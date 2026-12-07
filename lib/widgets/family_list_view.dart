import 'package:flutter/material.dart';

import '../kinship/kin_text.dart';
import '../kinship/kin_view.dart';
import '../l10n/l10n.dart';
import '../models/person.dart';
import '../settings_controller.dart';
import '../theme/app_theme.dart';
import '../util/pinyin.dart';
import 'avatar.dart';
import 'viewpoint_bar.dart';

/// 家族「列表视图」：按辈分分组的亲戚清单，每人带相对视角的称呼。
///
/// 与族谱图互补：树负责看结构（并折叠旁系保持整洁），列表负责快速回答
/// "我有哪些亲戚、各叫什么"——旁系不折叠、全部列出。视角与树共享。
class FamilyListView extends StatelessWidget {
  const FamilyListView({
    super.key,
    required this.people,
    required this.onOpen,
    this.viewerId,
    required this.onViewerChanged,
  });

  final List<Person> people;
  final void Function(int personId) onOpen;
  final int? viewerId;
  final ValueChanged<int?> onViewerChanged;

  @override
  Widget build(BuildContext context) {
    final view =
        KinView.of(people, viewerId,
            dialect: watchKinDialect(context), lang: watchKinLang(context));
    final groups = familyListGroups(people, view);
    final t = context.l10n;
    final scheme = Theme.of(context).colorScheme;

    return ListView(
      padding: const EdgeInsets.fromLTRB(Dim.pad, 8, Dim.pad, Dim.fabClearance),
      children: [
        Align(
          alignment: Alignment.centerLeft,
          child: ViewpointBar(
            view: view,
            candidates: people,
            onChanged: onViewerChanged,
          ),
        ),
        for (final (gen, members) in groups) ...[
          Padding(
            padding: const EdgeInsets.fromLTRB(4, Dim.pad, 4, 8),
            child: Text(
              '${_generationLabel(t, gen)}  ${members.length}',
              style: TextStyle(
                color: scheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          Card(
            clipBehavior: Clip.antiAlias,
            child: Column(
              children: [
                for (var i = 0; i < members.length; i++) ...[
                  if (i > 0) const Divider(),
                  _KinRow(
                    person: members[i],
                    title: view.titleOf(members[i]),
                    onOpen: () => onOpen(members[i].id),
                    onLongPress: () => showViewAsMenu(
                      context,
                      person: members[i],
                      onViewAs: onViewerChanged,
                    ),
                  ),
                ],
              ],
            ),
          ),
        ],
      ],
    );
  }
}

/// 按相对视角人的辈分分组（长辈在前），组内排序：
/// 1. 直系（只经父母/子女/配偶，如爸妈、祖父母、岳父母）在旁系前；
/// 2. 关系近的在前（弟弟先于堂哥）；
/// 3. 同样远近按父系 → 母系 → 配偶家（爷爷、奶奶、外公、外婆）；
/// 4. 配偶紧跟对方（伯父、伯母；堂哥、堂嫂）；最后年长在前、名字兜底。
/// 视角人本人不列出；与视角人不相连的归到最后一组（gen 为 null）。
List<(int?, List<Person>)> familyListGroups(List<Person> people, KinView view) {
  final byGen = <int?, List<Person>>{};
  for (final p in people) {
    if (p.id == view.viewerId) continue;
    byGen.putIfAbsent(view.kin[p.id]?.generation, () => []).add(p);
  }

  for (final list in byGen.values) {
    list.sort((a, b) {
      final c = _compareKey(view, a, b);
      if (c != 0) return c;
      final r = _byBirth(a, b);
      if (r != 0) return r;
      return comparePinyin(a.displayName, b.displayName);
    });
  }

  final gens = byGen.keys.whereType<int>().toList()
    ..sort((a, b) => b.compareTo(a)); // 长辈在前
  return [
    for (final g in gens) (g, byGen[g]!),
    if (byGen[null] case final unlinked?) (null, unlinked),
  ];
}

int _byBirth(Person a, Person b) {
  final da = a.birthDate, db = b.birthDate;
  if (da != null && db != null) return da.compareTo(db);
  if (da != null) return -1; // 有生日的在前
  if (db != null) return 1;
  return 0;
}

const _lineal = {'f', 'm', 's', 'd', 'c', 'h', 'w', 'sp'};
const _spouse = {'h', 'w', 'sp'};
const _stepRank = {
  'f': 0, 'm': 1, 'h': 2, 'w': 3, 'sp': 4, //
  'ob': 5, 'os': 6, 'xb': 7, 'xs': 8, 'sib': 9, 'lb': 10, 'ls': 11,
  's': 12, 'd': 13, 'c': 14,
};

/// 关系链排序键：见 [familyListGroups] 的规则 1–4。不相连的人（无链）排在最后。
int _compareKey(KinView view, Person a, Person b) {
  final ka = view.kin[a.id], kb = view.kin[b.id];
  if (ka == null || kb == null) {
    return (ka == null ? 1 : 0).compareTo(kb == null ? 1 : 0);
  }
  // 末尾的配偶一步剥掉，让"伯母"按"伯父"的位置排、并紧跟其后。
  (List<String>, int) split(String chain) {
    final steps = chain
        .split(',')
        .map((s) => s.replaceAll(RegExp(r'[+-]$'), ''))
        .toList();
    if (steps.length > 1 && _spouse.contains(steps.last)) {
      return (steps.sublist(0, steps.length - 1), 1);
    }
    return (steps, 0);
  }

  final (sa, wa) = split(ka.chain);
  final (sb, wb) = split(kb.chain);
  final la = sa.every(_lineal.contains) ? 0 : 1;
  final lb = sb.every(_lineal.contains) ? 0 : 1;
  if (la != lb) return la.compareTo(lb); // 1. 直系在前
  if (sa.length != sb.length) return sa.length.compareTo(sb.length); // 2. 近的在前
  for (var i = 0; i < sa.length; i++) {
    final c = (_stepRank[sa[i]] ?? 99).compareTo(_stepRank[sb[i]] ?? 99);
    if (c != 0) return c; // 3. 父系 → 母系 → 配偶家
  }
  return wa.compareTo(wb); // 4. 本人在前、配偶紧跟
}

String _generationLabel(AppLocalizations t, int? gen) => switch (gen) {
  null => t.genUnlinked,
  >= 4 => t.genGreatGreatGrand,
  3 => t.genGreatGrand,
  2 => t.genGrand,
  1 => t.genParent,
  0 => t.genSame,
  -1 => t.genChild,
  -2 => t.genGrandchild,
  -3 => t.genGreatGrandchild,
  _ => t.genGreatGreatGrandchild,
};

class _KinRow extends StatelessWidget {
  const _KinRow({
    required this.person,
    required this.title,
    required this.onOpen,
    required this.onLongPress,
  });

  final Person person;
  final String? title;
  final VoidCallback onOpen;
  final VoidCallback onLongPress;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final age = person.ageAt(DateTime.now());

    return InkWell(
      onTap: onOpen,
      onLongPress: onLongPress,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: Dim.pad, vertical: 12),
        child: Row(
          children: [
            Avatar(name: person.name, photoPath: person.photoPath),
            const SizedBox(width: Dim.gap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(person.displayName, style: theme.textTheme.titleMedium),
                  if (title != null || age != null)
                    Text.rich(
                      TextSpan(
                        children: [
                          if (title != null)
                            TextSpan(
                              text: title,
                              style: TextStyle(
                                color: scheme.primary,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          if (title != null && age != null)
                            const TextSpan(text: ' · '),
                          if (age != null)
                            TextSpan(text: context.l10n.ageYears(age)),
                        ],
                      ),
                      style: theme.textTheme.bodySmall,
                    ),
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
