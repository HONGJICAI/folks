import 'dart:math' as math;

import 'package:flutter/widgets.dart';
import 'package:lunar/lunar.dart';

import '../kinship/kin_text.dart';
import '../l10n/l10n.dart';

/// 农历日期（由公历换算而来）。[month] 为负表示闰月（-4 = 闰四月）。
class LunarDate {
  const LunarDate(this.year, this.month, this.day, this.monthText, this.dayText);

  final int year;
  final int month;
  final int day;
  final String monthText; // "三月" / "闰四月"
  final String dayText; // "初八" / "三十"

  bool get isLeapMonth => month < 0;

  /// "三月初八"、"闰四月三十"（不带"农历"二字，由调用方决定怎么拼）。
  String get text => '$monthText$dayText';
}

/// 农历月日给人看：三月初八 / 三月初八（繁体同形，闰→閏）/ month 3, day 8。
String lunarText(BuildContext context, LunarDate d) =>
    switch (watchKinLang(context)) {
      KinLang.hans => d.text,
      KinLang.hant => toHant(d.text),
      KinLang.en => d.isLeapMonth
          ? context.l10n.lunarLeapMonthDay(-d.month, d.day)
          : context.l10n.lunarMonthDay(d.month, d.day),
    };

/// 公历 → 农历。
LunarDate toLunar(DateTime solar) {
  final l = Solar.fromYmd(solar.year, solar.month, solar.day).getLunar();
  return LunarDate(l.getYear(), l.getMonth(), l.getDay(),
      '${l.getMonthInChinese()}月', l.getDayInChinese());
}

/// 某人的农历生日落在农历 [lunarYear] 年的哪一天（公历）。按民间习惯：
/// - 闰月出生、但那年没有这个闰月 → 在同名的普通月份过；
/// - 三十出生、但那年这个月只有 29 天 → 在二十九过。
DateTime lunarBirthdayIn(LunarDate birth, int lunarYear) {
  var month = birth.month;
  if (month < 0 && LunarYear.fromYear(lunarYear).getLeapMonth() != -month) {
    month = -month;
  }
  final days = LunarMonth.fromYm(lunarYear, month)!.getDayCount();
  final s = Lunar.fromYmd(lunarYear, month, math.min(birth.day, days))
      .getSolar();
  return DateTime(s.getYear(), s.getMonth(), s.getDay());
}

/// 下一个农历生日（今天也算）：(公历日期, 那时满几岁——按农历年算)。
(DateTime, int) nextLunarBirthday(DateTime birthSolar, DateTime now) {
  final birth = toLunar(birthSolar);
  final today = DateTime(now.year, now.month, now.day);
  final thisLunarYear = toLunar(today).year;
  // 今天所在农历年的生日可能已过，最多再看下一年。
  for (var y = thisLunarYear; y <= thisLunarYear + 1; y++) {
    final d = lunarBirthdayIn(birth, y);
    if (!d.isBefore(today)) return (d, y - birth.year);
  }
  final y = thisLunarYear + 2; // 理论上到不了这里
  return (lunarBirthdayIn(birth, y), y - birth.year);
}

/// 距离下一个农历生日还有几天（0 = 今天）。
int daysUntilNextLunarBirthday(DateTime birthSolar, DateTime now) {
  final (d, _) = nextLunarBirthday(birthSolar, now);
  return d.difference(DateTime(now.year, now.month, now.day)).inDays;
}
