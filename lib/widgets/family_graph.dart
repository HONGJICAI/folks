import 'dart:math' as math;

import '../models/person.dart';

/// 家谱的一个「单元」：一对夫妻（或单人）。
///
/// 与 [buildFamilyForest] 的树不同，这里是**有向图**：一个夫妻单元可以同时挂在
/// **双方各自的父辈单元**下面（dad 的爷爷 + mom 的外公），从而支持"拆分夫妻节点"
/// 的呈现——而树结构每个节点只有一个父槽，做不到。
class FamilyUnit {
  FamilyUnit(this.primary, this.secondary);

  /// 主位（血亲优先），渲染时在左格。
  final Person primary;

  /// 副位（配偶/姻亲），单人时为 null，渲染时在右格。
  final Person? secondary;

  /// 父辈单元（0..2）：primary 的父母所在单元、secondary 的父母所在单元。
  final List<FamilyUnit> parents = [];
  final List<FamilyUnit> children = [];

  int gen = 0; // 第几代（0 = 最顶层祖辈）

  /// 与"我"不相连的孤岛（尚未关联进家族的人）。孤岛另起几行画在主树下方，
  /// 行号不代表与"我"的辈分关系。
  bool island = false;
  double x = 0; // 布局左上角
  double y = 0;

  bool get isCouple => secondary != null;
  bool get hasSelf => primary.isSelf || (secondary?.isSelf ?? false);

  /// 该单元是否含此人。
  bool contains(int? id) =>
      id != null && (primary.id == id || secondary?.id == id);

  /// 该父辈单元是落在 primary 一侧（true）还是 secondary 一侧（false/null）。
  /// 用于决定连线接到夫妻框的左格还是右格。
  bool? sideForParent(FamilyUnit parent) {
    if (parent.contains(primary.fatherId) || parent.contains(primary.motherId)) {
      return true;
    }
    if (secondary != null &&
        (parent.contains(secondary!.fatherId) ||
            parent.contains(secondary!.motherId))) {
      return false;
    }
    return null;
  }
}

int _genderRank(Gender g) => switch (g) {
      Gender.male => 0,
      Gender.female => 1,
      Gender.unknown => 2,
    };

/// 家族树「左右」排序：先按出生日期升序（早的在左），**无生日靠后**；
/// 再「男左女右」（未知性别再靠后）；最后按 id 稳定兜底。
/// 用于：兄弟姐妹横向次序、以及夫妻血亲状态相同时的左右 tie-break。
int compareSiblings(Person a, Person b) {
  final ba = a.birthDate;
  final bb = b.birthDate;
  if (ba != null && bb != null) {
    final c = ba.compareTo(bb);
    if (c != 0) return c;
  } else if (ba != null) {
    return -1; // 有生日的在前（左），无生日的靠后（右）
  } else if (bb != null) {
    return 1;
  }
  final r = _genderRank(a.gender) - _genderRank(b.gender);
  if (r != 0) return r; // 男左女右
  return a.id.compareTo(b.id);
}

