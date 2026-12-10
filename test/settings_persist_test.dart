import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:folks/data/fake_repository.dart';
import 'package:folks/kinship/kinship.dart';
import 'package:folks/locale_controller.dart';
import 'package:folks/lock/biometrics.dart';
import 'package:folks/lock/lock_controller.dart';
import 'package:folks/main.dart';
import 'package:folks/settings_controller.dart';
import 'package:folks/storage/prefs.dart';

/// 存储里实际写了什么（看得到 PIN 有没有明文落盘）。
class _SpySecrets extends MemorySecretStore {
  final written = <String, String?>{};
  @override
  Future<void> write(String key, String? value) {
    written[key] = value;
    return super.write(key, value);
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('设置：改了以后"重开"（同一份存储新建控制器）还是改过的值', () {
    final prefs = MemoryPrefs();
    SettingsController(prefs: prefs)
      ..setThemeMode(ThemeMode.dark)
      ..setKinDialect(KinDialect.values.last)
      ..setHomeWindowDays(60)
      ..toggleLeadDay(3) // 默认 {0, 3} → {0}
      ..toggleLeadDay(7) // → {0, 7}
      ..setNotifyTime(const TimeOfDay(hour: 20, minute: 30))
      ..setLunarByDefault(false);

    final again = SettingsController(prefs: prefs);
    expect(again.themeMode, ThemeMode.dark);
    expect(again.kinDialect, KinDialect.values.last);
    expect(again.homeWindowDays, 60);
    expect(again.leadDays, {0, 7});
    expect(again.notifyTime, const TimeOfDay(hour: 20, minute: 30));
    expect(again.lunarByDefault, isFalse);
  });

  test('设置：存储里是坏值时用默认值，不崩', () {
    final s = SettingsController(
        prefs: MemoryPrefs({
      'theme_mode': '???',
      'home_window_days': '999',
      'lead_days': 'a,3,,100',
      'notify_time': '25',
      'kin_dialect': '',
    }));
    expect(s.themeMode, ThemeMode.system);
    expect(s.homeWindowDays, 30);
    expect(s.leadDays, {3});
    expect(s.notifyTime, const TimeOfDay(hour: 9, minute: 0));
    expect(s.kinDialect, KinDialect.standard);
  });

  test('语言：简体 / 繁体 / 英文 / 跟随系统 都能存回来', () {
    for (final l in [const Locale('zh'), localeHant, const Locale('en'), null]) {
      final prefs = MemoryPrefs();
      LocaleController(prefs: prefs).setLocale(const Locale('en'));
      LocaleController(prefs: prefs).setLocale(l);
      expect(LocaleController(prefs: prefs).locale, l);
    }
  });

  group('应用锁', () {
    late MemoryPrefs prefs;
    late _SpySecrets secrets;
    setUp(() {
      prefs = MemoryPrefs();
      secrets = _SpySecrets();
    });
    Future<LockController> reopen() => LockController.restore(
        biometrics: FakeBiometrics(), prefs: prefs, secrets: secrets);

    test('设了 PIN 重开：一开就锁，输对解锁；存的是加盐哈希不是明文', () async {
      (await reopen()).setPin('2580');
      final stored = secrets.written.values.single!;
      expect(stored, isNot(contains('2580')));
      expect(stored, startsWith('v1:'));

      final lock = await reopen();
      expect(lock.enabled, isTrue);
      lock.lockOnLaunch();
      expect(lock.locked, isTrue);
      expect(lock.tryUnlock('0000'), isFalse);
      expect(lock.tryUnlock('2580'), isTrue);
      expect(lock.locked, isFalse);
    });

    test('同一个 PIN 设两次，盐不同、存的值也不同', () async {
      final lock = await reopen();
      lock.setPin('1111');
      final first = secrets.written.values.single;
      lock.setPin('1111');
      expect(secrets.written.values.single, isNot(first));
    });

    test('输错次数落盘：杀掉 App 重开不会清零', () async {
      final lock = await reopen()
        ..setPin('1234');
      lock
        ..tryUnlock('0000')
        ..tryUnlock('0000')
        ..tryUnlock('0000');
      expect((await reopen()).attemptsLeft, LockController.maxAttempts - 3);
    });

    test('冷却中重开仍在冷却', () async {
      final lock = await reopen()
        ..setPin('1234');
      for (var i = 0; i < LockController.maxAttempts; i++) {
        lock.tryUnlock('0000');
      }
      final again = await reopen();
      expect(again.lockoutRemaining, isNotNull);
      expect(again.tryUnlock('1234'), isFalse);
    });

    test('上锁时机、指纹开关存回来；关掉应用锁后 PIN 从存储里删掉', () async {
      (await reopen())
        ..setPin('1234')
        ..setRelockDelay(RelockDelay.fiveMinutes)
        ..setUseBiometric(true);
      final lock = await reopen();
      expect(lock.relockDelay, RelockDelay.fiveMinutes);

      lock.disable();
      expect(await secrets.read('lock_pin'), isNull);
      final off = await reopen();
      expect(off.enabled, isFalse);
      expect(off.relockDelay, RelockDelay.fiveMinutes);
    });
  });

  testWidgets('存储里有 PIN：App 一打开就是锁屏', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('zh')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final prefs = MemoryPrefs();
    final secrets = MemorySecretStore();
    final first = await LockController.restore(
        biometrics: FakeBiometrics(), prefs: prefs, secrets: secrets);
    first.setPin('1234');
    first.dispose();

    final lock = await LockController.restore(
        biometrics: FakeBiometrics(), prefs: prefs, secrets: secrets);
    await tester.pumpWidget(FolksApp(mine: FakeRepository(), lock: lock));
    await tester.pumpAndSettle();
    expect(find.text('输入 PIN 解锁'), findsOneWidget);
  });
}
