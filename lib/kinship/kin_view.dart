import '../models/person.dart';
import 'kin_text.dart';
import 'kinship.dart';

/// 某一"视角"下的全家称呼：树和列表共用，保证两边说法一致。
class KinView {
  KinView._(this.viewerId, this.selfId, this.kin, this._byId, this.lang);

  /// [preferredViewerId] 为 null 或已不存在（被删）时回到"我"。
  factory KinView.of(List<Person> people, int? preferredViewerId,
      {KinDialect dialect = KinDialect.standard, KinLang lang = KinLang.hans}) {
    final byId = {for (final p in people) p.id: p};
    final selfId = people.where((p) => p.isSelf).firstOrNull?.id;
    final viewerId =
        byId.containsKey(preferredViewerId) ? preferredViewerId : selfId;
    final kin = viewerId == null
        ? const <int, Kinship>{}
        : kinshipFrom(viewerId, people, dialect: dialect);
    return KinView._(viewerId, selfId, kin, byId, lang);
  }

  /// 当前视角人（无"我"且未选人时为 null）。
  final int? viewerId;
  final int? selfId;
  final Map<int, Kinship> kin;
  final Map<int, Person> _byId;

  /// 称呼用哪种语言输出。
  final KinLang lang;

  Person? get viewer => _byId[viewerId];
  bool get isSelfView => viewerId != null && viewerId == selfId;

  /// [p] 相对视角人的称呼；视角人本人或不相连时为 null。
  /// 以"我"为视角时手填称呼优先。[compact] 用于窄格子："（随老婆叫）"缩成"·随妻"
  /// （不能直接去掉，否则爱人的爷爷也显示"爷爷"，与自己的爷爷混淆）。
  String? titleOf(Person p, {bool compact = false}) {
    if (p.id == viewerId) return null;
    if (isSelfView && p.customAppellation != null) return p.customAppellation;
    final k = kin[p.id];
    return k == null ? null : kinTitle(k, lang, compact: compact);
  }
}
