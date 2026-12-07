/// 「我的数据」的 SQLite 实现。
///
/// 读：启动时把整库读进内存（[MemoryRepository] 的 persons / events），之后的查询都走内存，
/// 和内置示例的行为完全一致。
/// 写：业务规则仍由 [MemoryRepository] 在内存里执行，每次写操作收尾时 [persist] 把
/// 「和上次落盘相比变了的人 / 回忆」在一个事务里写回库。
///
/// 存储和模型分开：库里父 / 母 / 配偶是 relationship 表的行，读进来时拼回
/// `Person.fatherId / motherId / spouseId`；标签、纪念日、回忆绑定、照片各在自己的表里。
library;

import 'package:clock/clock.dart';
import 'package:collection/collection.dart';
import 'package:drift/drift.dart';

import '../models/event.dart';
import '../models/person.dart';
import 'db/folks_db.dart' show FolksDb;
import 'memory_repository.dart';

class SqliteRepository extends MemoryRepository {
  SqliteRepository._(this._db);

  final FolksDb _db;

  /// 上次落盘时每个人 / 每条回忆的样子（toMap），用来找出这次变了什么。
  final Map<int, Map<String, Object?>> _savedPersons = {};
  final Map<int, Map<String, Object?>> _savedEvents = {};

  static const _mapEq = MapEquality<String, Object?>();

  /// 打开库并整份读进内存。
  static Future<SqliteRepository> open(QueryExecutor executor) async {
    final repo = SqliteRepository._(FolksDb(executor));
    await repo._load();
    return repo;
  }

  Future<void> close() => _db.close();

  /// 整库替换成给定的人和回忆（id 原样保留）。恢复备份、导入用。
  Future<void> replaceAll(List<Person> people, List<Event> evts) async {
    persons
      ..clear()
      ..addEntries(people.map((p) => MapEntry(p.id, p)));
    events
      ..clear()
      ..addEntries(evts.map((e) => MapEntry(e.id, e)));
    personSeq = [personSeq, ...persons.keys].max;
    eventSeq = [eventSeq, ...events.keys].max;
    await commit();
  }

  // ============ 读 ============

  Future<void> _load() async {
    Future<List<QueryRow>> q(String sql) => _db.customSelect(sql).get();

    final rels = await q('SELECT from_id, to_id, type FROM relationship');
    final father = <int, int>{}, mother = <int, int>{}, spouse = <int, int>{};
    for (final r in rels) {
      final from = r.read<int>('from_id'), to = r.read<int>('to_id');
      switch (r.read<String>('type')) {
        case 'father':
          father[from] = to;
        case 'mother':
          mother[from] = to;
        case 'spouse':
          spouse[from] = to;
      }
    }

    final personTags = <int, List<String>>{};
    for (final r in await q('SELECT pt.person_id, t.name FROM person_tag pt '
        'JOIN tag t ON t.id = pt.tag_id ORDER BY pt.rowid')) {
      personTags.putIfAbsent(r.read<int>('person_id'), () => []).add(r.read<String>('name'));
    }

    final annivs = <int, List<Anniversary>>{};
    for (final r in await q('SELECT person_id, label, date FROM anniversary ORDER BY sort, id')) {
      annivs.putIfAbsent(r.read<int>('person_id'), () => []).add(
          Anniversary(label: r.read<String>('label'), date: _parseDate(r.read<String>('date'))));
    }

    persons.clear();
    for (final r in await q('SELECT * FROM person')) {
      final id = r.read<int>('id');
      final birth = r.readNullable<String>('birth_date');
      persons[id] = Person(
        id: id,
        name: r.read<String>('name'),
        realName: r.readNullable<String>('real_name'),
        gender: Gender.values.byName(r.read<String>('gender')),
        birthDate: birth == null ? null : _parseDate(birth),
        birthPrecision: BirthPrecision.values.byName(r.read<String>('birth_precision')),
        remindBirthday: r.read<int>('remind_birthday') != 0,
        remindLunarBirthday: r.read<int>('remind_lunar_birthday') != 0,
        anniversaries: annivs[id] ?? const [],
        customAppellation: r.readNullable<String>('custom_appellation'),
        memo: r.readNullable<String>('memo'),
        group: PersonGroup.values.byName(r.read<String>('kind')),
        fatherId: father[id],
        motherId: mother[id],
        spouseId: spouse[id],
        marriedIn: r.read<int>('married_in') != 0,
        isSelf: r.read<int>('is_self') != 0,
        photoPath: r.readNullable<String>('photo_path'),
        tags: personTags[id] ?? const [],
      );
    }

    final bound = <int, List<int>>{};
    for (final r in await q('SELECT event_id, person_id FROM event_person ORDER BY rowid')) {
      bound.putIfAbsent(r.read<int>('event_id'), () => []).add(r.read<int>('person_id'));
    }
    final eventTags = <int, List<String>>{};
    for (final r in await q('SELECT et.event_id, t.name FROM event_tag et '
        'JOIN tag t ON t.id = et.tag_id ORDER BY et.rowid')) {
      eventTags.putIfAbsent(r.read<int>('event_id'), () => []).add(r.read<String>('name'));
    }
    final photos = <int, List<String>>{};
    for (final r in await q('SELECT event_id, path FROM event_photo ORDER BY sort, id')) {
      photos.putIfAbsent(r.read<int>('event_id'), () => []).add(r.read<String>('path'));
    }

    events.clear();
    for (final r in await q('SELECT * FROM event')) {
      final id = r.read<int>('id');
      final direction = r.readNullable<String>('direction');
      final minor = r.readNullable<int>('amount_minor');
      events[id] = Event(
        id: id,
        type: EventType.values.byName(r.read<String>('type')),
        title: r.read<String>('title'),
        detail: r.readNullable<String>('detail'),
        occurDate: _parseDate(r.read<String>('occur_date')),
        boundPersonIds: bound[id] ?? const [],
        photoPaths: photos[id] ?? const [],
        tags: eventTags[id] ?? const [],
        direction: direction == null ? null : MoneyDirection.values.byName(direction),
        amount: minor == null ? null : minor / 100,
        currency: r.readNullable<String>('currency'),
      );
    }

    // 新 id 接着库里用过的最大值往下排（删掉的 id 不复用）。
    final seq = {
      for (final r in await q('SELECT name, seq FROM sqlite_sequence'))
        r.read<String>('name'): r.read<int>('seq'),
    };
    personSeq = [seq['person'] ?? 0, ...persons.keys].max;
    eventSeq = [seq['event'] ?? 0, ...events.keys].max;

    _savedPersons
      ..clear()
      ..addAll({for (final p in persons.values) p.id: _personKey(p)});
    _savedEvents
      ..clear()
      ..addAll({for (final e in events.values) e.id: _eventKey(e)});
  }

