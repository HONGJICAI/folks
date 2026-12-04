import 'package:flutter/material.dart';

import '../kinship/kin_view.dart';
import '../l10n/l10n.dart';
import '../models/person.dart';
import 'avatar.dart';

/// 「视角：××」+「回到我」两个胶囊按钮；点视角弹出选人面板。树和列表共用。
class ViewpointBar extends StatelessWidget {
  const ViewpointBar({
    super.key,
    required this.view,
    required this.candidates,
    required this.onChanged,
  });

  final KinView view;

  /// 可选为视角的人（树里是当前可见的人，列表里是全部）。
  final List<Person> candidates;

  /// 选了新视角；null = 回到"我"。
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final viewer = view.viewer;
    if (viewer == null) return const SizedBox.shrink();
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: [
        _PillButton(
          icon: Icons.visibility_outlined,
          label: context.l10n.viewpoint(viewer.displayName),
          onTap: () => _pick(context),
        ),
        if (!view.isSelfView && view.selfId != null)
          _PillButton(
            icon: Icons.undo,
            label: context.l10n.backToMe,
            onTap: () => onChanged(null),
          ),
      ],
    );
  }

  /// 选人面板：附带相对当前视角的称呼，方便辨认。
  Future<void> _pick(BuildContext context) async {
    final picked = await showModalBottomSheet<int>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (ctx) => DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.6,
        builder: (ctx, controller) => ListView(
          controller: controller,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 0, 16, 8),
              child: Text(ctx.l10n.chooseViewpoint,
                  style: Theme.of(ctx).textTheme.titleMedium),
            ),
            for (final p in candidates)
              ListTile(
                leading: Avatar(name: p.name, photoPath: p.photoPath),
                title: Text(p.displayName),
                subtitle: switch (view.titleOf(p)) {
                  final t? => Text(t),
                  null => null,
                },
                onTap: () => Navigator.pop(ctx, p.id),
              ),
          ],
        ),
      ),
    );
    if (picked != null) onChanged(picked);
  }
}

/// 长按某人弹出的「以 TA 的视角看」菜单（[extra] 可追加其它操作，如主副对调）。
Future<void> showViewAsMenu(
  BuildContext context, {
  required Person person,
  required ValueChanged<int?> onViewAs,
  List<Widget> Function(BuildContext sheetContext) extra = _noExtra,
}) {
  return showModalBottomSheet<void>(
    context: context,
    showDragHandle: true,
    builder: (ctx) => SafeArea(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: const Icon(Icons.visibility_outlined),
            title: Text(ctx.l10n.viewAsThis),
            subtitle: Text(person.displayName),
            onTap: () {
              Navigator.pop(ctx);
              onViewAs(person.id);
            },
          ),
          ...extra(ctx),
        ],
      ),
    ),
  );
}

List<Widget> _noExtra(BuildContext _) => const [];

/// 胶囊按钮。不用 ActionChip：web 端 Chip 会按中文字体加载前的宽度排版，标签被截断。
class _PillButton extends StatelessWidget {
  const _PillButton(
      {required this.icon, required this.label, required this.onTap});

  final IconData icon;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: scheme.secondaryContainer,
      shape: const StadiumBorder(),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(icon, size: 16, color: scheme.onSecondaryContainer),
              const SizedBox(width: 6),
              Text(label,
                  style: TextStyle(
                      color: scheme.onSecondaryContainer, fontSize: 13)),
            ],
          ),
        ),
      ),
    );
  }
}
