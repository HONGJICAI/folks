import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folks/data/fake_repository.dart';
import 'package:folks/l10n/app_localizations.dart';
import 'package:folks/main.dart';
import 'package:folks/models/person.dart';
import 'package:folks/notify/notifier.dart';
import 'package:folks/notify/reminder_plan.dart';
import 'package:folks/settings_controller.dart';

final t = lookupAppLocalizations(const Locale('zh'));
final now = DateTime(2026, 3, 1, 8, 0); // 早上 8 点，还没到 9 点
const nine = TimeOfDay(hour: 9, minute: 0);

Person born(int id, String name, DateTime birth) => Person(
    id: id, name: name, birthDate: birth, remindLunarBirthday: false);

List<PlannedNotice> plan(List<Person> people,
        {Set<int> leads = const {0, 3}, DateTime? at}) =>
    planNotices(people: people, leadDays: leads, at: nine, now: at ?? now, t: t);

void main() {
  test('提前 3 天 + 当天：各发一条，9 点发，文字说"3 天后""今天"', () {
    final out = plan([born(1, '妈妈', DateTime(1966, 3, 4))]);
    expect(out.map((n) => n.at),
        [DateTime(2026, 3, 1, 9), DateTime(2026, 3, 4, 9)]);
    expect(out.map((n) => n.title), ['妈妈 · 3 天后', '妈妈 · 今天']);
    expect(out.first.body, '生日 · 60 岁');
    expect(out.map((n) => n.id).toSet().length, 2);
  });

  test('已经过了今天的提醒时间：今天那条不排', () {
    final out = plan([born(1, '妈妈', DateTime(1966, 3, 4))],
        at: DateTime(2026, 3, 1, 10));
    expect(out.map((n) => n.at), [DateTime(2026, 3, 4, 9)]);
  });

  test('同一天几个提醒合成一条：标题写几条，正文一行一个', () {
    final out = plan([
      born(1, '妈妈', DateTime(1966, 3, 4)),
      born(2, '小王', DateTime(1990, 3, 1)),
    ], leads: {0, 3});
    final first = out.first; // 3 月 1 日：小王今天 + 妈妈 3 天后
    expect(first.title, '2 个提醒');
    expect(first.body.split('\n'),
        ['小王 · 今天 · 生日 · 36 岁', '妈妈 · 3 天后 · 生日 · 60 岁']);
  });

  test('纪念日也提醒', () {
    final p = Person(id: 1, name: '爸妈', anniversaries: [
      Anniversary(label: '结婚纪念日', date: DateTime(1990, 3, 2)),
    ]);
    final out = plan([p], leads: {0});
    expect(out.single.body, '结婚纪念日 · 36 周年');
  });

  test('不选提前天数 = 不发；60 天以外的先不排', () {
    expect(plan([born(1, '妈妈', DateTime(1966, 3, 4))], leads: {}), isEmpty);
    expect(plan([born(1, '妈妈', DateTime(1966, 7, 1))]), isEmpty);
  });

  testWidgets('打开 App 就按我的数据排好通知；不选提前天数后清空', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('zh')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final notifier = MemoryNotifier();
    final settings = SettingsController(notifier: notifier);
    await tester.pumpWidget(
        FolksApp(mine: FakeRepository(), settings: settings));
    await tester.pumpAndSettle();
    expect(notifier.scheduled, isNotEmpty);

    for (final d in settings.leadDays.toList()) {
      settings.toggleLeadDay(d);
    }
    await tester.pumpAndSettle();
    expect(notifier.scheduled, isEmpty);
  });
}
