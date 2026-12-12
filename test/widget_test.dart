// 冒烟测试：App 能起来，且底部四个 Tab 都在。
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';

import 'package:folks/data/repository.dart';
import 'package:folks/l10n/l10n.dart';
import 'package:folks/data/fake_repository.dart';
import 'package:folks/main.dart';
import 'package:folks/models/person.dart';
import 'package:folks/widgets/family_tree_chart.dart';
import 'package:folks/widgets/reminders.dart';

/// 把测试固定到中文 locale，断言才稳定（否则默认英文）。
void _useChinese(WidgetTester tester) {
  tester.platformDispatcher.localesTestValue = const [Locale('zh')];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
}

/// 从「我」→「看看示例」打开某个示例。
Future<void> _openSample(WidgetTester tester, String name) async {
  await tester.tap(find.byIcon(Icons.person_outline));
  await tester.pumpAndSettle();
  await tester.scrollUntilVisible(find.text('看看示例'), 100,
      scrollable: find.byType(Scrollable).last);
  await tester.ensureVisible(find.text('看看示例'));
  await tester.pumpAndSettle();
  await tester.tap(find.text('看看示例'));
  await tester.pumpAndSettle();
  await tester.tap(find.text(name));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('App boots with four tabs, home first', (WidgetTester tester) async {
    _useChinese(tester);
    await tester.pumpWidget(FolksApp(mine: FakeRepository()));
    await tester.pumpAndSettle();

    expect(find.text('首页'), findsWidgets);
    expect(find.text('身边人'), findsWidgets);
    expect(find.text('回忆'), findsWidgets);
    expect(find.text('我'), findsWidgets);
    expect(find.text('近期提醒'), findsOneWidget); // 提醒已挪到首页
  });

  testWidgets('身边人 Tab 可在家族与圈子之间切换', (WidgetTester tester) async {
    _useChinese(tester);
    await tester.pumpWidget(FolksApp(mine: FakeRepository()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('身边人'));
    await tester.pumpAndSettle();

    expect(find.text('张建国'), findsOneWidget); // 默认家族
    await tester.tap(find.text('圈子').first);
    await tester.pumpAndSettle();
    expect(find.text('陈晓明'), findsOneWidget); // 多标签也只出现一次
  });

  testWidgets('朋友的家人：圈子列表注明是谁的家人，详情页用家人小块',
      (WidgetTester tester) async {
    _useChinese(tester);
    await tester.pumpWidget(FolksApp(mine: FakeRepository()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('身边人'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('圈子').first);
    await tester.pumpAndSettle();

    expect(find.textContaining('陈晓明的配偶'), findsOneWidget); // 王晓雯
    expect(find.textContaining('陈晓明的儿子'), findsOneWidget); // 豆豆
    expect(find.text('未分组'), findsNothing); // 随行家人不算"未分组"

    // 按拼音分组排序：陈(C) 在 林(L) 前面（按编码排时林在前）
    expect(find.text('C'), findsNWidgets(2)); // 分组标题 + 右侧字母条
    expect(find.text('L'), findsNWidgets(2));
    expect(tester.getTopLeft(find.text('陈晓明')).dy,
        lessThan(tester.getTopLeft(find.text('林婷')).dy));

    // 按标签筛：家人跟着陈晓明一起出现
    await tester.tap(find.text('#大学室友'));
    await tester.pumpAndSettle();
    expect(find.text('王晓雯'), findsOneWidget);
    expect(find.text('豆豆'), findsOneWidget);
    await tester.tap(find.text('#前公司同事'));
    await tester.pumpAndSettle();
    expect(find.text('王晓雯'), findsNothing);
    await tester.tap(find.text('全部'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('陈晓明'));
    await tester.pumpAndSettle();
    expect(find.text('王晓雯'), findsOneWidget);
    expect(find.text('豆豆'), findsOneWidget);
    expect(find.text('+ 子女'), findsOneWidget);
    expect(find.text('+ 父亲'), findsOneWidget); // 朋友父母过寿、白事也常走动

    // 豆豆的详情页头部注明是谁家的
    await tester.tap(find.text('豆豆'));
    await tester.pumpAndSettle();
    expect(find.textContaining('陈晓明的儿子'), findsOneWidget);
  });

  testWidgets('全局搜索支持拼音首字母', (WidgetTester tester) async {
    _useChinese(tester);
    await tester.pumpWidget(FolksApp(mine: FakeRepository()));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.search).first);
    await tester.pumpAndSettle();
    await tester.enterText(find.byType(TextField), 'cxm');
    await tester.pumpAndSettle();
    expect(find.text('陈晓明'), findsOneWidget);
    expect(find.text('林婷'), findsNothing);
  });

  testWidgets('快速添加多人：每人选性别才能添加，统一打标签，加完筛到这批人',
      (WidgetTester tester) async {
    _useChinese(tester);
    await tester.pumpWidget(FolksApp(mine: FakeRepository()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('身边人'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('圈子').first);
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.person_add));
    await tester.pumpAndSettle();
    await tester.tap(find.text('快速添加多人'));
    await tester.pumpAndSettle();

    await tester.enterText(
        find.widgetWithText(TextField, '名字'), '周子豪 林思雨，赵一鸣、陈晓明');
    await tester.pumpAndSettle();
    expect(find.text('还有 4 人没选性别'), findsOneWidget);
    expect(find.text('圈子里已经有叫这个名字的人'), findsOneWidget); // 陈晓明
    final submit = find.widgetWithText(FilledButton, '添加 4 人');
    expect(tester.widget<FilledButton>(submit).onPressed, isNull);

    // 删掉两行，剩下的先全设为男，再把林思雨改成女
    Finder rowOf(String name) =>
        find.ancestor(of: find.text(name), matching: find.byType(Row)).first;
    for (final n in ['赵一鸣', '陈晓明']) {
      await tester.tap(
          find.descendant(of: rowOf(n), matching: find.byIcon(Icons.close)));
      await tester.pumpAndSettle();
    }
    await tester.tap(find.text('全设为男'));
    await tester.pumpAndSettle();
    await tester.tap(find.descendant(of: rowOf('林思雨'), matching: find.text('女')));
    await tester.pumpAndSettle();
    expect(find.textContaining('没选性别'), findsNothing);

    await tester.enterText(
        find.widgetWithText(TextField, '标签（这批人都会打上）'), '大学室友');
    await tester.tap(find.widgetWithText(FilledButton, '添加 2 人'));
    await tester.pumpAndSettle();

    // 回到圈子，已筛到 #大学室友：陈晓明 + 新加的两位，林婷不在
    expect(find.text('已添加 2 人'), findsOneWidget);
    expect(find.text('周子豪'), findsOneWidget);
    expect(find.text('林思雨'), findsOneWidget);
    expect(find.text('陈晓明'), findsOneWidget);
    expect(find.text('林婷'), findsNothing);
  });

  testWidgets('复杂样例：随行家人的几种情况', (WidgetTester tester) async {
    _useChinese(tester);
    await tester.pumpWidget(FolksApp(mine: FakeRepository()));
    await tester.pumpAndSettle();
    await _openSample(tester, '大家族');
    await tester.tap(find.text('身边人'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('圈子').first);
    await tester.pumpAndSettle();

    // 标签那一排横向滚动：先滚到再点。
    final chips = find.byWidgetPredicate(
        (w) => w is Scrollable && w.axisDirection == AxisDirection.right);
    Future<void> tapChip(String label) async {
      await tester.drag(chips, const Offset(2000, 0)); // 先回到最左
      await tester.pumpAndSettle();
      await tester.scrollUntilVisible(find.text(label), 100,
          scrollable: chips);
      // 点整个标签块（不是里面的字），并先让它完整露出来，别点到屏幕外。
      final chip =
          find.ancestor(of: find.text(label), matching: find.byType(RawChip));
      await tester.ensureVisible(chip);
      await tester.pumpAndSettle();
      await tester.tap(chip);
      await tester.pumpAndSettle();
    }

    // ③ 都没标签的夫妻不互相"随行"，在未分组里各占一行
    await tapChip('未分组');
    expect(find.text('老李'), findsOneWidget);
    expect(find.text('李婶'), findsOneWidget);
    expect(find.text('赵小满'), findsNothing);

    // ① 夫妻都有标签：筛到只剩妈妈时，孩子跟着妈妈
    await tapChip('#现同事');
    expect(find.textContaining('孙佳的女儿'), findsOneWidget);

    // ② 朋友的妈妈挂在朋友名下
    await tapChip('#骑行搭子');
    expect(find.textContaining('周子豪的母亲'), findsOneWidget);

    // 标签多了：栏里只放人多的 8 个，其余进"更多"；可拼音搜，选中后临时排到最前
    expect(find.text('#邻居'), findsNothing);
    await tapChip('更多');
    await tester.enterText(
        find.descendant(
            of: find.byType(BottomSheet), matching: find.byType(TextField)),
        'lj');
    await tester.pumpAndSettle();
    expect(find.text('#前公司同事'), findsNothing); // 搜索把别的过滤掉了
    await tester.tap(find.text('#邻居'));
    await tester.pumpAndSettle();
    expect(find.text('吴建'), findsOneWidget);
    expect(find.text('周子豪'), findsNothing);
    // 再点一下已选中的标签 = 取消筛选
    await tapChip('#邻居');
    expect(find.text('#邻居'), findsNothing);
  });

  testWidgets('删除家族成员后，家族树里不再显示他', (WidgetTester tester) async {
    _useChinese(tester);
    await tester.pumpWidget(FolksApp(mine: FakeRepository()));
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
    await tester.pumpWidget(FolksApp(mine: FakeRepository()));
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
    await tester.pumpWidget(FolksApp(mine: FakeRepository()));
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

  testWidgets('编辑资料：家人小块可解除、可从已有家人里重新挑',
      (WidgetTester tester) async {
    _useChinese(tester);
    await tester.pumpWidget(FolksApp(mine: FakeRepository()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('身边人'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('张建国'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('李秀兰'), 200,
        scrollable: find
            .ancestor(of: find.text('显示名 *'), matching: find.byType(Scrollable))
            .first);
    await tester.ensureVisible(find.text('李秀兰'));
    await tester.pumpAndSettle();
    expect(find.text('家人'), findsNWidgets(2)); // 关系小块的标题 + 「家人」标签
    expect(find.text('+ 配偶'), findsNothing);
    expect(find.text('儿子'), findsOneWidget); // 已有的孩子「我」
    expect(find.text('+ 子女'), findsOneWidget);

    // 点一下：菜单里没有"查看 TA"（不跳走），解除后立刻变回空位
    await tester.tap(find.text('李秀兰'));
    await tester.pumpAndSettle();
    expect(find.text('查看 TA'), findsNothing);
    expect(find.text('张建国的配偶'), findsOneWidget);
    await tester.tap(find.text('解除关联'));
    await tester.pumpAndSettle();
    expect(find.text('+ 配偶'), findsOneWidget);

    // 点空位：从已有家人里挑回来
    await tester.tap(find.text('+ 配偶'));
    await tester.pumpAndSettle();
    expect(find.text('新建'), findsNothing);
    await tester.tap(find.text('李秀兰').last);
    await tester.pumpAndSettle();
    expect(find.text('+ 配偶'), findsNothing);
    expect(find.text('李秀兰'), findsOneWidget);
  });

  testWidgets('新建成员时顺手挑子女：保存后孩子挂到这个人名下',
      (WidgetTester tester) async {
    _useChinese(tester);
    await tester.pumpWidget(FolksApp(mine: FakeRepository()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('身边人'));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.person_add));
    await tester.pumpAndSettle();

    await tester.enterText(
        find.widgetWithText(TextFormField, '显示名 *'), '李老爷');
    await tester.tap(find.text('男'));
    await tester.pumpAndSettle();

    final form = find
        .ancestor(of: find.text('显示名 *'), matching: find.byType(Scrollable))
        .first;
    await tester.scrollUntilVisible(find.text('+ 子女'), 200, scrollable: form);
    await tester.drag(find.text('+ 子女'), const Offset(0, -200)); // 别贴在屏幕底边上
    await tester.pumpAndSettle();
    await tester.tap(find.text('+ 子女'));
    await tester.pumpAndSettle();
    await tester.enterText(
        find.descendant(
            of: find.byType(BottomSheet), matching: find.byType(TextField)),
        '秀兰');
    await tester.pumpAndSettle();
    await tester.tap(find.text('李秀兰'));
    await tester.pumpAndSettle();
    expect(find.text('女儿'), findsOneWidget);

    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();

    // 李秀兰的家人里出现了这位父亲
    await tester.tap(find.text('李秀兰'));
    await tester.pumpAndSettle();
    expect(find.text('李老爷'), findsOneWidget);
    expect(find.text('+ 父亲'), findsNothing);
  });

  testWidgets('人物详情页显示与"我"的互相称呼', (WidgetTester tester) async {
    _useChinese(tester);
    await tester.pumpWidget(FolksApp(mine: FakeRepository()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('身边人'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('张建国'));
    await tester.pumpAndSettle();

    expect(find.text('你叫 TA'), findsOneWidget);
    expect(find.text('TA 叫你'), findsOneWidget);
    expect(find.text('爸爸'), findsOneWidget); // 张建国是"我"的爸爸
  });

  testWidgets('家人小块：长按 → 解除关联要再确认，确认后变回空位',
      (WidgetTester tester) async {
    _useChinese(tester);
    await tester.pumpWidget(FolksApp(mine: FakeRepository()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('身边人'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('张建国'));
    await tester.pumpAndSettle();

    expect(find.text('家人'), findsOneWidget);
    expect(find.text('配偶'), findsOneWidget); // 李秀兰 · 配偶
    expect(find.text('+ 配偶'), findsNothing); // 已有配偶，不显示空位
    expect(find.text('+ 子女'), findsOneWidget);

    await tester.longPress(find.text('配偶'));
    await tester.pumpAndSettle();
    expect(find.text('张建国的配偶'), findsOneWidget);
    expect(find.text('换成别人'), findsOneWidget);
    await tester.tap(find.text('解除关联'));
    await tester.pumpAndSettle();

    // 先取消：关系还在
    expect(find.byType(AlertDialog), findsOneWidget);
    await tester.tap(find.text('取消'));
    await tester.pumpAndSettle();
    expect(find.text('配偶'), findsOneWidget);

    // 再来一次并确认：变回"+ 配偶"
    await tester.longPress(find.text('配偶'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('解除关联'));
    await tester.pumpAndSettle();
    await tester.tap(find.widgetWithText(FilledButton, '解除关联'));
    await tester.pumpAndSettle();
    expect(find.text('+ 配偶'), findsOneWidget);
  });

  testWidgets('我 Tab 切换称呼习惯 → 家族树里外公变姥爷', (WidgetTester tester) async {
    _useChinese(tester);
    await tester.pumpWidget(FolksApp(mine: FakeRepository()));
    await tester.pumpAndSettle();
    // 给默认样例的妈妈补一位父亲，好让树里出现"外公"
    final ctx = tester.element(find.byType(Scaffold).first);
    final repo = Provider.of<FolksRepository>(ctx, listen: false);
    final mom = (await repo.getAllPersons()).firstWhere((p) => p.name == '李秀兰');
    final grandpa = await repo.addPerson(const Person(
        id: 0, name: '李老爷子', gender: Gender.male));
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

  testWidgets('首页提醒是一排横向小卡，最近的在最前', (WidgetTester tester) async {
    _useChinese(tester);
    await tester.pumpWidget(FolksApp(mine: FakeRepository()));
    await tester.pumpAndSettle();
    final ctx = tester.element(find.byType(Scaffold).first);
    final repo = Provider.of<FolksRepository>(ctx, listen: false);
    final soon = DateTime.now().add(const Duration(days: 2));
    for (var i = 0; i < 6; i++) {
      await repo.addPerson(Person(
          id: 0,
          name: '寿星$i',
          birthDate: DateTime(1990, soon.month, soon.day),
          inFamily: false,
          inCircle: true));
    }
    await tester.pumpAndSettle();

    // 一排横向卡片，不把页面撑长；最前面一张是最近的提醒
    final strip = find.ancestor(
        of: find.byType(ReminderCard).first, matching: find.byType(ListView));
    expect(
        tester.widget<ListView>(strip.first).scrollDirection, Axis.horizontal);
    final first = tester.widget<ReminderCard>(find.byType(ReminderCard).first);
    expect(first.highlight, isTrue);
    expect(first.item.days, 2);
  });

  testWidgets('农历生日：首页出农历提醒卡，详情两个生日都显示，表单两个开关',
      (WidgetTester tester) async {
    _useChinese(tester);
    await tester.pumpWidget(FolksApp(mine: FakeRepository()));
    await tester.pumpAndSettle();
    // 演示数据：奶奶刘桂兰的农历生日在 8 天后
    final card = find.ancestor(
        of: find.text('刘桂兰'), matching: find.byType(ReminderCard));
    expect(tester.widget<ReminderCard>(card).item.lunar, isTrue);
    expect(tester.widget<ReminderCard>(card).item.days, 8);
    expect(find.textContaining('农历生日 ·'), findsWidgets);
    await tester.ensureVisible(card);
    await tester.tap(card);
    await tester.pumpAndSettle();

    final scroll = find.byType(Scrollable).first;
    await tester.scrollUntilVisible(find.text('农历生日'), 100,
        scrollable: scroll);
    expect(find.text('还有8天'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.edit_outlined));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.text('提醒农历生日'), 200,
        scrollable: find
            .ancestor(of: find.text('显示名 *'), matching: find.byType(Scrollable))
            .first);
    expect(find.text('提醒公历生日'), findsOneWidget);
    expect(find.textContaining('农历'), findsWidgets);
  });

  testWidgets('家族树：系统 2 倍字号时格子不挤爆，整棵树按倍数放大',
      (WidgetTester tester) async {
    _useChinese(tester);
    final people = [
      const Person(
          id: 1, name: '本人', gender: Gender.male, isSelf: true, fatherId: 2),
      Person(
          id: 2,
          name: '张建国',
          gender: Gender.male,
          fatherId: 3,
          birthDate: DateTime(1968)),
      const Person(id: 3, name: '阿公', gender: Gender.male),
    ];
    await tester.pumpWidget(MaterialApp(
      locale: const Locale('zh'),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context)
            .copyWith(textScaler: const TextScaler.linear(2)),
        child: child!,
      ),
      home: Scaffold(
        body: FamilyTreeChart(people: people, onOpen: (_) {}, onSwap: (_) {}),
      ),
    ));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull); // 没有 RenderFlex overflow
    final viewer =
        tester.widget<InteractiveViewer>(find.byType(InteractiveViewer));
    final scale = viewer.transformationController!.value.getMaxScaleOnAxis();
    expect(scale, greaterThanOrEqualTo(1.2)); // 至少 0.6 × 2
  });

  testWidgets('圈子右侧字母条：点字母跳到那一组，按住滑动浮出大字母',
      (WidgetTester tester) async {
    _useChinese(tester);
    await tester.pumpWidget(FolksApp(mine: FakeRepository.large()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('身边人'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('圈子').first);
    await tester.pumpAndSettle();

    // 字母条上的字母在最右边（分组标题在左边）。
    Finder barLetter(String l) {
      final all = find.text(l).evaluate().toList();
      all.sort((a, b) => tester
          .getTopLeft(find.byElementPredicate((e) => e == a))
          .dx
          .compareTo(tester.getTopLeft(find.byElementPredicate((e) => e == b)).dx));
      return find.byElementPredicate((e) => e == all.last);
    }

    final screenH = tester.view.physicalSize.height / tester.view.devicePixelRatio;
    expect(tester.getTopLeft(find.text('7号')).dy, greaterThan(screenH)); // 起初在屏幕外
    await tester.tap(barLetter('#')); // 数字开头归 # 排最后
    await tester.pumpAndSettle();
    final y = tester.getTopLeft(find.text('7号')).dy;
    expect(y, inInclusiveRange(0, screenH));

    // 按住上下滑：中间浮出当前字母，松手消失
    final g = await tester.startGesture(tester.getCenter(barLetter('Z')));
    await tester.pump(const Duration(milliseconds: 200));
    await g.moveBy(const Offset(0, -5));
    await g.moveBy(const Offset(0, -20));
    await tester.pump();
    final bubble = find.byWidgetPredicate(
        (w) => w is Text && w.style?.fontSize == 30); // 浮层大字母
    expect(bubble, findsOneWidget);
    await g.up();
    await tester.pumpAndSettle();
    expect(bubble, findsNothing);
  });
}
