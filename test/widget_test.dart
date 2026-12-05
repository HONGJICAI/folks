// 冒烟测试：App 能起来，且底部四个 Tab 都在。
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:folks/data/repository.dart';
import 'package:folks/l10n/l10n.dart';
import 'package:folks/main.dart';
import 'package:folks/models/person.dart';
import 'package:folks/widgets/family_tree_chart.dart';
import 'package:folks/widgets/reminders.dart';

/// 把测试固定到中文 locale，断言才稳定（否则默认英文）。
void _useChinese(WidgetTester tester) {
  tester.platformDispatcher.localesTestValue = const [Locale('zh')];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
}

void main() {
  testWidgets('App boots with four tabs, home first', (WidgetTester tester) async {
    _useChinese(tester);
    await tester.pumpWidget(const FolksApp());
    await tester.pumpAndSettle();

    expect(find.text('首页'), findsWidgets);
    expect(find.text('身边人'), findsWidgets);
    expect(find.text('回忆'), findsWidgets);
    expect(find.text('我'), findsWidgets);
    expect(find.text('近期提醒'), findsOneWidget); // 提醒已挪到首页
  });

  testWidgets('身边人 Tab 可在家族与圈子之间切换', (WidgetTester tester) async {
    _useChinese(tester);
    await tester.pumpWidget(const FolksApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('身边人'));
    await tester.pumpAndSettle();

    expect(find.text('张建国'), findsOneWidget); // 默认家族
    await tester.tap(find.text('圈子').first);
    await tester.pumpAndSettle();
    expect(find.text('陈晓明'), findsOneWidget); // 多标签也只出现一次
  });

  testWidgets('删除家族成员后，家族树里不再显示他', (WidgetTester tester) async {
    _useChinese(tester);
    await tester.pumpWidget(const FolksApp());
    await tester.pumpAndSettle();

    await tester.tap(find.text('身边人'));
    await tester.pumpAndSettle();

    // 用直系成员（爸·张建国）——渐进展开默认只显示直系，旁系(如狗蛋)默认折叠。
    expect(find.text('张建国'), findsOneWidget);

    // 点进详情
    await tester.tap(find.text('张建国'));
    await tester.pumpAndSettle();

    // 删除 → 确认
    await tester.tap(find.byIcon(Icons.delete_outline));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '删除'));
    await tester.pumpAndSettle();

    // 回到家族树，张建国应已消失
    expect(find.text('张建国'), findsNothing);
  });

  testWidgets('未登记为配偶的共同父母不会重复整支', (WidgetTester tester) async {
    _useChinese(tester);
    // 本人←阿爸；阿爸←阿公(父)+阿婆(母)，但阿公阿婆未设为配偶。
    // 用多字名，避免与头像首字（单字）撞，影响 find.text 计数；
    // 也避开称呼用词（格子下会显示"爸爸""爷爷"等推算出的称呼）。
    final people = [
      const Person(id: 1, name: '本人', isSelf: true, fatherId: 2),
      const Person(id: 2, name: '阿爸', fatherId: 3, motherId: 4),
      const Person(id: 3, name: '阿公'),
      const Person(id: 4, name: '阿婆'),
    ];
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('zh'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: FamilyTreeChart(people: people, onOpen: (_) {}, onSwap: (_) {}),
      ),
    ));
    await tester.pumpAndSettle();

    // 阿爸 / 本人 各只出现一次（修复前会各出现两次）。
    expect(find.text('阿爸'), findsOneWidget);
    expect(find.text('本人'), findsOneWidget);
    expect(find.text('阿公'), findsOneWidget);
    expect(find.text('阿婆'), findsOneWidget);
  });

  testWidgets('家族树：格子显示称呼，长按可换视角、可回到我', (WidgetTester tester) async {
    _useChinese(tester);
    final people = [
      const Person(
          id: 1, name: '本人', gender: Gender.male, isSelf: true, fatherId: 2),
      const Person(id: 2, name: '阿爸', gender: Gender.male, fatherId: 3),
      const Person(id: 3, name: '阿公', gender: Gender.male),
    ];
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('zh'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: Scaffold(
        body: FamilyTreeChart(people: people, onOpen: (_) {}, onSwap: (_) {}),
      ),
    ));
    await tester.pumpAndSettle();

    // 以"我"为视角
    expect(find.text('视角：本人'), findsOneWidget);
    expect(find.text('爸爸'), findsOneWidget);
    expect(find.text('爷爷'), findsOneWidget);

    // 长按阿爸 → 以 TA 的视角看
    await tester.longPress(find.text('阿爸'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('以 TA 的视角看'));
    await tester.pumpAndSettle();
    expect(find.text('视角：阿爸'), findsOneWidget);
    expect(find.text('儿子'), findsOneWidget); // 本人
    expect(find.text('爸爸'), findsOneWidget); // 阿公

    // 回到我
    await tester.tap(find.text('回到我'));
    await tester.pumpAndSettle();
    expect(find.text('视角：本人'), findsOneWidget);
    expect(find.text('爷爷'), findsOneWidget);
  });

  testWidgets('树里换的视角，切到列表后保持', (WidgetTester tester) async {
    _useChinese(tester);
    await tester.pumpWidget(const FolksApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('身边人'));
    await tester.pumpAndSettle();

    await tester.longPress(find.text('张建国'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('以 TA 的视角看'));
    await tester.pumpAndSettle();
    expect(find.text('视角：张建国'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.list)); // 切到列表
    await tester.pumpAndSettle();
    expect(find.text('视角：张建国'), findsOneWidget);
    expect(find.textContaining('晚辈'), findsOneWidget); // "我"成了张建国的晚辈
  });

  testWidgets('编辑资料：称呼栏提示自动推算结果', (WidgetTester tester) async {
    _useChinese(tester);
    await tester.pumpWidget(const FolksApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('身边人'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('张建国'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();

    // 表单页有多个可滚动区域，指定滚动表单本身（名字栏所在的那个）。
    await tester.scrollUntilVisible(find.textContaining('自动推算：'), 200,
        scrollable: find
            .ancestor(of: find.text('显示名 *'), matching: find.byType(Scrollable))
            .first);
    expect(find.textContaining('自动推算：爸爸'), findsOneWidget);
  });

  testWidgets('人物详情页显示与"我"的互相称呼', (WidgetTester tester) async {
    _useChinese(tester);
    await tester.pumpWidget(const FolksApp());
    await tester.pumpAndSettle();
    await tester.tap(find.text('身边人'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('张建国'));
    await tester.pumpAndSettle();

    expect(find.textContaining('你叫 TA：'), findsOneWidget);
    expect(find.textContaining('TA 叫你：'), findsOneWidget);
  });

  testWidgets('我 Tab 切换称呼习惯 → 家族树里外公变姥爷', (WidgetTester tester) async {
    _useChinese(tester);
    await tester.pumpWidget(const FolksApp());
    await tester.pumpAndSettle();
    // 给默认样例的妈妈补一位父亲，好让树里出现"外公"
    final ctx = tester.element(find.byType(Scaffold).first);
    final repo = Provider.of<FolksRepository>(ctx, listen: false);
    final mom = (await repo.getAllPersons()).firstWhere((p) => p.name == '李秀兰');
    final grandpa = await repo.addPerson(const Person(
        id: 0, name: '李老爷子', gender: Gender.male, group: PersonGroup.family));
    await repo.setParent(mom.id, grandpa.id, asFather: true);
    await tester.pumpAndSettle();

    await tester.tap(find.text('身边人'));
    await tester.pumpAndSettle();
    expect(find.text('外公'), findsOneWidget);

    await tester.tap(find.text('我').last);
    await tester.pumpAndSettle();
    await tester.tap(find.text('姥爷·姥姥'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('身边人'));
    await tester.pumpAndSettle();
    expect(find.text('姥爷'), findsOneWidget);
    expect(find.text('外公'), findsNothing);
  });

  testWidgets('首页提醒最多 5 条，其余折叠在"全部 N 条"', (WidgetTester tester) async {
    _useChinese(tester);
    // 视口拉高，展开后的列表才会全部构建（ListView 懒加载）。
    tester.view.physicalSize = const Size(800, 3000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(const FolksApp());
    await tester.pumpAndSettle();
    final ctx = tester.element(find.byType(Scaffold).first);
    final repo = Provider.of<FolksRepository>(ctx, listen: false);
    final soon = DateTime.now().add(const Duration(days: 2));
    for (var i = 0; i < 6; i++) {
      await repo.addPerson(Person(
          id: 0,
          name: '寿星$i',
          birthDate: DateTime(1990, soon.month, soon.day),
          group: PersonGroup.circle));
    }
    await tester.pumpAndSettle();

    final total = find.byType(ReminderTile).evaluate().length;
    expect(total, 5);
    final more = find.textContaining(RegExp(r'^全部 \d+ 条$'));
    expect(more, findsOneWidget);
    await tester.tap(more);
    await tester.pumpAndSettle();
    expect(find.byType(ReminderTile).evaluate().length, greaterThan(5));
    await tester.tap(find.text('收起'));
    await tester.pumpAndSettle();
    expect(find.byType(ReminderTile).evaluate().length, 5);
  });
}

