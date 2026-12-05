import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/repository.dart';
import '../kinship/kinship.dart';
import '../models/balance.dart';
import '../models/event.dart';
import '../models/person.dart';
import '../settings_controller.dart';
import '../theme/app_theme.dart';
import '../l10n/l10n.dart';
import '../util/dates.dart';
import '../widgets/avatar.dart';
import '../widgets/event_card.dart';
import '../widgets/family_graph.dart';
import 'event_detail.dart';
import 'event_form.dart';
import 'person_form.dart';

/// 成员详情页：头部资料 + 差额清算面板 + 个人时光轴。
class PersonDetailPage extends StatefulWidget {
  const PersonDetailPage({super.key, required this.personId});

  final int personId;

  @override
  State<PersonDetailPage> createState() => _PersonDetailPageState();
}

class _DetailData {
  _DetailData(this.person, this.events, this.balance, this.byId, this.children);
  final Person? person;
  final List<Event> events;
  final PersonBalance balance;
  final Map<int, Person> byId;
  final List<Person> children; // 父/母指向该人的成员
}

class _PersonDetailPageState extends State<PersonDetailPage> {
  late final FolksRepository _repo;
  late Future<_DetailData> _future;

  @override
  void initState() {
    super.initState();
    _repo = context.read<FolksRepository>();
    _future = _load();
  }

  Person? _loaded; // 最近一次加载到的成员，供编辑按钮使用

  void _reload() {
    if (!mounted) return;
    setState(() {
      _future = _load();
    });
  }

  Future<void> _editPerson() async {
    final p = _loaded;
    if (p == null) return;
    final saved = await Navigator.of(context).push<Person>(
      MaterialPageRoute(builder: (_) => PersonFormPage(existing: p)),
    );
    if (saved != null) _reload();
  }

