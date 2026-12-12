import 'dart:io';
import 'dart:typed_data';

import 'package:archive/archive_io.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folks/backup/backup_service.dart';
import 'package:folks/backup/backup_storage.dart';
import 'package:folks/backup/backup_storage_io.dart';
import 'package:folks/data/fake_repository.dart';
import 'package:folks/data/sqlite_repository.dart';
import 'package:folks/models/event.dart';
import 'package:folks/models/person.dart';
import 'package:folks/storage/photo_ref.dart';
import 'package:folks/storage/photo_store.dart';
import 'package:path_provider_platform_interface/path_provider_platform_interface.dart';
import 'package:plugin_platform_interface/plugin_platform_interface.dart';

class _Paths extends Fake
    with MockPlatformInterfaceMixin
    implements PathProviderPlatform {
  _Paths(this.root);
  final String root;
  @override
  Future<String?> getTemporaryPath() async => '$root/tmp';
  @override
  Future<String?> getApplicationDocumentsPath() async => '$root/docs';
}

Map<String, Object?> _p(Person p) => {...p.toMap(), 'birth_date': p.birthDisplay};
Map<String, Object?> _e(Event e) => {
      ...e.toMap(),
      'occur_date': DateTime(e.occurDate.year, e.occurDate.month, e.occurDate.day)
          .toIso8601String(),
    };

/// 手机上真正走的路：照片在 App 目录里 → 临时目录流式打 zip → 按文件流读回 →
/// 照片写回 App 目录 → 换进 SQLite → 关掉重开，和原来一样。
void main() {
  driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
  late Directory root;

  setUp(() async {
    root = Directory.systemTemp.createTempSync('folks_backup_device');
    PathProviderPlatform.instance = _Paths(root.path);
    await PhotoStore.init();
  });
  tearDown(() => root.deleteSync(recursive: true));

  test('备份 zip 写到磁盘再恢复进 SQLite：数据和照片一样不差', () async {
    final jpeg = Uint8List.fromList(List.generate(5000, (i) => i % 251));
    final avatar = Uint8List.fromList(List.generate(300, (i) => 255 - i % 200));
    final photo = await PhotoStore.storeBytes(jpeg, 'jpg');
    final face = await PhotoStore.storeBytes(avatar, 'png');

    final source = FakeRepository.large();
    final ev = (await source.getAllEvents()).first;
    await source.updateEvent(ev.copyWith(photoPaths: [...ev.photoPaths, photo]));
    final me = (await source.getAllPersons()).firstWhere((p) => p.isSelf);
    await source.updatePerson(me.copyWith(photoPath: face));

    final storage = DeviceBackupStorage();
    final (archive, _) = await buildBackup(source, storage,
        now: DateTime(2026, 12, 12, 9, 30), chinese: true);
    expect(File(archive.path!).lengthSync(), archive.sizeBytes);

    // 换机：原来的照片没了，库是新的
    await Directory('${photoRoot!}/photos').delete(recursive: true);
    await Directory('${photoRoot!}/photos').create();
    final dbFile = File('${root.path}/folks.sqlite');
    var target = await SqliteRepository.open(NativeDatabase(dbFile));

    final input = InputFileStream(archive.path!);
    final picked = openBackup(input);
    await restoreBackup(target, storage, picked, readBackup(picked));
    await picked.close();
    await input.close();
    await target.close();

    target = await SqliteRepository.open(NativeDatabase(dbFile));
    final gotEv = (await target.getEvent(ev.id))!;
    final newPhoto = gotEv.photoPaths.last;
    expect(newPhoto, isNot(photo)); // 存成了新文件
    expect(File(resolvePhotoPath(newPhoto)).readAsBytesSync(), jpeg);
    final gotMe = (await target.getPerson(me.id))!;
    expect(File(resolvePhotoPath(gotMe.photoPath!)).readAsBytesSync(), avatar);

    // 除了照片路径，全部一样
    await source.updateEvent(ev.copyWith(photoPaths: gotEv.photoPaths));
    await source.updatePerson(me.copyWith(photoPath: gotMe.photoPath));
    expect({for (final p in await target.getAllPersons()) p.id: _p(p)},
        {for (final p in await source.getAllPersons()) p.id: _p(p)});
    expect({for (final e in await target.getAllEvents()) e.id: _e(e)},
        {for (final e in await source.getAllEvents()) e.id: _e(e)});
    await target.close();
  });
}