/// 把平面成员构建成家谱「单元图」：配偶成对、按血亲定主副、双方父辈各自连边、定代。
List<FamilyUnit> buildFamilyGraph(List<Person> people) {
  final byId = {for (final p in people) p.id: p};

  List<Person> childrenOf(int id) =>
      people.where((p) => p.fatherId == id || p.motherId == id).toList();

  // 伴侣：配偶优先；否则取"共同父母"（同一孩子的另一位家长）。
  Person? partnerOf(Person p) {
    if (p.spouseId != null) return byId[p.spouseId];
    for (final c in childrenOf(p.id)) {
      final otherId = c.fatherId == p.id ? c.motherId : c.fatherId;
      if (otherId != null && byId.containsKey(otherId)) return byId[otherId];
    }
    return null;
  }

  // 1) 组单元：每人恰好属于一个单元。
  final unitOf = <int, FamilyUnit>{};
  final units = <FamilyUnit>[];
  final seen = <int>{};
  for (final p in people) {
    if (seen.contains(p.id)) continue;
    final spouse = partnerOf(p);
    seen.add(p.id);
    var primary = p;
    var secondary = spouse;
    if (spouse != null) {
      seen.add(spouse.id);
      final pBlood = !p.marriedIn;
      final sBlood = !spouse.marriedIn;
      // 血亲优先做主位(左)；血亲状态相同时，按出生→男左女右决定左右。
      final bool spouseFirst;
      if (sBlood != pBlood) {
        spouseFirst = sBlood; // 配偶是血亲、p 是姻亲 → 配偶在左
      } else {
        spouseFirst = compareSiblings(spouse, p) < 0;
      }
      if (spouseFirst) {
        primary = spouse;
        secondary = p;
      }
    }
    final u = FamilyUnit(primary, secondary);
    units.add(u);
    unitOf[primary.id] = u;
    if (secondary != null) unitOf[secondary.id] = u;
  }

  // 2) 连父子边（双方父母各自的单元都算父辈，去重）。
  void linkParent(FamilyUnit child, int? parentId) {
    if (parentId == null) return;
    final pu = unitOf[parentId];
    if (pu == null || identical(pu, child)) return;
    if (!child.parents.contains(pu)) child.parents.add(pu);
    if (!pu.children.contains(child)) pu.children.add(child);
  }

  for (final u in units) {
    linkParent(u, u.primary.fatherId);
    linkParent(u, u.primary.motherId);
    if (u.secondary != null) {
      linkParent(u, u.secondary!.fatherId);
      linkParent(u, u.secondary!.motherId);
    }
  }

  // 3) 定代：gen = 无父辈则 0，否则 max(父辈) + 1（含环兜底）。
  // 代数：以"我"为基准对齐——父辈 -1、子辈 +1，按"离我多少代"定行。
  // （而非按顶层根对齐：那样浅支的长辈会和深支的高祖挤在同一顶层，辈分错位。）
  final genMap = <FamilyUnit, int>{};
  void assignFrom(FamilyUnit seed) {
    final stack = <FamilyUnit>[seed];
    genMap[seed] = 0;
    while (stack.isNotEmpty) {
      final u = stack.removeLast();
      final g = genMap[u]!;
      for (final pa in u.parents) {
        if (!genMap.containsKey(pa)) {
          genMap[pa] = g - 1;
          stack.add(pa);
        }
      }
      for (final c in u.children) {
        if (!genMap.containsKey(c)) {
          genMap[c] = g + 1;
          stack.add(c);
        }
      }
    }
  }

  // 以"我"所在单元为基准定主树的代数；没有"我"时各分量各自顶格对齐。
  FamilyUnit? anchor;
  for (final u in units) {
    if (u.hasSelf) {
      anchor = u;
      break;
    }
  }
  void normalize(Iterable<FamilyUnit> part, int offset) {
    final minGen = part.map((u) => genMap[u]!).fold(0, math.min);
    for (final u in part) {
      u.gen = genMap[u]! - minGen + offset;
    }
  }

  if (anchor != null) {
    assignFrom(anchor);
    final main = units.where(genMap.containsKey).toSet();
    normalize(main, 0);
    // 孤岛：和"我"没有任何关系边，辈分无从得知。不与主树混排（否则会碰巧
    // 落在"我"这一行，看着像平辈），统一放到主树下方、空一行留给分隔标签。
    final islandTop = main.map((u) => u.gen).fold(0, math.max) + 2;
    for (final u in units) {
      if (genMap.containsKey(u)) continue;
      assignFrom(u);
      final part = units.where((x) => genMap.containsKey(x) && !main.contains(x) && !x.island).toList();
      for (final x in part) {
        x.island = true;
      }
      normalize(part, islandTop);
    }
  } else {
    for (final u in units) {
      if (!genMap.containsKey(u)) assignFrom(u);
    }
    normalize(units, 0);
  }

  // 兄弟姐妹按"出生→男左女右"排序（比较各单元的主位＝血亲那一方）。
  for (final u in units) {
    u.children.sort((x, y) => compareSiblings(x.primary, y.primary));
  }
  return units;
}

/// 某人的全部**后代** id（含间接）。用于"加父母"时排除，避免成环（祖先不能是自己的后代）。
Set<int> descendantIds(int id, List<Person> people) {
  final result = <int>{};
  final queue = <int>[id];
  while (queue.isNotEmpty) {
    final cur = queue.removeLast();
    for (final p in people) {
      if ((p.fatherId == cur || p.motherId == cur) && result.add(p.id)) {
        queue.add(p.id);
      }
    }
  }
  return result;
}

