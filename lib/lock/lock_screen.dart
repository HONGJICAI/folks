import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../data/repository.dart';
import '../l10n/l10n.dart';
import 'lock_controller.dart';
import 'pin_pad.dart';

/// 挂在 MaterialApp.builder 里：锁着时盖一层锁屏，底下的页面原样保留
/// （解锁后回到原来的位置），但不接收焦点、不读给读屏软件。
class LockGate extends StatelessWidget {
  const LockGate({super.key, required this.child});
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final locked = context.select<LockController, bool>((c) => c.locked);
    return Stack(
      children: [
        ExcludeFocus(
          excluding: locked,
          child: ExcludeSemantics(excluding: locked, child: child),
        ),
        if (locked)
          // 自带一个 Navigator：锁屏上的对话框（忘记 PIN、指纹）要有地方弹。
          Positioned.fill(
            child: HeroControllerScope.none(
              child: Navigator(
                onGenerateRoute: (_) =>
                    MaterialPageRoute(builder: (_) => const LockScreen()),
              ),
            ),
          ),
      ],
    );
  }
}

class LockScreen extends StatefulWidget {
  const LockScreen({super.key});

  @override
  State<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends State<LockScreen> with LockoutTicker {
  int _round = 0; // 每输错一次换个 key，把圆点清空
  bool _wrong = false;

  LockController get _lock => context.read<LockController>();

  @override
  void initState() {
    super.initState();
    _startTickerIfLockedOut();
    // 开了指纹就直接弹，省一步。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted && _lock.useBiometric) _lock.unlockWithBiometrics(context);
    });
  }

  /// 冷却中每秒刷新倒计时；结束后重新计次，旧的出错提示不再显示。
  void _startTickerIfLockedOut() =>
      startLockoutTicker(_lock, () => _wrong = false);

  void _onCompleted(String pin) {
    if (_lock.tryUnlock(pin)) return; // 解锁后 LockGate 自己撤掉锁屏
    setState(() {
      _round++;
      _wrong = true;
    });
    _startTickerIfLockedOut();
  }

  Future<void> _forgot() async {
    final t = context.l10n;
    final clear = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: Text(t.pinForgot),
        content: Text(t.pinForgotBody),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(t.actionCancel)),
          TextButton(
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(t.pinForgotClear,
                  style: TextStyle(color: Theme.of(ctx).colorScheme.error))),
        ],
      ),
    );
    if (clear != true || !mounted) return;
    final sure = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        content: Text(t.pinForgotClearConfirm),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(ctx, false),
              child: Text(t.actionCancel)),
          FilledButton(
              style: FilledButton.styleFrom(
                  backgroundColor: Theme.of(ctx).colorScheme.error),
              onPressed: () => Navigator.pop(ctx, true),
              child: Text(t.pinForgotClear)),
        ],
      ),
    );
    if (sure != true || !mounted) return;
    await context.read<FolksRepository>().clearAll(selfName: t.tabMe);
    _lock.disable();
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final lock = context.watch<LockController>();
    final lockout = lock.lockoutRemaining;
    final message = lockout != null
        ? t.pinLockedOut(lockout.inSeconds + 1)
        : (_wrong ? t.pinWrong(lock.attemptsLeft) : null);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(vertical: 24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(Icons.lock_outline,
                    size: 36, color: Theme.of(context).colorScheme.primary),
                const SizedBox(height: 16),
                PinPad(
                  key: ValueKey(_round),
                  title: t.pinEnterToUnlock,
                  message: message,
                  isError: message != null,
                  enabled: lockout == null,
                  onCompleted: _onCompleted,
                  leftAction: lock.useBiometric
                      ? IconButton(
                          tooltip: t.biometricUnlock,
                          iconSize: 32,
                          onPressed: () => lock.unlockWithBiometrics(context),
                          icon: const Icon(Icons.fingerprint),
                        )
                      : null,
                ),
                const SizedBox(height: 8),
                TextButton(onPressed: _forgot, child: Text(t.pinForgot)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
