import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../kinship/kin_text.dart';
import '../kinship/kin_view.dart';
import '../l10n/l10n.dart';
import '../models/person.dart';
import '../settings_controller.dart';
import 'avatar.dart';
import 'family_graph.dart';
import 'viewpoint_bar.dart';

// 节点与间距尺寸。
const double _nodeW = 150; // 单人节点宽
const double _coupleW = 250; // 夫妻节点更宽（左右两人并排）
const double _nodeH = 64;
const double _hGap = 20;
const double _vGap = 52;
const double _minFitScale = 0.6; // 首帧自动缩放的下限，保证名字可读
const double _laneGap = 8; // 两组横线水平间距小于此值即视为重叠，需分道

double _widthOf(FamilyUnit u) => u.isCouple ? _coupleW : _nodeW;
double _centerX(FamilyUnit u) => u.x + _widthOf(u) / 2;

/// 横向家谱图：分层有向图布局，支持夫妻双方各自挂到不同祖辈下（拆分夫妻节点）。
/// 整体可平移/缩放，首帧自动适配并以"我"为水平中点。
class FamilyTreeChart extends StatefulWidget {
  const FamilyTreeChart({
    super.key,
    required this.people,
    required this.onOpen,
    required this.onSwap,
    this.viewerId,
    this.onViewerChanged,
  });

  final List<Person> people;
  final void Function(int personId) onOpen; // 点节点进详情
  final void Function(int secondaryId) onSwap; // 长按菜单「主副对调」：把副位提升为主位

  /// 称呼视角（null = "我"）。由外层持有时与列表视图共享；不传则树自己管。
  final int? viewerId;
  final ValueChanged<int?>? onViewerChanged;

  @override
  State<FamilyTreeChart> createState() => _FamilyTreeChartState();
}

class _FamilyTreeChartState extends State<FamilyTreeChart> {
  final TransformationController _tc = TransformationController();
  bool _fitted = false;

  /// 已展开的旁系单元（以主位 person id 为键）。默认折叠，点角标加入/移出。
  final Set<int> _expanded = {};

  /// 称呼视角：以谁的身份看全家的称呼。null = "我"。
  late int? _viewerId = widget.viewerId;

  @override
  void didUpdateWidget(FamilyTreeChart old) {
    super.didUpdateWidget(old);
    if (widget.viewerId != old.viewerId) {
      _viewerId = widget.viewerId;
      _fitted = false; // 换视角：可见集变了，重新以视角人为中心适配
    }
  }

  void _setViewer(int? id) {
    setState(() {
      _viewerId = id;
      _fitted = false;
    });
    widget.onViewerChanged?.call(id);
  }

  @override
  void dispose() {
    _tc.dispose();
    super.dispose();
  }

  void _toggleExpand(int primaryId) {
    setState(() {
      if (!_expanded.remove(primaryId)) _expanded.add(primaryId);
    });
  }

