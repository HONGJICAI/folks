import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/person.dart';
import '../theme/app_theme.dart';
import 'avatar.dart';
import 'family_graph.dart';

/// 家族「列表视图」：缩进表达层级，配偶成对、子女去重，与族谱图同一套主副规则。
class FamilyListView extends StatelessWidget {
  const FamilyListView({
    super.key,
    required this.people,
    required this.onOpen,
    required this.onSwap,
  });

  final List<Person> people;
  final void Function(int personId) onOpen;
  final void Function(int secondaryId) onSwap;

  @override
  Widget build(BuildContext context) {
    final rows = _buildForest(context);
    return ListView(
      padding: const EdgeInsets.fromLTRB(
          Dim.pad, Dim.pad, Dim.pad, Dim.fabClearance),
      children: [
        Card(
          clipBehavior: Clip.antiAlias,
          child: Column(
            children: [
              for (var i = 0; i < rows.length; i++) ...[
                if (i > 0) const Divider(),
                rows[i],
              ],
            ],
          ),
        ),
      ],
    );
  }

  List<Widget> _buildForest(BuildContext context) {
    // 与家族树图共用同一套单元图（配偶配对、共同父母、出生→男左女右排序一致）；
    // 列表是树形缩进，故对"双父辈"的单元用 visited 守卫：只在首次遇到处展开。
    final units = buildFamilyGraph(people);
    final visited = <FamilyUnit>{};
    final rows = <Widget>[];
    void walk(FamilyUnit u, int depth) {
      if (!visited.add(u)) return;
      rows.add(_FamilyRow(
        primary: u.primary,
        secondary: u.secondary,
        depth: depth,
        onOpen: () => onOpen(u.primary.id),
        onSwapPersist: onSwap, // 行内乐观翻转 + 静默持久化
      ));
      for (final c in u.children) {
        walk(c, depth + 1);
      }
    }

    final roots = units.where((u) => u.parents.isEmpty).toList()
      ..sort((a, b) => compareSiblings(a.primary, b.primary));
    for (final r in roots) {
      walk(r, 0);
    }
    for (final u in units) {
      walk(u, 0); // 兜底：环/孤立
    }
    return rows;
  }
}

/// 有状态行：主副对调时**只刷新本行**（乐观就地翻转），持久化交给 [onSwapPersist]。
class _FamilyRow extends StatefulWidget {
  const _FamilyRow({
    required this.primary,
    this.secondary,
    required this.depth,
    required this.onOpen,
    this.onSwapPersist,
  });

  final Person primary;
  final Person? secondary;
  final int depth;
  final VoidCallback onOpen;
  final void Function(int newPrimaryId)? onSwapPersist;

  @override
  State<_FamilyRow> createState() => _FamilyRowState();
}

class _FamilyRowState extends State<_FamilyRow> {
  late Person _primary;
  Person? _secondary;

  @override
  void initState() {
    super.initState();
    _primary = widget.primary;
    _secondary = widget.secondary;
  }

  @override
  void didUpdateWidget(_FamilyRow old) {
    super.didUpdateWidget(old);
    // 父级用新数据重建（如新增成员）时，同步本地展示。
    if (old.primary.id != widget.primary.id ||
        old.secondary?.id != widget.secondary?.id) {
      _primary = widget.primary;
      _secondary = widget.secondary;
    }
  }

  void _swap() {
    final s = _secondary;
    if (s == null) return;
    setState(() {
      _secondary = _primary;
      _primary = s;
    });
    widget.onSwapPersist?.call(_primary.id); // 静默持久化，不触发整页刷新
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final age = _primary.ageAt(DateTime.now());
    final subtitle = [
      if (_primary.customAppellation != null) _primary.customAppellation!,
      if (age != null) context.l10n.ageYears(age),
    ].join(' · ');

    return InkWell(
      onTap: widget.onOpen,
      child: Padding(
        padding:
            EdgeInsets.fromLTRB(Dim.pad + widget.depth * 20.0, 12, Dim.pad, 12),
        child: Row(
          children: [
            Avatar(name: _primary.name, photoPath: _primary.photoPath),
            const SizedBox(width: Dim.gap),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(_primary.displayName,
                            style: theme.textTheme.titleMedium),
                      ),
                      if (_secondary != null) ...[
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: Icon(Icons.favorite,
                              size: 12, color: scheme.primary),
                        ),
                        Flexible(
                          child: Text(_secondary!.displayName,
                              style: theme.textTheme.bodyMedium
                                  ?.copyWith(color: scheme.onSurfaceVariant)),
                        ),
                      ],
                    ],
                  ),
                  if (subtitle.isNotEmpty)
                    Text(subtitle, style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            if (_secondary != null)
              IconButton(
                icon: const Icon(Icons.swap_horiz, size: 18),
                color: scheme.outline,
                tooltip: context.l10n.swapPrimary,
                onPressed: _swap,
              ),
            Icon(Icons.chevron_right, color: scheme.outline),
          ],
        ),
      ),
    );
  }
}