  Future<void> _openEvent(Event event) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => EventDetailPage(eventId: event.id)),
    );
    _reload(); // 详情里可能编辑/删除
  }

  /// 快捷「记一笔」：自动绑定当前这个人。
  Future<void> _addMemory(int personId) async {
    final saved = await Navigator.of(context).push<bool>(
      MaterialPageRoute(
          builder: (_) => EventFormPage(presetPersonIds: [personId])),
    );
    if (saved == true) _reload();
  }

  Future<void> _deletePerson() async {
    final p = _loaded;
    if (p == null) return;
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(context.l10n.deleteMemberTitle),
        content: Text(context.l10n.deleteMemberBody(p.displayName)),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(context.l10n.actionCancel)),
          FilledButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(context.l10n.actionDelete)),
        ],
      ),
    );
    if (ok == true) {
      await _repo.deletePerson(p.id);
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text(context.l10n.toastDeleted)),
        );
        Navigator.of(context).pop(true);
      }
    }
  }

  Future<_DetailData> _load() async {
    final person = await _repo.getPerson(widget.personId);
    final events = await _repo.getEventsByPerson(widget.personId);
    final balance = await _repo.getBalanceWith(widget.personId);
    final all = await _repo.getAllPersons();
    final children = all
        .where((p) =>
            p.fatherId == widget.personId || p.motherId == widget.personId)
        .toList();
    return _DetailData(
      person,
      events,
      balance,
      {for (final p in all) p.id: p},
      children,
    );
  }

  // ── 关系：每个"添加"入口都先让你「链接已有」或「新建」，并排除会成环/自身的人 ──

  /// 选择器：返回 'new'（新建）/ int（已有 id）/ null（取消）。带搜索。
  Future<Object?> _pickRelative(String createLabel, List<Person> candidates) {
    return showModalBottomSheet<Object>(
      context: context,
      isScrollControlled: true,
      builder: (_) =>
          _RelativePickerSheet(createLabel: createLabel, candidates: candidates),
    );
  }

  /// 解析"当前这人作为孩子的家长"是父还是母（性别推断，未知则问）。null=取消。
  Future<bool?> _resolveParentRole(Person parent) async {
    if (parent.gender == Gender.male) return true;
    if (parent.gender == Gender.female) return false;
    return showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(ctx.l10n.chooseParentRole),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(ctx.l10n.relationFather)),
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(ctx.l10n.relationMother)),
        ],
      ),
    );
  }

  Future<Person?> _pushAddFamily({Gender? forcedGender}) =>
      Navigator.of(context).push<Person>(MaterialPageRoute(
          builder: (_) => PersonFormPage(
              group: PersonGroup.family,
              showRelations: false,
              forcedGender: forcedGender)));

  Future<void> _addChild(Person parent) async {
    final isFather = await _resolveParentRole(parent);
    if (isFather == null || !mounted) return;
    final all = await _repo.getAllPersons();
    final exclude = {parent.id, ...ancestorIds(parent.id, all)};
    final candidates = all.where((c) => !exclude.contains(c.id)).toList();
    if (!mounted) return;
    final pick = await _pickRelative(context.l10n.addChild, candidates);
    if (pick == null || !mounted) return;
    final int childId;
    if (pick == 'new') {
      // 表单负责建人（带"添加子女"标题、分组随家长）；关系统一交给 linkChild。
      final created = await Navigator.of(context).push<Person>(
        MaterialPageRoute(
            builder: (_) => PersonFormPage(
                parentOf: parent,
                parentIsFather: isFather,
                showRelations: false)),
      );
      if (created == null) return;
      childId = created.id;
    } else {
      childId = pick as int;
    }
    // 孩子挂到这位家长，并把家长的配偶一并补到另一侧空位（见 linkChild）。
    await _repo.linkChild(parent.id, childId, parentIsFather: isFather);
    _reload();
  }

  Future<void> _addParent(bool isFather) async {
    final p = _loaded;
    if (p == null) return;
    final all = await _repo.getAllPersons();
    final exclude = {p.id, ...descendantIds(p.id, all)};
    // 软过滤：只排除"明确异性"的候选（父排除女、母排除男），保留同性 + 未知性别。
    final wrongGender = isFather ? Gender.female : Gender.male;
    final candidates = all
        .where((c) => !exclude.contains(c.id) && c.gender != wrongGender)
        .toList();
    if (!mounted) return;
    final pick = await _pickRelative(
        isFather ? context.l10n.addFather : context.l10n.addMother, candidates);
    if (pick == null) return;
    int? parentId;
    if (pick == 'new') {
      // 以父/母角色新建：性别在表单里就锁定（父=男、母=女）。
      final created = await _pushAddFamily(
          forcedGender: isFather ? Gender.male : Gender.female);
      if (created == null) return;
      parentId = created.id;
    } else {
      parentId = pick as int;
    }
    await _repo.setParent(p.id, parentId, asFather: isFather);
    _reload();
  }

  Future<void> _addSpouseFor() async {
    final p = _loaded;
    if (p == null) return;
    final all = await _repo.getAllPersons();
    final candidates = all.where((c) => c.id != p.id).toList();
    if (!mounted) return;
    final pick = await _pickRelative(context.l10n.addSpouse, candidates);
    if (pick == null) return;
    int? spouseId;
    if (pick == 'new') {
      final created = await _pushAddFamily();
      if (created == null) return;
      spouseId = created.id;
    } else {
      spouseId = pick as int;
    }
    await _repo.setSpouse(p.id, spouseId);
    _reload();
  }

  Future<void> _unlinkParent(bool isFather) async {
    final p = _loaded;
    if (p == null) return;
    await _repo.updatePerson(
        isFather ? p.copyWith(fatherId: null) : p.copyWith(motherId: null));
    _reload();
  }

  Future<void> _unlinkSpouseFor() async {
    final p = _loaded;
    if (p == null) return;
    await _repo.clearSpouse(p.id);
    _reload();
  }

  /// 从子女区解除某个孩子的链接（清掉孩子指向当前这人的父/母）。
  Future<void> _unlinkChild(Person child) async {
    final me = _loaded;
    if (me == null) return;
    await _repo.updatePerson(child.copyWith(
      fatherId: child.fatherId == me.id ? null : child.fatherId,
      motherId: child.motherId == me.id ? null : child.motherId,
    ));
    _reload();
  }

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<_DetailData>(
      future: _future,
      builder: (context, snap) {
        final person = snap.data?.person;
        _loaded = person;
        return Scaffold(
          appBar: AppBar(
            actions: [
              if (person != null)
                IconButton(
                  icon: const Icon(Icons.edit_outlined),
                  tooltip: context.l10n.actionEdit,
                  onPressed: _editPerson,
                ),
              // "我"是固定成员，不提供删除。
              if (person != null && !person.isSelf)
                IconButton(
                  icon: const Icon(Icons.delete_outline),
                  tooltip: context.l10n.actionDelete,
                  onPressed: _deletePerson,
                ),
            ],
          ),
          body: _body(context, snap),
        );
      },
    );
  }

  /// 与"我"的互相称呼：(我叫 TA, TA 叫我)。本人、无"我"、或与我不相连时为 null。
  /// 我叫 TA 时，手填的称呼优先于推算结果。
  (String, String)? _kinWithSelf(
      Person person, Map<int, Person> byId, KinDialect dialect) {
    final self = byId.values.where((p) => p.isSelf).firstOrNull;
    if (self == null || self.id == person.id) return null;
    final all = byId.values.toList();
    final mine = kinshipBetween(self.id, person.id, all, dialect: dialect);
    final theirs = kinshipBetween(person.id, self.id, all, dialect: dialect);
    if (mine == null || theirs == null) return null;
    return (person.customAppellation ?? mine.title, theirs.title);
  }

  Widget _body(BuildContext context, AsyncSnapshot<_DetailData> snap) {
    if (snap.connectionState != ConnectionState.done) {
      return const Center(child: CircularProgressIndicator());
    }
    final data = snap.data!;
    final person = data.person;
    if (person == null) {
      return Center(child: Text(context.l10n.personGone));
    }
    return ListView(
            padding: const EdgeInsets.all(Dim.pad),
            children: [
              _Header(person: person, kin: _kinWithSelf(
                      person, data.byId, watchKinDialect(context))),
              const SizedBox(height: Dim.gap),
              if (person.group == PersonGroup.family ||
                  person.fatherId != null ||
                  person.motherId != null ||
                  person.spouseId != null)
                _Relations(
                  person: person,
                  byId: data.byId,
                  showAdd: person.group == PersonGroup.family,
                  onOpen: _open,
                  onAddParent: _addParent,
                  onAddSpouse: _addSpouseFor,
                  onUnlinkParent: _unlinkParent,
                  onUnlinkSpouse: _unlinkSpouseFor,
                ),
              _ContactInfo(person: person),
              _DatesSection(person: person),
              const SizedBox(height: Dim.gap),
              _ChildrenSection(
                children: data.children,
                // 年龄已知且未满 18 则不显示「添加子女」（数据合理性软门槛）；年龄未知照常显示。
                showAdd: (person.ageAt(DateTime.now()) ?? 99) >= 18,
                onOpen: _open,
                onAdd: () => _addChild(person),
                onUnlink: _unlinkChild,
              ),
              if (data.balance.hasAny) ...[
                const SizedBox(height: Dim.gap),
                _BalancePanel(balance: data.balance),
              ],
              const SizedBox(height: 24),
              Row(
                children: [
                  Text(context.l10n.timelineTitle,
                      style: Theme.of(context).textTheme.titleMedium),
                  const Spacer(),
                  TextButton.icon(
                    onPressed: () => _addMemory(person.id),
                    icon: const Icon(Icons.add, size: 18),
                    label: Text(context.l10n.recordEntry),
                  ),
                ],
              ),
              const SizedBox(height: Dim.gap),
              if (data.events.isEmpty)
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Center(
                    child: Text(context.l10n.noRecordsWith(person.displayName),
                        style: Theme.of(context).textTheme.bodySmall),
                  ),
                )
              else
                for (var i = 0; i < data.events.length; i++)
                  EventTimelineRow(
                    event: data.events[i],
                    byId: data.byId,
                    first: i == 0,
                    last: i == data.events.length - 1,
                    padding: EdgeInsets.zero,
                    onTap: () => _openEvent(data.events[i]),
                  ),
            ],
    );
  }

  void _open(int personId) {
    Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => PersonDetailPage(personId: personId)),
    );
  }
}

