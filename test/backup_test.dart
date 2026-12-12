import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folks/backup/backup_controller.dart';
import 'package:folks/backup/backup_format.dart';
import 'package:folks/backup/backup_storage.dart';
import 'package:folks/data/fake_repository.dart';
import 'package:folks/models/event.dart';
import 'package:folks/models/person.dart';
import 'package:folks/storage/prefs.dart';

/// 比较用：生日按精度比（只知年的不管月日），时间到秒。
Map<String, Object?> _p(Person p) =>
    {...p.toMap(), 'birth_date': p.birthDisplay};

Map<String, Object?> _e(Event e) {
  final d = e.occurDate;
  return {
    ...e.toMap(),
    'occur_date':
        DateTime(d.year, d.month, d.day, d.hour, d.minute, d.second).toIso8601String(),
  };
}

Future<void> _expectSame(FakeRepository a, FakeRepository b) async {
  expect({for (final p in await b.getAllPersons()) p.id: _p(p)},
      {for (final p in await a.getAllPersons()) p.id: _p(p)});
  expect({for (final e in await b.getAllEvents()) e.id: _e(e)},
      {for (final e in await a.getAllEvents()) e.id: _e(e)});
}

/// 一份最小的合法备份，测试里在上面改。
Map<String, Object?> _minimal() => {
      'format': 'folks-backup',
      'version': 1,
      'people': [
        {'id': 1, 'name': '我', 'isMe': true, 'family': true, 'spouse': {'id': 2, 'name': '林婷'}},
        {'id': 2, 'name': '林婷', 'gender': 'female', 'family': true, 'circle': true, 'spouse': {'id': 1}},
        {'id': 3, 'name': '小宝', 'family': true, 'father': 1, 'mother': {'id': 2}, 'birthday': '2020-06'},
      ],
      'events': [
        {
          'id': 1,
          'type': 'material',
          'title': '满月酒',
          'date': '2020-07-15',
          'people': [{'id': 3}],
          'money': {'direction': 'expense', 'amount': 600},
        },
      ],
    };

String _error(Object? json) {
  try {
    decodeBackup(json);
  } on BackupFormatException catch (e) {
    return e.message;
  }
  fail('应该报错');
}

