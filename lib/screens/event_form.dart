import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:provider/provider.dart';

import '../backup/backup_controller.dart' show formatBytes;
import '../data/repository.dart';
import '../l10n/l10n.dart';
import '../models/event.dart';
import '../models/person.dart';
import '../storage/photo_store.dart';
import '../theme/app_theme.dart';
import '../util/person_match.dart';
import '../widgets/event_style.dart';
import '../widgets/local_image.dart';
import '../widgets/tag_suggestions.dart';

/// 记一笔回忆 / 人情往来：新增或编辑。传 [existing] 进入编辑模式。
/// 返回 true 表示已保存。
class EventFormPage extends StatefulWidget {
  const EventFormPage(
      {super.key, this.existing, this.presetPersonIds = const []});

  final Event? existing;

  /// 新增时预先勾选的人物（如从某人详情页「记一笔」自动绑定 ta）。
  final List<int> presetPersonIds;

  bool get isEditing => existing != null;

  @override
  State<EventFormPage> createState() => _EventFormPageState();
}

class _EventFormPageState extends State<EventFormPage> {
  late final FolksRepository _repo;
  final _formKey = GlobalKey<FormState>();

  final _title = TextEditingController();
  final _amount = TextEditingController();
  final _detail = TextEditingController();
  final _tags = TextEditingController();

  EventType _type = EventType.material;
  MoneyDirection _direction = MoneyDirection.expense;
  late DateTime _occurDate;
  final Set<int> _selected = {};
  /// 照片路径：已存好的（库里的路径）+ 刚选还没存的（picker 给的临时路径，见 [_pending]）。
  final List<String> _photos = [];

  /// 刚选、还没存进 App 的图（临时路径 → 文件）。保存时才压缩/复制。
  final Map<String, XFile> _pending = {};
  int _pendingBytes = 0;

  /// 「原图」：对这次新加的所有照片生效。默认压缩。
  bool _original = false;
  bool _saving = false;
  List<Person> _people = const [];
  List<String> _tagSuggestions = const [];
  bool _dirty = false;

  void _markDirty() {
    if (!_dirty) setState(() => _dirty = true);
  }

  bool get _isMoney => _type == EventType.material;

  @override
  void initState() {
    super.initState();
    _repo = context.read<FolksRepository>();

    final e = widget.existing;
    if (e != null) {
      _type = e.type;
      _title.text = e.title;
      _detail.text = e.detail ?? '';
      _direction = e.direction ?? MoneyDirection.expense;
      _amount.text = e.amount?.toStringAsFixed(0) ?? '';
      _occurDate = e.occurDate;
      _selected.addAll(e.boundPersonIds);
      _photos.addAll(e.photoPaths);
      _tags.text = e.tags.join(' ');
    } else {
      _occurDate = DateTime.now();
      _selected.addAll(widget.presetPersonIds); // 预绑定（详情页「记一笔」）
    }

    _repo.getAllPersons().then((list) {
      if (mounted) setState(() => _people = list);
    });
    _repo.getAllEventTags().then((tags) {
      if (mounted) setState(() => _tagSuggestions = tags);
    });

    for (final c in [_title, _amount, _detail, _tags]) {
      c.addListener(_markDirty);
    }
  }

