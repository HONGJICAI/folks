import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:folks/data/fake_repository.dart';
import 'package:folks/main.dart';
import 'package:folks/widgets/reminders.dart';

void _useChinese(WidgetTester tester) {
  tester.platformDispatcher.localesTestValue = const [Locale('zh')];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
}

/// 打开「我」Tab 里的某个设置入口（列表可能要滚一下）。
Future<void> _openSetting(WidgetTester tester, String label) async {
  // 底部导航「我」：没选中时是空心图标，已经在「我」就不用点了。
  final meTab = find.byIcon(Icons.person_outline);
  if (meTab.evaluate().isNotEmpty) {
    await tester.tap(meTab);
    await tester.pumpAndSettle();
  }
  await tester.scrollUntilVisible(find.text(label), 100,
      scrollable: find.byType(Scrollable).last);
  await tester.ensureVisible(find.text(label)); // 完整露出来，别点在边上
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

/// 在数字键盘上依次点。
Future<void> _typePin(WidgetTester tester, String pin) async {
  for (final d in pin.split('')) {
    await tester.tap(find.text(d).last);
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('应用锁：设 PIN 要输两次一致，锁屏输错计次，输对解锁回到原页面',
      (tester) async {
    _useChinese(tester);
    await tester.pumpWidget(FolksApp(mine: FakeRepository()));
    await tester.pumpAndSettle();
    await _openSetting(tester, '应用锁');

    await tester.tap(find.text('开启应用锁'));
    await tester.pumpAndSettle();
    expect(find.text('设置 4 位 PIN'), findsOneWidget);
    await _typePin(tester, '1234');
    expect(find.text('再输入一次'), findsOneWidget);
    await _typePin(tester, '1111'); // 两次不一样 → 重来
    expect(find.text('两次输入不一样，请重新设置'), findsOneWidget);
    await _typePin(tester, '1234');
    await _typePin(tester, '1234');
    expect(find.text('应用锁已开启'), findsOneWidget);
    expect(find.text('修改 PIN'), findsOneWidget);

    await tester.tap(find.text('现在锁定'));
    await tester.pumpAndSettle();
    expect(find.text('输入 PIN 解锁'), findsOneWidget);
    await _typePin(tester, '0000');
    expect(find.text('PIN 不对，还可以试 4 次'), findsOneWidget);
    await _typePin(tester, '1234');
    expect(find.text('输入 PIN 解锁'), findsNothing);
    expect(find.text('现在锁定'), findsOneWidget); // 回到锁之前的设置页
  });

  testWidgets('应用锁：连错 5 次冷却 30 秒；开了指纹，锁屏直接弹模拟验证',
      (tester) async {
    _useChinese(tester);
    await tester.pumpWidget(FolksApp(mine: FakeRepository()));
    await tester.pumpAndSettle();
    await _openSetting(tester, '应用锁');
    await tester.tap(find.text('开启应用锁'));
    await tester.pumpAndSettle();
    await _typePin(tester, '2468');
    await _typePin(tester, '2468');

    await tester.tap(find.text('现在锁定'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 5; i++) {
      await _typePin(tester, '0000');
    }
    expect(find.textContaining('秒后再试'), findsOneWidget);
    await tester.pump(const Duration(seconds: 31));
    await tester.pumpAndSettle();
    expect(find.textContaining('秒后再试'), findsNothing);
    await _typePin(tester, '2468');

    await tester.tap(find.text('指纹 / 面容解锁'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('现在锁定'));
    await tester.pumpAndSettle();
    expect(find.text('模拟指纹验证'), findsOneWidget);
    await tester.tap(find.text('验证成功'));
    await tester.pumpAndSettle();
    expect(find.text('输入 PIN 解锁'), findsNothing);
  });

  testWidgets('备份：很久没备份会提醒；立即备份后提醒消失；恢复前要确认', (tester) async {
    _useChinese(tester);
    await tester.pumpWidget(FolksApp(mine: FakeRepository()));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.textContaining('上次备份：'), 100,
        scrollable: find.byType(Scrollable).last);
    expect(find.textContaining('上次备份：1个月前'), findsOneWidget); // 演示数据：40 天前
    await _openSetting(tester, '备份与导出');

    expect(find.textContaining('已经很久没备份了'), findsOneWidget);
    await tester.tap(find.text('立即备份'));
    await tester.pumpAndSettle();
    expect(find.text('备份已生成'), findsOneWidget);
    expect(find.textContaining('rel_backup_'), findsOneWidget);
    await tester.tap(find.text('分享…'));
    await tester.pumpAndSettle();
    expect(find.textContaining('演示'), findsOneWidget);
    expect(find.textContaining('已经很久没备份了'), findsNothing);
    expect(find.textContaining('上次备份：今天'), findsOneWidget);

    await tester.tap(find.text('从备份恢复'));
    await tester.pumpAndSettle();
    expect(find.text('用这份备份替换当前数据？'), findsOneWidget);
    await tester.tap(find.text('替换'));
    await tester.pumpAndSettle();
    expect(find.textContaining('才会真正恢复'), findsOneWidget);
  });

  testWidgets('关于：版本号、隐私说明、开源许可', (tester) async {
    _useChinese(tester);
    await tester.pumpWidget(FolksApp(mine: FakeRepository()));
    await tester.pumpAndSettle();
    await _openSetting(tester, '关于');
    expect(find.text('版本 1.0.0'), findsOneWidget);
    expect(find.text('所有数据只存在这台设备上，不会上传。'), findsOneWidget);
    await tester.tap(find.text('开源许可'));
    await tester.pumpAndSettle();
    expect(find.byType(LicensePage), findsOneWidget);
  });

  testWidgets('提醒设置：没开通知会提示；改首页范围后首页立即变；关掉新人默认农历',
      (tester) async {
    _useChinese(tester);
    await tester.pumpWidget(FolksApp(mine: FakeRepository()));
    await tester.pumpAndSettle();
    final before = find.byType(ReminderCard).evaluate().length;
    expect(before, greaterThan(0));

    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();
    // 默认要发通知（当天、提前 3 天），但系统通知还没开 → 入口标红提示
    expect(find.text('系统通知还没打开，到日子不会收到提醒'), findsOneWidget);
    await _openSetting(tester, '提醒设置');
    await tester.tap(find.text('打开通知'));
    await tester.pumpAndSettle();
    expect(find.text('已允许通知'), findsOneWidget);

    // 都不选 = 不发通知，权限提示也不需要了
    Future<void> tapText(String text) async {
      await tester.scrollUntilVisible(find.text(text), 100,
          scrollable: find.byType(Scrollable).last);
      await tester.pumpAndSettle();
      // 标签块选中后会多出勾、字往右挪：点整个块，不点字。
      final chip =
          find.ancestor(of: find.text(text), matching: find.byType(RawChip));
      await tester.tap(chip.evaluate().isEmpty ? find.text(text) : chip);
      await tester.pumpAndSettle();
    }

    await tapText('当天');
    await tapText('提前 3 天');
    expect(find.text('已允许通知'), findsNothing);
    await tapText('提前 1 天');
    await tapText('7 天');
    await tapText('新加的人默认提醒农历生日');
    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    // 时间按系统格式显示（中文是"上午 9:00"）
    expect(find.textContaining('首页显示 7 天内 · 提前 1 天 '), findsOneWidget);

    // 首页只剩 7 天内的（演示数据里林婷 6 天后、王晓雯 10 天后）
    await tester.tap(find.byIcon(Icons.home_outlined));
    await tester.pumpAndSettle();
    final cards = tester
        .widgetList<ReminderCard>(find.byType(ReminderCard))
        .toList();
    expect(cards.length, lessThan(before));
    expect(cards.every((c) => c.item.days <= 7), isTrue);
    expect(cards.any((c) => c.item.person.name == '林婷'), isTrue);
    expect(cards.any((c) => c.item.person.name == '王晓雯'), isFalse);
  });
}
