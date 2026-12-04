import 'package:flutter/material.dart';

import '../l10n/l10n.dart';
import '../models/person.dart';
import '../screens/person_detail.dart';
import '../util/dates.dart';
import 'avatar.dart';

/// 一条近期提醒：某人的生日或某个纪念日。
class Reminder {
  const Reminder({
    required this.person,
    required this.days,
    required this.isBirthday,
    required this.count,
    this.anniLabel,
  });
  final Person person;
  final int days; // 距离还有几天（0 = 今天）
  final bool isBirthday;
  final int count; // 生日：将满岁数；纪念日：周年数
  final String? anniLabel;
}

/// 未来 [withinDays] 天内的提醒：生日（若开启）+ 各纪念日，按天数升序。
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

class ReminderTile extends StatelessWidget {
  const ReminderTile({super.key, required this.item});
  final Reminder item;

  @override
  Widget build(BuildContext context) {
    final t = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final today = item.days == 0;
    final when = today
        ? (item.isBirthday ? t.birthdayToday : t.dateToday)
        : t.birthdayInDays(item.days);
    final subtitle = item.isBirthday
        ? '${t.labelBirthday} · ${t.turnsAge(item.count)}'
        : '${item.anniLabel} · ${t.anniversaryYears(item.count)}';
    return ListTile(
      leading: Avatar(
          name: item.person.name,
          photoPath: item.person.photoPath,
          radius: 18),
      title: Text(item.person.displayName),
      subtitle: Text(subtitle),
      trailing: Text(
        when,
        style: TextStyle(
          color: today ? scheme.primary : scheme.onSurfaceVariant,
          fontWeight: today ? FontWeight.w700 : FontWeight.normal,
        ),
      ),
      onTap: () => Navigator.of(context).push(
        MaterialPageRoute(
            builder: (_) => PersonDetailPage(personId: item.person.id)),
      ),
    );
  }
}
