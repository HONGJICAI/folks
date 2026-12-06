import 'package:flutter/material.dart';

import '../models/person.dart';
import '../l10n/l10n.dart';
import '../theme/app_theme.dart';
import '../util/companion.dart';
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
    final byId = {for (final p in people) p.id: p};
    // 朋友的随行家人（见 companionOf）不单独占行，缩进挂在 TA 跟着的朋友下面。
    final companions = <int, Companion>{
      for (final p in people) p.id: ?companionOf(context, p, byId),
    };
    final mains = people.where((p) => !companions.containsKey(p.id)).toList();

    final tags = <String>{for (final p in mains) ...p.tags}.toList()..sort();
    final hasUntagged = mains.any((p) => p.tags.isEmpty);
    // 标签被删光后，原筛选失效则回到"全部"。
    final filter = (_tagFilter == null ||
            (_tagFilter!.isEmpty ? hasUntagged : tags.contains(_tagFilter)))
        ? _tagFilter
        : null;

    final shown = mains.where((p) {
      if (filter == null) return true;
      if (filter.isEmpty) return p.tags.isEmpty;
      return p.tags.contains(filter);
    }).toList()
      ..sort((a, b) => a.displayName.compareTo(b.displayName));

    // 随行家人挂在第一位正显示着的家人下面：看"全部"时跟着父亲，
    // 筛到只剩母亲时就跟着母亲。一个都不在就不显示。
    final shownIds = {for (final m in shown) m.id};
    final placed = <int, List<(Person, CompanionLink)>>{};
    for (final p in people) {
      final c = companions[p.id];
      if (c == null) continue;
      for (final link in c.links) {
        if (shownIds.contains(link.root.id)) {
          (placed[link.root.id] ??= []).add((p, link));
          break;
        }
      }
    }
    // 每位朋友名下：配偶、子女（按年龄）、父母。
    List<(Person, CompanionLink)> followersOf(Person main) =>
        (placed[main.id] ?? [])
          ..sort((x, y) {
            final k = _followOrder(x.$1, x.$2.anchor)
                .compareTo(_followOrder(y.$1, y.$2.anchor));
            if (k != 0) return k;
            final bx = x.$1.birthDate, by = y.$1.birthDate;
            if (bx != null && by != null) return bx.compareTo(by);
            return x.$1.displayName.compareTo(y.$1.displayName);
          });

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
                _PeopleCard(
                  rows: [
                    for (final m in shown) ...[
                      (m, null),
                      for (final (p, link) in followersOf(m))
                        (p, link.note(context)),
                    ],
                  ],
                  onOpen: widget.onOpen,
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// 随行家人在朋友名下的排序：配偶 → 子女 → 父母 → 其他（如孙辈）。
int _followOrder(Person p, Person anchor) {
  if (p.spouseId == anchor.id) return 0;
  if (p.fatherId == anchor.id || p.motherId == anchor.id) return 1;
  if (anchor.fatherId == p.id || anchor.motherId == p.id) return 2;
  return 3;
}

class _PeopleCard extends StatelessWidget {
  const _PeopleCard({required this.rows, required this.onOpen});

  /// (人, 随行说明)。说明非空的是随行家人：缩进显示在上一位朋友下面。
  final List<(Person, String?)> rows;
  final void Function(int personId) onOpen;

  @override
  Widget build(BuildContext context) {
    return Card(
      clipBehavior: Clip.antiAlias,
      child: Column(
        children: [
          for (var i = 0; i < rows.length; i++) ...[
            // 随行家人和所跟的朋友之间不画分隔线，看起来是一组。
            if (i > 0 && rows[i].$2 == null) const Divider(),
            _FriendRow(
                person: rows[i].$1, note: rows[i].$2, onOpen: onOpen),
          ],
        ],
      ),
    );
  }
}

class _FriendRow extends StatelessWidget {
  const _FriendRow({required this.person, this.note, required this.onOpen});
  final Person person;

  /// 随行家人的说明（"陈晓明的儿子"）；有值时缩进、头像变小。
  final String? note;
  final void Function(int personId) onOpen;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final age = person.ageAt(DateTime.now());
    final follower = note != null;
    // 谁的家人 · 年龄 · #标签1 #标签2（标签挂名下，取代按标签分组导致的重复出现）。
    final subtitle = [
      ?note,
      if (age != null) context.l10n.ageYears(age),
      if (person.tags.isNotEmpty) person.tags.map((t) => '#$t').join(' '),
    ].join(' · ');

    return InkWell(
      onTap: () => onOpen(person.id),
      child: Padding(
        padding: follower
            ? const EdgeInsets.fromLTRB(
                Dim.pad + 40 + Dim.gap, 0, Dim.pad, Dim.pad)
            : const EdgeInsets.all(Dim.pad),
        child: Row(
          children: [
            Avatar(
                name: person.name,
                photoPath: person.photoPath,
                radius: follower ? 14 : 20),
            const SizedBox(width: Dim.gap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(person.displayName,
                      style: follower
                          ? theme.textTheme.bodyLarge
                          : theme.textTheme.titleMedium),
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
