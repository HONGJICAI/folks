import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../models/person.dart';
import '../l10n/l10n.dart';
import '../theme/app_theme.dart';
import '../util/companion.dart';
import '../util/pinyin.dart';
import '../util/repo_watcher.dart';
import '../widgets/avatar.dart';
import '../widgets/empty_hint.dart';
import '../widgets/search_button.dart';
import '../widgets/rebuild_on_fonts_change.dart';
import 'person_detail.dart';
import 'person_form.dart';
import 'quick_add_page.dart';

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

  /// 快速添加后让列表筛到这批人打的标签；[_focusSeq] 每次加一，重复同一标签也能生效。
  String? _focusTag;
  int _focusSeq = 0;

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

  /// "+"：添加一个人（完整表单）或快速添加多人。
  Future<void> _chooseAdd() async {
    final t = context.l10n;
    final quick = await showModalBottomSheet<bool>(
      context: context,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            ListTile(
              leading: const Icon(Icons.person_add_alt),
              title: Text(t.addFriend),
              subtitle: Text(t.addOneMenuHint),
              onTap: () => Navigator.pop(ctx, false),
            ),
            ListTile(
              leading: const Icon(Icons.group_add_outlined),
              title: Text(t.quickAddMenu),
              subtitle: Text(t.quickAddMenuHint),
              onTap: () => Navigator.pop(ctx, true),
            ),
          ],
        ),
      ),
    );
    if (quick == null || !mounted) return;
    if (!quick) return _addFriend();
    final tag = await Navigator.of(context).push<String>(
        MaterialPageRoute(builder: (_) => const QuickAddPage()));
    if (tag == null) return;
    setState(() {
      // 打了标签就筛到这批人；没打标签就回到"全部"。
      _focusTag = tag.isEmpty ? null : tag;
      _focusSeq++;
    });
    reload();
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
          // 只有第一次加载转圈；之后刷新保留旧列表直到新数据到（不拆掉列表，
          // 筛选、滚动位置都留着）。
          if (!snap.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final people = snap.data!;
          if (people.isEmpty) {
            return EmptyHint(
              icon: Icons.groups_outlined,
              text: context.l10n.circleEmpty,
              actionLabel: context.l10n.addFriend,
              onAction: _addFriend,
            );
          }
          return _FriendList(
              people: people,
              onOpen: _openPerson,
              focusTag: _focusTag,
              focusSeq: _focusSeq);
        },
      ),
      floatingActionButton: FloatingActionButton(
        heroTag: 'fab_circle',
        onPressed: _chooseAdd,
        child: const Icon(Icons.person_add),
      ),
    );
  }
}

/// 平铺列表：每人只出现一次，标签挂在名字下方；顶部单选标签筛选条。
/// （旧版按标签分组，多标签的人会在多个分组里重复出现。）
class _FriendList extends StatefulWidget {
  const _FriendList({
    required this.people,
    required this.onOpen,
    this.focusTag,
    this.focusSeq = 0,
  });
  final List<Person> people;
  final void Function(int personId) onOpen;

  /// 外面要求筛到的标签（null = 全部），[focusSeq] 变了才生效。
  final String? focusTag;
  final int focusSeq;

  @override
  State<_FriendList> createState() => _FriendListState();
}

class _FriendListState extends State<_FriendList> {
  /// null = 全部；'' = 未分组（无标签）；其它 = 某个标签。
  String? _tagFilter;

  /// 每个字母分组标题的 key：右侧字母条点哪个字母就滚到哪组。
  final _letterKeys = <String, GlobalKey>{};

  void _jumpTo(String letter) {
    final ctx = _letterKeys[letter]?.currentContext;
    if (ctx != null) Scrollable.ensureVisible(ctx);
  }

  @override
  void didUpdateWidget(_FriendList old) {
    super.didUpdateWidget(old);
    // 外面要求筛到某个标签（快速添加完成后）。
    if (widget.focusSeq != old.focusSeq) _tagFilter = widget.focusTag;
  }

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

