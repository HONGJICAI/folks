// 生成 Play 商店截图的原始画面（不进 `flutter test` 默认的 test/ 目录）。
//
//   flutter test tool/store_screenshots_test.dart
//   python tool/frame_screenshots.py
//
// 用「大家族」示例数据，按手机尺寸把几个页面渲染成 PNG，存到 build/store/raw/<语言>/。
// 字体：思源黑体（Noto Sans SC，免费可商用）+ Material 图标，都从本机读取。
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:folks/data/fake_repository.dart';
import 'package:folks/l10n/app_localizations.dart';
import 'package:folks/main.dart';

const _cjkFont = r'C:\Windows\Fonts\NotoSansSC-VF.ttf';

final _locales = {
  'zh-CN': const Locale('zh'),
  'zh-TW': const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant'),
  'en-US': const Locale('en'),
};

Future<void> _loadFonts() async {
  final flutterRoot = Platform.environment['FLUTTER_ROOT']!;
  final icons = File('$flutterRoot/bin/cache/artifacts/material_fonts/materialicons-regular.otf');
  final cjk = File(_cjkFont).readAsBytesSync();
  // 所有文字都用思源黑体（它也带拉丁字母），测试环境里没有字体回退。
  await (FontLoader('Roboto')..addFont(Future.value(ByteData.sublistView(cjk))))
      .load();
  await (FontLoader('MaterialIcons')
        ..addFont(Future.value(ByteData.sublistView(icons.readAsBytesSync()))))
      .load();
}

void main() {
  setUpAll(_loadFonts);

  for (final MapEntry(key: code, value: locale) in _locales.entries) {
    testWidgets('screenshots $code', (tester) async {
      tester.platformDispatcher.localesTestValue = [locale];
      addTearDown(tester.platformDispatcher.clearLocalesTestValue);
      tester.view.physicalSize = const Size(1080, 2340);
      tester.view.devicePixelRatio = 3;
      addTearDown(tester.view.reset);
      final t = lookupAppLocalizations(locale);
      final key = GlobalKey();
      final dir = Directory('build/store/raw/$code')..createSync(recursive: true);

      Future<void> shot(String name) async {
        await tester.pumpAndSettle();
        final boundary =
            tester.renderObject<RenderRepaintBoundary>(find.byKey(key));
        await tester.runAsync(() async {
          final image = await boundary.toImage(pixelRatio: 3);
          final png = await image.toByteData(format: ui.ImageByteFormat.png);
          File('${dir.path}/$name.png')
              .writeAsBytesSync(png!.buffer.asUint8List());
        });
      }

      Future<void> tab(int i) async {
        await tester.tap(find.byType(NavigationDestination).at(i));
        await tester.pumpAndSettle();
      }

      await tester.pumpWidget(RepaintBoundary(
          key: key, child: FolksApp(mine: FakeRepository.large())));
      await tester.pumpAndSettle();
      await shot('1-home');

      await tab(1);
      // 人物详情：妈妈
      await tester.tap(find.text('王秀梅').first);
      await shot('5-person');
      await tester.tap(find.byType(BackButton));
      await tester.pumpAndSettle();

      // 树默认整棵缩小放下；两指张开放大到 1.3 倍，再往下挪一点，格子里的称呼看得清。
      final center = tester.getCenter(find.text('张明').first);
      final a = await tester.startGesture(center - const Offset(40, 0));
      final b = await tester.startGesture(center + const Offset(40, 0));
      for (var i = 0; i < 6; i++) {
        await a.moveBy(const Offset(-2, 0));
        await b.moveBy(const Offset(2, 0));
        await tester.pump();
      }
      await a.up();
      await b.up();
      await tester.pumpAndSettle();
      await tester.timedDragFrom(
          center, const Offset(0, 70), const Duration(milliseconds: 600));
      await shot('2-family');

      await tester.tap(find.text(t.tabCircle));
      await shot('3-circle');

      await tab(2);
      await shot('4-memories');
    });
  }
}
