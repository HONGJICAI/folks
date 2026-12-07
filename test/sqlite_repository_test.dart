import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folks/data/fake_repository.dart';
import 'package:folks/data/sqlite_repository.dart';
import 'package:folks/models/event.dart';
import 'package:folks/models/person.dart';

/// 比较用：日期只到"日"（库里只存到日）。
Map<String, Object?> _p(Person p) => {
      ...p.toMap(),
      'birth_date': p.birthDate == null
          ? null
          : DateTime(p.birthDate!.year, p.birthDate!.month, p.birthDate!.day)
              .toIso8601String(),
    };

Map<String, Object?> _e(Event e) => {
      ...e.toMap(),
      'occur_date': DateTime(e.occurDate.year, e.occurDate.month, e.occurDate.day)
          .toIso8601String(),
    };

void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;

  late Directory dir;
  late File file;

  setUp(() {
    dir = Directory.systemTemp.createTempSync('folks_db_test');
    file = File('${dir.path}/folks.sqlite');
  });
  tearDown(() => dir.deleteSync(recursive: true));

  Future<SqliteRepository> open() => SqliteRepository.open(NativeDatabase(file));

  /// 把示例数据整份写进库，关掉重开。
  Future<(SqliteRepository, FakeRepository)> seeded(FakeRepository sample) async {
    final repo = await open();
    await repo.replaceAll(await sample.getAllPersons(), await sample.getAllEvents());
    await repo.close();
    return (await open(), sample);
  }

  test('空库：没有人、没有回忆', () async {
    final repo = await open();
    expect(await repo.getAllPersons(), isEmpty);
    expect(await repo.getAllEvents(), isEmpty);
    await repo.close();
  });

  for (final (name, make) in [
    ('小家庭', FakeRepository.new),
    ('大家族', FakeRepository.large),
  ]) {
    test('$name示例写进库、重开后原样读回（关系、标签、纪念日、回忆绑定、照片、金额）', () async {
      final (repo, sample) = await seeded(make());
      final want = {for (final p in await sample.getAllPersons()) p.id: _p(p)};
      final got = {for (final p in await repo.getAllPersons()) p.id: _p(p)};
      expect(got, want);
      final wantE = {for (final e in await sample.getAllEvents()) e.id: _e(e)};
      final gotE = {for (final e in await repo.getAllEvents()) e.id: _e(e)};
      expect(gotE, wantE);
      await repo.close();
    });
  }

  test('配偶双向；换配偶时旧配偶的回指清掉，重开后仍然一致', () async {
    final repo = await open();
    final a = await repo.addPerson(const Person(id: 0, name: 'A', gender: Gender.male));
    final b = await repo.addPerson(const Person(id: 0, name: 'B', gender: Gender.female));
    final c = await repo.addPerson(const Person(id: 0, name: 'C', gender: Gender.female));
    await repo.setSpouse(a.id, b.id);
    await repo.setSpouse(a.id, c.id);
    await repo.close();

    final again = await open();
    expect((await again.getPerson(a.id))!.spouseId, c.id);
    expect((await again.getPerson(c.id))!.spouseId, a.id);
    expect((await again.getPerson(b.id))!.spouseId, isNull);
    await again.close();
  });

  test('删人：子女的父母、配偶、回忆绑定都清掉，回忆本身保留', () async {
    final (repo, _) = await seeded(FakeRepository());
    final all = await repo.getAllPersons();
    final dad = all.firstWhere((p) => all.any((c) => c.fatherId == p.id));
    final kids = all.where((c) => c.fatherId == dad.id).map((c) => c.id).toList();
    final spouse = dad.spouseId;
    final event = await repo.addEvent(Event(
      id: 0,
      type: EventType.experience,
      title: '一起吃饭',
      occurDate: DateTime(2026, 1, 1),
      boundPersonIds: [dad.id, kids.first],
    ));
    await repo.deletePerson(dad.id);
    await repo.close();

    final again = await open();
    expect(await again.getPerson(dad.id), isNull);
    for (final id in kids) {
      expect((await again.getPerson(id))!.fatherId, isNull);
    }
    if (spouse != null) expect((await again.getPerson(spouse))!.spouseId, isNull);
    final e = await again.getEvent(event.id);
    expect(e, isNotNull);
    expect(e!.boundPersonIds, [kids.first]);
    await again.close();
  });

  test('换"我"：同一时刻库里只有一个"我"', () async {
    final (repo, _) = await seeded(FakeRepository());
    final other = (await repo.getAllPersons()).firstWhere((p) => !p.isSelf);
    await repo.setSelf(other.id);
    await repo.close();

    final again = await open();
    final selves = (await again.getAllPersons()).where((p) => p.isSelf).toList();
    expect(selves.map((p) => p.id), [other.id]);
    await again.close();
  });

  test('加父亲时把性别收敛成男，并写进库', () async {
    final repo = await open();
    final kid = await repo.addPerson(const Person(id: 0, name: '孩子'));
    final dad = await repo.addPerson(const Person(id: 0, name: '爸爸'));
    await repo.setParent(kid.id, dad.id, asFather: true);
    await repo.close();

    final again = await open();
    expect((await again.getPerson(kid.id))!.fatherId, dad.id);
    expect((await again.getPerson(dad.id))!.gender, Gender.male);
    await again.close();
  });

  test('清空数据：只剩一张"我"，没人用的标签也清掉', () async {
    final (repo, _) = await seeded(FakeRepository());
    expect(await repo.getAllTags(), isNotEmpty);
    await repo.clearAll(selfName: '我');
    await repo.close();

    final again = await open();
    final all = await again.getAllPersons();
    expect(all.map((p) => (p.name, p.isSelf)), [('我', true)]);
    expect(await again.getAllEvents(), isEmpty);
    expect(await again.getAllTags(), isEmpty);
    await again.close();
  });

  test('删掉的人的 id 重开后不复用', () async {
    final repo = await open();
    await repo.addPerson(const Person(id: 0, name: 'A'));
    final b = await repo.addPerson(const Person(id: 0, name: 'B'));
    await repo.deletePerson(b.id);
    await repo.close();

    final again = await open();
    final c = await again.addPerson(const Person(id: 0, name: 'C'));
    expect(c.id, greaterThan(b.id));
    await again.close();
  });

  test('金额按分存：0.1 + 0.2 不会变成 0.30000000000000004', () async {
    final repo = await open();
    final p = await repo.addPerson(const Person(id: 0, name: 'A'));
    final e = await repo.addEvent(Event(
      id: 0,
      type: EventType.material,
      title: '红包',
      occurDate: DateTime(2026, 2, 17),
      direction: MoneyDirection.expense,
      amount: 0.1 + 0.2,
      currency: 'HKD',
      boundPersonIds: [p.id],
    ));
    await repo.close();

    final again = await open();
    final got = (await again.getEvent(e.id))!;
    expect(got.amount, 0.3);
    expect(got.currency, 'HKD');
    await again.close();
  });
}