  // ============ 写 ============

  /// 落盘排队：上一次写完才算下一次的差异，避免同一个新人被插两遍。
  Future<void> _writing = Future.value();

  @override
  Future<void> persist() {
    final next = _writing.then((_) => _persistNow());
    _writing = next.catchError((Object _) {});
    return next;
  }

  Future<void> _persistNow() async {
    final nowPersons = {for (final p in persons.values) p.id: _personKey(p)};
    final nowEvents = {for (final e in events.values) e.id: _eventKey(e)};

    final deletedPersons = _savedPersons.keys.where((id) => !nowPersons.containsKey(id)).toList();
    final changedPersons = persons.values
        .where((p) => !_mapEq.equals(_savedPersons[p.id], nowPersons[p.id]))
        .toList()
      // "我"只能有一个（唯一索引）：先写取消"我"的，再写成为"我"的。
      ..sort((a, b) => (a.isSelf ? 1 : 0) - (b.isSelf ? 1 : 0));
    final deletedEvents = _savedEvents.keys.where((id) => !nowEvents.containsKey(id)).toList();
    final changedEvents = events.values
        .where((e) => !_mapEq.equals(_savedEvents[e.id], nowEvents[e.id]))
        .toList();

    if (deletedPersons.isEmpty &&
        changedPersons.isEmpty &&
        deletedEvents.isEmpty &&
        changedEvents.isEmpty) {
      return;
    }

    final now = clock.now().toUtc().toIso8601String();
    await _db.transaction(() async {
      // 先删：关系、纪念日、标签、回忆绑定由外键级联清掉。
      for (final id in deletedEvents) {
        await _exec('DELETE FROM event WHERE id = ?', [id]);
      }
      for (final id in deletedPersons) {
        await _exec('DELETE FROM person WHERE id = ?', [id]);
      }

      // 人：先写所有行，再写关系（关系两头的人都得先在库里）。
      for (final p in changedPersons) {
        await _writePersonRow(p, isNew: !_savedPersons.containsKey(p.id), now: now);
      }
      for (final p in changedPersons) {
        await _exec("DELETE FROM relationship WHERE from_id = ? "
            "AND type IN ('father', 'mother', 'spouse')", [p.id]);
        for (final (type, to) in [
          ('father', p.fatherId),
          ('mother', p.motherId),
          ('spouse', p.spouseId),
        ]) {
          if (to == null || to == p.id || !persons.containsKey(to)) continue;
          await _exec('INSERT INTO relationship (from_id, to_id, type, created_at) '
              'VALUES (?, ?, ?, ?)', [p.id, to, type, now]);
        }
        await _exec('DELETE FROM anniversary WHERE person_id = ?', [p.id]);
        for (final (i, a) in p.anniversaries.indexed) {
          await _exec('INSERT INTO anniversary (person_id, label, date, sort) '
              'VALUES (?, ?, ?, ?)', [p.id, a.label, _formatDate(a.date), i]);
        }
        await _exec('DELETE FROM person_tag WHERE person_id = ?', [p.id]);
        for (final t in p.tags) {
          await _exec('INSERT OR IGNORE INTO person_tag (person_id, tag_id) '
              'VALUES (?, ?)', [p.id, await _tagId(t)]);
        }
      }

      // 回忆（绑定的人已经在库里了）。
      for (final e in changedEvents) {
        await _writeEventRow(e, isNew: !_savedEvents.containsKey(e.id), now: now);
        await _exec('DELETE FROM event_person WHERE event_id = ?', [e.id]);
        for (final pid in e.boundPersonIds.toSet()) {
          if (!persons.containsKey(pid)) continue;
          await _exec('INSERT INTO event_person (event_id, person_id) VALUES (?, ?)', [e.id, pid]);
        }
        await _exec('DELETE FROM event_tag WHERE event_id = ?', [e.id]);
        for (final t in e.tags) {
          await _exec('INSERT OR IGNORE INTO event_tag (event_id, tag_id) '
              'VALUES (?, ?)', [e.id, await _tagId(t)]);
        }
        await _exec('DELETE FROM event_photo WHERE event_id = ?', [e.id]);
        for (final (i, path) in e.photoPaths.indexed) {
          await _exec('INSERT INTO event_photo (event_id, path, sort) VALUES (?, ?, ?)',
              [e.id, path, i]);
        }
      }

      // 没人用的标签顺手清掉。
      await _exec('DELETE FROM tag WHERE id NOT IN (SELECT tag_id FROM person_tag) '
          'AND id NOT IN (SELECT tag_id FROM event_tag)');
    });

    for (final id in deletedPersons) {
      _savedPersons.remove(id);
    }
    for (final p in changedPersons) {
      _savedPersons[p.id] = nowPersons[p.id]!;
    }
    for (final id in deletedEvents) {
      _savedEvents.remove(id);
    }
    for (final e in changedEvents) {
      _savedEvents[e.id] = nowEvents[e.id]!;
    }
  }