/// 关系选择器底部弹层：顶部「新建」+ 搜索框 + 可链接的已有成员列表。
class _RelativePickerSheet extends StatefulWidget {
  const _RelativePickerSheet(
      {required this.createLabel, required this.candidates});
  final String createLabel;
  final List<Person> candidates;

  @override
  State<_RelativePickerSheet> createState() => _RelativePickerSheetState();
}

class _RelativePickerSheetState extends State<_RelativePickerSheet> {
  final _q = TextEditingController();

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final q = _q.text.trim().toLowerCase();
    final filtered = q.isEmpty
        ? widget.candidates
        : widget.candidates.where((c) {
            return c.name.toLowerCase().contains(q) ||
                (c.realName?.toLowerCase().contains(q) ?? false) ||
                (c.customAppellation?.toLowerCase().contains(q) ?? false) ||
                c.tags.any((t) => t.toLowerCase().contains(q));
          }).toList();

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.6,
          child: Column(
            children: [
              ListTile(
                leading: const Icon(Icons.person_add_alt_1),
                title: Text(widget.createLabel),
                onTap: () => Navigator.pop(context, 'new'),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(Dim.pad, 0, Dim.pad, 8),
                child: TextField(
                  controller: _q,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView(
                  children: [
                    for (final c in filtered)
                      ListTile(
                        leading: Avatar(
                            name: c.name, photoPath: c.photoPath, radius: 16),
                        title: Text(c.displayName),
                        onTap: () => Navigator.pop(context, c.id),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.person, this.kin});
  final Person person;

  /// (我叫 TA, TA 叫我)，见 `_kinWithSelf`。
  final (String, String)? kin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final age = person.ageAt(DateTime.now());
    final kin = this.kin;
    final meta = [
      // 有互称行时，手填称呼已体现在"你叫 TA"里，不再重复。
      if (kin == null && person.customAppellation != null)
        person.customAppellation!,
      person.gender.label(context.l10n),
      if (age != null) context.l10n.ageYears(age),
    ].join(' · ');

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Avatar(name: person.name, photoPath: person.photoPath, radius: 32),
            const SizedBox(width: Dim.pad),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(person.displayName,
                      style: theme.textTheme.headlineSmall),
                  const SizedBox(height: 4),
                  Text(meta,
                      style: theme.textTheme.bodyMedium
                          ?.copyWith(color: scheme.onSurfaceVariant)),
                  if (person.tags.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    Wrap(
                      spacing: 6,
                      runSpacing: 6,
                      children: [
                        for (final t in person.tags)
                          Chip(
                            label: Text('#$t'),
                            visualDensity: VisualDensity.compact,
                            materialTapTargetSize:
                                MaterialTapTargetSize.shrinkWrap,
                          ),
                      ],
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        if (kin != null) ...[
          const SizedBox(height: Dim.pad),
          _KinCard(youCall: kin.$1, callsYou: kin.$2),
        ],
      ],
    );
  }
}

/// 互相称呼：一张两格卡片，左"你叫 TA"、右"TA 叫你"，称呼用大字。
class _KinCard extends StatelessWidget {
  const _KinCard({required this.youCall, required this.callsYou});
  final String youCall;
  final String callsYou;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    Widget half(String label, String title, {required bool accent}) =>
        Expanded(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 12, 14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style:
                        TextStyle(fontSize: 12, color: scheme.onSurfaceVariant)),
                const SizedBox(height: 4),
                Text(title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      fontSize: 22,
                      fontWeight: FontWeight.w700,
                      color: accent ? scheme.primary : scheme.onSurface,
                    )),
              ],
            ),
          ),
        );
    return Card(
      child: IntrinsicHeight(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            half(t.kinYouCall, youCall, accent: true),
            VerticalDivider(width: 1, color: scheme.outlineVariant),
            half(t.kinCallsYou, callsYou, accent: false),
          ],
        ),
      ),
    );
  }
}

