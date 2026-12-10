import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'kinship/kinship.dart';
import 'storage/prefs.dart';

/// 首页"近期提醒"可选的范围（天）。
const homeWindowChoices = [7, 14, 30, 60];

/// 可选的提前通知天数（0 = 当天）。
const leadDayChoices = [0, 1, 3, 7];

/// 外观、称呼、提醒设置。存在 [Prefs] 里（正式运行是 shared_preferences），重启后还在。
class SettingsController extends ChangeNotifier {
  SettingsController({Prefs? prefs}) : _prefs = prefs ?? MemoryPrefs() {
    T? pick<T extends Enum>(List<T> values, String key) =>
        values.asNameMap()[_prefs.get(key)];
    _themeMode = pick(ThemeMode.values, _kTheme) ?? _themeMode;
    _kinDialect = pick(KinDialect.values, _kKinDialect) ?? _kinDialect;
    final window = int.tryParse(_prefs.get(_kHomeWindow) ?? '');
    if (homeWindowChoices.contains(window)) _homeWindowDays = window!;
    final lead = _prefs.get(_kLeadDays);
    if (lead != null) {
      _leadDays = {
        for (final d in lead.split(',').map(int.tryParse))
          if (leadDayChoices.contains(d)) d!,
      };
    }
    final time = _prefs.get(_kNotifyTime)?.split(':').map(int.tryParse).toList();
    if (time != null && time.length == 2 && time[0] != null && time[1] != null) {
      _notifyTime = TimeOfDay(hour: time[0]!, minute: time[1]!);
    }
    final lunar = _prefs.get(_kLunarDefault);
    if (lunar != null) _lunarByDefault = lunar == '1';
  }

  static const _kTheme = 'theme_mode';
  static const _kKinDialect = 'kin_dialect';
  static const _kHomeWindow = 'home_window_days';
  static const _kLeadDays = 'lead_days';
  static const _kNotifyTime = 'notify_time';
  static const _kLunarDefault = 'lunar_by_default';

  final Prefs _prefs;

  ThemeMode _themeMode = ThemeMode.system;
  KinDialect _kinDialect = KinDialect.standard;

  // --- 提醒 ---
  int _homeWindowDays = 30;
  Set<int> _leadDays = {0, 3};
  TimeOfDay _notifyTime = const TimeOfDay(hour: 9, minute: 0);
  bool _lunarByDefault = true;
  bool _notificationsAllowed = false; // 系统通知权限（演示：点一下就"允许"）

  /// 首页显示多少天以内的生日 / 纪念日。
  int get homeWindowDays => _homeWindowDays;

  /// 提前几天发通知（可多选；空 = 不发通知，只在首页看）。
  Set<int> get leadDays => _leadDays;

  /// 每天几点发通知。
  TimeOfDay get notifyTime => _notifyTime;

  /// 新加的人默认提醒农历生日。已有的人在各自资料里单独开关。
  bool get lunarByDefault => _lunarByDefault;

  /// 系统是否允许本应用发通知。接真通知时改为查询 / 申请系统权限。
  bool get notificationsAllowed => _notificationsAllowed;

  void setHomeWindowDays(int d) {
    _homeWindowDays = d;
    _prefs.set(_kHomeWindow, '$d');
    notifyListeners();
  }

  void toggleLeadDay(int d) {
    _leadDays = {..._leadDays};
    if (!_leadDays.remove(d)) _leadDays.add(d);
    _prefs.set(_kLeadDays, (_leadDays.toList()..sort()).join(','));
    notifyListeners();
  }

  void setNotifyTime(TimeOfDay t) {
    _notifyTime = t;
    _prefs.set(_kNotifyTime, '${t.hour}:${t.minute}');
    notifyListeners();
  }

  void setLunarByDefault(bool on) {
    _lunarByDefault = on;
    _prefs.set(_kLunarDefault, on ? '1' : '0');
    notifyListeners();
  }

  /// 申请通知权限。演示版：直接当作用户点了"允许"。
  Future<bool> requestNotifications() async {
    _notificationsAllowed = true;
    notifyListeners();
    return true;
  }

  ThemeMode get themeMode => _themeMode;

  /// 称呼习惯：外公外婆 / 姥爷姥姥。
  KinDialect get kinDialect => _kinDialect;

  void setThemeMode(ThemeMode m) {
    _themeMode = m;
    _prefs.set(_kTheme, m.name);
    notifyListeners();
  }

  void setKinDialect(KinDialect d) {
    _kinDialect = d;
    _prefs.set(_kKinDialect, d.name);
    notifyListeners();
  }
}

/// 当前称呼习惯（并订阅变化）。上层没有 [SettingsController]（如单测里单独挂一个组件）时用默认。
KinDialect watchKinDialect(BuildContext context) {
  try {
    return context.select<SettingsController, KinDialect>((s) => s.kinDialect);
  } on ProviderNotFoundException {
    return KinDialect.standard;
  }
}

/// 同 [watchKinDialect]，但不订阅（用于 initState、回调里）。
KinDialect readKinDialect(BuildContext context) {
  try {
    return context.read<SettingsController>().kinDialect;
  } on ProviderNotFoundException {
    return KinDialect.standard;
  }
}

/// 新加的人是否默认提醒农历生日（不订阅）。上层没有 [SettingsController] 时默认开。
bool readLunarByDefault(BuildContext context) {
  try {
    return context.read<SettingsController>().lunarByDefault;
  } on ProviderNotFoundException {
    return true;
  }
}
