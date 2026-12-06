import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../l10n/l10n.dart';
import '../lock/lock_controller.dart';
import '../lock/pin_pad.dart';
import '../theme/app_theme.dart';

/// 应用锁设置：开关、修改 PIN、指纹、离开多久后上锁、现在锁定。
class LockSettingsPage extends StatelessWidget {
  const LockSettingsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final lock = context.watch<LockController>();
    final scheme = Theme.of(context).colorScheme;

    Future<void> toggle(bool on) async {
      final messenger = ScaffoldMessenger.of(context);
      if (on) {
        final pin = await createPin(context);
        if (pin == null) return;
        lock.setPin(pin);
        messenger.showSnackBar(SnackBar(content: Text(t.lockOn)));
      } else {
        if (!await verifyPin(context)) return;
        lock.disable();
        messenger.showSnackBar(SnackBar(content: Text(t.lockOff)));
      }
    }

    Future<void> changePin() async {
      final messenger = ScaffoldMessenger.of(context);
      if (!await verifyPin(context) || !context.mounted) return;
      final pin = await createPin(context);
      if (pin == null) return;
      lock.setPin(pin);
      messenger.showSnackBar(SnackBar(content: Text(t.lockPinChanged)));
    }

    Future<void> pickDelay() async {
      final picked = await showDialog<RelockDelay>(
        context: context,
        builder: (ctx) => SimpleDialog(
          title: Text(t.lockRelockAfter),
          children: [
            for (final d in RelockDelay.values)
              ListTile(
                title: Text(relockLabel(ctx, d)),
                trailing: d == lock.relockDelay
                    ? Icon(Icons.check, color: scheme.primary)
                    : null,
                onTap: () => Navigator.pop(ctx, d),
              ),
          ],
        ),
      );
      if (picked != null) lock.setRelockDelay(picked);
    }

    return Scaffold(
      appBar: AppBar(title: Text(t.settingAppLock)),
      body: ListView(
        children: [
          SwitchListTile(
            secondary: const Icon(Icons.lock_outline),
            title: Text(t.lockEnable),
            subtitle: Text(t.lockEnableHint),
            value: lock.enabled,
            onChanged: toggle,
          ),
          if (lock.enabled) ...[
            ListTile(
              leading: const Icon(Icons.pin_outlined),
              title: Text(t.lockChangePin),
              trailing: const Icon(Icons.chevron_right),
              onTap: changePin,
            ),
            // Web 不支持指纹，整行不显示。
            if (lock.biometrics.available)
              SwitchListTile(
                secondary: const Icon(Icons.fingerprint),
                title: Text(t.lockBiometric),
                value: lock.useBiometric,
                onChanged: lock.setUseBiometric,
              ),
            ListTile(
              leading: const Icon(Icons.timer_outlined),
              title: Text(t.lockRelockAfter),
              subtitle: Text(relockLabel(context, lock.relockDelay)),
              trailing: const Icon(Icons.chevron_right),
              onTap: pickDelay,
            ),
            ListTile(
              leading: const Icon(Icons.lock_clock_outlined),
              title: Text(t.lockNow),
              onTap: lock.lockNow,
            ),
          ],
          Padding(
            padding: const EdgeInsets.all(Dim.pad),
            child: Text(t.lockForgetNote,
                style: TextStyle(fontSize: 13, color: scheme.onSurfaceVariant)),
          ),
        ],
      ),
    );
  }
}

String relockLabel(BuildContext context, RelockDelay d) {
  final t = context.l10n;
  return d == RelockDelay.immediately
      ? t.relockImmediately
      : t.relockMinutes(d.duration.inMinutes);
}

/// 设一个新 PIN：输两次一致才算数。取消返回 null。
Future<String?> createPin(BuildContext context) =>
    Navigator.of(context).push<String>(
        MaterialPageRoute(builder: (_) => const _CreatePinPage()));

/// 确认身份：输对当前 PIN 返回 true。输错计次，和锁屏共用冷却。
Future<bool> verifyPin(BuildContext context) async =>
    await Navigator.of(context).push<bool>(
        MaterialPageRoute(builder: (_) => const _VerifyPinPage())) ==
    true;

class _CreatePinPage extends StatefulWidget {
  const _CreatePinPage();

  @override
  State<_CreatePinPage> createState() => _CreatePinPageState();
}

class _CreatePinPageState extends State<_CreatePinPage> {
  String? _first; // 第一次输的；null 表示还在第一步
  bool _mismatch = false;
  int _round = 0;

  void _onCompleted(String pin) {
    if (_first == null) {
      setState(() {
        _first = pin;
        _mismatch = false;
        _round++;
      });
    } else if (pin == _first) {
      Navigator.pop(context, pin);
    } else {
      setState(() {
        _first = null;
        _mismatch = true;
        _round++;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: SingleChildScrollView(
          child: PinPad(
            key: ValueKey(_round),
            title: _first == null ? t.pinCreate : t.pinConfirm,
            message: _mismatch ? t.pinMismatch : null,
            isError: _mismatch,
            onCompleted: _onCompleted,
          ),
        ),
      ),
    );
  }
}

class _VerifyPinPage extends StatefulWidget {
  const _VerifyPinPage();

  @override
  State<_VerifyPinPage> createState() => _VerifyPinPageState();
}

class _VerifyPinPageState extends State<_VerifyPinPage>
    with LockoutTicker {
  bool _wrong = false;
  int _round = 0;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final lock = context.watch<LockController>();
    final lockout = lock.lockoutRemaining;
    final message = lockout != null
        ? t.pinLockedOut(lockout.inSeconds + 1)
        : (_wrong ? t.pinWrong(lock.attemptsLeft) : null);
    return Scaffold(
      appBar: AppBar(),
      body: Center(
        child: SingleChildScrollView(
          child: PinPad(
            key: ValueKey(_round),
            title: t.pinEnterCurrent,
            message: message,
            isError: message != null,
            enabled: lockout == null,
            onCompleted: (pin) {
              if (lock.tryUnlock(pin)) {
                Navigator.pop(context, true);
              } else {
                setState(() {
                  _wrong = true;
                  _round++;
                });
                startLockoutTicker(lock, () => _wrong = false);
              }
            },
          ),
        ),
      ),
    );
  }
}
