import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:folks/main.dart';

void _useChinese(WidgetTester tester) {
  tester.platformDispatcher.localesTestValue = const [Locale('zh')];
  addTearDown(tester.platformDispatcher.clearLocalesTestValue);
}

/// 打开「我」Tab 里的某个设置入口（列表可能要滚一下）。
Future<void> _openSetting(WidgetTester tester, String label) async {
  // 底部导航「我」：没选中时是空心图标，已经在「我」就不用点了。
  final meTab = find.byIcon(Icons.person_outline);
  if (meTab.evaluate().isNotEmpty) {
    await tester.tap(meTab);
    await tester.pumpAndSettle();
  }
  await tester.scrollUntilVisible(find.text(label), 100,
      scrollable: find.byType(Scrollable).last);
  await tester.ensureVisible(find.text(label)); // 完整露出来，别点在边上
  await tester.pumpAndSettle();
  await tester.tap(find.text(label));
  await tester.pumpAndSettle();
}

/// 在数字键盘上依次点。
Future<void> _typePin(WidgetTester tester, String pin) async {
  for (final d in pin.split('')) {
    await tester.tap(find.text(d).last);
    await tester.pump();
  }
  await tester.pumpAndSettle();
}

void main() {
  testWidgets('应用锁：设 PIN 要输两次一致，锁屏输错计次，输对解锁回到原页面',
      (tester) async {
    _useChinese(tester);
    await tester.pumpWidget(const FolksApp());
    await tester.pumpAndSettle();
    await _openSetting(tester, '应用锁');

    await tester.tap(find.text('开启应用锁'));
    await tester.pumpAndSettle();
    expect(find.text('设置 4 位 PIN'), findsOneWidget);
    await _typePin(tester, '1234');
    expect(find.text('再输入一次'), findsOneWidget);
    await _typePin(tester, '1111'); // 两次不一样 → 重来
    expect(find.text('两次输入不一样，请重新设置'), findsOneWidget);
    await _typePin(tester, '1234');
    await _typePin(tester, '1234');
    expect(find.text('应用锁已开启'), findsOneWidget);
    expect(find.text('修改 PIN'), findsOneWidget);

    await tester.tap(find.text('现在锁定'));
    await tester.pumpAndSettle();
    expect(find.text('输入 PIN 解锁'), findsOneWidget);
    await _typePin(tester, '0000');
    expect(find.text('PIN 不对，还可以试 4 次'), findsOneWidget);
    await _typePin(tester, '1234');
    expect(find.text('输入 PIN 解锁'), findsNothing);
    expect(find.text('现在锁定'), findsOneWidget); // 回到锁之前的设置页
  });

  testWidgets('应用锁：连错 5 次冷却 30 秒；开了指纹，锁屏直接弹模拟验证',
      (tester) async {
    _useChinese(tester);
    await tester.pumpWidget(const FolksApp());
    await tester.pumpAndSettle();
    await _openSetting(tester, '应用锁');
    await tester.tap(find.text('开启应用锁'));
    await tester.pumpAndSettle();
    await _typePin(tester, '2468');
    await _typePin(tester, '2468');

    await tester.tap(find.text('现在锁定'));
    await tester.pumpAndSettle();
    for (var i = 0; i < 5; i++) {
      await _typePin(tester, '0000');
    }
    expect(find.textContaining('秒后再试'), findsOneWidget);
    await tester.pump(const Duration(seconds: 31));
    await tester.pumpAndSettle();
    expect(find.textContaining('秒后再试'), findsNothing);
    await _typePin(tester, '2468');

    await tester.tap(find.text('指纹 / 面容解锁'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('现在锁定'));
    await tester.pumpAndSettle();
    expect(find.text('模拟指纹验证'), findsOneWidget);
    await tester.tap(find.text('验证成功'));
    await tester.pumpAndSettle();
    expect(find.text('输入 PIN 解锁'), findsNothing);
  });

  testWidgets('备份：很久没备份会提醒；立即备份后提醒消失；恢复前要确认', (tester) async {
    _useChinese(tester);
    await tester.pumpWidget(const FolksApp());
    await tester.pumpAndSettle();
    await tester.tap(find.byIcon(Icons.person_outline));
    await tester.pumpAndSettle();
    expect(find.textContaining('上次备份：1个月前'), findsOneWidget); // 演示数据：40 天前
    await _openSetting(tester, '备份与导出');

    expect(find.textContaining('已经很久没备份了'), findsOneWidget);
    await tester.tap(find.text('立即备份'));
    await tester.pumpAndSettle();
    expect(find.text('备份已生成'), findsOneWidget);
    expect(find.textContaining('rel_backup_'), findsOneWidget);
    await tester.tap(find.text('分享…'));
    await tester.pumpAndSettle();
    expect(find.textContaining('演示'), findsOneWidget);
    expect(find.textContaining('已经很久没备份了'), findsNothing);
    expect(find.textContaining('上次备份：今天'), findsOneWidget);

    await tester.tap(find.text('从备份恢复'));
    await tester.pumpAndSettle();
    expect(find.text('用这份备份替换当前数据？'), findsOneWidget);
    await tester.tap(find.text('替换'));
    await tester.pumpAndSettle();
    expect(find.textContaining('才会真正恢复'), findsOneWidget);
  });

  testWidgets('关于：版本号、隐私说明、开源许可', (tester) async {
    _useChinese(tester);
    await tester.pumpWidget(const FolksApp());
    await tester.pumpAndSettle();
    await _openSetting(tester, '关于');
    expect(find.text('版本 1.0.0'), findsOneWidget);
    expect(find.text('所有数据只存在这台设备上，不会上传。'), findsOneWidget);
    await tester.tap(find.text('开源许可'));
    await tester.pumpAndSettle();
    expect(find.byType(LicensePage), findsOneWidget);
  });
}
