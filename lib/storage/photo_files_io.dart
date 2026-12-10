import 'dart:io';
import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import 'photo_ref.dart';

const _dir = 'photos';
final _rand = Random();

/// 只清启动前就有的文件：启动后刚存、还没写进库的照片不能误删。
DateTime? _startedAt;

Future<void> init() async {
  _startedAt = DateTime.now();
  final docs = await getApplicationDocumentsDirectory();
  photoRoot = docs.path;
  await Directory('${docs.path}/$_dir').create(recursive: true);
}

/// 写进 `photos/`，返回相对路径（库里存这个；换机恢复后根目录变了也不影响）。
Future<String> write(Uint8List bytes, String ext) async {
  final root = photoRoot;
  if (root == null) throw StateError('PhotoStore.init() 还没调用');
  final stamp = DateTime.now().microsecondsSinceEpoch.toRadixString(36);
  final tail = _rand.nextInt(1 << 32).toRadixString(36);
  final rel = '$_dir/$stamp$tail.$ext';
  await File('$root/$rel').writeAsBytes(bytes, flush: true);
  return rel;
}

Future<int> sweep(Set<String> referenced) async {
  final root = photoRoot;
  if (root == null) return 0;
  final dir = Directory('$root/$_dir');
  if (!await dir.exists()) return 0;
  var n = 0;
  await for (final f in dir.list()) {
    if (f is! File) continue;
    final rel = '$_dir/${f.uri.pathSegments.last}';
    if (referenced.contains(rel)) continue;
    if ((await f.lastModified()).isAfter(_startedAt ?? DateTime.now())) continue;
    try {
      await f.delete();
      n++;
    } catch (e) {
      debugPrint('清理照片失败：$rel $e');
    }
  }
  return n;
}