  /// 返回 true 表示可离开（无改动或已确认放弃）。
  Future<bool> _confirmDiscard() async {
    if (!_dirty) return true;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l10n.discardTitle),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(ctx.l10n.actionCancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(ctx.l10n.actionDiscard)),
        ],
      ),
    );
    return ok ?? false;
  }

  @override
  void dispose() {
    _title.dispose();
    _amount.dispose();
    _detail.dispose();
    _tags.dispose();
    super.dispose();
  }

  Future<void> _addPhotos() async {
    final picked = await ImagePicker().pickMultiImage();
    if (picked.isEmpty) return;
    setState(() {
      for (final x in picked) {
        _photos.add(x.path);
        _pending[x.path] = x;
      }
      _dirty = true;
    });
    await _recountPending();
  }

  void _removePhoto(int i) {
    setState(() {
      _pending.remove(_photos.removeAt(i));
      _dirty = true;
    });
    _recountPending();
  }

  Future<void> _recountPending() async {
    var total = 0;
    for (final x in _pending.values.toList()) {
      total += await x.length();
    }
    if (mounted) setState(() => _pendingBytes = total);
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _occurDate,
      firstDate: DateTime(1970),
      lastDate: DateTime.now(),
      helpText: context.l10n.fieldOccurDate,
    );
    if (picked != null) {
      setState(() {
        _occurDate = picked;
        _dirty = true;
      });
    }
  }

  Future<void> _save() async {
    if (_saving) return;
    if (!_formKey.currentState!.validate()) return;
    if (_selected.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.atLeastOnePerson)),
      );
      return;
    }
    setState(() => _saving = true);
    try {
      await _savePending();
      await _saveEvent();
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  /// 把刚选的图压缩（或原样）存进 App，路径换成库里的路径。
  Future<void> _savePending() async {
    for (var i = 0; i < _photos.length; i++) {
      final x = _pending[_photos[i]];
      if (x == null) continue;
      _photos[i] = await PhotoStore.savePhoto(x, original: _original);
    }
    _pending.clear();
  }

  Future<void> _saveEvent() async {
    final draft = Event(
      id: widget.existing?.id ?? 0,
      type: _type,
      title: _title.text.trim(),
      detail: _detail.text.trim().isEmpty ? null : _detail.text.trim(),
      occurDate: _occurDate,
      boundPersonIds: _selected.toList(),
      photoPaths: List.of(_photos),
      tags: _tags.text
          .split(RegExp(r'[,，;；\s]+'))
          .where((e) => e.isNotEmpty)
          .toList(),
      direction: _isMoney ? _direction : null,
      amount: _isMoney ? double.tryParse(_amount.text.trim()) : null,
    );
    if (widget.isEditing) {
      await _repo.updateEvent(draft);
    } else {
      await _repo.addEvent(draft);
    }
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.toastSaved)),
      );
      Navigator.of(context).pop(true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final dateText =
        '${_occurDate.year}-${_occurDate.month.toString().padLeft(2, '0')}-${_occurDate.day.toString().padLeft(2, '0')}';

    return PopScope(
      canPop: !_dirty,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        final discard = await _confirmDiscard();
        if (discard && context.mounted) Navigator.pop(context);
      },
      child: Scaffold(
      appBar: AppBar(
        title: Text(widget.isEditing ? t.editEntry : t.recordEntry),
        actions: [
          _saving
              ? const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 20),
                  child: Center(
                      child: SizedBox.square(
                          dimension: 20,
                          child: CircularProgressIndicator(strokeWidth: 2))),
                )
              : TextButton(onPressed: _save, child: Text(t.actionSave)),
        ],
      ),
      body: Form(
        key: _formKey,
        child: ListView(
          padding: const EdgeInsets.all(Dim.pad),
          children: [
            SegmentedButton<EventType>(
              segments: [
                for (final type in EventType.values)
                  ButtonSegment(
                      value: type,
                      icon: Icon(eventTypeIcon(type), size: 18),
                      label: Text(type.label(t))),
              ],
              selected: {_type},
              onSelectionChanged: (s) => setState(() {
                _type = s.first;
                _dirty = true;
              }),
            ),
            const SizedBox(height: Dim.gap),
            TextFormField(
              controller: _title,
              decoration: InputDecoration(
                  labelText: t.fieldEventTitle,
                  hintText: t.fieldEventTitleHint,
                  border: const OutlineInputBorder()),
              validator: (v) =>
                  (v == null || v.trim().isEmpty) ? t.validateTitle : null,
            ),
            const SizedBox(height: Dim.gap),
            ListTile(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(4),
                side: BorderSide(color: Theme.of(context).colorScheme.outline),
              ),
              leading: const Icon(Icons.event_outlined),
              title: Text(t.fieldOccurDate),
              subtitle: Text(dateText),
              trailing: const Icon(Icons.calendar_today, size: 18),
              onTap: _pickDate,
            ),
            if (_isMoney) ...[
              const SizedBox(height: Dim.gap),
              SegmentedButton<MoneyDirection>(
                segments: [
                  ButtonSegment(
                      value: MoneyDirection.expense, label: Text(t.dirExpense)),
                  ButtonSegment(
                      value: MoneyDirection.income, label: Text(t.dirIncome)),
                ],
                selected: {_direction},
                onSelectionChanged: (s) => setState(() {
                  _direction = s.first;
                  _dirty = true;
                }),
              ),
              const SizedBox(height: Dim.gap),
              TextFormField(
                controller: _amount,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                    labelText: t.fieldAmount,
                    prefixText: '¥ ',
                    border: const OutlineInputBorder()),
              ),
            ],
            const SizedBox(height: 20),
            Text(t.relatedPeopleReq,
                style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(height: 4),
            Text(t.relatedPeopleHint,
                style: Theme.of(context).textTheme.bodySmall),
            const SizedBox(height: Dim.gap),
            _PeoplePicker(
              people: _people,
              selected: _selected,
              onChanged: _markDirty,
            ),
            const SizedBox(height: 20),
            Row(
              children: [
                Text(t.sectionPhotos,
                    style: Theme.of(context).textTheme.titleMedium),
                const Spacer(),
                TextButton.icon(
                  onPressed: _addPhotos,
                  icon: const Icon(Icons.add_photo_alternate_outlined, size: 18),
                  label: Text(t.actionAdd),
                ),
              ],
            ),
            if (_photos.isNotEmpty)
              SizedBox(
                height: 80,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: _photos.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (_, i) => Stack(
                    children: [
                      LocalImage(_photos[i], size: 80),
                      Positioned(
                        right: 0,
                        top: 0,
                        child: GestureDetector(
                          onTap: () => _removePhoto(i),
                          child: Container(
                            decoration: const BoxDecoration(
                              color: Colors.black54,
                              shape: BoxShape.circle,
                            ),
                            child: const Icon(Icons.close,
                                size: 16, color: Colors.white),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            // 像微信发图：默认压缩，勾上存原图。只管这次新加的照片。
            if (_pending.isNotEmpty)
              Align(
                alignment: Alignment.centerLeft,
                child: InkWell(
                  borderRadius: BorderRadius.circular(8),
                  onTap: () => setState(() => _original = !_original),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Checkbox(
                        value: _original,
                        onChanged: (v) => setState(() => _original = v!),
                      ),
                      Text(_pendingBytes > 0
                          ? t.photoOriginalWithSize(formatBytes(_pendingBytes))
                          : t.photoOriginal),
                      const SizedBox(width: 8),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: Dim.gap),
            TextFormField(
              controller: _detail,
              maxLines: 3,
              decoration: InputDecoration(
                  labelText: t.fieldJournal,
                  border: const OutlineInputBorder()),
            ),
            const SizedBox(height: Dim.gap),
            TextFormField(
              controller: _tags,
              decoration: InputDecoration(
                labelText: t.fieldTags,
                hintText: t.eventTagsHint,
                border: const OutlineInputBorder(),
              ),
            ),
            TagSuggestions(
              all: _tagSuggestions,
              controller: _tags,
              onChanged: _markDirty,
            ),
          ],
        ),
      ),
      ),
    );
  }
}

/// 可搜索的多选人物：已选在上（可删），下方按搜索过滤未选的人。
class _PeoplePicker extends StatefulWidget {
  const _PeoplePicker(
      {required this.people, required this.selected, required this.onChanged});
  final List<Person> people;
  final Set<int> selected; // 就地修改
  final VoidCallback onChanged;

  @override
  State<_PeoplePicker> createState() => _PeoplePickerState();
}

class _PeoplePickerState extends State<_PeoplePicker> {
  final _q = TextEditingController();

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  void _toggle(int id, bool add) {
    setState(() => add ? widget.selected.add(id) : widget.selected.remove(id));
    widget.onChanged();
  }

  bool _match(Person p, String q) => personMatches(p, q);

  @override
  Widget build(BuildContext context) {
    final byId = {for (final p in widget.people) p.id: p};
    final q = _q.text.trim().toLowerCase();
    final selectedPeople =
        widget.selected.map((id) => byId[id]).whereType<Person>().toList();
    final candidates = widget.people
        .where((p) =>
            !widget.selected.contains(p.id) && (q.isEmpty || _match(p, q)))
        .toList();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (selectedPeople.isNotEmpty) ...[
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (final p in selectedPeople)
                InputChip(
                  label: Text(p.displayName),
                  onDeleted: () => _toggle(p.id, false),
                ),
            ],
          ),
          const SizedBox(height: Dim.gap),
        ],
        TextField(
          controller: _q,
          onChanged: (_) => setState(() {}),
          decoration: const InputDecoration(
            prefixIcon: Icon(Icons.search),
            isDense: true,
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 8),
        Wrap(
          spacing: 6,
          runSpacing: 6,
          children: [
            for (final p in candidates)
              ActionChip(
                label: Text(p.displayName),
                onPressed: () => _toggle(p.id, true),
              ),
          ],
        ),
      ],
    );
  }
}

