import 'package:flutter/material.dart';

import '../models/person.dart';
import '../l10n/l10n.dart';
import '../theme/app_theme.dart';
import '../util/repo_watcher.dart';
import '../widgets/avatar.dart';
import '../widgets/empty_hint.dart';
import '../widgets/search_button.dart';
import 'person_detail.dart';
import 'person_form.dart';

/// 圈子 Tab：平铺展示朋友，每人一行、标签挂在名下；顶部按标签筛选。
class CircleTab extends StatefulWidget {
  const CircleTab({super.key, this.title});

  /// AppBar 标题。放在「身边人」里时由外层传入家族/圈子切换器；为空则显示默认标题。
  final Widget? title;

  @override
  State<CircleTab> createState() => _CircleTabState();
}

class _CircleTabState extends State<CircleTab> with RepoWatcherState {
  late Future<List<Person>> _future;

  @override
  void initState() {
    super.initState();
    initRepoWatcher();
    _future = _load();
  }

  Future<List<Person>> _load() => repo.getPersonsByGroup(PersonGroup.circle);

  @override
  void reload() {
    if (!mounted) return;
    setState(() {
      _future = _load();
    });
  }

  Future<void> _addFriend() async {
    final added = await Navigator.of(context).push<Person>(
      MaterialPageRoute(
          builder: (_) => const PersonFormPage(group: PersonGroup.circle)),
    );
    if (added != null) reload();
  }

  /// 打开详情页，返回后刷新（详情页里可能编辑过资料）。
  Future<void> _openPerson(int personId) async {
    await Navigator.of(context).push(
      MaterialPageRoute(builder: (_) => PersonDetailPage(personId: personId)),
    );
    reload();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: widget.title ?? Text(context.l10n.tabCircle),
        actions: const [SearchButton()],
      ),
      body: FutureBuilder<List<Person>>(
        future: _future,
        builder: (context, snap) {
          if (snap.connectionState != ConnectionState.done) {
            return const Center(child: CircularProgressIndicator());
          }
          final people = snap.data ?? const <Person>[];
          if (people.isEmpty) {
            return EmptyHint(
              icon: Icons.groups_outlined,
              text: context.l10n.circleEmpty,
              actionLabel: context.l10n.addFriend,
              onAction: _addFriend,
            );
          }
          return _FriendList(people: people, onOpen: _openPerson);
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab_circle',
        onPressed: _addFriend,
        child: const Icon(Icons.person_add),
      ),
    );
  }
}

/// 平铺列表：每人只出现一次，标签挂在名字下方；顶部单选标签筛选条。
/// （旧版按标签分组，多标签的人会在多个分组里重复出现。）
class _FriendList extends StatefulWidget {
  const _FriendList({required this.people, required this.onOpen});
  final List<Person> people;
  final void Function(int personId) onOpen;

  @override
  State<_FriendList> createState() => _FriendListState();
}

class _FriendListState extends State<_FriendList> {
  /// null = 全部；'' = 未分组（无标签）；其它 = 某个标签。
  String? _tagFilter;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final people = widget.people;
    final tags = <String>{for (final p in people) ...p.tags}.toList()..sort();
    final hasUntagged = people.any((p) => p.tags.isEmpty);
    // 标签被删光后，原筛选失效则回到"全部"。
    final filter = (_tagFilter == null ||
            (_tagFilter!.isEmpty ? hasUntagged : tags.contains(_tagFilter)))
        ? _tagFilter
        : null;

    final shown = people.where((p) {
      if (filter == null) return true;
      if (filter.isEmpty) return p.tags.isEmpty;
      return p.tags.contains(filter);
    }).toList()
      ..sort((a, b) => a.displayName.compareTo(b.displayName));

    Widget chip(String label, String? value) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ChoiceChip(
            label: Text(label),
            selected: filter == value,
            onSelected: (_) => setState(() => _tagFilter = value),
          ),
        );

    return Column(
      children: [
        if (tags.isNotEmpty)
          SizedBox(
            height: 48,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: Dim.pad),
              children: [
                chip(t.filterAll, null),
                for (final tag in tags) chip('#$tag', tag),
                if (hasUntagged) chip(t.ungrouped, ''),
              ],
            ),
          ),
        Expanded(
          child: ListView(
            padding: const EdgeInsets.fromLTRB(
                Dim.pad, Dim.pad, Dim.pad, Dim.fabClearance),
            children: [
              if (shown.isNotEmpty)
                _PeopleCard(people: shown, onOpen: widget.onOpen),
            ],
          ),
        ),
      ],
    );
  }
}

class _PeopleCard extends StatelessWidget {
  const _PeopleCard({required this.people, required this.onOpen});
  final List<Person> people;
  final void Function(int personId) onOpen;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < people.length; i++) ...[
            if (i > 0) const Divider(),
            _FriendRow(person: people[i], onOpen: onOpen),
          ],
        ],
      ),
    );
  }
}

class _FriendRow extends StatelessWidget {
  const _FriendRow({required this.person, required this.onOpen});
  final Person person;
  final void Function(int personId) onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final age = person.ageAt(DateTime.now());
    // 年龄 · #标签1 #标签2（标签挂名下，取代按标签分组导致的重复出现）。
    final subtitle = [
      if (age != null) context.l10n.ageYears(age),
      if (person.tags.isNotEmpty) person.tags.map((t) => '#$t').join(' '),
    ].join(' · ');

    return InkWell(
      onTap: () => onOpen(person.id),
      child: Padding(
        padding: const EdgeInsets.all(Dim.pad),
        child: Row(
          children: [
            Avatar(name: person.name, photoPath: person.photoPath),
            const SizedBox(width: Dim.gap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(person.displayName, style: theme.textTheme.titleMedium),
                  if (subtitle.isNotEmpty)
                    Text(subtitle,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            Icon(Icons.chevron_right, color: scheme.outline),
          ],
        ),
      ),
    );
  }
}
