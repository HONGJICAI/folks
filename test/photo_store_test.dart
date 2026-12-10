import 'dart:io';
import 'dart:typed_data';

import 'package:flutter_test/flutter_test.dart';
import 'package:folks/storage/photo_ref.dart';
import 'package:folks/storage/photo_store.dart';
import 'package:image/image.dart' as img;
import 'package:image_picker/image_picker.dart';

Uint8List _png(int w, int h, {bool transparent = false}) {
  final im = img.Image(width: w, height: h, numChannels: 4);
  img.fill(im, color: img.ColorRgba8(200, 30, 30, transparent ? 0 : 255));
  return img.encodePng(im);
}

void main() {
  late Directory dir;
  setUp(() {
    dir = Directory.systemTemp.createTempSync('folks_photos');
    Directory('${dir.path}/photos').createSync();
    photoRoot = dir.path;
  });
  tearDown(() {
    photoRoot = null;
    dir.deleteSync(recursive: true);
  });

  testWidgets('大图压到长边 2048，比例不变，变成 JPEG', (tester) async {
    await tester.runAsync(() async {
      final out = (await shrinkToJpeg(_png(4000, 3000), PhotoStore.maxEdge))!;
      final back = img.decodeJpg(out)!;
      expect((back.width, back.height), (2048, 1536));
    });
  });

  testWidgets('小图不放大', (tester) async {
    await tester.runAsync(() async {
      final out = (await shrinkToJpeg(_png(300, 500), PhotoStore.maxEdge))!;
      final back = img.decodeJpg(out)!;
      expect((back.width, back.height), (300, 500));
    });
  });

  testWidgets('透明 PNG 压成 JPEG 是白底不是黑底', (tester) async {
    await tester.runAsync(() async {
      final out =
          (await shrinkToJpeg(_png(64, 64, transparent: true), 2048))!;
      final px = img.decodeJpg(out)!.getPixel(32, 32);
      expect(px.r, greaterThan(240));
      expect(px.g, greaterThan(240));
    });
  });

  testWidgets('不是图片：解不开返回 null（调用方改存原文件）', (tester) async {
    await tester.runAsync(() async {
      expect(await shrinkToJpeg(Uint8List.fromList([1, 2, 3]), 2048), isNull);
    });
  });

  testWidgets('勾原图：一个字节不改；不勾：存成压缩后的 jpg', (tester) async {
    await tester.runAsync(() async {
      final bytes = _png(3000, 2000);
      final x = XFile.fromData(bytes, path: 'IMG_0001.PNG');
      final orig = await PhotoStore.savePhoto(x, original: true);
      expect(orig, startsWith('photos/'));
      expect(orig, endsWith('.png'));
      expect(File(resolvePhotoPath(orig)).readAsBytesSync(), bytes);

      final small = await PhotoStore.savePhoto(x);
      expect(small, endsWith('.jpg'));
      final back = img.decodeJpg(File(resolvePhotoPath(small)).readAsBytesSync())!;
      expect(back.width, 2048);
    });
  });

  testWidgets('清理：没被引用的删掉，引用着的留下', (tester) async {
    await tester.runAsync(() async {
      final keep =
          await PhotoStore.savePhoto(XFile.fromData(_png(10, 10), name: 'a.png'));
      final drop =
          await PhotoStore.savePhoto(XFile.fromData(_png(10, 10), name: 'b.png'));
      expect(await PhotoStore.sweep({keep}), 1);
      expect(File(resolvePhotoPath(keep)).existsSync(), isTrue);
      expect(File(resolvePhotoPath(drop)).existsSync(), isFalse);
    });
  });

  test('路径：相对路径接到 App 目录；网络图、内嵌图原样', () {
    expect(resolvePhotoPath('photos/x.jpg'), '${dir.path}/photos/x.jpg');
    expect(resolvePhotoPath('https://a/b.jpg'), 'https://a/b.jpg');
    expect(isInline('${inlinePrefix}AAAA'), isTrue);
    expect(inlineBytes('${inlinePrefix}AQID'), [1, 2, 3]);
  });
}
