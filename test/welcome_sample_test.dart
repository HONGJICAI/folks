import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:folks/data/fake_repository.dart';
import 'package:folks/main.dart';
import 'package:folks/widgets/reminders.dart';

void _useChinese(WidgetTester tester) {
  tester.platformDispatcher.localesTestValue = const [Locale('zh')];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
}

Future<void> _tapText(WidgetTester tester, String text) async {
  await tester.scrollUntilVisible(find.text(text), 100,
      scrollable: find.byType(Scrollable).last);
  await tester.ensureVisible(find.text(text));
  await tester.pumpAndSettle();
  await tester.tap(find.text(text));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('第一次打开：先建"我"（只有性别必选，名字不填就叫"我"），建好进首页，起步卡片指向家人',
      (tester) async {
    _useChinese(tester);
    await tester.pumpWidget(const FolksApp()); // 我的数据是空的
    await tester.pumpAndSettle();
    expect(find.text('先从你自己开始'), findsOneWidget);

    final start = find.widgetWithText(FilledButton, '开始');
    expect(tester.widget<FilledButton>(start).onPressed, isNull); // 还没选性别
    await tester.tap(find.text('男')); // 名字不填，就叫"我"
    await tester.pump();
    await tester.tap(start);
    await tester.pumpAndSettle();

    expect(find.textContaining('，我'), findsNothing); // 叫"我"时问候不带名字
    expect(find.text('从家人开始'), findsOneWidget);
    await tester.tap(find.text('添加家人'));
    await tester.pumpAndSettle();
    // 进了自己的资料页，家人小块里有空位可加
    expect(find.text('我'), findsWidgets);
    expect(find.text('+ 父亲'), findsOneWidget);
    expect(find.text('+ 母亲'), findsOneWidget);
  });

  testWidgets('欢迎页直接看示例：横幅提示，回到我的数据又是欢迎页', (tester) async {
    _useChinese(tester);
    await tester.pumpWidget(const FolksApp());
    await tester.pumpAndSettle();
    await _tapText(tester, '看看示例');
    await tester.tap(find.text('小家庭'));
    await tester.pumpAndSettle();
    expect(find.text('正在看示例「小家庭」· 改动不会保留'), findsOneWidget);
    expect(find.byType(ReminderCard), findsWidgets); // 示例里有生日提醒

    await tester.tap(find.text('回到我的数据'));
    await tester.pumpAndSettle();
    expect(find.text('先从你自己开始'), findsOneWidget);
    expect(find.textContaining('正在看示例'), findsNothing);
  });

  testWidgets('示例里的改动离开就丢，不碰我的数据；看示例时不给清空',
      (tester) async {
    _useChinese(tester);
    await tester.pumpWidget(FolksApp(mine: FakeRepository()));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();
    await _tapText(tester, '看看示例');
    await tester.tap(find.text('大家族'));
    await tester.pumpAndSettle();
    expect(find.text('正在看示例「大家族」· 改动不会保留'), findsOneWidget);
    expect(find.text('首页'), findsOneWidget); // 切过去从首页开始

    // 在示例里删掉一个人
    await tester.tap(find.text('身边人'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('圈子').first);
    await tester.pumpAndSettle();
    expect(find.text('周子豪'), findsOneWidget);
    await tester.ensureVisible(find.text('周子豪'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('周子豪'));
    await tester.pumpAndSettle();
    await tester.tap(find.byTooltip('删除'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '删除'));
    await tester.pumpAndSettle();
    expect(find.text('周子豪'), findsNothing);

    // 看示例时「我」页没有清空数据
    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();
    expect(find.text('清空数据'), findsNothing);

    // 回到我的数据：是小家庭那份（有陈晓明），清空又回来了
    await tester.tap(find.text('回到我的数据'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('清空数据'), 100,
        scrollable: find.byType(Scrollable).last);
    expect(find.text('清空数据'), findsOneWidget);
    await tester.tap(find.text('身边人'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('圈子').first);
    await tester.pumpAndSettle();
    expect(find.text('陈晓明'), findsOneWidget);

    // 再进大家族：周子豪又在了
    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();
    await _tapText(tester, '看看示例');
    await tester.tap(find.text('大家族'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('身边人'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('圈子').first);
    await tester.pumpAndSettle();
    expect(find.text('周子豪'), findsOneWidget);
  });
}