/// 家族关系：父 / 母 / 配偶。已有的可点进、可解除；空槽位（家族）可添加。
class _Relations extends StatelessWidget {
  const _Relations({
    required this.person,
    required this.byId,
    required this.showAdd,
    required this.onOpen,
    required this.onAddParent,
    required this.onAddSpouse,
    required this.onUnlinkParent,
    required this.onUnlinkSpouse,
  });

  final Person person;
  final Map<int, Person> byId;
  final bool showAdd; // 家族才显示「添加父母/配偶」
  final void Function(int personId) onOpen;
  final void Function(bool isFather) onAddParent;
  final VoidCallback onAddSpouse;
  final void Function(bool isFather) onUnlinkParent;
  final VoidCallback onUnlinkSpouse;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final rows = <Widget>[];

    void existing(String label, int id, VoidCallback onUnlink) {
      final p = byId[id];
      if (p == null) return;
      rows.add(ListTile(
        dense: true,
        leading: const Icon(Icons.link, size: 18),
        title: Text('$label: ${p.displayName}'),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            IconButton(
              icon: const Icon(Icons.link_off, size: 18),
              tooltip: t.removeLink,
              onPressed: onUnlink,
            ),
            const Icon(Icons.chevron_right, size: 18),
          ],
        ),
        onTap: () => onOpen(p.id),
      ));
    }

    void addBtn(String label, VoidCallback onTap) {
      rows.add(ListTile(
        dense: true,
        leading: const Icon(Icons.person_add_alt, size: 18),
        title: Text(label),
        onTap: onTap,
      ));
    }

    if (person.fatherId != null) {
      existing(t.relationFather, person.fatherId!, () => onUnlinkParent(true));
    } else if (showAdd) {
      addBtn(t.addFather, () => onAddParent(true));
    }
    if (person.motherId != null) {
      existing(t.relationMother, person.motherId!, () => onUnlinkParent(false));
    } else if (showAdd) {
      addBtn(t.addMother, () => onAddParent(false));
    }
    if (person.spouseId != null) {
      existing(t.relationSpouse, person.spouseId!, onUnlinkSpouse);
    } else if (showAdd) {
      addBtn(t.addSpouse, onAddSpouse);
    }

    if (rows.isEmpty) return const SizedBox.shrink();
    return Card(clipBehavior: Clip.antiAlias, child: Column(children: rows));
  }
}

