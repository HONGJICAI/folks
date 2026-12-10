import 'dart:async';
import 'dart:convert';
import 'dart:math';

import 'package:clock/clock.dart';
import 'package:crypto/crypto.dart';
import 'package:flutter/widgets.dart';

import '../storage/prefs.dart';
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
/// 存储：PIN 只存**加盐哈希**，放在 [SecretStore]（Android Keystore / iOS Keychain），
/// 不存明文；指纹开关、上锁时机、试错次数和冷却时间放在 [Prefs]。
/// 试错次数也落盘：杀掉 App 重开不能重置次数。
class LockController extends ChangeNotifier with WidgetsBindingObserver {
  LockController({
    required this.biometrics,
    DateTime Function()? clock,
    Prefs? prefs,
    SecretStore? secrets,
    String? pinRecord,
  })  : _clock = clock ?? _now,
        _prefs = prefs ?? MemoryPrefs(),
        _secrets = secrets ?? MemorySecretStore(),
        _pinHash = pinRecord {
    _useBiometric = _prefs.get(_kBiometric) == '1';
    _relockDelay =
        RelockDelay.values.asNameMap()[_prefs.get(_kRelock)] ?? _relockDelay;
    _failedAttempts = int.tryParse(_prefs.get(_kFailed) ?? '') ?? 0;
    _lockoutUntil = DateTime.tryParse(_prefs.get(_kLockoutUntil) ?? '');
    WidgetsBinding.instance.addObserver(this);
  }

  /// 从存储里读回 PIN 哈希后再建（正式启动用；PIN 要在第一帧前就知道，才能一开就锁）。
  static Future<LockController> restore({
    required Biometrics biometrics,
    required Prefs prefs,
    required SecretStore secrets,
  }) async =>
      LockController(
        biometrics: biometrics,
        prefs: prefs,
        secrets: secrets,
        pinRecord: await secrets.read(_kPin),
      );

  static const _kPin = 'lock_pin';
  static const _kBiometric = 'lock_biometric';
  static const _kRelock = 'lock_relock_delay';
  static const _kFailed = 'lock_failed_attempts';
  static const _kLockoutUntil = 'lock_lockout_until';

  final Prefs _prefs;
  final SecretStore _secrets;

  static const pinLength = 4;
  static const maxAttempts = 5;
  static const lockoutDuration = Duration(seconds: 30);

  final Biometrics biometrics;
  final DateTime Function() _clock;

  /// `v1:<盐 base64>:<哈希 hex>`；null = 没开应用锁。
  String? _pinHash;
  bool _useBiometric = false;
  RelockDelay _relockDelay = RelockDelay.immediately;
  bool _locked = false;
  int _failedAttempts = 0;
  DateTime? _lockoutUntil;
  DateTime? _backgroundAt;

  bool get enabled => _pinHash != null;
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
    final salt = base64Encode(
        List<int>.generate(16, (_) => Random.secure().nextInt(256)));
    _pinHash = 'v1:$salt:${_hash(salt, pin)}';
    _secrets.write(_kPin, _pinHash);
    _resetAttempts();
    notifyListeners();
  }

  /// 只比对，不计入失败次数（设置页里确认身份用）。
  bool checkPin(String pin) {
    final parts = _pinHash?.split(':');
    if (parts == null || parts.length != 3 || parts[0] != 'v1') return false;
    return _hash(parts[1], pin) == parts[2];
  }

  /// 加盐、迭代的 SHA-256。4 位 PIN 只有一万种，迭代是为了让离线穷举慢一点；
  /// 真正的保护是哈希本身放在 Keystore 里拿不出来。
  static String _hash(String salt, String pin) {
    List<int> bytes = utf8.encode('$salt:$pin');
    for (var i = 0; i < 10000; i++) {
      bytes = sha256.convert(bytes).bytes;
    }
    return bytes.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
  }

  /// 关闭应用锁，连同指纹开关一起清掉。
  void disable() {
    _pinHash = null;
    _secrets.write(_kPin, null);
    _useBiometric = false;
    _prefs.set(_kBiometric, null);
    _locked = false;
    _resetAttempts();
    notifyListeners();
  }

  void setUseBiometric(bool on) {
    _useBiometric = on;
    _prefs.set(_kBiometric, on ? '1' : null);
    notifyListeners();
  }

  void setRelockDelay(RelockDelay d) {
    _relockDelay = d;
    _prefs.set(_kRelock, d.name);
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
    if (checkPin(pin)) {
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
    _saveAttempts();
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
    _saveAttempts();
  }

  void _saveAttempts() {
    _prefs.set(_kFailed, _failedAttempts == 0 ? null : '$_failedAttempts');
    _prefs.set(_kLockoutUntil, _lockoutUntil?.toIso8601String());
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