  @override
  Widget build(BuildContext context) {
    // 称呼视角：默认"我"；选中的人被删了则回到"我"。格子窄，用紧凑称呼。
    final view = KinView.of(widget.people, _viewerId,
        dialect: watchKinDialect(context), lang: watchKinLang(context));
    String? titleOf(Person p) => view.titleOf(p, compact: true);

    // 只渲染"可见集"："我"与视角人的直系+子孙+配偶两边，叠加已展开放出的旁系。
    final visible =
        visibleIds(widget.people, _expanded, viewerId: view.viewerId);
    final visiblePeople = widget.people
        .where((p) => visible.contains(p.id))
        .toList();

    // 各单元被折叠的子女数（基于完整 people），用于角标 "+N"。
    int hiddenChildrenOf(FamilyUnit u) {
      final ids = {u.primary.id, if (u.secondary != null) u.secondary!.id};
      var n = 0;
      for (final p in widget.people) {
        if ((ids.contains(p.fatherId) || ids.contains(p.motherId)) &&
            !visible.contains(p.id)) {
          n++;
        }
      }
      return n;
    }

    final units = buildFamilyGraph(visiblePeople);
    layoutFamilyGraph(
      units,
      widthOf: _widthOf,
      rowHeight: _nodeH + _vGap,
      nodeHeight: _nodeH,
      hGap: _hGap,
    );

    final width = units.isEmpty
        ? _nodeW
        : units.map((u) => u.x + _widthOf(u)).reduce(math.max);
    final maxGen = units.isEmpty ? 0 : units.map((u) => u.gen).reduce(math.max);
    final height = maxGen * (_nodeH + _vGap) + _nodeH;
    final scheme = Theme.of(context).colorScheme;
    // 系统大字号：格子里按 1 倍排版（格子是定高的，放大字号会挤爆），
    // 改为把整棵树按字号倍数放大显示 —— 视觉效果一样，排版不乱。
    final textScale = MediaQuery.textScalerOf(context).scale(14) / 14;

    // 水平锚点：以视角人(默认"我")所在单元的中心为中点（找不到则用整体中点）。
    final selfUnit = units.cast<FamilyUnit?>().firstWhere(
      (u) => u!.contains(view.viewerId),
      orElse: () => null,
    );
    final anchorX = selfUnit != null ? _centerX(selfUnit) : width / 2;
    final anchorY = selfUnit != null ? selfUnit.y + _nodeH / 2 : height / 2;

    // 孤岛（未关联的人）画在主树下方；分隔行的位置 = 孤岛首行的上一行。
    final islandGens = [for (final u in units) if (u.island) u.gen];
    final islandLabelY = islandGens.isEmpty
        ? null
        : (islandGens.reduce(math.min) - 1) * (_nodeH + _vGap) + _nodeH / 2;

    return LayoutBuilder(
      builder: (context, constraints) {
        _fitOnce(constraints.biggest, width, height, anchorX, anchorY,
            textScale);
        return Stack(
          children: [
            Positioned.fill(
              child: InteractiveViewer(
                transformationController: _tc,
                constrained: false,
                boundaryMargin: const EdgeInsets.all(240),
                minScale: 0.3,
                maxScale: 2.5 * textScale,
                child: MediaQuery.withNoTextScaling(
                  child: SizedBox(
                    width: width,
                    height: height,
                    child: Stack(
                      children: [
                        CustomPaint(
                          size: Size(width, height),
                          painter: _ConnectorPainter(
                            units,
                            scheme.outline,
                          ),
                        ),
                        if (islandLabelY != null)
                          Positioned(
                            left: 0,
                            right: 0,
                            top: islandLabelY - 10,
                            child: _IslandDivider(color: scheme.outline),
                          ),
                        for (final u in units)
                          Positioned(
                            left: u.x,
                            top: u.y,
                            child: _UnitBox(
                              unit: u,
                              onOpenPerson: widget.onOpen,
                              hiddenChildren: hiddenChildrenOf(u),
                              expanded: _expanded.contains(u.primary.id),
                              onToggleExpand: () => _toggleExpand(u.primary.id),
                              viewerId: view.viewerId,
                              titleOf: titleOf,
                              onLongPressPerson: (p) => _showPersonMenu(p, u),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            Positioned(
              left: 12,
              top: 8,
              right: 12,
              child: Align(
                alignment: Alignment.topLeft,
                child: ViewpointBar(
                  view: view,
                  candidates: widget.people, // 折叠着的人也能直接选为视角
                  onChanged: _setViewer,
                ),
              ),
            ),
          ],
        );
      },
    );
  }

  /// 长按某人：以 TA 的视角看 / 主副对调（夫妻格）。
  Future<void> _showPersonMenu(Person p, FamilyUnit unit) => showViewAsMenu(
        context,
        person: p,
        onViewAs: _setViewer,
        extra: (ctx) => [
          if (unit.secondary != null)
            ListTile(
              leading: const Icon(Icons.swap_horiz),
              title: Text(ctx.l10n.swapPrimary),
              onTap: () {
                Navigator.pop(ctx);
                widget.onSwap(unit.secondary!.id);
              },
            ),
        ],
      );

  /// 首帧：尽量整体放下（最多缩到 [_minFitScale]，再小字就看不清；都按系统字号倍数放大），
  /// 以"我"为中心，但夹紧平移量：放得下时整棵树不出屏，放不下时至少"我"在视口内。
  /// 之后保留用户的平移/缩放。
  void _fitOnce(
    Size viewport,
    double w,
    double h,
    double anchorX,
    double anchorY,
    double textScale,
  ) {
    if (_fitted || viewport.isEmpty || w <= 0 || h <= 0) return;
    _fitted = true;
    final scale = math
        .min(viewport.width / w, viewport.height / h)
        .clamp(_minFitScale * textScale, textScale);
    // 以锚点居中，再夹到 [内容贴右/下边, 内容贴左/上边] 区间里。
    double place(double view, double content, double anchor) {
      final centered = view / 2 - anchor * scale;
      final slack = view - content * scale; // >0 放得下，<0 放不下
      return centered.clamp(math.min(0.0, slack), math.max(0.0, slack));
    }

    final tx = place(viewport.width, w, anchorX);
    final ty = place(viewport.height, h, anchorY);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      _tc.value = Matrix4.identity()
        ..translateByDouble(tx, ty, 0, 1)
        ..scaleByDouble(scale, scale, 1, 1);
    });
  }
}

/// 父→子折线连接。夫妻有双方祖辈时，两条线分别接到左格(primary)/右格(secondary)。
class _ConnectorPainter extends CustomPainter {
  _ConnectorPainter(this.units, this.color);
  final List<FamilyUnit> units;
  final Color color;

  // 夫妻框左右格中心的近似比例（左格 ~1/4 处、右格 ~3/4 处）。
  double _childAnchorX(FamilyUnit u, FamilyUnit parent) {
    if (!u.isCouple || u.parents.length == 1) return _centerX(u);
    final side = u.sideForParent(parent);
    if (side == true) return u.x + _widthOf(u) * 0.25;
    if (side == false) return u.x + _widthOf(u) * 0.75;
    return _centerX(u);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 1.5
      ..style = PaintingStyle.stroke;

    // 按「父辈单元 + 子代所在行」分组：同一父辈下的子女共用一条横线（一组）。
    final groups = <(FamilyUnit, double), List<FamilyUnit>>{};
    for (final u in units) {
      for (final pa in u.parents) {
        groups.putIfAbsent((pa, u.y), () => []).add(u);
      }
    }

    // 分道：同一行间隙里，横向范围重叠的组放到不同高度，避免两组横线并成一条
    // （否则交叉处会误读成"舅舅也连到了爱人"）。不重叠的组共用中线。
    final laneOf = <(FamilyUnit, double), int>{};
    final lanesInGap = <double, int>{};
    final byGap = <double, List<(FamilyUnit, double)>>{};
    for (final k in groups.keys) {
      byGap.putIfAbsent(k.$2, () => []).add(k);
    }
    (double, double) span((FamilyUnit, double) k) {
      final xs = [
        _centerX(k.$1),
        for (final c in groups[k]!) _childAnchorX(c, k.$1),
      ];
      return (xs.reduce(math.min), xs.reduce(math.max));
    }

    for (final MapEntry(key: gapY, value: keys) in byGap.entries) {
      keys.sort((a, b) => span(a).$1.compareTo(span(b).$1));
      final laneEnds = <double>[]; // 每条道当前最右端
      for (final k in keys) {
        final (l, r) = span(k);
        var lane = laneEnds.indexWhere((end) => end + _laneGap < l);
        if (lane == -1) {
          lane = laneEnds.length;
          laneEnds.add(r);
        } else {
          laneEnds[lane] = r;
        }
        laneOf[k] = lane;
      }
      lanesInGap[gapY] = laneEnds.length;
    }

    for (final MapEntry(key: k, value: kids) in groups.entries) {
      final pa = k.$1;
      final cy = k.$2; // 子代顶部
      final n = lanesInGap[cy]!;
      final busY = cy - _vGap + _vGap * (laneOf[k]! + 1) / (n + 1);
      final px = _centerX(pa);
      canvas.drawLine(Offset(px, pa.y + _nodeH), Offset(px, busY), paint);
      for (final c in kids) {
        final cx = _childAnchorX(c, pa);
        canvas.drawLine(Offset(px, busY), Offset(cx, busY), paint);
        canvas.drawLine(Offset(cx, busY), Offset(cx, cy), paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _ConnectorPainter old) =>
      old.units != units || old.color != color;
}

class _UnitBox extends StatelessWidget {
  const _UnitBox({
    required this.unit,
    required this.onOpenPerson,
    this.hiddenChildren = 0,
    this.expanded = false,
    this.onToggleExpand,
    this.viewerId,
    required this.titleOf,
    required this.onLongPressPerson,
  });

  final FamilyUnit unit;
  final void Function(int personId) onOpenPerson; // 点哪个名字进哪个详情
  final int hiddenChildren; // 被折叠的子女数（>0 显示 "+N" 角标）
  final bool expanded; // 当前是否已展开旁系
  final VoidCallback? onToggleExpand;
  final int? viewerId; // 当前称呼视角（该人格子标"视角"）
  final String? Function(Person p) titleOf; // 相对视角的称呼
  final void Function(Person p) onLongPressPerson; // 长按菜单

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final isSelf = unit.hasSelf;
    final couple = unit.secondary != null;
    final showBadge = hiddenChildren > 0 || expanded;

    return SizedBox(
      width: _widthOf(unit),
      height: _nodeH,
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Material(
            color: isSelf ? scheme.primaryContainer : scheme.surface,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12),
              side: BorderSide(
                color: isSelf ? scheme.primary : scheme.outlineVariant,
                width: isSelf ? 1.5 : 1,
              ),
            ),
            clipBehavior: Clip.antiAlias,
            child: couple
                ? Row(
                    children: [
                      Expanded(
                        child: _cell(context, unit.primary, spouse: false),
                      ),
                      Icon(Icons.favorite,
                          size: 12,
                          color: isSelf ? scheme.primary : scheme.outline),
                      Expanded(
                        child: _cell(context, unit.secondary!, spouse: true),
                      ),
                    ],
                  )
                : _cell(context, unit.primary, spouse: false, single: true),
          ),
          if (showBadge)
            Positioned(
              right: -6,
              bottom: -8,
              child: _ExpandBadge(
                count: hiddenChildren,
                expanded: expanded,
                onTap: onToggleExpand,
              ),
            ),
        ],
      ),
    );
  }

  /// 一个可点的人格（点进详情、长按出菜单：换视角 / 主副对调）。夫妻左右各一格，单人独占整格并显示称呼/年龄。
  Widget _cell(
    BuildContext context,
    Person p, {
    required bool spouse,
    bool single = false,
  }) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final age = p.ageAt(DateTime.now());
    final isViewer = p.id == viewerId;
    final meta = [
      if (isViewer) context.l10n.viewpointSelf else ?titleOf(p),
      if (single && age != null) context.l10n.ageYears(age),
    ].join(' · ');

    return InkWell(
      onTap: () => onOpenPerson(p.id),
      onLongPress: () => onLongPressPerson(p),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        child: Row(
          children: [
            if (p.photoPath != null && p.photoPath!.isNotEmpty) ...[
              Avatar(
                name: p.name,
                photoPath: p.photoPath,
                radius: single ? 14 : 12,
              ),
              const SizedBox(width: 6),
            ],
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    p.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: theme.textTheme.bodyMedium?.copyWith(
                      fontWeight: spouse ? FontWeight.w400 : FontWeight.w500,
                    ),
                  ),
                  if (meta.isNotEmpty)
                    Text(
                      meta,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: scheme.primary,
                        fontWeight: isViewer ? FontWeight.w700 : null,
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 节点角标：折叠时显示 "+N"（还有 N 支旁系），已展开时显示收起图标。点击切换。
class _ExpandBadge extends StatelessWidget {
  const _ExpandBadge({required this.count, required this.expanded, this.onTap});

  final int count;
  final bool expanded;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return GestureDetector(
      onTap: onTap,
      child: Container(
        height: 20,
        padding: const EdgeInsets.symmetric(horizontal: 6),
        decoration: BoxDecoration(
          color: scheme.inverseSurface,
          borderRadius: BorderRadius.circular(10),
          border: Border.all(color: scheme.surface, width: 1.5),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(
              expanded ? Icons.remove : Icons.add,
              size: 12,
              color: scheme.onInverseSurface,
            ),
            if (!expanded && count > 0)
              Padding(
                padding: const EdgeInsets.only(left: 1),
                child: Text(
                  '$count',
                  style: TextStyle(
                    color: scheme.onInverseSurface,
                    fontSize: 11,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// 主树与"未关联"孤岛之间的分隔：一条细线 + 居中小字。
class _IslandDivider extends StatelessWidget {
  const _IslandDivider({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    final line = Expanded(child: Divider(color: color.withValues(alpha: 0.4)));
    return SizedBox(
      height: 20,
      child: Row(
        children: [
          line,
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            child: Text(
              context.l10n.genUnlinked,
              style: Theme.of(context)
                  .textTheme
                  .labelMedium
                  ?.copyWith(color: color),
            ),
          ),
          line,
        ],
      ),
    );
  }
}
