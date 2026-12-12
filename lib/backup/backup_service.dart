/// 备份 / 恢复的流程：数据 ↔ 备份包。格式见 backup_format.dart，文件进出见 backup_storage.dart。
library;

import 'dart:convert';
import 'dart:typed_data';

import '../data/repository.dart';
import '../models/person.dart';
import '../storage/photo_ref.dart';
import 'backup_format.dart';
import 'backup_readme.dart';
import 'backup_storage.dart';

/// 打一个备份包。
Future<(BackupArchive, BackupData)> buildBackup(
  FolksRepository repo,
  BackupStorage storage, {
  required DateTime now,
  required bool chinese,
}) async {
  final people = await repo.getAllPersons();
  final events = await repo.getAllEvents();

  // 库里的照片路径 → zip 里的名字。存在 App 里的照片原名照搬（photos/xxx.jpg），
  // web 内嵌的起个名字；外部地址（http…）原样写进 JSON；找不到文件的不写。
  final names = <String, String?>{};
  final photos = <String, String>{}; // zip 名 → 库里路径
  var inline = 0;
  for (final ref in {
    for (final p in people)
      if (p.photoPath != null) p.photoPath!,
    for (final e in events) ...e.photoPaths,
  }) {
    if (_isExternal(ref)) {
      names[ref] = ref;
    } else if (!await storage.hasPhoto(ref)) {
      names[ref] = null;
    } else {
      final name = isStoredFile(ref)
          ? ref
          : '${backupPhotoDir}p${++inline}.${_sniffExt(inlineBytes(ref))}';
      names[ref] = name;
      photos[name] = ref;
    }
  }

  final json = encodeBackup(
    people,
    events,
    exportedAt: now,
    photoName: (ref) => names[ref],
  );
  final archive = await storage.write('folks-backup-${_stamp(now)}.zip', {
    backupJsonName: const JsonEncoder.withIndent('  ').convert(json),
    backupReadmeName: backupReadme(chinese: chinese),
  }, photos);
  final data = decodeBackup(json); // 顺便自检：打出来的包一定能恢复
  return (archive, data);
}

/// 选中的备份 → 校验好的数据（照片还在包里）。不对抛 [BackupFormatException]。
BackupData readBackup(PickedBackup picked) => decodeBackup(picked.json);

/// 用备份整份替换我的数据：照片先存进 App，再换数据。
Future<void> restoreBackup(
  FolksRepository repo,
  BackupStorage storage,
  PickedBackup picked,
  BackupData data,
) async {
  final mapped = <String, String?>{};
  for (final ref in data.photoRefs) {
    if (_isExternal(ref)) {
      mapped[ref] = ref;
      continue;
    }
    final bytes = ref.startsWith(backupPhotoDir) ? picked.photo(ref) : null;
    if (bytes != null) {
      mapped[ref] = await storage.storePhoto(bytes, _ext(ref, bytes));
    } else if (await storage.hasPhoto(ref)) {
      // 只导入了 folks.json（比如 AI 改完只给回 JSON）：同一台手机上照片还在，接着用。
      mapped[ref] = ref;
    } else {
      mapped[ref] = null; // 照片丢了：去掉引用，人和回忆照常恢复
    }
  }

  Person avatar(Person p) {
    final ref = p.photoPath;
    if (ref == null) return p;
    final m = mapped[ref];
    return m == null ? _withoutAvatar(p) : p.copyWith(photoPath: m);
  }

  final people = [for (final p in data.people) avatar(p)];
  final events = [
    for (final e in data.events)
      e.copyWith(photoPaths: [for (final ref in e.photoPaths) ?mapped[ref]]),
  ];
  await repo.replaceAll(people, events);
}

/// copyWith 没法把头像清成 null，重建一个。
Person _withoutAvatar(Person p) => Person(
  id: p.id,
  name: p.name,
  realName: p.realName,
  gender: p.gender,
  birthDate: p.birthDate,
  birthPrecision: p.birthPrecision,
  remindBirthday: p.remindBirthday,
  remindLunarBirthday: p.remindLunarBirthday,
  anniversaries: p.anniversaries,
  customAppellation: p.customAppellation,
  memo: p.memo,
  inFamily: p.inFamily,
  inCircle: p.inCircle,
  fatherId: p.fatherId,
  motherId: p.motherId,
  spouseId: p.spouseId,
  marriedIn: p.marriedIn,
  isSelf: p.isSelf,
  tags: p.tags,
);

bool _isExternal(String ref) =>
    ref.startsWith('http://') || ref.startsWith('https://');

String _ext(String name, Uint8List bytes) {
  final dot = name.lastIndexOf('.');
  final ext = dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
  return RegExp(r'^[a-z0-9]{1,5}$').hasMatch(ext) ? ext : _sniffExt(bytes);
}

/// 看文件头猜扩展名，认不出就当 jpg。
String _sniffExt(Uint8List b) {
  bool at(int i, List<int> sig) =>
      b.length >= i + sig.length &&
      [for (var k = 0; k < sig.length; k++) b[i + k]].join(',') ==
          sig.join(',');
  if (at(0, [0x89, 0x50, 0x4e, 0x47])) return 'png';
  if (at(0, [0x47, 0x49, 0x46])) return 'gif';
  if (at(0, [0x52, 0x49, 0x46, 0x46]) && at(8, [0x57, 0x45, 0x42, 0x50])) {
    return 'webp';
  }
  if (at(4, [0x66, 0x74, 0x79, 0x70])) return 'heic';
  return 'jpg';
}

String _stamp(DateTime d) {
  String two(int n) => n.toString().padLeft(2, '0');
  return '${d.year}${two(d.month)}${two(d.day)}-${two(d.hour)}${two(d.minute)}';
}
