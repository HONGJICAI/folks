/// 添加父母 / 子女 / 配偶时，候选人怎么筛、怎么排。
///
/// 两层：
/// 1. **不可能成立的直接不给选**：自己、会成环的（祖先 / 后代）、兄弟姐妹、性别对不上的家长、
///    出生先后明显不对的（只在双方都有出生日期、按精度也确定先后时才判断，没填的一律保留）。
/// 2. **能选但值得一提的**：排序和提示。很可能就是 TA 的（[RelativeCandidate.suggested]）排最前（不另加标记）；
///    选了会顶掉别人现有关系的，给出现有的那位（[RelativeCandidate.replaces]）。
///
/// 人物详情页的「添加」和编辑表单里的挑人都走这里。分组限制由调用方自己加。
library;

import '../models/person.dart';
import '../widgets/family_graph.dart' show ancestorIds, descendantIds;

enum RelativeSlot { father, mother, child, spouse }

class RelativeCandidate {
  const RelativeCandidate(this.person, {this.suggested = false, this.replaces});

  final Person person;

  /// 很可能就是 TA：父亲的配偶（加母亲时）、共同孩子的另一位家长（加配偶时）……
  final bool suggested;

  /// 选了会被替换掉的现有关系：加子女时对方已有的父 / 母，加配偶时对方已有的配偶。
  final Person? replaces;
}

/// 给 [anchor] 加一位 [slot]。
///
/// - [anchor] 可以是表单里还没存的人（id 不在 [all] 里也行），父 / 母 / 配偶按表单当前所选。
/// - [slot] 是 [RelativeSlot.child] 时，[parentIsFather] 说明 [anchor] 当父亲还是母亲
///   （不知道就传 null，不提示"已有父亲 / 母亲"）。
/// - [pendingChildren]：表单里刚挑、还没存的子女，也当作后代。
/// - [exclude]：调用方另外要排除的。
List<RelativeCandidate> relativeCandidates({
  required Person anchor,
  required RelativeSlot slot,
  required List<Person> all,
  bool? parentIsFather,
  Set<int> pendingChildren = const {},
  Set<int> exclude = const {},
}) {
  final byId = {for (final p in all) p.id: p, anchor.id: anchor};
  final people = byId.values.toList();

  final ancestors = ancestorIds(anchor.id, people);
  final descendants = {
    ...descendantIds(anchor.id, people),
    for (final c in pendingChildren) ...{c, ...descendantIds(c, people)},
  };
  final siblings = {
    for (final p in people)
      if (p.id != anchor.id &&
          ((anchor.fatherId != null && p.fatherId == anchor.fatherId) ||
              (anchor.motherId != null && p.motherId == anchor.motherId)))
        p.id,
  };

  // 四种关系都一样：自己、祖先、后代（会成环或辈分乱）、兄弟姐妹、现在的配偶，都不可能。
  final banned = <int>{
    anchor.id,
    ...exclude,
    ...siblings,
    ...ancestors,
    ...descendants,
    ?anchor.spouseId,
  };

  bool allowed(Person c) {
    if (banned.contains(c.id)) return false;
    return switch (slot) {
      RelativeSlot.father =>
        c.gender != Gender.female && !bornAfter(c, anchor),
      RelativeSlot.mother =>
        c.gender != Gender.male && !bornAfter(c, anchor),
      RelativeSlot.child => !bornAfter(anchor, c),
      RelativeSlot.spouse => true,
    };
  }

  // 很可能就是 TA 的。
  final suggested = <int>{};
  switch (slot) {
    case RelativeSlot.father:
    case RelativeSlot.mother:
      final isFather = slot == RelativeSlot.father;
      // 另一位家长的配偶
      final other = byId[isFather ? anchor.motherId : anchor.fatherId];
      if (other?.spouseId case final s?) suggested.add(s);
      // 兄弟姐妹在这个位置上的家长（同父的兄弟，他的妈妈多半也是你的妈妈）
      for (final s in siblings) {
        final sib = byId[s]!;
        if ((isFather ? sib.fatherId : sib.motherId) case final id?) {
          suggested.add(id);
        }
      }
    case RelativeSlot.child:
      // 配偶的孩子里，这个位置还空着的
      final spouse = anchor.spouseId;
      if (spouse != null) {
        for (final p in people) {
          if (p.fatherId != spouse && p.motherId != spouse) continue;
          final mine = parentIsFather == null
              ? (p.fatherId == null || p.motherId == null)
              : (parentIsFather ? p.fatherId == null : p.motherId == null);
          if (mine) suggested.add(p.id);
        }
      }
    case RelativeSlot.spouse:
      // 和 TA 有共同孩子的另一位家长
      for (final p in people) {
        if (p.fatherId == anchor.id && p.motherId != null) {
          suggested.add(p.motherId!);
        }
        if (p.motherId == anchor.id && p.fatherId != null) {
          suggested.add(p.fatherId!);
        }
      }
  }

  Person? replaces(Person c) => switch (slot) {
        RelativeSlot.child => switch (parentIsFather) {
            true => byId[c.fatherId],
            false => byId[c.motherId],
            null => null,
          },
        RelativeSlot.spouse => byId[c.spouseId],
        _ => null,
      };

  final result = [
    for (final c in all)
      if (c.id != anchor.id && allowed(c))
        RelativeCandidate(c,
            suggested: suggested.contains(c.id), replaces: replaces(c)),
  ];
  // 推荐的排最前；其次是和 TA 同在家人 / 圈子里的（家人挑家人，朋友的家人挑圈子里的）；
  // 其余（比如圈子里的朋友，后来成了配偶）放最后。各段内保持原来的顺序。
  int rank(RelativeCandidate c) => c.suggested
      ? 0
      : (c.person.inFamily == anchor.inFamily ? 1 : 2);
  return [
    for (final r in [0, 1, 2]) ...result.where((c) => rank(c) == r),
  ];
}

/// [a] 肯定比 [b] 出生晚：按各自精度取可能的最早 / 最晚日期，a 最早都晚于 b 最晚才算。
/// 任何一方没填出生日期都返回 false。
bool bornAfter(Person a, Person b) {
  final ea = _earliest(a), lb = _latest(b);
  return ea != null && lb != null && ea.isAfter(lb);
}

DateTime? _earliest(Person p) {
  final d = p.birthDate;
  if (d == null) return null;
  return switch (p.birthPrecision) {
    BirthPrecision.year => DateTime(d.year),
    BirthPrecision.yearMonth => DateTime(d.year, d.month),
    BirthPrecision.full => DateTime(d.year, d.month, d.day),
  };
}

DateTime? _latest(Person p) {
  final d = p.birthDate;
  if (d == null) return null;
  return switch (p.birthPrecision) {
    BirthPrecision.year => DateTime(d.year, 12, 31),
    BirthPrecision.yearMonth => DateTime(d.year, d.month + 1, 0),
    BirthPrecision.full => DateTime(d.year, d.month, d.day),
  };
}
