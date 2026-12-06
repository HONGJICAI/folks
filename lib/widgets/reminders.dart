import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/person.dart';
import '../screens/person_detail.dart';
import '../util/dates.dart';
import '../util/lunar_birthday.dart';

/// 一条近期提醒：某人的生日或某个纪念日。
class Reminder {
  const Reminder({
    required this.person,
    required this.days,
    required this.isBirthday,
    required this.count,
    this.lunar = false,
    this.anniLabel,
  });
  final Person person;
  final int days; // 距离还有几天（0 = 今天）
  final bool isBirthday;
  final bool lunar; // 生日：是不是农历生日
  final int count; // 生日：将满岁数；纪念日：周年数
  final String? anniLabel;
}

/// 未来 [withinDays] 天内的提醒：公历 / 农历生日（各自开着才算）+ 各纪念日，按天数升序。
/// 两个生日偶尔会落在同一天（某些年份公历农历重合），那就只出一张公历的。
List<Reminder> upcomingReminders(List<Person> people,
    {DateTime? now, int withinDays = 30}) {
  final today = now ?? DateTime.now();
  final list = <Reminder>[];
  for (final p in people) {
    if (p.canRemindBirthday && p.remindBirthday) {
      final b = p.birthDate!;
      final d = daysUntilNextBirthday(b, today);
      if (d <= withinDays) {
        list.add(Reminder(
            person: p,
            days: d,
            isBirthday: true,
            count: nextBirthdayAge(b, today)));
      }
    }
    if (p.canRemindBirthday && p.remindLunarBirthday) {
      final b = p.birthDate!;
      final (date, age) = nextLunarBirthday(b, today);
      final d =
          date.difference(DateTime(today.year, today.month, today.day)).inDays;
      final sameDay = p.remindBirthday && d == daysUntilNextBirthday(b, today);
      if (d <= withinDays && !sameDay) {
        list.add(Reminder(
            person: p, days: d, isBirthday: true, lunar: true, count: age));
      }
    }
    for (final a in p.anniversaries) {
      final d = daysUntilNextBirthday(a.date, today);
      if (d <= withinDays) {
        list.add(Reminder(
            person: p,
            days: d,
            isBirthday: false,
            anniLabel: a.label,
            count: nextBirthdayAge(a.date, today)));
      }
    }
  }
  list.sort((a, b) => a.days.compareTo(b.days));
  return list;
}

/// 首页一张提醒小卡：大号数字写"还有几天"，下面是人名和事由。
/// [highlight] 的那张（最近的）用实心品牌色。文案保持中性：生日写岁数，
/// 纪念日只写"N 周年"，忌日也不冒犯。
class ReminderCard extends StatelessWidget {
  const ReminderCard(
      {super.key, required this.item, this.note, this.highlight = false});
  final Reminder item;

  /// 朋友的随行家人注明是谁家的（"陈晓明的儿子"），免得冒出个陌生名字。
  final String? note;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final fg = highlight ? scheme.onPrimary : scheme.onSurface;
    final sub = highlight
        ? scheme.onPrimary.withValues(alpha: 0.8)
        : scheme.onSurfaceVariant;
    final prefix = note == null ? '' : '$note · ';
    final what = item.isBirthday
        ? '${note == null ? '' : '$note\n'}${item.lunar ? t.reminderLunarBirthdayAge(item.count) : t.reminderBirthdayAge(item.count)}'
        // 名称可能较长：周年数另起一行
        : '$prefix${item.anniLabel}\n${t.anniversaryYears(item.count)}';

    return SizedBox(
      width: 132,
      child: Material(
        color: highlight ? scheme.primary : scheme.surface,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(14),
          side: highlight
              ? BorderSide.none
              : BorderSide(color: scheme.outlineVariant),
        ),
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () => Navigator.of(context).push(MaterialPageRoute(
              builder: (_) => PersonDetailPage(personId: item.person.id))),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 10, 10),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (item.days == 0)
                  Text(t.dateToday,
                      style: TextStyle(
                          color: fg, fontSize: 22, fontWeight: FontWeight.w700))
                else
                  Text.rich(
                    TextSpan(children: [
                      TextSpan(
                          text: '${item.days}',
                          style: const TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.w700,
                              height: 1,
                              fontFeatures: [FontFeature.tabularFigures()])),
                      TextSpan(
                          text: ' ${t.daysLater}',
                          style: const TextStyle(
                              fontSize: 13, fontWeight: FontWeight.w500)),
                    ]),
                    style: TextStyle(color: fg),
                  ),
                const Spacer(),
                Text(item.person.displayName,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        color: fg, fontSize: 15, fontWeight: FontWeight.w500)),
                const SizedBox(height: 2),
                Text(what,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: sub, fontSize: 12)),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
