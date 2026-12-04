import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import 'circle_tab.dart';
import 'family_tab.dart';

/// 「身边人」Tab：家族与圈子共用同一套人物数据，这里只是两种呈现，
/// 顶部分段切换。两边各自保留状态（树/列表视图、筛选、缩放位置）。
class PeopleTab extends StatefulWidget {
  const PeopleTab({super.key});

  @override
  State<PeopleTab> createState() => _PeopleTabState();
}

class _PeopleTabState extends State<PeopleTab> {
  int _index = 0; // 0 = 家族，1 = 圈子

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final switcher = SegmentedButton<int>(
      showSelectedIcon: false,
      style: const ButtonStyle(visualDensity: VisualDensity.compact),
      segments: [
        ButtonSegment(value: 0, label: Text(t.tabFamily)),
        ButtonSegment(value: 1, label: Text(t.tabCircle)),
      ],
      selected: {_index},
      onSelectionChanged: (s) => setState(() => _index = s.first),
    );
    return IndexedStack(
      index: _index,
      children: [
        FamilyTab(title: switcher),
        CircleTab(title: switcher),
      ],
    );
  }
}
