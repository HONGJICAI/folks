/// 集中式设计系统入口：「暖白」一套风格（浅色 + 深色）。
///
/// 气质：微暖的米白底、白色卡片 + 细描边、唯一的强调色是深绿；
/// 主按钮用近黑色。文案保持中性（生日、纪念日、忌日都不冒犯）。
///
/// 规矩：页面里**不要硬编码** `Color(0xFF...)`，一律走 `Theme.of(context)`，
/// 换皮只改这个文件。
library;

import 'package:flutter/material.dart';

class AppTheme {
  AppTheme._();

  /// 品牌主色：深绿。
  static const Color seed = Color(0xFF2F6B57);

  static ThemeData light() => _build(Brightness.light);
  static ThemeData dark() => _build(Brightness.dark);

  static ColorScheme _scheme(Brightness b) {
    final base = ColorScheme.fromSeed(seedColor: seed, brightness: b);
    if (b == Brightness.light) {
      return base.copyWith(
        primary: seed,
        onPrimary: Colors.white,
        primaryContainer: const Color(0xFFE8F0EC),
        onPrimaryContainer: const Color(0xFF1E4A3B),
        secondaryContainer: const Color(0xFFEFEDE7), // 标签、分段控件底
        onSecondaryContainer: const Color(0xFF45413B),
        surface: Colors.white, // 卡片
        onSurface: const Color(0xFF22201C),
        onSurfaceVariant: const Color(0xFF625E57),
        surfaceContainerLowest: const Color(0xFFF8F6F1), // 页面底色
        surfaceContainerLow: const Color(0xFFF3F1EB),
        surfaceContainer: const Color(0xFFEFEDE7),
        surfaceContainerHigh: const Color(0xFFEAE7E0),
        surfaceContainerHighest: const Color(0xFFE4E1D9),
        outline: const Color(0xFFC9C3B8), // 连线、较强的边
        outlineVariant: const Color(0xFFE6E2DA), // 卡片描边、分隔线
        inverseSurface: const Color(0xFF22201C), // 主按钮（近黑）
        onInverseSurface: Colors.white,
      );
    }
    return base.copyWith(
      primary: const Color(0xFF8CC7AF),
      onPrimary: const Color(0xFF0F2A21),
      primaryContainer: const Color(0xFF23403A),
      onPrimaryContainer: const Color(0xFFCFE6DC),
      secondaryContainer: const Color(0xFF2C2A26),
      onSecondaryContainer: const Color(0xFFD9D4CA),
      surface: const Color(0xFF211F1C),
      onSurface: const Color(0xFFECE8E1),
      onSurfaceVariant: const Color(0xFFA8A298),
      surfaceContainerLowest: const Color(0xFF171614),
      surfaceContainerLow: const Color(0xFF1C1A18),
      surfaceContainer: const Color(0xFF26241F),
      surfaceContainerHigh: const Color(0xFF2C2A26),
      surfaceContainerHighest: const Color(0xFF33302B),
      outline: const Color(0xFF5A564E),
      outlineVariant: const Color(0xFF3A3732),
      inverseSurface: const Color(0xFFECE8E1),
      onInverseSurface: const Color(0xFF22201C),
    );
  }

  static ThemeData _build(Brightness brightness) {
    final scheme = _scheme(brightness);
    final canvas = scheme.surfaceContainerLowest;
    final base = ThemeData(useMaterial3: true, colorScheme: scheme);
    const radius = 14.0;

    WidgetStateProperty<T> navState<T>(T selected, T other) =>
        WidgetStateProperty.resolveWith(
            (s) => s.contains(WidgetState.selected) ? selected : other);

    return base.copyWith(
      scaffoldBackgroundColor: canvas,
      textTheme: base.textTheme.copyWith(
        headlineSmall: base.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
        ),
        titleMedium: base.textTheme.titleMedium?.copyWith(
          fontWeight: FontWeight.w500,
        ),
        bodySmall: base.textTheme.bodySmall?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
      ),
      appBarTheme: AppBarTheme(
        centerTitle: false,
        backgroundColor: canvas,
        foregroundColor: scheme.onSurface,
        elevation: 0,
        scrolledUnderElevation: 0,
        titleTextStyle: base.textTheme.headlineSmall?.copyWith(
          fontWeight: FontWeight.w700,
          color: scheme.onSurface,
        ),
      ),
      cardTheme: CardThemeData(
        elevation: 0,
        color: scheme.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(radius),
          side: BorderSide(color: scheme.outlineVariant),
        ),
        margin: EdgeInsets.zero,
      ),
      dividerTheme: DividerThemeData(
        color: scheme.outlineVariant,
        thickness: 1,
        space: 1,
      ),
      listTileTheme: const ListTileThemeData(
        contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: scheme.secondaryContainer,
        // 从主题文字样式派生（带字体），别用裸 TextStyle。
        labelStyle: base.textTheme.labelMedium
            ?.copyWith(color: scheme.onSecondaryContainer, fontSize: 12),
        side: BorderSide.none,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 0),
      ),
      // 底部导航：白底、顶部细线；选中项只变绿加粗，不要药丸底。
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 68,
        indicatorColor: Colors.transparent,
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: navState(
          IconThemeData(color: scheme.primary),
          IconThemeData(color: scheme.onSurfaceVariant),
        ),
        labelTextStyle: navState(
          TextStyle(
              color: scheme.primary, fontSize: 12, fontWeight: FontWeight.w700),
          TextStyle(color: scheme.onSurfaceVariant, fontSize: 12),
        ),
      ),
      // 主操作按钮：近黑圆角方块。
      floatingActionButtonTheme: FloatingActionButtonThemeData(
        elevation: 2,
        highlightElevation: 4,
        backgroundColor: scheme.inverseSurface,
        foregroundColor: scheme.onInverseSurface,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(18)),
      ),
      segmentedButtonTheme: SegmentedButtonThemeData(
        style: ButtonStyle(
          backgroundColor: navState(scheme.primaryContainer, scheme.surface),
          foregroundColor:
              navState(scheme.onPrimaryContainer, scheme.onSurfaceVariant),
          side: WidgetStatePropertyAll(
              BorderSide(color: scheme.outlineVariant)),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide(color: scheme.outlineVariant),
        ),
        filled: true,
        fillColor: scheme.surface,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: canvas,
        surfaceTintColor: Colors.transparent,
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: canvas,
        surfaceTintColor: Colors.transparent,
      ),
    );
  }
}

/// 设计尺度（间距 / 圆角）的统一常量，避免页面里写魔法数字。
class Dim {
  Dim._();
  static const double gap = 12;
  static const double pad = 16;
  static const double radius = 12;

  /// 列表底部留白：给右下角悬浮按钮（FAB）让位，避免挡住最后一张卡片。
  static const double fabClearance = 88;
}
