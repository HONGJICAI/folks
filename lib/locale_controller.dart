import 'package:flutter/material.dart';

/// 繁体中文。
const localeHant = Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant');

/// 跟随系统时选哪种语言：中文按文字/地区分简繁（台湾、香港、澳门 → 繁体，
/// 安卓常只报 zh-TW 不带文字代码），其他语言一律英文。
Locale resolveAppLocale(Locale? device, Iterable<Locale> supported) {
  if (device == null || device.languageCode != 'zh') return const Locale('en');
  final hant = device.scriptCode == 'Hant' ||
      const {'TW', 'HK', 'MO'}.contains(device.countryCode);
  return hant ? localeHant : const Locale('zh');
}

/// 应用语言控制器。null = 跟随系统；否则强制简体 / 繁体 / 英文。
class LocaleController extends ChangeNotifier {
  Locale? _locale;
  Locale? get locale => _locale;

  void setLocale(Locale? l) {
    _locale = l;
    notifyListeners();
  }
}