    // 每个标签下有几位朋友（随行家人没有标签，不计）。
    final counts = <String, int>{};
    for (final p in mains) {
      for (final tag in p.tags) {
        counts[tag] = (counts[tag] ?? 0) + 1;
      }
    }
    final tags = counts.keys.toList();
    final untagged = mains.where((p) => p.tags.isEmpty).length;
    final hasUntagged = untagged > 0;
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
      ..sort((a, b) => comparePinyin(a.displayName, b.displayName));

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
            return comparePinyin(x.$1.displayName, y.$1.displayName);
          });

    // 标签栏：人多的标签排前面，最多放 [_barLimit] 个，其余收进"更多"。
    // 从"更多"里选中的冷门标签临时排到最前，一眼看得到在筛什么。
    final byCount = [...tags]..sort((a, b) {
        final c = counts[b]!.compareTo(counts[a]!);
        return c != 0 ? c : comparePinyin(a, b);
      });
    final barTags = byCount.take(_barLimit).toList();
    if (filter != null && filter.isNotEmpty && !barTags.contains(filter)) {
      barTags.insert(0, filter);
    }

    final groups = _byLetter(shown);

    // 再点一下已选中的标签 = 取消筛选。
    Widget chip(String label, String? value, {int? count}) => Padding(
          padding: const EdgeInsets.only(right: 8),
          child: ChoiceChip(
            label: _ChipLabel(label, count),
            selected: filter == value,
            onSelected: (on) =>
                setState(() => _tagFilter = on || value == null ? value : null),
          ),
        );

    Future<void> openAllTags() async {
      final picked = await showModalBottomSheet<String>(
        context: context,
        isScrollControlled: true,
        builder: (_) => _AllTagsSheet(
            tags: [...tags]..sort(comparePinyin),
            counts: counts,
            selected: filter),
      );
      if (picked != null && mounted) setState(() => _tagFilter = picked);
    }

    return Column(
      children: [
        if (tags.isNotEmpty)
          // Web 版中文字体晚到时标签会被截断，字体到了重建一次（见 RebuildOnFontsChange）。
          SizedBox(
            height: 48,
            child: RebuildOnFontsChange(child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: Dim.pad),
              children: [
                chip(t.filterAll, null),
                for (final tag in barTags)
                  chip('#$tag', tag, count: counts[tag]),
                if (hasUntagged) chip(t.ungrouped, '', count: untagged),
                if (tags.length > _barLimit)
                  Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ActionChip(
                      avatar: const Icon(Icons.expand_more, size: 18),
                      label: Text(t.filterMore),
                      onPressed: openAllTags,
                    ),
                  ),
              ],
            )),
          ),
        Expanded(
          child: Stack(
            children: [
              // 圈子顶多几百人，一次建好（不用懒加载的 ListView），
              // 字母条才能直接滚到还没出现在屏幕上的分组。
              SingleChildScrollView(
                padding: EdgeInsets.fromLTRB(Dim.pad, Dim.pad,
                    groups.length > 1 ? _indexBarWidth + 4 : Dim.pad,
                    Dim.fabClearance),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    // 像通讯录：按拼音首字母分组，随行家人跟着朋友、不另算字母。
                    for (final (i, MapEntry(key: letter, value: ms))
                        in groups.entries.indexed) ...[
                      _LetterHeader(letter,
                          first: i == 0,
                          key: _letterKeys.putIfAbsent(letter, GlobalKey.new)),
                      _PeopleCard(
                        rows: [
                          for (final m in ms) ...[
                            (m, null),
                            for (final (p, link) in followersOf(m))
                              (p, link.note(context)),
                          ],
                        ],
                        onOpen: widget.onOpen,
                      ),
                    ],
                  ],
                ),
              ),
              // 只列有人的字母；只有一组就不需要。
              if (groups.length > 1)
                Positioned(
                  top: 0,
                  bottom: Dim.fabClearance - Dim.pad,
                  right: 0,
                  width: _indexBarWidth,
                  child: _LetterIndexBar(
                      letters: groups.keys.toList(), onPick: _jumpTo),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// 标签栏最多直接放几个标签，其余收进"更多"。
const _barLimit = 8;

/// 标签名 + 浅色人数，如"#大学室友 5"。
class _ChipLabel extends StatelessWidget {
  const _ChipLabel(this.label, this.count);
  final String label;
  final int? count;

  @override
  Widget build(BuildContext context) {
    if (count == null) return Text(label);
    return Row(mainAxisSize: MainAxisSize.min, children: [
      Text(label),
      const SizedBox(width: 4),
      Text('$count',
          style: TextStyle(
              fontSize: 12,
              color: Theme.of(context).colorScheme.onSurfaceVariant)),
    ]);
  }
}

/// "更多"：全部标签平铺（按拼音），可搜（支持拼音），点一个即筛选并关闭。
class _AllTagsSheet extends StatefulWidget {
  const _AllTagsSheet(
      {required this.tags, required this.counts, required this.selected});
  final List<String> tags;
  final Map<String, int> counts;
  final String? selected;

  @override
  State<_AllTagsSheet> createState() => _AllTagsSheetState();
}

class _AllTagsSheetState extends State<_AllTagsSheet> {
  final _q = TextEditingController();

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final shown =
        widget.tags.where((tag) => textMatches(tag, _q.text)).toList();
    return SafeArea(
      child: Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.6,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(Dim.pad, Dim.pad, Dim.pad, 8),
                child: Text(t.allTagsTitle,
                    style: Theme.of(context).textTheme.titleMedium),
              ),
              Padding(
                padding: const EdgeInsets.fromLTRB(Dim.pad, 0, Dim.pad, 8),
                child: TextField(
                  controller: _q,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    hintText: t.searchTagsHint,
                    prefixIcon: const Icon(Icons.search),
                    isDense: true,
                    border: const OutlineInputBorder(),
                  ),
                ),
              ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(Dim.pad, 4, Dim.pad, Dim.pad),
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    children: [
                      for (final tag in shown)
                        ChoiceChip(
                          label: _ChipLabel('#$tag', widget.counts[tag]),
                          selected: widget.selected == tag,
                          onSelected: (_) => Navigator.pop(context, tag),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 已按拼音排好的人，按首字母分组（保持顺序）。
Map<String, List<Person>> _byLetter(List<Person> sorted) {
  final groups = <String, List<Person>>{};
  for (final p in sorted) {
    (groups[indexLetter(p.displayName)] ??= []).add(p);
  }
  return groups;
}

class _LetterHeader extends StatelessWidget {
  const _LetterHeader(this.letter, {required this.first, super.key});
  final String letter;
  final bool first;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: EdgeInsets.fromLTRB(4, first ? 0 : 14, 4, 6),
      child: Text(letter,
          style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: scheme.onSurfaceVariant)),
    );
  }
}

const double _indexBarWidth = 22;

/// 右侧字母条（像通讯录）：点或按住上下滑，跳到对应字母的分组；
/// 滑动时屏幕中间浮一个大字母，告诉你现在到哪了。
class _LetterIndexBar extends StatefulWidget {
  const _LetterIndexBar({required this.letters, required this.onPick});
  final List<String> letters;
  final ValueChanged<String> onPick;

  @override
  State<_LetterIndexBar> createState() => _LetterIndexBarState();
}

class _LetterIndexBarState extends State<_LetterIndexBar> {
  static const _itemMaxH = 20.0;
  String? _active; // 正按着的字母（显示浮层）
  OverlayEntry? _bubble;

  @override
  void dispose() {
    _bubble?.remove();
    super.dispose();
  }

  void _pickAt(double dy, double itemH) {
    final letters = widget.letters;
    final top = (context.size!.height - itemH * letters.length) / 2;
    final i = ((dy - top) / itemH).floor().clamp(0, letters.length - 1);
    final letter = letters[i];
    if (letter == _active) return;
    _active = letter;
    HapticFeedback.selectionClick();
    widget.onPick(letter);
    _bubble?.markNeedsBuild();
    if (_bubble == null) {
      _bubble = OverlayEntry(builder: (_) => _LetterBubble(_active ?? ''));
      Overlay.of(context).insert(_bubble!);
    }
    setState(() {});
  }

  void _release() {
    _bubble?.remove();
    _bubble = null;
    setState(() => _active = null);
  }

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return LayoutBuilder(builder: (context, c) {
      final itemH = (c.maxHeight / widget.letters.length).clamp(0.0, _itemMaxH);
      return GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: (d) => _pickAt(d.localPosition.dy, itemH),
        onTapUp: (_) => _release(),
        onTapCancel: _release,
        onVerticalDragStart: (d) => _pickAt(d.localPosition.dy, itemH),
        onVerticalDragUpdate: (d) => _pickAt(d.localPosition.dy, itemH),
        onVerticalDragEnd: (_) => _release(),
        onVerticalDragCancel: _release,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (final l in widget.letters)
              SizedBox(
                height: itemH,
                child: Center(
                  // 字母条按格子定高排，不跟系统字号放大（放大了就挤成一团）。
                  child: Text(l,
                      textScaler: TextScaler.noScaling,
                      style: TextStyle(
                          fontSize: 11,
                          height: 1,
                          fontWeight: FontWeight.w600,
                          color: l == _active
                              ? scheme.primary
                              : scheme.onSurfaceVariant)),
                ),
              ),
          ],
        ),
      );
    });
  }
}

class _LetterBubble extends StatelessWidget {
  const _LetterBubble(this.letter);
  final String letter;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return IgnorePointer(
      child: Center(
        child: Container(
          width: 64,
          height: 64,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: scheme.inverseSurface.withValues(alpha: 0.85),
            borderRadius: BorderRadius.circular(16),
          ),
          child: Text(letter,
              style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w600,
                  color: scheme.onInverseSurface,
                  decoration: TextDecoration.none)),
        ),
      ),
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