  Future<void> _writePersonRow(Person p, {required bool isNew, required String now}) async {
    final values = <Object?>[
      p.name,
      p.realName,
      p.gender.name,
      p.birthDate == null ? null : _formatDate(p.birthDate!),
      p.birthPrecision.name,
      p.remindBirthday ? 1 : 0,
      p.remindLunarBirthday ? 1 : 0,
      p.customAppellation,
      p.memo,
      p.group.name,
      p.marriedIn ? 1 : 0,
      p.isSelf ? 1 : 0,
      p.photoPath,
      now,
    ];
    if (isNew) {
      await _exec(
          'INSERT INTO person (name, real_name, gender, birth_date, birth_precision, '
          'remind_birthday, remind_lunar_birthday, custom_appellation, memo, kind, '
          'married_in, is_self, photo_path, updated_at, id, created_at) '
          'VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
          [...values, p.id, now]);
    } else {
      await _exec(
          'UPDATE person SET name = ?, real_name = ?, gender = ?, birth_date = ?, '
          'birth_precision = ?, remind_birthday = ?, remind_lunar_birthday = ?, '
          'custom_appellation = ?, memo = ?, kind = ?, married_in = ?, is_self = ?, '
          'photo_path = ?, updated_at = ? WHERE id = ?',
          [...values, p.id]);
    }
  }

  Future<void> _writeEventRow(Event e, {required bool isNew, required String now}) async {
    final values = <Object?>[
      e.type.name,
      e.title,
      e.detail,
      _formatDate(e.occurDate),
      e.direction?.name,
      e.amount == null ? null : (e.amount! * 100).round(),
      e.currency,
      now,
    ];
    if (isNew) {
      await _exec(
          'INSERT INTO event (type, title, detail, occur_date, direction, amount_minor, '
          'currency, updated_at, id, created_at) VALUES (?, ?, ?, ?, ?, ?, ?, ?, ?, ?)',
          [...values, e.id, now]);
    } else {
      await _exec(
          'UPDATE event SET type = ?, title = ?, detail = ?, occur_date = ?, direction = ?, '
          'amount_minor = ?, currency = ?, updated_at = ? WHERE id = ?',
          [...values, e.id]);
    }
  }

  Future<int> _tagId(String name) async {
    await _exec('INSERT OR IGNORE INTO tag (name) VALUES (?)', [name]);
    final row = await _db
        .customSelect('SELECT id FROM tag WHERE name = ?', variables: [Variable<String>(name)])
        .getSingle();
    return row.read<int>('id');
  }

  Future<void> _exec(String sql, [List<Object?> args = const []]) =>
      _db.customStatement(sql, args);

  // ============ 工具 ============

  /// 比较用的快照：日期只看到"日"（库里也只存到日）。
  static Map<String, Object?> _personKey(Person p) => {
        ...p.toMap(),
        'birth_date': p.birthDate == null ? null : _formatDate(p.birthDate!),
        'anniversaries': p.anniversaries.map((a) => '${a.label}|${_formatDate(a.date)}').join(';;'),
      };

  static Map<String, Object?> _eventKey(Event e) => {
        ...e.toMap(),
        'occur_date': _formatDate(e.occurDate),
      };

  static String _formatDate(DateTime d) =>
      '${d.year.toString().padLeft(4, '0')}-${d.month.toString().padLeft(2, '0')}-'
      '${d.day.toString().padLeft(2, '0')}';

  static DateTime _parseDate(String s) {
    final parts = s.split('-').map(int.parse).toList();
    return DateTime(parts[0], parts[1], parts[2]);
  }
}