/// 子女区：列出父/母指向该人的成员，并提供「添加子女」（家族/圈子通用）。
class _ChildrenSection extends StatelessWidget {
  const _ChildrenSection(
      {required this.children,
      required this.showAdd,
      required this.onOpen,
      required this.onAdd,
      required this.onUnlink});
  final List<Person> children;
  final bool showAdd;
  final void Function(int personId) onOpen;
  final VoidCallback onAdd;
  final void Function(Person child) onUnlink;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    // 既无子女、又不允许添加 → 整块不显示。
    if (children.isEmpty && !showAdd) return const SizedBox.shrink();
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (final c in children)
            ListTile(
              dense: true,
              leading: Avatar(name: c.name, photoPath: c.photoPath, radius: 16),
              title: Text(c.displayName),
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  IconButton(
                    icon: const Icon(Icons.link_off, size: 18),
                    tooltip: t.removeLink,
                    onPressed: () => onUnlink(c),
                  ),
                  const Icon(Icons.chevron_right, size: 18),
                ],
              ),
              onTap: () => onOpen(c.id),
            ),
          if (showAdd)
            ListTile(
              dense: true,
              leading: const Icon(Icons.person_add_alt, size: 18),
              title: Text(t.addChild),
              onTap: onAdd,
            ),
        ],
      ),
    );
  }
}

