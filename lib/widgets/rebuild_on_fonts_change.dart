import 'package:flutter/widgets.dart';

/// 字体加载完成（系统字体变化）时，把子树整个重建一遍。
///
/// 绕过 Flutter 的一个问题：文字的"试算宽度"（dry layout / 固有宽度）用的是
/// 另一套排版缓存，字体变化时框架只让正式排版失效，试算缓存却留着旧结果。
/// Web 版的中文字体是启动后按需下载的，标签（Chip）在字体到之前试算出来的宽度
/// 偏窄，字体到了也不更新，文字就被截掉。换个 key 重建，旧的文字对象连同缓存一起丢掉。
///
/// 只包住没有自身状态的小块（如一排筛选标签）：重建会丢掉子树里的状态，
/// 比如滚动位置、输入框内容。选中哪个标签这类状态要放在外面。
class RebuildOnFontsChange extends StatefulWidget {
  const RebuildOnFontsChange({super.key, required this.child});
  final Widget child;

  @override
  State<RebuildOnFontsChange> createState() => _RebuildOnFontsChangeState();
}

class _RebuildOnFontsChangeState extends State<RebuildOnFontsChange> {
  int _generation = 0;

  @override
  void initState() {
    super.initState();
    PaintingBinding.instance.systemFonts.addListener(_onFontsChanged);
  }

  @override
  void dispose() {
    PaintingBinding.instance.systemFonts.removeListener(_onFontsChanged);
    super.dispose();
  }

  void _onFontsChanged() {
    if (mounted) setState(() => _generation++);
  }

  @override
  Widget build(BuildContext context) =>
      KeyedSubtree(key: ValueKey(_generation), child: widget.child);
}
