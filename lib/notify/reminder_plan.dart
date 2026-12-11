import 'dart:collection';
import 'dart:math';

import 'package:flutter/material.dart';

import '../l10n/app_localizations.dart';
import '../models/person.dart';
import '../widgets/reminders.dart';
import 'notifier.dart';

/// 一次排多少天以内的通知。生日是农历的话没法用"每年重复"，只能一条条排；
/// 每次打开 App、改了人或设置都会重排，所以 60 天足够（Android 也限制待发数量）。
const notifyHorizonDays = 60;

/// 按提醒设置算出接下来要发的通知：同一天的合成一条（标题写几条，正文一行一条）。
///
/// [leadDays] 是"提前几天"（0 = 当天），[at] 是每天几点发。已经过了点的不排。
List<PlannedNotice> planNotices({
  required List<Person> people,
  required Set<int> leadDays,
  required TimeOfDay at,
  required DateTime now,
  required AppLocalizations t,
  int horizonDays = notifyHorizonDays,
}) {
  if (leadDays.isEmpty) return const [];
  final today = DateTime(now.year, now.month, now.day);
  final reminders = upcomingReminders(people,
      now: now, withinDays: horizonDays + leadDays.reduce(max));

  // 第几天发 → [(提醒, 发的时候距离那天还有几天)]
  final byDay = SplayTreeMap<int, List<(Reminder, int)>>();
  for (final r in reminders) {
    for (final lead in leadDays) {
      final offset = r.days - lead;
      if (offset < 0 || offset > horizonDays) continue;
      byDay.putIfAbsent(offset, () => []).add((r, lead));
    }
  }

  final out = <PlannedNotice>[];
  for (final MapEntry(key: offset, value: items) in byDay.entries) {
    final fire =
        DateTime(today.year, today.month, today.day + offset, at.hour, at.minute);
    if (!fire.isAfter(now)) continue;
    items.sort((a, b) => a.$2.compareTo(b.$2));
    String when(int lead) => lead == 0 ? t.dateToday : t.notifInDays(lead);
    String what(Reminder r) => r.isBirthday
        ? (r.lunar
            ? t.reminderLunarBirthdayAge(r.count)
            : t.reminderBirthdayAge(r.count))
        : '${r.anniLabel} · ${t.anniversaryYears(r.count)}';
    final (title, body) = items.length == 1
        ? (
            '${items.single.$1.person.name} · ${when(items.single.$2)}',
            what(items.single.$1)
          )
        : (
            t.notifTitleMany(items.length),
            items
                .map((e) => '${e.$1.person.name} · ${when(e.$2)} · ${what(e.$1)}')
                .join('\n')
          );
    out.add(PlannedNotice(
      // 用"那天是 1970 年以来第几天"当 id：同一天只有一条，重排时也对得上。
      id: DateTime.utc(fire.year, fire.month, fire.day)
              .millisecondsSinceEpoch ~/
          Duration.millisecondsPerDay,
      at: fire,
      title: title,
      body: body,
    ));
  }
  return out;
}
