import 'dart:convert';
import 'dart:typed_data';

import 'photo_ref.dart';

/// web 没有文件系统：图片编成 base64 直接存进库（库本身在浏览器 IndexedDB 里）。
Future<void> init() async {}

Future<String> write(Uint8List bytes, String ext) async =>
    '$inlinePrefix${base64Encode(bytes)}';

/// 图片就在库里，删了回忆就没了，不用扫。
Future<int> sweep(Set<String> referenced) async => 0;
