import 'dart:async';

import 'package:clock/clock.dart';
import 'package:flutter/widgets.dart';

import 'biometrics.dart';

/// 用 package:clock 取时间：正式运行就是系统时间，测试里跟着假时间走（能快进冷却）。
DateTime _now() => clock.now();

/// 离开 App 多久后再回来需要重新解锁。
enum RelockDelay {
  immediately(Duration.zero),
  oneMinute(Duration(minutes: 1)),
  fiveMinutes(Duration(minutes: 5)),
  fifteenMinutes(Duration(minutes: 15));

  const RelockDelay(this.duration);
  final Duration duration;
}

/// 应用锁的状态：PIN、指纹开关、上锁时机、当前是否锁着。
///
/// 现在是内存态（mock 阶段重启即重置）。接存储时：PIN 只存**加盐哈希**，放进
/// flutter_secure_storage（Android Keystore / iOS Keychain），不存明文。
class LockController extends ChangeNotifier with WidgetsBindingObserver {
  LockController({required this.biometrics, DateTime Function()? clock})
      : _clock = clock ?? _now {
    WidgetsBinding.instance.addObserver(this);
  }

  static const pinLength = 4;
  static const maxAttempts = 5;
  static const lockoutDuration = Duration(seconds: 30);

  final Biometrics biometrics;
  final DateTime Function() _clock;

  String? _pin; // TODO(storage): 改为加盐哈希 + 安全存储
  bool _useBiometric = false;
  RelockDelay _relockDelay = RelockDelay.immediately;
  bool _locked = false;
  int _failedAttempts = 0;
  DateTime? _lockoutUntil;
  DateTime? _backgroundAt;

  bool get enabled => _pin != null;
  bool get locked => enabled && _locked;
  bool get useBiometric => enabled && _useBiometric && biometrics.available;
  RelockDelay get relockDelay => _relockDelay;

  /// 还剩几次可以试（锁屏上提示用）。
  int get attemptsLeft => maxAttempts - _failedAttempts;

  /// 试错太多后还要等多久；没在冷却中返回 null。
  Duration? get lockoutRemaining {
    final until = _lockoutUntil;
    if (until == null) return null;
    final left = until.difference(_clock());
    return left > Duration.zero ? left : null;
  }

  /// 开启（或重设）PIN。刚设好不立刻锁。
  void setPin(String pin) {
    assert(pin.length == pinLength);
    _pin = pin;
    _resetAttempts();
    notifyListeners();
  }

  /// 只比对，不计入失败次数（设置页里确认身份用）。
  bool checkPin(String pin) => pin == _pin;

  /// 关闭应用锁，连同指纹开关一起清掉。
  void disable() {
    _pin = null;
    _useBiometric = false;
    _locked = false;
    _resetAttempts();
    notifyListeners();
  }

  void setUseBiometric(bool on) {
    _useBiometric = on;
    notifyListeners();
  }

  void setRelockDelay(RelockDelay d) {
    _relockDelay = d;
    notifyListeners();
  }

  /// 立刻上锁（设置页的"现在锁定"，也方便演示）。
  void lockNow() {
    if (!enabled) return;
    _locked = true;
    notifyListeners();
  }

  /// 锁屏上输 PIN：对了解锁；错了计次，满 [maxAttempts] 次冷却 [lockoutDuration]。
  bool tryUnlock(String pin) {
    if (lockoutRemaining != null) return false;
    if (pin == _pin) {
      _locked = false;
      _resetAttempts();
      notifyListeners();
      return true;
    }
    _failedAttempts++;
    if (_failedAttempts >= maxAttempts) {
      _lockoutUntil = _clock().add(lockoutDuration);
      _failedAttempts = 0;
    }
    notifyListeners();
    return false;
  }

  Future<bool> unlockWithBiometrics(BuildContext context) async {
    if (!useBiometric) return false;
    final ok = await biometrics.authenticate(context);
    if (ok) {
      _locked = false;
      _resetAttempts();
      notifyListeners();
    }
    return ok;
  }

  void _resetAttempts() {
    _failedAttempts = 0;
    _lockoutUntil = null;
  }

  /// 冷启动时调用：开着应用锁就先锁上。
  void lockOnLaunch() {
    if (enabled) {
      _locked = true;
      notifyListeners();
    }
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    switch (state) {
      case AppLifecycleState.paused:
      case AppLifecycleState.hidden:
        _backgroundAt ??= _clock();
      case AppLifecycleState.resumed:
        final since = _backgroundAt;
        _backgroundAt = null;
        if (enabled &&
            since != null &&
            _clock().difference(since) >= _relockDelay.duration) {
          _locked = true;
          notifyListeners();
        }
      case AppLifecycleState.inactive:
      case AppLifecycleState.detached:
        break;
    }
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }
}
