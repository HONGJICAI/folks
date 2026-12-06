import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import 'lock_controller.dart';

/// PIN 输入：上面一排圆点，下面 3×4 数字键盘。输满 [LockController.pinLength] 位
/// 回调 [onCompleted]；要清空重输，由外面换一个 key 重建。
/// 实体键盘（Chrome / 桌面）也能直接打数字、退格。
class PinPad extends StatefulWidget {
  const PinPad({
    super.key,
    required this.title,
    required this.onCompleted,
    this.message,
    this.isError = false,
    this.enabled = true,
    this.leftAction,
  });

  final String title;
  final ValueChanged<String> onCompleted;

  /// 圆点下面的一行提示（如"PIN 不对，还可以试 3 次"）。
  final String? message;
  final bool isError;

  /// 冷却中等情况下禁用键盘。
  final bool enabled;

  /// 键盘左下角的按钮（如指纹）；不给就空着。
  final Widget? leftAction;

  @override
  State<PinPad> createState() => _PinPadState();
}

class _PinPadState extends State<PinPad> {
  String _digits = '';
  final _focus = FocusNode();

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _press(String d) {
    if (!widget.enabled || _digits.length >= LockController.pinLength) return;
    setState(() => _digits += d);
    if (_digits.length == LockController.pinLength) {
      widget.onCompleted(_digits);
    }
  }

  void _backspace() {
    if (!widget.enabled || _digits.isEmpty) return;
    setState(() => _digits = _digits.substring(0, _digits.length - 1));
  }

  KeyEventResult _onKey(FocusNode _, KeyEvent e) {
    if (e is! KeyDownEvent) return KeyEventResult.ignored;
    final ch = e.character;
    if (ch != null && RegExp(r'^[0-9]$').hasMatch(ch)) {
      _press(ch);
      return KeyEventResult.handled;
    }
    if (e.logicalKey == LogicalKeyboardKey.backspace) {
      _backspace();
      return KeyEventResult.handled;
    }
    return KeyEventResult.ignored;
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Focus(
      focusNode: _focus,
      autofocus: true,
      onKeyEvent: _onKey,
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(widget.title, style: theme.textTheme.titleLarge),
          const SizedBox(height: 24),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              for (var i = 0; i < LockController.pinLength; i++)
                Container(
                  width: 14,
                  height: 14,
                  margin: const EdgeInsets.symmetric(horizontal: 10),
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    color: i < _digits.length ? scheme.primary : null,
                    border: Border.all(color: scheme.primary, width: 1.5),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 16),
          SizedBox(
            height: 40,
            child: widget.message == null
                ? null
                : Text(widget.message!,
                    textAlign: TextAlign.center,
                    style: TextStyle(
                        color: widget.isError
                            ? scheme.error
                            : scheme.onSurfaceVariant)),
          ),
          const SizedBox(height: 8),
          for (final row in const [
            ['1', '2', '3'],
            ['4', '5', '6'],
            ['7', '8', '9'],
          ])
            Row(
              mainAxisSize: MainAxisSize.min,
              children: [for (final d in row) _Key(label: d, onTap: () => _press(d))],
            ),
          Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              SizedBox(
                  width: _Key.size + 24,
                  height: _Key.size + 12,
                  child: Center(child: widget.leftAction)),
              _Key(label: '0', onTap: () => _press('0')),
              SizedBox(
                width: _Key.size + 24,
                height: _Key.size + 12,
                child: IconButton(
                  onPressed: widget.enabled ? _backspace : null,
                  icon: const Icon(Icons.backspace_outlined),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Key extends StatelessWidget {
  const _Key({required this.label, required this.onTap});
  static const size = 64.0;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Material(
        color: scheme.surfaceContainerHighest,
        shape: const CircleBorder(),
        child: InkWell(
          customBorder: const CircleBorder(),
          onTap: onTap,
          child: SizedBox(
            width: size,
            height: size,
            child: Center(
              child: Text(label,
                  style: const TextStyle(
                      fontSize: 26, fontWeight: FontWeight.w500)),
            ),
          ),
        ),
      ),
    );
  }
}

/// 试错太多进入冷却时，每秒刷新一次倒计时；冷却结束回调 [onLockoutOver]。
/// 锁屏和"确认当前 PIN"页共用。
mixin LockoutTicker<T extends StatefulWidget> on State<T> {
  Timer? _lockoutTimer;

  void startLockoutTicker(LockController lock, VoidCallback onLockoutOver) {
    _lockoutTimer?.cancel();
    if (lock.lockoutRemaining == null) return;
    _lockoutTimer = Timer.periodic(const Duration(seconds: 1), (t) {
      if (!mounted) return t.cancel();
      final over = lock.lockoutRemaining == null;
      setState(() {
        if (over) onLockoutOver();
      });
      if (over) t.cancel();
    });
  }

  @override
  void dispose() {
    _lockoutTimer?.cancel();
    super.dispose();
  }
}
