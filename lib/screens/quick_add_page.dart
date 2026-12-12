import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/repository.dart';
import '../l10n/l10n.dart';
import '../models/person.dart';
import '../settings_controller.dart';
import '../theme/app_theme.dart';
import '../widgets/tag_suggestions.dart';

/// 快速添加多位朋友：一次输入好几个名字，每人点一下性别（必填），统一打标签。
/// 生日等其他资料以后点进去再补。
///
/// 返回这批人打上的第一个标签（圈子列表据此直接筛到这批人）；没打标签返回 ''；
/// 取消返回 null。
class QuickAddPage extends StatefulWidget {
  const QuickAddPage({super.key});

  @override
  State<QuickAddPage> createState() => _QuickAddPageState();
}

/// 名字之间的分隔：空格、逗号、顿号、分号、换行。
final _nameSeparators = RegExp(r'[\s,，、;；]+');
final _tagSeparators = RegExp(r'[,，;；\s]+');

class _QuickAddPageState extends State<QuickAddPage> {
  final _names = TextEditingController();
  final _tags = TextEditingController();
  final _genders = <String, Gender>{}; // 按名字记，改名字列表时已选的不丢
  Set<String> _existingNames = const {};
  List<String> _allTags = const [];
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    final repo = context.read<FolksRepository>();
    repo.getPersonsByGroup(PersonGroup.circle).then((list) {
      if (mounted) setState(() => _existingNames = {for (final p in list) p.name});
    });
    repo.getAllTags().then((tags) {
      if (mounted) setState(() => _allTags = tags);
    });
  }

  @override
  void dispose() {
    _names.dispose();
    _tags.dispose();
    super.dispose();
  }

  /// 输入框里解析出的名字：去掉空的、去重，保持输入顺序。
  List<String> get _parsed => {
        for (final n in _names.text.split(_nameSeparators))
          if (n.trim().isNotEmpty) n.trim(),
      }.toList();

  List<String> get _tagList =>
      {for (final t in _tags.text.split(_tagSeparators)) if (t.isNotEmpty) t}
          .toList();

  bool get _dirty => _names.text.trim().isNotEmpty || _tags.text.isNotEmpty;

  /// 删掉某一行：从输入框里去掉这个名字，其余名字用空格重新连起来。
  void _remove(String name) {
    _names.text = _parsed.where((n) => n != name).join(' ');
    setState(() {});
  }

  void _setAll(Gender g) => setState(() {
        for (final n in _parsed) {
          _genders[n] = g;
        }
      });

  Future<void> _submit() async {
    final names = _parsed;
    final tags = _tagList;
    setState(() => _saving = true);
    final repo = context.read<FolksRepository>();
    final lunar = readLunarByDefault(context);
    for (final n in names) {
      await repo.addPerson(Person(
        id: 0, // addPerson 分配真实 id
        name: n,
        gender: _genders[n]!,
        inFamily: false,
        inCircle: true,
        tags: tags,
        remindLunarBirthday: lunar,
      ));
    }
    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(context.l10n.quickAddDone(names.length))));
    Navigator.pop(context, tags.isEmpty ? '' : tags.first);
  }

  Future<bool> _confirmDiscard() async {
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
  Widget build(BuildContext context) {
    final t = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final names = _parsed;
    final missing = names.where((n) => _genders[n] == null).length;
    final canSubmit = names.isNotEmpty && missing == 0 && !_saving;

    return PopScope(
      canPop: !_dirty || _saving,
      onPopInvokedWithResult: (didPop, _) async {
        if (didPop) return;
        if (await _confirmDiscard() && context.mounted) Navigator.pop(context);
      },
      child: Scaffold(
        appBar: AppBar(title: Text(t.quickAddTitle)),
        body: ListView(
          padding: const EdgeInsets.all(Dim.pad),
          children: [
            TextField(
              controller: _names,
              autofocus: true,
              minLines: 2,
              maxLines: 5,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: t.quickAddNamesLabel,
                hintText: t.quickAddNamesHint,
                alignLabelWithHint: true,
                border: const OutlineInputBorder(),
              ),
            ),
            if (names.isNotEmpty) ...[
              const SizedBox(height: Dim.gap),
              Row(
                children: [
                  const Spacer(),
                  TextButton(
                      onPressed: () => _setAll(Gender.male),
                      child: Text(t.quickAddAllMale)),
                  TextButton(
                      onPressed: () => _setAll(Gender.female),
                      child: Text(t.quickAddAllFemale)),
                ],
              ),
              Card(
                clipBehavior: Clip.antiAlias,
                child: Column(
                  children: [
                    for (var i = 0; i < names.length; i++) ...[
                      if (i > 0) const Divider(height: 1),
                      _NameRow(
                        name: names[i],
                        gender: _genders[names[i]],
                        sameName: _existingNames.contains(names[i]),
                        onGender: (g) =>
                            setState(() => _genders[names[i]] = g),
                        onRemove: () => _remove(names[i]),
                      ),
                    ],
                  ],
                ),
              ),
            ],
            const SizedBox(height: Dim.pad),
            TextField(
              controller: _tags,
              onChanged: (_) => setState(() {}),
              decoration: InputDecoration(
                labelText: t.quickAddTagsLabel,
                border: const OutlineInputBorder(),
              ),
            ),
            TagSuggestions(
              all: _allTags,
              controller: _tags,
              onChanged: () => setState(() {}),
            ),
          ],
        ),
        bottomNavigationBar: SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(Dim.pad, 8, Dim.pad, Dim.pad),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                if (names.isNotEmpty && missing > 0)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Text(t.quickAddMissingGender(missing),
                        style: TextStyle(
                            fontSize: 13, color: scheme.onSurfaceVariant)),
                  ),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton(
                    onPressed: canSubmit ? _submit : null,
                    child: Text(t.quickAddSubmit(names.length)),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// 一行：名字 + 男 / 女 + 删除。和圈子里已有的人重名时轻轻提示一句（不拦着，同名的人很常见）。
class _NameRow extends StatelessWidget {
  const _NameRow({
    required this.name,
    required this.gender,
    required this.sameName,
    required this.onGender,
    required this.onRemove,
  });

  final String name;
  final Gender? gender;
  final bool sameName;
  final ValueChanged<Gender> onGender;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.fromLTRB(Dim.pad, 6, 4, 6),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(name, style: Theme.of(context).textTheme.titleMedium),
                if (sameName)
                  Text(t.quickAddSameName,
                      style: TextStyle(
                          fontSize: 12, color: scheme.onSurfaceVariant)),
              ],
            ),
          ),
          SegmentedButton<Gender>(
            emptySelectionAllowed: true,
            showSelectedIcon: false,
            segments: [
              ButtonSegment(value: Gender.male, label: Text(t.genderMale)),
              ButtonSegment(value: Gender.female, label: Text(t.genderFemale)),
            ],
            selected: gender == null ? const {} : {gender!},
            onSelectionChanged: (s) {
              if (s.isNotEmpty) onGender(s.first);
            },
          ),
          IconButton(
            tooltip: MaterialLocalizations.of(context).deleteButtonTooltip,
            onPressed: onRemove,
            icon: const Icon(Icons.close),
          ),
        ],
      ),
    );
  }
}
