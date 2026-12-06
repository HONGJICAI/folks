import 'package:flutter/widgets.dart';

import '../l10n/l10n.dart';
import '../models/person.dart';
import '../widgets/family_tiles.dart';

/// 朋友的随行家人：不存"附属"标记，按数据推出来。
///
/// - 圈子里**有标签**的人是你自己认识的，单独占一行；
/// - **没标签**、但和圈子里某人是家人（父母 / 配偶 / 子女）的人，跟着那个人走；
/// - 两者都不是的，照旧算"未分组"。
///
/// 例：A、B 夫妻都有标签 → 各自一行；他们没打标签的孩子跟着父母。
/// 哪天给 B 打上标签，B 就自动变回单独一行。
class Companion {
  const Companion(this.links);

  /// 可以挂靠的家人，按优先级排（父、母、配偶、子女）。至少一项。
  /// 直接家人里有带标签的，就是这些人；都没标签时顺着跟随链找到一位有标签的。
  final List<CompanionLink> links;

  /// 默认挂靠：提醒卡、详情页头部用。
  CompanionLink get primary => links.first;
}

class CompanionLink {
  const CompanionLink(this.anchor, this.root, this.relation);

  /// 直接跟着的那位（关系名相对 TA 而言："陈晓明的儿子"）。
  final Person anchor;

  /// 有标签的那位：列表里缩进挂在 TA 下面。一般就是 [anchor]；
  /// 朋友的孙辈之类，[anchor] 自己也是随行的，再往上找一层。
  final Person root;

  /// 这个人相对 [anchor] 的关系名：儿子 / 女儿 / 配偶 / 父亲 / 母亲。
  final String relation;

  /// "陈晓明的儿子"
  String note(BuildContext context) =>
      context.l10n.relationOf(anchor.displayName, relation);
}

/// [byId] 里应包含圈子里的人（可以更多，只看圈子成员）。不是随行家人返回 null。
Companion? companionOf(
    BuildContext context, Person p, Map<int, Person> byId) {
  final relatives = _relativesOf(p, byId);
  if (relatives.isEmpty) return null;
  final tagged = relatives.where((r) => r.tags.isNotEmpty).toList();
  if (tagged.isNotEmpty) {
    return Companion([
      for (final r in tagged) CompanionLink(r, r, _relationTo(context, p, r)),
    ]);
  }
  // 直接家人都没标签：跟着第一位，顺着链往上找有标签的人；
  // 找不到（比如一对都没标签的夫妻互相指）就不算随行。
  final anchor = relatives.first;
  final seen = <int>{p.id};
  var root = anchor;
  while (root.tags.isEmpty) {
    if (!seen.add(root.id)) return null;
    final next = _relativesOf(root, byId);
    if (next.isEmpty) return null;
    root =
        next.firstWhere((r) => r.tags.isNotEmpty, orElse: () => next.first);
  }
  return Companion(
      [CompanionLink(anchor, root, _relationTo(context, p, anchor))]);
}

/// 圈子里没标签的人才跟别人走：返回 TA 在圈子里的直接家人，依次是父、母、配偶、子女。
List<Person> _relativesOf(Person p, Map<int, Person> byId) {
  if (p.group != PersonGroup.circle || p.tags.isNotEmpty) return const [];
  return [
    byId[p.fatherId],
    byId[p.motherId],
    byId[p.spouseId],
    for (final c in byId.values)
      if (c.fatherId == p.id || c.motherId == p.id) c,
  ].whereType<Person>().where((c) => c.group == PersonGroup.circle).toList();
}

String _relationTo(BuildContext context, Person p, Person anchor) {
  final t = context.l10n;
  if (p.fatherId == anchor.id || p.motherId == anchor.id) {
    return childRelationLabel(context, p);
  }
  if (p.spouseId == anchor.id) return t.relationSpouse;
  return p.gender == Gender.female ? t.relationMother : t.relationFather;
}

/// 默认挂靠的说明，"陈晓明的儿子"——提醒卡、详情页头部用；不是随行家人返回 null。
String? companionNoteOf(
        BuildContext context, Person p, Map<int, Person> byId) =>
    companionOf(context, p, byId)?.primary.note(context);