/// 某人的全部**祖先** id（含间接）。用于"加子女"时排除，避免成环（后代不能是自己的祖先）。
Set<int> ancestorIds(int id, List<Person> people) {
  final byId = {for (final p in people) p.id: p};
  final result = <int>{};
  final stack = <int>[];
  void pushParents(Person? x) {
    if (x?.fatherId != null) stack.add(x!.fatherId!);
    if (x?.motherId != null) stack.add(x!.motherId!);
  }

  pushParents(byId[id]);
  while (stack.isNotEmpty) {
    final a = stack.removeLast();
    if (!result.add(a)) continue;
    pushParents(byId[a]);
  }
  return result;
}

/// 默认可见的人(渐进展开的初始集)：以"我"为锚，并跟随称呼视角——
/// "我"的直系 ∪ 视角人([viewerId])的直系。直系 = 本人 + 全部祖先(双方,到顶)
/// + 全部子孙及其配偶 + 配偶及配偶的祖先。
/// 旁系(直系成员的兄弟姐妹及其家庭)默认不在内。无"我"则全部可见(无从定锚)。
/// 视角换到大伯 → 大伯一家(大伯母、堂哥…)自动放出来；"我"这一支始终保留。
Set<int> defaultVisibleIds(List<Person> people, {int? viewerId}) {
  Person? self;
  for (final p in people) {
    if (p.isSelf) self = p;
  }
  if (self == null) return people.map((p) => p.id).toSet();
  final byId = {for (final p in people) p.id: p};
  final v = <int>{};
  void addLine(Person who) {
    v.add(who.id);
    v.addAll(ancestorIds(who.id, people));
    // 子孙连同其配偶（儿媳、孙女婿…）：都在直系这条线上，折叠起来反倒奇怪。
    for (final d in descendantIds(who.id, people)) {
      v.add(d);
      final ds = byId[d]?.spouseId;
      if (ds != null) v.add(ds);
    }
    final spouseId = who.spouseId;
    if (spouseId != null) {
      v.add(spouseId);
      v.addAll(ancestorIds(spouseId, people)); // 配偶那边的祖辈
    }
  }

  addLine(self);
  final viewer = byId[viewerId];
  if (viewer != null && viewer.id != self.id) addLine(viewer);
  // 不与"我"相连的孤立成员（尚未 link 到家族里的人）照常显示，避免凭空消失。
  // "我"自己的旁系(在同一连通分量内)仍折叠，靠角标展开。
  final connected = _componentOf(self.id, people);
  for (final p in people) {
    if (!connected.contains(p.id)) v.add(p.id);
  }
  return v;
}

/// 与 [id] 经血缘/婚姻边(父/母/配偶/子女)相连的全部 person id（连通分量）。
Set<int> _componentOf(int id, List<Person> people) {
  final byId = {for (final p in people) p.id: p};
  final childrenByParent = <int, List<int>>{};
  for (final p in people) {
    if (p.fatherId != null) childrenByParent.putIfAbsent(p.fatherId!, () => []).add(p.id);
    if (p.motherId != null) childrenByParent.putIfAbsent(p.motherId!, () => []).add(p.id);
  }
  final seen = <int>{};
  final stack = <int>[id];
  while (stack.isNotEmpty) {
    final cur = stack.removeLast();
    if (!seen.add(cur)) continue;
    final p = byId[cur];
    if (p != null) {
      for (final n in [p.fatherId, p.motherId, p.spouseId]) {
        if (n != null) stack.add(n);
      }
    }
    stack.addAll(childrenByParent[cur] ?? const []);
  }
  return seen;
}

