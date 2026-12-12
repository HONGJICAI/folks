/// 照片落盘：选好的图复制一份进 App 自己的地方，相册里删了也不丢。
///
/// - 默认压缩：长边缩到 [PhotoStore.maxEdge]、JPEG 质量 [PhotoStore.quality]。
///   重新编码会去掉 EXIF（拍摄位置等）。
/// - 勾「原图」：原样复制，一个字节不改。
/// - 头像固定压到 [PhotoStore.avatarEdge]。
///
/// 存到哪：Android 等是 App 私有目录下的 `photos/xxx.jpg`，库里只存这个相对路径；
/// web 没有文件系统，直接把图片编成 `b64:<base64>` 存进库（见 photo_ref.dart）。
library;

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:flutter/foundation.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

import 'photo_files_io.dart' if (dart.library.js_interop) 'photo_files_web.dart'
    as files;

class PhotoStore {
  PhotoStore._();

  static const maxEdge = 2048;
  static const avatarEdge = 1024;
  static const quality = 85;

  /// 启动时调一次：找到照片目录。
  static Future<void> init() => files.init();

  /// 存一张回忆照片，返回写进库里的路径。
  static Future<String> savePhoto(XFile picked, {bool original = false}) async {
    final bytes = await picked.readAsBytes();
    if (original) return files.write(bytes, _ext(picked));
    final jpeg = await shrinkToJpeg(bytes, maxEdge);
    // 解不开的格式（极少见）就原样存，总比丢了强。
    return jpeg == null
        ? files.write(bytes, _ext(picked))
        : files.write(jpeg, 'jpg');
  }

  /// 存头像（始终压缩）。
  static Future<String> saveAvatar(XFile picked) async {
    final bytes = await picked.readAsBytes();
    final jpeg = await shrinkToJpeg(bytes, avatarEdge);
    return jpeg == null
        ? files.write(bytes, _ext(picked))
        : files.write(jpeg, 'jpg');
  }

  /// 原样存一张（恢复备份时用：备份里的照片已经处理过了）。
  static Future<String> storeBytes(Uint8List bytes, String ext) =>
      files.write(bytes, ext);

  /// 删掉照片目录里库中没引用的文件：删掉的回忆、编辑时移除的照片、
  /// 选了图却没保存就退出的，都在下次启动时清掉。
  static Future<int> sweep(Set<String> referenced) => files.sweep(referenced);

  /// 原文件的扩展名（name 有时是空的，再看 path）。认不出就当 jpg。
  static String _ext(XFile f) {
    final name = f.name.isNotEmpty ? f.name : f.path;
    final dot = name.lastIndexOf('.');
    final ext = dot < 0 ? '' : name.substring(dot + 1).toLowerCase();
    return RegExp(r'^[a-z0-9]{1,5}$').hasMatch(ext) ? ext : 'jpg';
  }
}

/// 缩到长边不超过 [maxEdge]（小图不放大）并编成 JPEG。解不开时返回 null。
///
/// 解码用 Flutter 自带的（原生、快，Android 上 HEIC 也认，自动按 EXIF 转正），
/// 编码用纯 Dart 的 image 包，放到后台 isolate 里跑，不卡界面。
Future<Uint8List?> shrinkToJpeg(Uint8List bytes, int maxEdge,
    {int quality = PhotoStore.quality}) async {
  final ui.Codec codec;
  try {
    final buffer = await ui.ImmutableBuffer.fromUint8List(bytes);
    codec = await ui.instantiateImageCodecWithSize(buffer,
        getTargetSize: (w, h) {
      final long = math.max(w, h);
      if (long <= maxEdge) return ui.TargetImageSize(width: w, height: h);
      final s = maxEdge / long;
      return ui.TargetImageSize(
          width: math.max(1, (w * s).round()),
          height: math.max(1, (h * s).round()));
    });
  } catch (e) {
    debugPrint('照片解码失败，改存原图：$e');
    return null;
  }
  try {
    final frame = await codec.getNextFrame();
    final image = frame.image;
    final data = await image.toByteData(format: ui.ImageByteFormat.rawRgba);
    final w = image.width, h = image.height;
    image.dispose();
    if (data == null) return null;
    return await compute(_encodeJpeg, (w, h, data.buffer.asUint8List(), quality));
  } catch (e) {
    debugPrint('照片压缩失败，改存原图：$e');
    return null;
  } finally {
    codec.dispose();
  }
}

/// [rgba] 是预乘过 alpha 的像素。JPEG 没有透明通道：透明处铺白底
/// （预乘下"叠在白底上" = c + 255 - a），不然透明的 PNG 会变黑。
Uint8List _encodeJpeg((int, int, Uint8List, int) job) {
  final (w, h, rgba, quality) = job;
  for (var i = 0; i < rgba.length; i += 4) {
    final a = rgba[i + 3];
    if (a == 255) continue;
    final pad = 255 - a;
    rgba[i] = math.min(255, rgba[i] + pad);
    rgba[i + 1] = math.min(255, rgba[i + 1] + pad);
    rgba[i + 2] = math.min(255, rgba[i + 2] + pad);
    rgba[i + 3] = 255;
  }
  final image = img.Image.fromBytes(
      width: w, height: h, bytes: rgba.buffer, numChannels: 4);
  return img.encodeJpg(image, quality: quality);
}
