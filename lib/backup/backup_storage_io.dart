import 'dart:io';

import 'package:archive/archive_io.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_file_dialog/flutter_file_dialog.dart';
import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

import '../storage/photo_ref.dart';
import '../storage/photo_store.dart';
import 'backup_storage.dart';

BackupStorage create() => DeviceBackupStorage();

/// Android 等：在临时目录里流式打包（照片一张张从文件拷进 zip，不整份读进内存），
/// 再交给系统「另存为」或分享面板。
class DeviceBackupStorage implements BackupStorage {
  @override
  Future<bool> hasPhoto(String ref) async =>
      isStoredFile(ref) &&
      photoRoot != null &&
      await File(resolvePhotoPath(ref)).exists();

  @override
  Future<BackupArchive> write(
    String name,
    Map<String, String> texts,
    Map<String, String> photos,
  ) async {
    final dir = Directory('${(await getTemporaryDirectory()).path}/backup');
    // 上次打的包已经存走或分享出去了，删掉，别占空间。
    if (await dir.exists()) await dir.delete(recursive: true);
    await dir.create(recursive: true);
    final path = '${dir.path}/$name';
    final zip = ZipFileEncoder()..create(path);
    try {
      for (final MapEntry(:key, :value) in texts.entries) {
        zip.addArchiveFile(ArchiveFile.string(key, value));
      }
      for (final MapEntry(:key, :value) in photos.entries) {
        await zip.addFile(
          File(resolvePhotoPath(value)),
          key,
          ZipFileEncoder.store,
        );
      }
    } finally {
      await zip.close();
    }
    return BackupArchive(
      name: name,
      sizeBytes: await File(path).length(),
      path: path,
    );
  }

  @override
  Future<bool> saveAs(BackupArchive archive) async {
    final saved = await FlutterFileDialog.saveFile(
      params: SaveFileDialogParams(
        sourceFilePath: archive.path,
        fileName: archive.name,
        mimeTypesFilter: const ['application/zip'],
      ),
    );
    return saved != null;
  }

  @override
  bool get canShare => true;

  @override
  Future<bool> share(BackupArchive archive) async {
    final r = await SharePlus.instance.share(
      ShareParams(files: [XFile(archive.path!, mimeType: 'application/zip')]),
    );
    return r.status != ShareResultStatus.dismissed;
  }

  @override
  Future<PickedBackup?> pick() async {
    // 不按类型过滤：zip / json 在各家文件管理器里的类型标得五花八门，选完再看内容。
    final path = await FlutterFileDialog.pickFile(
      params: const OpenFileDialogParams(copyFileToCacheDir: true),
    );
    if (path == null) return null;
    final input = InputFileStream(path);
    Future<void> cleanup() async {
      await input.close();
      try {
        await File(path).delete(); // 选的时候拷进缓存的副本
      } catch (e) {
        debugPrint('删除缓存的备份文件失败：$e');
      }
    }

    try {
      final picked = openBackup(input);
      return PickedBackup(
        json: picked.json,
        photo: picked.photo,
        onClose: () async {
          await picked.close();
          await cleanup();
        },
      );
    } catch (_) {
      await cleanup();
      rethrow;
    }
  }

  @override
  Future<String> storePhoto(Uint8List bytes, String ext) =>
      PhotoStore.storeBytes(bytes, ext);
}