/// 在默认可见集基础上，叠加"已展开节点"逐层放出的旁系。
/// [expandedPrimaryIds]：被点开的单元(以其主位 person id 为键)。
/// 展开一个单元 = 放出它的直接子女及其配偶(一层)；逐层传播直到稳定。
Set<int> visibleIds(List<Person> people, Set<int> expandedPrimaryIds,
    {int? viewerId}) {
  final byId = {for (final p in people) p.id: p};
  final visible = defaultVisibleIds(people, viewerId: viewerId);
  var changed = true;
  while (changed) {
    changed = false;
    for (final pid in expandedPrimaryIds) {
      if (!visible.contains(pid)) continue; // 仅展开"已可见"的单元
      final p = byId[pid];
      final coupleIds = {pid, if (p?.spouseId != null) p!.spouseId!};
      for (final c in people) {
        if (coupleIds.contains(c.fatherId) || coupleIds.contains(c.motherId)) {
          if (visible.add(c.id)) changed = true;
          final cs = c.spouseId;
          if (cs != null && visible.add(cs)) changed = true;
        }
      }
    }
  }
  return visible;
}

/// 分层布局：按代分行，行内 x 用"父子重心 + 去重叠"迭代松弛。纯函数，写入各单元的 x/y。
void layoutFamilyGraph(
  List<FamilyUnit> units, {
  required double Function(FamilyUnit u) widthOf,
  required double rowHeight,
  required double nodeHeight,
  required double hGap,
  int iterations = 14,
}) {
  if (units.isEmpty) return;

  double centerOf(FamilyUnit u) => u.x + widthOf(u) / 2;
  void setCenter(FamilyUnit u, double c) => u.x = c - widthOf(u) / 2;

  // 按代分组。
  final maxGen = units.map((u) => u.gen).reduce(math.max);
  final rows = List.generate(maxGen + 1, (_) => <FamilyUnit>[]);
  for (final u in units) {
    u.y = u.gen * rowHeight;
    rows[u.gen].add(u);
  }

  // 初始排序：从顶层 DFS，按已排好序的子代聚拢，减少交叉。
  // 顶层根也按"出生→男左女右"排序，让最年长一支在左。
  final order = <FamilyUnit, int>{};
  var counter = 0;
  void dfs(FamilyUnit u) {
    if (order.containsKey(u)) return;
    order[u] = counter++;
    for (final c in u.children) {
      dfs(c);
    }
  }

  final roots = units.where((u) => u.parents.isEmpty).toList()
    ..sort((a, b) => compareSiblings(a.primary, b.primary));
  for (final r in roots) {
    dfs(r);
  }
  for (final u in units) {
    dfs(u); // 兜底：环/孤立
  }
  for (final row in rows) {
    row.sort((a, b) => order[a]!.compareTo(order[b]!));
  }

  // 初始 x：行内顺序铺开。
  for (final row in rows) {
    var cx = 0.0;
    for (final u in row) {
      u.x = cx;
      cx += widthOf(u) + hGap;
    }
  }

  double avgCenter(List<FamilyUnit> related) =>
      related.map(centerOf).reduce((a, b) => a + b) / related.length;

  // 按「目标中心」排布一行：先按目标排序、向右消重叠得到一组合法间距，
  // 再整行平移使「实际 - 目标」的平均位移为 0 —— 即围绕重心对称摆放，
  // 而不是一味左靠。这样两侧祖辈会均匀分布在夫妻两边，连线不再单侧funnel。
  // 定序阶段之后为非空：行内次序固定为交叉消减的结果，只调坐标不再重排。
  Map<FamilyUnit, int>? fixedRank;

  void packRow(List<FamilyUnit> row, double Function(FamilyUnit) target) {
    if (row.isEmpty) return;
    final rank = fixedRank;
    // 目标重心相同（同胞共享父辈重心）时，用预排序 order 兜底，保住"出生→男左女右"次序。
    final sorted = [...row]..sort(rank != null
        ? (a, b) => rank[a]!.compareTo(rank[b]!)
        : (a, b) {
            final t = target(a).compareTo(target(b));
            return t != 0 ? t : order[a]!.compareTo(order[b]!);
          });
    final centers = <double>[];
    for (var i = 0; i < sorted.length; i++) {
      var c = target(sorted[i]);
      if (i > 0) {
        final minC = centers[i - 1] +
            widthOf(sorted[i - 1]) / 2 +
            hGap +
            widthOf(sorted[i]) / 2;
        if (c < minC) c = minC;
      }
      centers.add(c);
    }
    var shift = 0.0;
    for (var i = 0; i < sorted.length; i++) {
      shift += target(sorted[i]) - centers[i];
    }
    shift /= sorted.length;
    for (var i = 0; i < sorted.length; i++) {
      setCenter(sorted[i], centers[i] + shift);
    }
  }

  void downPass() {
    for (var g = 1; g <= maxGen; g++) {
      packRow(rows[g],
          (u) => u.parents.isNotEmpty ? avgCenter(u.parents) : centerOf(u));
    }
  }

  void upPass() {
    for (var g = maxGen - 1; g >= 0; g--) {
      packRow(rows[g],
          (u) => u.children.isNotEmpty ? avgCenter(u.children) : centerOf(u));
    }
  }

  // 松弛：向下（按父辈重心）与向上（按子代重心）交替收敛。
  for (var it = 0; it < iterations; it++) {
    downPass();
    upPass();
  }
  // 收尾必须以向下结束：让每对夫妻落到「双方父辈的中点」正下方、子代落到夫妻正下方，
  // 否则会停在某一侧父辈下面、另一侧祖辈的连线横跨过来缠在一起。
  downPass();

  // 交叉消减：重心松弛只找到局部解，会出现"旁系夹在两亲家之间"（爸妈、舅舅、岳父）
  // 这种连线必交叉的次序。这里在相邻两行间数交叉，逐对试换相邻单元，严格变少才保留。
  // 次序定下后以固定次序再松弛一遍坐标。
  final ordered = [
    for (final row in rows) [...row]..sort((a, b) => a.x.compareTo(b.x))
  ];
  if (_reduceCrossings(ordered)) {
    fixedRank = {
      for (final row in ordered)
        for (var i = 0; i < row.length; i++) row[i]: i
    };
    for (var it = 0; it < iterations; it++) {
      downPass();
      upPass();
    }
    downPass();
  }

  // 归零左边界。
  final minX = units.map((u) => u.x).reduce(math.min);
  if (minX != 0) {
    for (final u in units) {
      u.x -= minX;
    }
  }
}

