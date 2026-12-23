// 主题构建器 —— 根据当前 accent palette 构建 light / dark ThemeData。
//
// 用法（见 theme_providers.dart）：
//   final theme = buildLightTheme(palette);
//   MaterialApp(theme: theme, ...);
//
// 字体 W2-1 暂用系统字体（降低启动依赖）；W2-2 改为 Geist / Instrument Serif（Google Fonts）。

import 'package:flutter/material.dart';

import 'accent_palettes.dart';
import 'app_colors.dart';
import 'bee_color_tokens.dart';

ThemeData buildDarkTheme(BeeAccentPalette palette, {bool redUp = false}) {
  final scheme = ColorScheme.dark(
    brightness: Brightness.dark,
    surface: AppColors.bgDark,
    onSurface: AppColors.inkDark,
    surfaceContainerLow: AppColors.surfaceDark,
    surfaceContainer: AppColors.surface2Dark,
    surfaceContainerHigh: AppColors.surface3Dark,
    primary: palette.primary,
    onPrimary: palette.onPrimary,
    primaryContainer: palette.primary.withValues(alpha: 0.18),
    onPrimaryContainer: palette.primary,
    secondary: AppColors.violet,
    onSecondary: Colors.white,
    tertiary: AppColors.blue,
    onTertiary: Colors.white,
    error: AppColors.red,
    onError: Colors.white,
    outline: AppColors.borderDark,
    outlineVariant: AppColors.hairlineDark,
  );

  return _buildBase(
    brightness: Brightness.dark,
    scheme: scheme,
    scaffoldBg: AppColors.bgDark,
    beeColors: BeeColors.dark(redUp: redUp).copyWith(honey: palette.primary),
  );
}

ThemeData buildLightTheme(BeeAccentPalette palette, {bool redUp = false}) {
  final scheme = ColorScheme.light(
    brightness: Brightness.light,
    surface: AppColors.bgLight,
    onSurface: AppColors.inkLight,
    surfaceContainerLow: AppColors.surfaceLight,
    surfaceContainer: AppColors.surface2Light,
    surfaceContainerHigh: AppColors.surface3Light,
    primary: palette.primaryLight,
    onPrimary: palette.onPrimary,
    primaryContainer: palette.primaryLight.withValues(alpha: 0.14),
    onPrimaryContainer: palette.primaryLight,
    secondary: AppColors.violetLight,
    onSecondary: Colors.white,
    tertiary: AppColors.blueLight,
    onTertiary: Colors.white,
    error: AppColors.redLight,
    onError: Colors.white,
    outline: AppColors.borderLight,
    outlineVariant: AppColors.hairlineLight,
  );

  return _buildBase(
    brightness: Brightness.light,
    scheme: scheme,
    scaffoldBg: AppColors.bgLight,
    beeColors:
        BeeColors.light(redUp: redUp).copyWith(honey: palette.primaryLight),
  );
}

ThemeData _buildBase({
  required Brightness brightness,
  required ColorScheme scheme,
  required Color scaffoldBg,
  required BeeColors beeColors,
}) {
  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: scaffoldBg,
    fontFamily: null, // W2-2 引入 Geist
    extensions: <ThemeExtension<dynamic>>[beeColors],
    textTheme: _textTheme(scheme),
    cardTheme: CardThemeData(
      elevation: 0,
      color: scheme.surfaceContainerLow,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(BeeRadius.r3),
        side: BorderSide(color: beeColors.border),
      ),
      margin: EdgeInsets.zero,
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: scheme.primary,
        foregroundColor: scheme.onPrimary,
        textStyle: const TextStyle(fontSize: 15, fontWeight: FontWeight.w600),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(BeeRadius.r2),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: BeeSpacing.xl,
          vertical: BeeSpacing.md,
        ),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: scheme.onSurface,
        side: BorderSide(color: beeColors.border),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(BeeRadius.r2),
        ),
        padding: const EdgeInsets.symmetric(
          horizontal: BeeSpacing.xl,
          vertical: BeeSpacing.md,
        ),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(
        foregroundColor: scheme.primary,
        textStyle: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600),
      ),
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: beeColors.surface2,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(BeeRadius.r2),
        borderSide: BorderSide(color: beeColors.border),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(BeeRadius.r2),
        borderSide: BorderSide(color: beeColors.border),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(BeeRadius.r2),
        borderSide: BorderSide(color: scheme.primary, width: 1.5),
      ),
    ),
    dividerTheme: DividerThemeData(
      color: beeColors.hairline,
      thickness: 0.5,
      space: 0.5,
    ),
    appBarTheme: AppBarTheme(
      backgroundColor: scaffoldBg,
      foregroundColor: scheme.onSurface,
      elevation: 0,
      centerTitle: false,
      surfaceTintColor: Colors.transparent,
    ),
    snackBarTheme: SnackBarThemeData(
      backgroundColor: scheme.surfaceContainerHigh,
      contentTextStyle: TextStyle(color: scheme.onSurface, fontSize: 14),
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(BeeRadius.r2),
      ),
    ),
  );
}

TextTheme _textTheme(ColorScheme scheme) {
  // W2-1 精简版：只定义常用的几级，其余走 Material 默认。
  // W2-2 会按 design-tokens.md 扩展全 12 级 + 字体。
  final baseColor = scheme.onSurface;
  return TextTheme(
    displayLarge: TextStyle(
      fontSize: 44,
      fontWeight: FontWeight.w700,
      height: 1.1,
      letterSpacing: -1.5,
      color: baseColor,
    ),
    displayMedium: TextStyle(
      fontSize: 32,
      fontWeight: FontWeight.w700,
      height: 1.15,
      letterSpacing: -1.0,
      color: baseColor,
    ),
    headlineMedium: TextStyle(
      fontSize: 22,
      fontWeight: FontWeight.w700,
      color: baseColor,
    ),
    titleLarge: TextStyle(
      fontSize: 17,
      fontWeight: FontWeight.w600,
      color: baseColor,
    ),
    titleMedium: TextStyle(
      fontSize: 15,
      fontWeight: FontWeight.w600,
      color: baseColor,
    ),
    bodyLarge: TextStyle(
      fontSize: 15,
      height: 1.5,
      color: baseColor,
    ),
    bodyMedium: TextStyle(
      fontSize: 13.5,
      height: 1.5,
      color: baseColor,
    ),
    bodySmall: TextStyle(
      fontSize: 12,
      color: baseColor,
    ),
    labelSmall: TextStyle(
      fontSize: 11,
      letterSpacing: 0.4,
      color: baseColor,
    ),
  );
}
