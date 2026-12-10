/// 库里存的照片路径 → 能显示的东西。三种：
/// - `photos/xxx.jpg`：App 私有目录里的相对路径（Android 等）。
/// - `b64:<base64>`：web 上直接存在库里的图片。
/// - 其它（http / blob: / 绝对路径）：示例数据、刚选还没保存的图，原样用。
library;

import 'dart:convert';
import 'dart:typed_data';

/// web 上内嵌图片的前缀。不用 `data:image/jpeg;base64,`：里面有分号，
/// 而 Event.toMap 用分号拼接照片路径。
const inlinePrefix = 'b64:';

/// App 私有目录（PhotoStore.init 设置）。测试里没设 = 只有示例的网络图。
String? photoRoot;

bool isStoredFile(String path) => path.startsWith('photos/');

bool isInline(String path) => path.startsWith(inlinePrefix);

/// 相对路径 → 绝对路径；其它原样返回。
String resolvePhotoPath(String path) =>
    isStoredFile(path) && photoRoot != null ? '$photoRoot/$path' : path;

/// 内嵌图片解码一次后缓存（列表滚动时不反复解 base64）。
final _decoded = <String, Uint8List>{}; // 插入有序，最早的先淘汰

Uint8List inlineBytes(String path) {
  final hit = _decoded.remove(path);
  final bytes = hit ?? base64Decode(path.substring(inlinePrefix.length));
  _decoded[path] = bytes;
  if (_decoded.length > 40) _decoded.remove(_decoded.keys.first);
  return bytes;
}
