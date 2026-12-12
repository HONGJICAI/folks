import 'dart:async';
import 'dart:js_interop';
import 'dart:typed_data';

import 'package:archive/archive.dart';
import 'package:web/web.dart' as web;

import '../storage/photo_ref.dart';
import '../storage/photo_store.dart';
import 'backup_storage.dart';

BackupStorage create() => WebBackupStorage();

/// web：照片就在库里（b64:），内存里打包；「另存为」= 浏览器下载，选文件用 <input type=file>。
class WebBackupStorage implements BackupStorage {
  @override
  Future<bool> hasPhoto(String ref) async => isInline(ref);

  @override
  Future<BackupArchive> write(
    String name,
    Map<String, String> texts,
    Map<String, String> photos,
  ) async {
    final bytes = zipInMemory(texts, {
      for (final MapEntry(:key, :value) in photos.entries)
        key: inlineBytes(value),
    });
    return BackupArchive(name: name, sizeBytes: bytes.length, bytes: bytes);
  }

  @override
  Future<bool> saveAs(BackupArchive archive) async {
    final blob = web.Blob(
      [archive.bytes!.toJS].toJS,
      web.BlobPropertyBag(type: 'application/zip'),
    );
    final url = web.URL.createObjectURL(blob);
    final a = web.HTMLAnchorElement()
      ..href = url
      ..download = archive.name;
    web.document.body!.append(a);
    a.click();
    a.remove();
    // 给浏览器一点时间开始下载再释放。
    Timer(const Duration(seconds: 30), () => web.URL.revokeObjectURL(url));
    return true;
  }

  @override
  bool get canShare => false;

  @override
  Future<bool> share(BackupArchive archive) async => false;

  @override
  Future<PickedBackup?> pick() async {
    final input = web.HTMLInputElement()
      ..type = 'file'
      ..accept = '.zip,.json,application/zip,application/json';
    final done = Completer<web.File?>();
    input.onchange = (web.Event _) {
      final files = input.files;
      done.complete(files == null || files.length == 0 ? null : files.item(0));
    }.toJS;
    input.oncancel = (web.Event _) {
      if (!done.isCompleted) done.complete(null);
    }.toJS;
    input.click();
    final file = await done.future;
    if (file == null) return null;
    final buffer = await file.arrayBuffer().toDart;
    return openBackup(InputMemoryStream(buffer.toDart.asUint8List()));
  }

  @override
  Future<String> storePhoto(Uint8List bytes, String ext) =>
      PhotoStore.storeBytes(bytes, ext);
}