void main() {
  group('格式', () {
    for (final (name, make) in [
      ('小家庭', FakeRepository.new),
      ('大家族', FakeRepository.large),
    ]) {
      test('$name示例：导出再读回，一样不差', () async {
        final repo = make();
        final json = encodeBackup(
            await repo.getAllPersons(), await repo.getAllEvents(),
            exportedAt: DateTime(2026, 12, 12, 9, 30), photoName: (r) => r);
        // 走一遍真正的 JSON 文本
        final data = decodeBackup(jsonDecode(jsonEncode(json)));
        final back = FakeRepository.empty();
        await back.replaceAll(data.people, data.events);
        await _expectSame(repo, back);
        expect(data.exportedAt, DateTime(2026, 12, 12, 9, 30));
      });
    }

    test('写得好读：引用带名字、生日按精度、默认值不写', () {
      final json = encodeBackup(
        [
          const Person(id: 1, name: '我', isSelf: true, fatherId: 2),
          Person(
              id: 2,
              name: '张建国',
              gender: Gender.male,
              birthDate: DateTime(1958, 3),
              birthPrecision: BirthPrecision.yearMonth,
              remindLunarBirthday: false),
        ],
        [
          Event(
              id: 1,
              type: EventType.material,
              title: '红包',
              occurDate: DateTime(2024, 2, 10),
              boundPersonIds: const [2],
              direction: MoneyDirection.income,
              amount: 500),
        ],
        exportedAt: DateTime(2026, 12, 12),
        photoName: (r) => r,
      );
      final people = json['people'] as List;
      expect(people[0], {
        'id': 1,
        'name': '我',
        'isMe': true,
        'family': true,
        'father': {'id': 2, 'name': '张建国'},
      });
      expect(people[1], {
        'id': 2,
        'name': '张建国',
        'gender': 'male',
        'birthday': '1958-03',
        'remindLunarBirthday': false,
        'family': true,
      });
      expect((json['events'] as List).single, {
        'id': 1,
        'type': 'material',
        'title': '红包',
        'date': '2024-02-10',
        'people': [
          {'id': 2, 'name': '张建国'}
        ],
        'money': {'direction': 'income', 'amount': 500},
      });
    });

    test('只认 id：引用可以直接写数字，名字写错也不影响', () {
      final data = decodeBackup(_minimal());
      final kid = data.people.firstWhere((p) => p.id == 3);
      expect(kid.fatherId, 1);
      expect(kid.motherId, 2);
      expect(kid.birthPrecision, BirthPrecision.yearMonth);
      expect(data.events.single.signedAmount, -600);
    });

    test('严格校验：错在哪说清楚', () {
      Map<String, Object?> edit(void Function(Map<String, Object?> j) f) {
        final j = jsonDecode(jsonEncode(_minimal())) as Map<String, Object?>;
        f(j);
        return j;
      }

      List people(Map j) => j['people'] as List;

      expect(_error('[]'), contains('JSON object'));
      expect(_error(edit((j) => j['format'] = 'x')), startsWith('format'));
      expect(
          _error(edit((j) => people(j)[2]['father'] = {'id': 99})),
          'people[2].father: no person with id 99');
      expect(_error(edit((j) => (people(j)[1] as Map).remove('spouse'))),
          contains('spouse must be mutual'));
      expect(_error(edit((j) => people(j)[1]['isMe'] = true)),
          contains('exactly one person'));
      expect(_error(edit((j) => people(j)[2]['id'] = 1)),
          'people[2].id: duplicate id 1');
      expect(_error(edit((j) => people(j)[2]['birthday'] = '2020-13')),
          'people[2].birthday: invalid month');
      expect(_error(edit((j) => people(j)[0]['gender'] = 'man')),
          contains('"male", "female"'));
      expect(_error(edit((j) => people(j)[0]['name'] = ' ')),
          'people[0].name: is required');
      expect(_error(edit((j) => (people(j)[0] as Map).remove('family'))),
          contains('"family": true or "circle": true'));
      expect(
          _error(edit((j) => ((j['events'] as List)[0] as Map)['date'] = '7/15')),
          startsWith('events[0].date'));
      expect(
          _error(edit(
              (j) => ((j['events'] as List)[0] as Map)['people'] = [{'id': 7}])),
          'events[0].people[0]: no person with id 7');

      try {
        decodeBackup(edit((j) => j['version'] = 2));
        fail('应该报错');
      } on BackupFormatException catch (e) {
        expect(e.tooNew, isTrue);
      }
    });
  });

  group('备份包', () {
    test('打包 → 存走才算备份 → 选回来 → 整份替换（含照片）', () async {
      final prefs = MemoryPrefs();
      final storage = MemoryBackupStorage();
      final backup = BackupController(prefs: prefs, storage: storage);
      expect(backup.lastBackupAt, isNull);
      expect(backup.overdue, isFalse); // 刚装好不催

      final source = FakeRepository.large();
      // 加一张存在 App 里的照片和一张 web 内嵌的照片
      final jpeg = Uint8List.fromList([0xff, 0xd8, 0xff, 0xe0, 1, 2, 3]);
      final png = Uint8List.fromList([0x89, 0x50, 0x4e, 0x47, 4, 5]);
      storage.photoFiles['photos/abc.jpg'] = jpeg;
      final e = (await source.getAllEvents()).first;
      await source.updateEvent(e.copyWith(photoPaths: [
        ...e.photoPaths,
        'photos/abc.jpg',
        'b64:${base64Encode(png)}',
        'photos/gone.jpg', // 文件已经没了：不写进备份
      ]));

      final file = await backup.createBackup(source, chinese: true);
      expect(file.name, startsWith('folks-backup-'));
      expect(file.name, endsWith('.zip'));
      expect(backup.lastBackupAt, isNull); // 还没存走
      expect(await backup.saveAs(file), isTrue);
      expect(backup.lastBackupAt, isNotNull);
      expect(prefs.get('backup.last'), isNotNull);

      // zip 里有什么
      final zip = ZipDecoder().decodeBytes(storage.saved.single.bytes!);
      expect(zip.find('folks.json'), isNotNull);
      expect(utf8.decode(zip.find('README.md')!.readBytes()!), contains('给 AI 的规则'));
      expect(zip.find('photos/abc.jpg')!.readBytes(), jpeg);
      expect(zip.find('photos/p1.png')!.readBytes(), png);
      expect(zip.files.length, 4);

      // 恢复到一份空数据里
      final target = FakeRepository.empty();
      final pending = await backup.pickRestore();
      expect(pending!.people, (await source.getAllPersons()).length);
      await backup.restore(target, pending);
      final restored = (await target.getAllEvents()).firstWhere((x) => x.id == e.id);
      final stored = restored.photoPaths.where((p) => p.startsWith('photos/')).toList();
      expect(stored.length, 2);
      expect(storage.photoFiles[stored[0]], jpeg);
      expect(storage.photoFiles[stored[1]], png);
      expect(restored.photoPaths, isNot(contains('photos/gone.jpg')));
      // 除了照片换了新路径，其它一样
      final fix = await source.getEvent(e.id);
      await source.updateEvent(fix!.copyWith(photoPaths: restored.photoPaths));
      await _expectSame(source, target);
    });

    test('只给回 folks.json（AI 改过的）也能恢复；本机还在的照片接着用', () async {
      final storage = MemoryBackupStorage();
      storage.photoFiles['photos/keep.jpg'] = Uint8List.fromList([1]);
      final json = _minimal();
      ((json['events'] as List)[0] as Map)['photos'] = [
        'photos/keep.jpg',
        'photos/lost.jpg',
      ];
      // 带 BOM（Windows 记事本存的）
      storage.nextPick = Uint8List.fromList(
          [0xef, 0xbb, 0xbf, ...utf8.encode(jsonEncode(json))]);
      final backup = BackupController(storage: storage);
      final target = FakeRepository();
      final pending = await backup.pickRestore();
      await backup.restore(target, pending!);
      expect((await target.getAllPersons()).map((p) => p.name),
          ['我', '林婷', '小宝']);
      expect((await target.getAllEvents()).single.photoPaths, ['photos/keep.jpg']);
    });

    test('zip 里 folks.json 套了一层文件夹也认；坏文件说清楚', () async {
      final storage = MemoryBackupStorage();
      final backup = BackupController(storage: storage);
      storage.nextPick = zipInMemory(
          {'folks-backup-1/folks.json': jsonEncode(_minimal())}, {});
      expect((await backup.pickRestore())!.people, 3);

      storage.nextPick = zipInMemory({'notes.txt': 'hi'}, {});
      await expectLater(backup.pickRestore(),
          throwsA(isA<BackupFormatException>().having(
              (e) => e.message, 'message', contains('folks.json not found'))));

      storage.nextPick = Uint8List.fromList(utf8.encode('{"format": '));
      await expectLater(backup.pickRestore(),
          throwsA(isA<BackupFormatException>().having(
              (e) => e.message, 'message', contains('not valid JSON'))));
    });
  });
}
