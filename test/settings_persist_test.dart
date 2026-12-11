import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:folks/kinship/kinship.dart';
import 'package:folks/locale_controller.dart';
import 'package:folks/settings_controller.dart';
import 'package:folks/storage/prefs.dart';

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
}
