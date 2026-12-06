import 'package:flutter_test/flutter_test.dart';

import 'package:folks/models/person.dart';
import 'package:folks/util/lunar_birthday.dart';
import 'package:folks/widgets/reminders.dart';

void main() {
  test('公历换算农历：普通日子、闰月、三十', () {
    expect(toLunar(DateTime(1950, 9, 20)).text, '八月初九');
    final leap = toLunar(DateTime(2020, 6, 1)); // 2020 年闰四月
    expect(leap.isLeapMonth, isTrue);
    expect(leap.text, '闰四月初十');
    expect(toLunar(DateTime(1948, 10, 2)).text, '八月三十');
  });

  test('农历生日：今年还没过就是今年，过了就是明年', () {
    final b = DateTime(1950, 9, 20); // 八月初九
    // 2026 年八月初九 = 公历 9 月 19 日
    expect(nextLunarBirthday(b, DateTime(2026, 9, 1)), (DateTime(2026, 9, 19), 76));
    expect(daysUntilNextLunarBirthday(b, DateTime(2026, 9, 19)), 0);
    expect(nextLunarBirthday(b, DateTime(2026, 9, 20)).$1.year, 2027);
  });

  test('闰月出生：那年没有这个闰月就在同名月份过；有就过闰月', () {
    final b = DateTime(2020, 6, 1); // 闰四月初十
    final birth = toLunar(b);
    // 2026 年没有闰四月 → 四月初十
    expect(toLunar(lunarBirthdayIn(birth, 2026)).text, '四月初十');
    // 2020 年本身有闰四月
    expect(lunarBirthdayIn(birth, 2020), DateTime(2020, 6, 1));
  });

  test('三十出生：那个月只有 29 天就在二十九过', () {
    final birth = toLunar(DateTime(1948, 10, 2)); // 八月三十
    expect(toLunar(lunarBirthdayIn(birth, 2027)).text, '八月廿九');
  });

  test('提醒：公历农历各出一张，可分别关掉；日期不全不算农历', () {
    final now = DateTime(2026, 9, 1);
    final p = Person(id: 1, name: '奶奶', birthDate: DateTime(1950, 9, 20));
    var list = upcomingReminders([p], now: now);
    expect(list.map((r) => (r.lunar, r.days)), [(true, 18), (false, 19)]);
    list = upcomingReminders([p.copyWith(remindLunarBirthday: false)], now: now);
    expect(list.map((r) => r.lunar), [false]);
    list = upcomingReminders([p.copyWith(remindBirthday: false)], now: now);
    expect(list.map((r) => r.lunar), [true]);
    final ym = p.copyWith(birthPrecision: BirthPrecision.yearMonth);
    expect(upcomingReminders([ym], now: now), isEmpty);
  });
}
