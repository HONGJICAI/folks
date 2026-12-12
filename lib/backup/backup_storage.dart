/// 备份文件进出 App：打包、另存为、分享、选文件、恢复时把照片存回来。
///
/// 平台各一份：[DeviceBackupStorage]（Android 等：临时目录里流式打包，照片不整个读进内存；
/// 系统「另存为」/ 分享面板）和 web 版（内存里打包，浏览器下载 / 选文件）。
/// 测试用 [MemoryBackupStorage]。
library;

import 'dart:convert';
import 'dart:typed_data';

import 'package:archive/archive.dart';

import '../storage/photo_ref.dart';
import 'backup_format.dart';
import 'backup_storage_io.dart'
    if (dart.library.js_interop) 'backup_storage_web.dart'
    as platform;

/// 打好的一个备份包。
class BackupArchive {
  BackupArchive({
    required this.name,
    required this.sizeBytes,
    this.path,
    this.bytes,
  });

  /// 文件名：folks-backup-20261212-0930.zip
  final String name;
  final int sizeBytes;

  /// 临时文件（Android 等）。
  final String? path;

  /// 整个 zip（web、测试）。
  final Uint8List? bytes;
}

/// 选中的一份备份：zip，或单独一个 folks.json（AI 改完只给回 JSON 的情况）。
class PickedBackup {
  PickedBackup({required this.json, required this.photo, this.onClose});

  /// 解析好的 folks.json（还没校验）。
  final Object? json;

  /// 按 zip 里的名字（`photos/xxx.jpg`）取照片；没有返回 null。
  final Uint8List? Function(String name) photo;

  final Future<void> Function()? onClose;

  Future<void> close() async => onClose?.call();
}

abstract class BackupStorage {
  /// 这张照片还在不在（在才打进包里）。
  Future<bool> hasPhoto(String ref);

  /// 打包。[texts]：zip 里的文本文件（名字 → 内容）；[photos]：zip 里的名字 → 库里的路径。
  Future<BackupArchive> write(
    String name,
    Map<String, String> texts,
    Map<String, String> photos,
  );

  /// 系统「另存为」（web：下载）。存好了返回 true，取消返回 false。
  Future<bool> saveAs(BackupArchive archive);

  /// 有没有分享面板（web 没有）。
  bool get canShare;

  /// 分享给别的 App（网盘、聊天…）。分享出去了返回 true。
  Future<bool> share(BackupArchive archive);

  /// 选一份备份文件。取消返回 null；文件不对抛 [BackupFormatException]。
  Future<PickedBackup?> pick();

  /// 恢复时把照片存进 App，返回库里存的路径。
  Future<String> storePhoto(Uint8List bytes, String ext);

  /// 当前平台的实现。
  static BackupStorage device() => platform.create();
}

/// zip 或 JSON 的字节 → [PickedBackup]。
PickedBackup openBackup(InputStream input) {
  final head = input.length >= 4
      ? input.peekBytes(4).toUint8List()
      : Uint8List(0);
  final isZip =
      head.length == 4 &&
      head[0] == 0x50 &&
      head[1] == 0x4b &&
      head[2] == 0x03 &&
      head[3] == 0x04;
  if (!isZip) {
    final bytes = input.toUint8List();
    return PickedBackup(json: _parseJson(bytes), photo: (_) => null);
  }
  final Archive zip;
  try {
    zip = ZipDecoder().decodeStream(input);
  } catch (e) {
    throw BackupFormatException('not a valid zip file ($e)');
  }
  // 允许 folks.json 在一层文件夹里（解压后连文件夹一起重新压缩的情况）。
  final entries =
      zip.files
          .where(
            (f) =>
                f.isFile &&
                (f.name == backupJsonName ||
                    f.name.endsWith('/$backupJsonName')),
          )
          .toList()
        ..sort((a, b) => a.name.length.compareTo(b.name.length));
  if (entries.isEmpty) {
    throw BackupFormatException('$backupJsonName not found in the zip');
  }
  final entry = entries.first;
  final prefix = entry.name.substring(
    0,
    entry.name.length - backupJsonName.length,
  );
  return PickedBackup(
    json: _parseJson(entry.readBytes() ?? Uint8List(0)),
    photo: (name) => zip.find('$prefix$name')?.readBytes(),
    onClose: zip.clear,
  );
}

Object? _parseJson(Uint8List bytes) {
  try {
    // 去掉 BOM（Windows 记事本存的 JSON 常带）。
    var text = utf8.decode(bytes);
    if (text.startsWith('﻿')) text = text.substring(1);
    return jsonDecode(text);
  } on FormatException catch (e) {
    throw BackupFormatException(
      '$backupJsonName is not valid JSON: ${e.message}',
    );
  }
}

/// 内存里打包，测试用；web 版也用 [zipInMemory]。
class MemoryBackupStorage implements BackupStorage {
  /// 库里路径 → 照片内容（[storePhoto] 存进来的也在这）。
  final Map<String, Uint8List> photoFiles = {};

  /// 另存为 / 分享出去的包。
  final List<BackupArchive> saved = [];

  /// 下一次 [pick] 返回的文件内容；null = 用最近存的那份，再没有就当取消。
  Uint8List? nextPick;

  @override
  Future<bool> hasPhoto(String ref) async =>
      isInline(ref) || photoFiles.containsKey(ref);

  @override
  Future<BackupArchive> write(
    String name,
    Map<String, String> texts,
    Map<String, String> photos,
  ) async {
    final bytes = zipInMemory(texts, {
      for (final MapEntry(:key, :value) in photos.entries)
        key: isInline(value) ? inlineBytes(value) : photoFiles[value]!,
    });
    return BackupArchive(name: name, sizeBytes: bytes.length, bytes: bytes);
  }

  @override
  Future<bool> saveAs(BackupArchive archive) async {
    saved.add(archive);
    return true;
  }

  @override
  bool get canShare => true;

  @override
  Future<bool> share(BackupArchive archive) => saveAs(archive);

  @override
  Future<PickedBackup?> pick() async {
    final bytes = nextPick ?? (saved.isEmpty ? null : saved.last.bytes);
    nextPick = null;
    return bytes == null ? null : openBackup(InputMemoryStream(bytes));
  }

  @override
  Future<String> storePhoto(Uint8List bytes, String ext) async {
    final ref = 'photos/restored${photoFiles.length}.$ext';
    photoFiles[ref] = bytes;
    return ref;
  }
}

/// 整个 zip 在内存里打：文本压缩，照片（本来就是压缩格式）直接存。
Uint8List zipInMemory(
  Map<String, String> texts,
  Map<String, Uint8List> photos,
) {
  final archive = Archive();
  for (final MapEntry(:key, :value) in texts.entries) {
    archive.add(ArchiveFile.bytes(key, utf8.encode(value)));
  }
  for (final MapEntry(:key, :value) in photos.entries) {
    archive.add(ArchiveFile.noCompress(key, value.length, value));
  }
  return ZipEncoder().encodeBytes(archive);
}
