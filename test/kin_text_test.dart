import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:folks/data/fake_repository.dart';
import 'package:folks/kinship/kin_text.dart';
import 'package:folks/locale_controller.dart';
import 'package:folks/main.dart';

void main() {
  test('跟随系统：台港澳和带 Hant 的用繁体，其余中文简体，非中文英文', () {
    Locale r(Locale l) => resolveAppLocale(l, const []);
    expect(r(const Locale('zh', 'TW')), localeHant);
    expect(r(const Locale('zh', 'HK')), localeHant);
    expect(r(const Locale.fromSubtags(languageCode: 'zh', scriptCode: 'Hant')),
        localeHant);
    expect(r(const Locale('zh', 'CN')), const Locale('zh'));
    expect(r(const Locale('zh', 'SG')), const Locale('zh')); // 新加坡用简体
    expect(r(const Locale('vi', 'VN')), const Locale('en'));
  });

  test('繁体：称谓用字逐字转换，同形字不动', () {
    expect(toHant('爷爷'), '爺爺');
    expect(toHant('舅妈'), '舅媽');
    expect(toHant('内侄'), '內姪');
    expect(toHant('岳父'), '岳父'); // 通用转换表会错成"嶽"
    expect(toHant('大伯（随老婆叫）'), '大伯（隨老婆叫）');
    expect(toHant('闰四月初十'), '閏四月初十');
  });

  test('英文：常见关系用英语叫法，后面附直译补回父系母系、长幼', () {
    expect(kinEnglish('f'), 'father');
    expect(kinEnglish('f,ob'), "uncle · father's older brother");
    expect(kinEnglish('m,lb'), "uncle · mother's younger brother");
    expect(kinEnglish('m,f'), "grandfather · mother's father");
    expect(kinEnglish('f,ob,s+'), "cousin · father's older brother's son");
    expect(kinEnglish('w,f'), "father-in-law · wife's father");
    expect(kinEnglish('lb,d'), "niece · younger brother's daughter");
    // 配偶那边的亲戚先说配偶
    expect(kinEnglish('w,f,f', compact: true), "wife's grandfather");
    // 英语没有专门叫法的：直译
    expect(kinEnglish('f,f,f,f'),
        "great-grandfather's father · father's father's father's father");
    expect(kinEnglish('f,ob', compact: true), 'uncle');
  });

  testWidgets('英文界面：称呼卡片是英文叫法 + 直译；农历按数字显示；没有称呼习惯设置',
      (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('en')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(FolksApp(mine: FakeRepository()));
    await tester.pumpAndSettle();
    await tester.tap(find.text('People'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('李秀兰')); // 妈妈
    await tester.pumpAndSettle();
    expect(find.text('mother'), findsOneWidget);
    expect(find.text('son'), findsOneWidget); // TA 叫我

    // 农历：month x, day y
    await tester.scrollUntilVisible(find.text('Lunar birthday'), 100,
        scrollable: find.byType(Scrollable).first);
    expect(find.textContaining(RegExp(r'^(leap )?month \d+, day \d+$')),
        findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();
    expect(find.text('Language'), findsOneWidget);
    expect(find.textContaining('外公'), findsNothing);
  });

  testWidgets('繁体界面：文案和推算出的称呼都是繁体，可以在「我」里切换语言',
      (tester) async {
    tester.platformDispatcher.localesTestValue = const [Locale('zh', 'TW')];
    addTearDown(tester.platformDispatcher.clearLocalesTestValue);
    await tester.pumpWidget(FolksApp(mine: FakeRepository()));
    await tester.pumpAndSettle();
    expect(find.text('近期提醒'), findsOneWidget);
    await tester.tap(find.text('身邊人'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('李秀兰')); // 名字是用户填的，不转
    await tester.pumpAndSettle();
    expect(find.text('媽媽'), findsOneWidget);

    await tester.tap(find.byType(BackButton));
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();
    expect(find.text('跟隨系統'), findsWidgets); // 当前语言：跟随系统（系统是台湾 → 繁体）
    await tester.tap(find.text('語言'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('简体中文'));
    await tester.pumpAndSettle();
    expect(find.text('语言'), findsOneWidget);
    expect(find.text('简体中文'), findsOneWidget);
  });
}
