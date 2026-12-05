import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'kinship/kinship.dart';
import 'theme/app_theme.dart';

/// 外观与称呼设置（内存态；mock 阶段重启重置，接 SQLite/偏好存储后再持久化）。
class SettingsController extends ChangeNotifier {
  AppStyle _style = AppStyle.play;
  ThemeMode _themeMode = ThemeMode.system;
  KinDialect _kinDialect = KinDialect.standard;

  AppStyle get style => _style;
  ThemeMode get themeMode => _themeMode;

  /// 称呼习惯：外公外婆 / 姥爷姥姥。
  KinDialect get kinDialect => _kinDialect;

  void setStyle(AppStyle s) {
    _style = s;
    notifyListeners();
  }

  void setThemeMode(ThemeMode m) {
    _themeMode = m;
    notifyListeners();
  }

  void setKinDialect(KinDialect d) {
    _kinDialect = d;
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
