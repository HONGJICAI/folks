import 'package:flutter/material.dart';

import '../kinship/relative_candidates.dart';
import '../l10n/l10n.dart';
import '../models/person.dart';
import '../theme/app_theme.dart';
import '../util/person_match.dart';
import 'avatar.dart';

/// 家人区的小块组件：详情页和成员表单共用同一套外观，交互由各自页面决定。

/// 孩子相对家长的关系名：儿子 / 女儿；性别未知时退回"子女"。
String childRelationLabel(BuildContext context, Person child) {
  final t = context.l10n;
  return switch (child.gender) {
    Gender.male => t.relationSon,
    Gender.female => t.relationDaughter,
    _ => t.sectionChildren,
  };
}

const double _tileHeight = 58;
const double _tileGap = 8;

/// "家人"标题 + 一行四个的小块网格 + 可选的底部提示。
class FamilyTileGrid extends StatelessWidget {
  const FamilyTileGrid({super.key, required this.tiles, this.hint});

  /// [FamilyTile] / [FamilyAddTile]，宽度由网格统一分配。
  final List<Widget> tiles;
  final String? hint;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          context.l10n.sectionFamily,
          style: TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
            color: scheme.onSurfaceVariant,
          ),
        ),
        const SizedBox(height: 10),
        LayoutBuilder(
          builder: (context, box) {
            final w = (box.maxWidth - _tileGap * 3) / 4;
            return Wrap(
              spacing: _tileGap,
              runSpacing: _tileGap,
              children: [
                for (final tile in tiles)
                  SizedBox(width: w, height: _tileHeight, child: tile),
              ],
            );
          },
        ),
        if (hint != null) ...[
          const SizedBox(height: 8),
          Text(
            hint!,
            style: TextStyle(fontSize: 12, color: scheme.onSurfaceVariant),
          ),
        ],
      ],
    );
  }
}

/// 已有家人的小块：名字 + 关系名。
class FamilyTile extends StatelessWidget {
  const FamilyTile({
    super.key,
    required this.name,
    required this.relation,
    required this.onTap,
    this.onLongPress,
  });
  final String name;
  final String relation;
  final VoidCallback onTap;
  final VoidCallback? onLongPress;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: BorderSide(color: scheme.outlineVariant),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        onLongPress: onLongPress,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 10),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                name,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                  color: scheme.onSurface,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                relation,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(fontSize: 12, color: scheme.primary),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// 虚线框的空位："+ 父亲"等。
class FamilyAddTile extends StatelessWidget {
  const FamilyAddTile({super.key, required this.label, required this.onTap});
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return CustomPaint(
      painter: _DashedRRectPainter(scheme.outline),
      child: Material(
        type: MaterialType.transparency,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: Center(
            child: Text(
              '+ $label',
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant),
            ),
          ),
        ),
      ),
    );
  }
}

class _DashedRRectPainter extends CustomPainter {
  _DashedRRectPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1;
    final path = Path()
      ..addRRect(
        RRect.fromRectAndRadius(
          (Offset.zero & size).deflate(0.5),
          const Radius.circular(12),
        ),
      );
    const dash = 4.0, gap = 3.0;
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += dash + gap) {
        canvas.drawPath(m.extractPath(d, d + dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedRRectPainter old) => old.color != color;
}

enum FamilyMenuAction { view, replace, unlink }

/// 家人小块的操作菜单（详情页长按、表单里点击）。取消返回 null。
class FamilyMenuSheet extends StatelessWidget {
  const FamilyMenuSheet({
    super.key,
    required this.name,
    required this.subtitle,
    this.canView = true,
    this.canReplace = true,
  });
  final String name;
  final String subtitle; // "何丽华的配偶"
  final bool canView; // 表单里不跳走，免得丢掉正在填的内容
  final bool canReplace; // 子女可以有多个，"换成别人"只对父/母/配偶

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(8, 4, 8, 12),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            ListTile(
              title: Text(
                name,
                style: const TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                ),
              ),
              subtitle: Text(subtitle),
            ),
            Divider(height: 1, color: scheme.outlineVariant),
            if (canView)
              ListTile(
                leading: const Icon(Icons.person_outline),
                title: Text(t.actionViewPerson),
                onTap: () => Navigator.pop(context, FamilyMenuAction.view),
              ),
            if (canReplace)
              ListTile(
                leading: const Icon(Icons.swap_horiz),
                title: Text(t.actionReplaceLink),
                onTap: () => Navigator.pop(context, FamilyMenuAction.replace),
              ),
            ListTile(
              leading: const Icon(Icons.link_off),
              title: Text(t.unlinkTitle),
              subtitle: Text(t.unlinkHint),
              onTap: () => Navigator.pop(context, FamilyMenuAction.unlink),
            ),
          ],
        ),
      ),
    );
  }
}

/// 挑一位亲人：带搜索。返回已有成员的 id；给了 [createLabel] 时多一项"新建"，
/// 选中返回 'new'；取消返回 null。候选怎么筛、怎么排见 relative_candidates.dart。
class RelativePickerSheet extends StatefulWidget {
  const RelativePickerSheet({
    super.key,
    this.createLabel,
    required this.slot,
    required this.candidates,
  });
  final String? createLabel;
  final RelativeSlot slot;
  final List<RelativeCandidate> candidates;

  @override
  State<RelativePickerSheet> createState() => _RelativePickerSheetState();
}

class _RelativePickerSheetState extends State<RelativePickerSheet> {
  final _q = TextEditingController();

  @override
  void dispose() {
    _q.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final filtered = widget.candidates
        .where((c) => personMatches(c.person, _q.text))
        .toList();
    final muted = Theme.of(context).colorScheme.onSurfaceVariant;

    /// "已有父亲：张建国"：选了会把这位换掉。
    String? note(RelativeCandidate c) {
      final r = c.replaces;
      if (r == null) return null;
      return switch (widget.slot) {
        RelativeSlot.spouse => t.candidateHasSpouse(r.displayName),
        _ => r.id == c.person.fatherId
            ? t.candidateHasFather(r.displayName)
            : t.candidateHasMother(r.displayName),
      };
    }

    return SafeArea(
      child: Padding(
        padding: EdgeInsets.only(
          bottom: MediaQuery.of(context).viewInsets.bottom,
        ),
        child: SizedBox(
          height: MediaQuery.of(context).size.height * 0.6,
          child: Column(
            children: [
              if (widget.createLabel != null)
                ListTile(
                  leading: const Icon(Icons.person_add_alt_1),
                  title: Text(widget.createLabel!),
                  onTap: () => Navigator.pop(context, 'new'),
                )
              else
                const SizedBox(height: Dim.pad),
              Padding(
                padding: const EdgeInsets.fromLTRB(Dim.pad, 0, Dim.pad, 8),
                child: TextField(
                  controller: _q,
                  onChanged: (_) => setState(() {}),
                  decoration: const InputDecoration(
                    prefixIcon: Icon(Icons.search),
                    isDense: true,
                    border: OutlineInputBorder(),
                  ),
                ),
              ),
              const Divider(height: 1),
              Expanded(
                child: ListView(
                  children: [
                    for (final c in filtered)
                      ListTile(
                        leading: Avatar(
                          name: c.person.name,
                          photoPath: c.person.photoPath,
                          radius: 16,
                        ),
                        title: Text(c.person.displayName),
                        subtitle: note(c) == null
                            ? null
                            : Text(note(c)!,
                                style: TextStyle(fontSize: 12, color: muted)),
                        onTap: () => Navigator.pop(context, c.person.id),
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
