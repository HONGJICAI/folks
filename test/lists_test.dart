import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folks/data/fake_repository.dart';
import 'package:folks/main.dart';
import 'package:folks/models/person.dart';
import 'package:folks/screens/person_form.dart';

/// 「家人」「圈子」两个开关的规则、取消「家人」的警告。
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  Future<Person> named(FakeRepository repo, String name) async =>
      (await repo.getAllPersons()).firstWhere((p) => p.name == name);

  group('规则', () {
    test('圈子朋友成了配偶：自动也是家人，圈子和标签都还在', () async {
      final repo = FakeRepository();
      final me = (await repo.getAllPersons()).firstWhere((p) => p.isSelf);
      final ting = await named(repo, '林婷');
      expect((ting.inFamily, ting.inCircle), (false, true));

      await repo.setSpouse(me.id, ting.id);
      final after = await named(repo, '林婷');
      expect((after.inFamily, after.inCircle), (true, true));
      expect(after.tags, ['前公司同事']);
      expect((await repo.getPersonsByGroup(PersonGroup.family)).map((p) => p.name),
          contains('林婷'));
      expect((await repo.getPersonsByGroup(PersonGroup.circle)).map((p) => p.name),
          contains('林婷'));
    });

    test('她那边已经连着的家人（姻亲）一起进家族；只在圈子里互相连着的不动', () async {
      final repo = FakeRepository();
      final me = (await repo.getAllPersons()).firstWhere((p) => p.isSelf);
      final mom = await repo.addPerson(const Person(
          id: 0, name: '林妈妈', gender: Gender.female, inFamily: false, inCircle: true));
      final ting = await named(repo, '林婷');
      await repo.setParent(ting.id, mom.id, asFather: false);
      expect((await named(repo, '林妈妈')).inFamily, isFalse); // 朋友和朋友的妈妈

      await repo.setSpouse(me.id, ting.id);
      expect((await named(repo, '林妈妈')).inFamily, isTrue);
      // 陈晓明一家和家人没关系，还在圈子
      expect((await named(repo, '豆豆')).inFamily, isFalse);
    });

    test('两个都没勾的当作圈子', () async {
      final repo = FakeRepository();
      final p = await repo.addPerson(
          const Person(id: 0, name: '路人', inFamily: false, inCircle: false));
      expect((await repo.getPerson(p.id))!.inCircle, isTrue);
    });
  });

  testWidgets('取消「家人」：还连着家人就警告，确认后解除关系、移出家族', (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('zh')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    final repo = FakeRepository();
    await tester.pumpWidget(FolksApp(mine: repo));
    await tester.pumpAndSettle();

    final zhao = await named(repo, '赵强'); // 表姐夫：配偶王丽、儿子狗蛋都是家人
    tester.state<NavigatorState>(find.byType(Navigator).first).push(
        MaterialPageRoute(builder: (_) => PersonFormPage(existing: zhao)));
    await tester.pumpAndSettle();

    Finder chip(String label) =>
        find.widgetWithText(FilterChip, label);
    await tester.scrollUntilVisible(chip('圈子'), 200,
        scrollable: find.byType(Scrollable).first);
    await tester.pumpAndSettle();

    // 只剩一个时不能取消
    await tester.tap(chip('家人'));
    await tester.pumpAndSettle();
    expect(find.text('「家人」「圈子」至少选一个'), findsOneWidget);

    await tester.tap(chip('圈子'));
    await tester.pumpAndSettle();
    await tester.tap(chip('家人'));
    await tester.pumpAndSettle();
    expect(find.text('不再作为家人？'), findsOneWidget);
    expect(find.textContaining('王丽、狗蛋'), findsOneWidget);
    await tester.tap(find.text('解除并取消'));
    await tester.pumpAndSettle();

    await tester.tap(find.text('保存'));
    await tester.pumpAndSettle();

    final after = await named(repo, '赵强');
    expect((after.inFamily, after.inCircle), (false, true));
    expect(after.spouseId, isNull);
    expect((await named(repo, '王丽')).spouseId, isNull);
    expect((await named(repo, '狗蛋')).fatherId, isNull);
  });
}
