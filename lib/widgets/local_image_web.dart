import 'package:flutter/material.dart';

import '../storage/photo_ref.dart';

/// web 端：存进库的图是 b64: 内嵌；示例是 http、刚选还没保存的是 blob: URL。
ImageProvider _provider(String path) =>
    isInline(path) ? MemoryImage(inlineBytes(path)) : NetworkImage(path);

const thumbDecodeEdge = 600;

Widget buildLocalImage(String path, double size) => Image(
      image: ResizeImage(_provider(path),
          width: thumbDecodeEdge,
          height: thumbDecodeEdge,
          policy: ResizeImagePolicy.fit),
      width: size,
      height: size,
      fit: BoxFit.cover,
      errorBuilder: _broken,
    );

/// 全屏查看：完整显示（contain），不裁剪。
Widget buildLocalImageFill(String path) =>
    Image(image: _provider(path), fit: BoxFit.contain, errorBuilder: _broken);

ImageProvider localImageProvider(String path) => _provider(path);

Widget _broken(BuildContext _, Object _, StackTrace? _) => Container(
      width: 72,
      height: 72,
      color: const Color(0x11000000),
      child: const Icon(Icons.broken_image_outlined, size: 20),
    );