/// 重要日期：生日（按精度显示）+ 各纪念日，含"还有 N 天"。
class _DatesSection extends StatelessWidget {
  const _DatesSection({required this.person});
  final Person person;

  String _fmt(DateTime d) =>
      '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';

  Widget? _countdown(BuildContext context, DateTime date) {
    final days = daysUntilNextBirthday(date, DateTime.now());
    final t = context.l10n;
    final text = days == 0 ? t.dateToday : t.birthdayInDays(days);
    return Text(text,
        style: TextStyle(
            color: days == 0
                ? Theme.of(context).colorScheme.primary
                : Theme.of(context).colorScheme.onSurfaceVariant,
            fontSize: 12));
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final rows = <Widget>[];

    if (person.birthDate != null) {
      rows.add(ListTile(
        dense: true,
        leading: const Icon(Icons.cake_outlined, size: 18),
        title: Text(t.labelBirthday),
        subtitle: Text(person.birthDisplay!),
        trailing: person.canRemindBirthday
            ? _countdown(context, person.birthDate!)
            : null,
      ));
    }
    for (final a in person.anniversaries) {
      rows.add(ListTile(
        dense: true,
        leading: const Icon(Icons.event_outlined, size: 18),
        title: Text(a.label),
        subtitle: Text(_fmt(a.date)),
        trailing: _countdown(context, a.date),
      ));
    }

    if (rows.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: Dim.gap),
      child: Card(clipBehavior: Clip.antiAlias, child: Column(children: rows)),
    );
  }
}

class _ContactInfo extends StatelessWidget {
  const _ContactInfo({required this.person});
  final Person person;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    if (person.phone != null) {
      rows.add(ListTile(
        dense: true,
        leading: const Icon(Icons.phone_outlined, size: 18),
        title: Text(person.phone!),
        trailing: const Icon(Icons.call, size: 16),
        onTap: () => _launch(context, 'tel:${person.phone}'),
      ));
    }
    if (person.email != null) {
      rows.add(ListTile(
        dense: true,
        leading: const Icon(Icons.email_outlined, size: 18),
        title: Text(person.email!),
        trailing: const Icon(Icons.mail_outline, size: 16),
        onTap: () => _launch(context, 'mailto:${person.email}'),
      ));
    }
    if (rows.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: const EdgeInsets.only(top: Dim.gap),
      child: Card(clipBehavior: Clip.antiAlias, child: Column(children: rows)),
    );
  }

  Future<void> _launch(BuildContext context, String uri) async {
    final parsed = Uri.tryParse(uri);
    if (parsed != null) await launchUrl(parsed); // 失败静默（无可用拨号/邮件应用）
  }
}

/// 人情往来面板：客观呈现你支出 / 收到的总额，不做顺差/逆差的金钱判断。
class _BalancePanel extends StatelessWidget {
  const _BalancePanel({required this.balance});
  final PersonBalance balance;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return Card(
      color: scheme.primary.withValues(alpha: 0.06),
      child: Padding(
        padding: const EdgeInsets.all(Dim.pad),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(context.l10n.exchangesTitle, style: theme.textTheme.bodySmall),
            const SizedBox(height: Dim.gap),
            Row(
              children: [
                _Stat(label: context.l10n.youGave, value: balance.totalExpense),
                const SizedBox(width: 32),
                _Stat(
                    label: context.l10n.youReceived,
                    value: balance.totalIncome),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.value});
  final String label;
  final double value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: theme.textTheme.bodySmall),
        const SizedBox(height: 2),
        Text('¥${value.toStringAsFixed(0)}',
            style: theme.textTheme.titleMedium),
      ],
    );
  }
}