/// 相邻两代之间、父辈单元 → 子代单元的连线交叉数（按行内名次计，与坐标无关）。
/// 夫妻单元有双方父辈时，两侧父辈分别接到左/右格（名次 ∓0.25），与绘制一致。
int _crossingsBetween(List<FamilyUnit> upper, List<FamilyUnit> lower) {
  final upPos = {for (var i = 0; i < upper.length; i++) upper[i]: i};
  final edges = <(double, double)>[];
  for (var j = 0; j < lower.length; j++) {
    final c = lower[j];
    for (final p in c.parents) {
      final pi = upPos[p];
      if (pi == null) continue; // 跨多代的边不在这两行之间
      var cx = j.toDouble();
      if (c.isCouple && c.parents.length > 1) {
        final side = c.sideForParent(p);
        if (side == true) cx -= 0.25;
        if (side == false) cx += 0.25;
      }
      edges.add((pi.toDouble(), cx));
    }
  }
  var n = 0;
  for (var a = 0; a < edges.length; a++) {
    for (var b = a + 1; b < edges.length; b++) {
      if ((edges[a].$1 - edges[b].$1) * (edges[a].$2 - edges[b].$2) < 0) n++;
    }
  }
  return n;
}

/// 相邻交换（Sugiyama transpose）：逐行试换相邻两个单元，若与上下两行的交叉总数
/// 严格减少则保留。原地修改 [rows]，返回是否有改动。
bool _reduceCrossings(List<List<FamilyUnit>> rows) {
  int local(int g) =>
      (g > 0 ? _crossingsBetween(rows[g - 1], rows[g]) : 0) +
      (g < rows.length - 1 ? _crossingsBetween(rows[g], rows[g + 1]) : 0);

  void swap(List<FamilyUnit> row, int i) {
    final t = row[i];
    row[i] = row[i + 1];
    row[i + 1] = t;
  }

  var changed = false;
  for (var pass = 0; pass < 20; pass++) {
    var improved = false;
    for (var g = 0; g < rows.length; g++) {
      final row = rows[g];
      for (var i = 0; i + 1 < row.length; i++) {
        final before = local(g);
        if (before == 0) break;
        swap(row, i);
        if (local(g) < before) {
          improved = true;
        } else {
          swap(row, i);
        }
      }
    }
    if (!improved) break;
    changed = true;
  }
  return changed;
}
