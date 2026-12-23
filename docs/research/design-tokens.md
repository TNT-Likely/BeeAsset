# BeeAssets Design Tokens → Flutter Theme

**Source:** 设计稿 tokens（原始文件已不在仓库中）。可交互的浏览器还原稿见仓库根目录 `design/`；Flutter 实装见 `lib/theme/`。  
**Date:** 2026-04-23  
**Aesthetic:** Warm black canvas + honey yellow accents + crisp data-forward typography

---

## 1. Color Mapping: Web Tokens → Flutter ColorScheme

| Token Name | Dark Mode | Light Mode | Flutter Slot | Purpose |
|---|---|---|---|---|
| `bg` | `#0E0E0C` | `#FBF8EF` | `surface` | App background |
| `surface` | `#171714` | `#FFFFFF` | `surfaceContainerLow` | Card/container base |
| `surface2` | `#1F1F1B` | `#F2EEE2` | `surfaceContainer` | Raised surface |
| `surface3` | `#2A2A25` | `#E8E3D3` | `surfaceContainerHigh` | Hover/elevated state |
| `border` | `#2A2924` | `#E6E1D1` | (custom) | Default border color |
| `borderHi` | `#3A382F` | `#D4CDB8` | (custom) | Prominent border |
| `hairline` | `rgba(255,220,120,0.08)` | `rgba(0,0,0,0.06)` | (custom) | Subtle divider |
| `ink` | `#F7F4EA` | `#1A1713` | `onSurface` | Primary text |
| `ink2` | `#D9D4C2` | `#3D362A` | (custom) | Secondary text |
| `ink3` | `#9B9787` | `#7A7465` | `onSurfaceVariant` | Tertiary text (muted) |
| `ink4` | `#6A6758` | `#ACA593` | (custom) | Quaternary text |
| `honey` | `#F7C23B` | `#E3A614` | `primary` | Brand accent (bees yellow) |
| `honeyDeep` | `#E39A12` | `#B27B00` | `primaryContainer` | Pressed/hover state |
| `honeySoft` | `#FCE69A` | `#FCE69A` | (custom) | Light tint |
| `honeyInk` | `#2A1F03` | `#2A1F03` | `onPrimary` | Text ON honey bg |
| `green` | `#4ED8A1` | `#2FAE6F` | (custom) | Up/positive ↑ |
| `red` | `#F06A5A` | `#D9543C` | (custom) | Down/negative ↓ |
| `blue` | `#6AB5E8` | `#2F7FC8` | `tertiary` | Info/secondary action |
| `violet` | `#B49CFF` | `#7B63DA` | (custom) | Secondary accent |
| `pink` | `#F09DC8` | `#C85A8E` | (custom) | Accent variant |
| `light` | `#F7F4EA` | `#1A1713` | (contrast pair) | Inverse bg |
| `lightInk` | `#1A1713` | `#FBF8EF` | (contrast pair) | Inverse text |

---

## 2. Complete Dart Theme Code

```dart
import 'package:flutter/material.dart';

/// BeeAssets color palette — honey yellow + graphite theme
class AppColors {
  // Dark theme surfaces
  static const Color bgDark = Color(0xFF0E0E0C);
  static const Color surfaceDark = Color(0xFF171714);
  static const Color surface2Dark = Color(0xFF1F1F1B);
  static const Color surface3Dark = Color(0xFF2A2A25);
  
  // Dark theme ink (text)
  static const Color inkDark = Color(0xFFF7F4EA);
  static const Color ink2Dark = Color(0xFFD9D4C2);
  static const Color ink3Dark = Color(0xFF9B9787);
  static const Color ink4Dark = Color(0xFF6A6758);
  
  // Light theme surfaces
  static const Color bgLight = Color(0xFFFBF8EF);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surface2Light = Color(0xFFF2EEE2);
  static const Color surface3Light = Color(0xFFE8E3D3);
  
  // Light theme ink (text)
  static const Color inkLight = Color(0xFF1A1713);
  static const Color ink2Light = Color(0xFF3D362A);
  static const Color ink3Light = Color(0xFF7A7465);
  static const Color ink4Light = Color(0xFFACA593);
  
  // Accent colors — honey system
  static const Color honey = Color(0xFFF7C23B);
  static const Color honeyDark = Color(0xFFE39A12);
  static const Color honeyDeep = Color(0xFFE39A12);
  static const Color honeySoft = Color(0xFFFCE69A);
  static const Color honeyInk = Color(0xFF2A1F03);
  
  // Data accent colors
  static const Color green = Color(0xFF4ED8A1); // Dark mode up
  static const Color greenLight = Color(0xFF2FAE6F);
  static const Color red = Color(0xFFF06A5A); // Dark mode down
  static const Color redLight = Color(0xFFD9543C);
  static const Color blue = Color(0xFF6AB5E8); // Dark mode info
  static const Color blueLight = Color(0xFF2F7FC8);
  static const Color violet = Color(0xFFB49CFF);
  static const Color violetLight = Color(0xFF7B63DA);
  static const Color pink = Color(0xFFF09DC8);
  static const Color pinkLight = Color(0xFFC85A8E);
  
  // Borders & dividers
  static const Color borderDark = Color(0xFF2A2924);
  static const Color borderHiDark = Color(0xFF3A382F);
  static const Color borderLight = Color(0xFFE6E1D1);
  static const Color borderHiLight = Color(0xFFD4CDB8);
  
  // Hairlines (dividers, subtle borders)
  static const Color hairlineDark = Color.fromRGBO(255, 220, 120, 0.08);
  static const Color hairlineLight = Color.fromRGBO(0, 0, 0, 0.06);
}

/// Dark theme — deep graphite + honey
final ThemeData darkTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.dark,
  
  // Color scheme anchored on Material Design 3
  colorScheme: ColorScheme.dark(
    surface: AppColors.bgDark,
    onSurface: AppColors.inkDark,
    surfaceContainerLow: AppColors.surfaceDark,
    surfaceContainer: AppColors.surface2Dark,
    surfaceContainerHigh: AppColors.surface3Dark,
    primary: AppColors.honey,
    onPrimary: AppColors.honeyInk,
    primaryContainer: AppColors.honeyDeep,
    onPrimaryContainer: AppColors.honeyInk,
    secondary: AppColors.violet,
    onSecondary: Colors.white,
    secondaryContainer: Color.fromARGB(255, 110, 94, 165),
    onSecondaryContainer: Colors.white,
    tertiary: AppColors.blue,
    onTertiary: Colors.white,
    tertiaryContainer: Color.fromARGB(255, 67, 120, 160),
    onTertiaryContainer: Colors.white,
    error: AppColors.red,
    onError: Colors.white,
    errorContainer: Color.fromARGB(255, 160, 80, 65),
    onErrorContainer: Colors.white,
    outline: AppColors.borderDark,
    outlineVariant: AppColors.hairlineDark,
    scrim: Colors.black,
  ),
  
  scaffoldBackgroundColor: AppColors.bgDark,
  
  // Typography — Geist (sans), Instrument Serif (display), Geist Mono (monospace)
  textTheme: const TextTheme(
    displayLarge: TextStyle(
      fontFamily: 'Instrument Serif',
      fontSize: 32,
      fontWeight: FontWeight.w400,
      height: 1.2,
      letterSpacing: -0.02,
      color: AppColors.inkDark,
    ),
    displayMedium: TextStyle(
      fontFamily: 'Instrument Serif',
      fontSize: 28,
      fontWeight: FontWeight.w400,
      height: 1.25,
      letterSpacing: -0.02,
      color: AppColors.inkDark,
    ),
    headlineLarge: TextStyle(
      fontFamily: 'Geist',
      fontSize: 24,
      fontWeight: FontWeight.w600,
      height: 1.3,
      letterSpacing: -0.01,
      color: AppColors.inkDark,
    ),
    headlineMedium: TextStyle(
      fontFamily: 'Geist',
      fontSize: 20,
      fontWeight: FontWeight.w600,
      height: 1.35,
      letterSpacing: -0.01,
      color: AppColors.inkDark,
    ),
    headlineSmall: TextStyle(
      fontFamily: 'Geist',
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.4,
      letterSpacing: -0.01,
      color: AppColors.inkDark,
    ),
    titleLarge: TextStyle(
      fontFamily: 'Geist',
      fontSize: 20,
      fontWeight: FontWeight.w500,
      height: 1.35,
      letterSpacing: -0.01,
      color: AppColors.inkDark,
    ),
    titleMedium: TextStyle(
      fontFamily: 'Geist',
      fontSize: 16,
      fontWeight: FontWeight.w500,
      height: 1.4,
      letterSpacing: -0.01,
      color: AppColors.inkDark,
    ),
    titleSmall: TextStyle(
      fontFamily: 'Geist',
      fontSize: 14,
      fontWeight: FontWeight.w500,
      height: 1.4,
      letterSpacing: -0.01,
      color: AppColors.inkDark,
    ),
    bodyLarge: TextStyle(
      fontFamily: 'Geist',
      fontSize: 16,
      fontWeight: FontWeight.w400,
      height: 1.5,
      letterSpacing: -0.01,
      color: AppColors.inkDark,
    ),
    bodyMedium: TextStyle(
      fontFamily: 'Geist',
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.5,
      letterSpacing: -0.01,
      color: AppColors.inkDark,
    ),
    bodySmall: TextStyle(
      fontFamily: 'Geist',
      fontSize: 12,
      fontWeight: FontWeight.w400,
      height: 1.5,
      letterSpacing: -0.01,
      color: AppColors.ink3Dark,
    ),
    labelLarge: TextStyle(
      fontFamily: 'Geist',
      fontSize: 14,
      fontWeight: FontWeight.w500,
      height: 1.4,
      letterSpacing: -0.01,
      color: AppColors.inkDark,
    ),
    labelMedium: TextStyle(
      fontFamily: 'Geist',
      fontSize: 12,
      fontWeight: FontWeight.w500,
      height: 1.4,
      letterSpacing: -0.01,
      color: AppColors.ink2Dark,
    ),
    labelSmall: TextStyle(
      fontFamily: 'Geist',
      fontSize: 11,
      fontWeight: FontWeight.w500,
      height: 1.4,
      letterSpacing: 0.01,
      color: AppColors.ink3Dark,
    ),
  ),
  
  // Button styles
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.honey,
      foregroundColor: AppColors.honeyInk,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 0,
      textStyle: const TextStyle(
        fontFamily: 'Geist',
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.01,
      ),
    ),
  ),
  
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: AppColors.honey,
      foregroundColor: AppColors.honeyInk,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: const TextStyle(
        fontFamily: 'Geist',
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.01,
      ),
    ),
  ),
  
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.honey,
      side: const BorderSide(color: AppColors.borderDark, width: 1),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: const TextStyle(
        fontFamily: 'Geist',
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.01,
      ),
    ),
  ),
  
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: AppColors.honey,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      textStyle: const TextStyle(
        fontFamily: 'Geist',
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.01,
      ),
    ),
  ),
  
  // Card styling
  cardTheme: CardTheme(
    color: AppColors.surfaceDark,
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    margin: const EdgeInsets.all(0),
  ),
  
  // Input decoration
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: AppColors.surface2Dark,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.borderDark, width: 1),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.borderDark, width: 1),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.honey, width: 2),
    ),
    hintStyle: const TextStyle(color: AppColors.ink3Dark),
    labelStyle: const TextStyle(color: AppColors.ink2Dark),
  ),
  
  // App bar
  appBarTheme: const AppBarTheme(
    backgroundColor: AppColors.bgDark,
    foregroundColor: AppColors.inkDark,
    elevation: 0,
    centerTitle: false,
    titleTextStyle: TextStyle(
      fontFamily: 'Geist',
      fontSize: 18,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.01,
      color: AppColors.inkDark,
    ),
  ),
  
  // Bottom navigation
  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
    backgroundColor: AppColors.surfaceDark,
    selectedItemColor: AppColors.honey,
    unselectedItemColor: AppColors.ink3Dark,
    elevation: 0,
    type: BottomNavigationBarType.fixed,
  ),
  
  // Divider
  dividerTheme: const DividerThemeData(
    color: AppColors.borderDark,
    thickness: 1,
    space: 16,
  ),
  
  // Extensions for custom colors
  extensions: [
    _BeeColorExtension(
      green: AppColors.green,
      red: AppColors.red,
      blue: AppColors.blue,
      violet: AppColors.violet,
      pink: AppColors.pink,
      honeySoft: AppColors.honeySoft,
      ink4: AppColors.ink4Dark,
      border: AppColors.borderDark,
      borderHi: AppColors.borderHiDark,
      hairline: AppColors.hairlineDark,
    ),
  ],
);

/// Light theme — cream bg + muted honey
final ThemeData lightTheme = ThemeData(
  useMaterial3: true,
  brightness: Brightness.light,
  
  colorScheme: ColorScheme.light(
    surface: AppColors.bgLight,
    onSurface: AppColors.inkLight,
    surfaceContainerLow: AppColors.surfaceLight,
    surfaceContainer: AppColors.surface2Light,
    surfaceContainerHigh: AppColors.surface3Light,
    primary: AppColors.honeyDark,
    onPrimary: AppColors.honeyInk,
    primaryContainer: Color.fromARGB(255, 240, 200, 100),
    onPrimaryContainer: AppColors.honeyInk,
    secondary: AppColors.violetLight,
    onSecondary: Colors.white,
    secondaryContainer: Color.fromARGB(255, 220, 210, 240),
    onSecondaryContainer: AppColors.inkLight,
    tertiary: AppColors.blueLight,
    onTertiary: Colors.white,
    tertiaryContainer: Color.fromARGB(255, 200, 230, 250),
    onTertiaryContainer: AppColors.inkLight,
    error: AppColors.redLight,
    onError: Colors.white,
    errorContainer: Color.fromARGB(255, 245, 210, 200),
    onErrorContainer: AppColors.inkLight,
    outline: AppColors.borderLight,
    outlineVariant: AppColors.hairlineLight,
    scrim: Colors.black,
  ),
  
  scaffoldBackgroundColor: AppColors.bgLight,
  
  textTheme: const TextTheme(
    displayLarge: TextStyle(
      fontFamily: 'Instrument Serif',
      fontSize: 32,
      fontWeight: FontWeight.w400,
      height: 1.2,
      letterSpacing: -0.02,
      color: AppColors.inkLight,
    ),
    displayMedium: TextStyle(
      fontFamily: 'Instrument Serif',
      fontSize: 28,
      fontWeight: FontWeight.w400,
      height: 1.25,
      letterSpacing: -0.02,
      color: AppColors.inkLight,
    ),
    headlineLarge: TextStyle(
      fontFamily: 'Geist',
      fontSize: 24,
      fontWeight: FontWeight.w600,
      height: 1.3,
      letterSpacing: -0.01,
      color: AppColors.inkLight,
    ),
    headlineMedium: TextStyle(
      fontFamily: 'Geist',
      fontSize: 20,
      fontWeight: FontWeight.w600,
      height: 1.35,
      letterSpacing: -0.01,
      color: AppColors.inkLight,
    ),
    headlineSmall: TextStyle(
      fontFamily: 'Geist',
      fontSize: 16,
      fontWeight: FontWeight.w600,
      height: 1.4,
      letterSpacing: -0.01,
      color: AppColors.inkLight,
    ),
    titleLarge: TextStyle(
      fontFamily: 'Geist',
      fontSize: 20,
      fontWeight: FontWeight.w500,
      height: 1.35,
      letterSpacing: -0.01,
      color: AppColors.inkLight,
    ),
    titleMedium: TextStyle(
      fontFamily: 'Geist',
      fontSize: 16,
      fontWeight: FontWeight.w500,
      height: 1.4,
      letterSpacing: -0.01,
      color: AppColors.inkLight,
    ),
    titleSmall: TextStyle(
      fontFamily: 'Geist',
      fontSize: 14,
      fontWeight: FontWeight.w500,
      height: 1.4,
      letterSpacing: -0.01,
      color: AppColors.inkLight,
    ),
    bodyLarge: TextStyle(
      fontFamily: 'Geist',
      fontSize: 16,
      fontWeight: FontWeight.w400,
      height: 1.5,
      letterSpacing: -0.01,
      color: AppColors.inkLight,
    ),
    bodyMedium: TextStyle(
      fontFamily: 'Geist',
      fontSize: 14,
      fontWeight: FontWeight.w400,
      height: 1.5,
      letterSpacing: -0.01,
      color: AppColors.inkLight,
    ),
    bodySmall: TextStyle(
      fontFamily: 'Geist',
      fontSize: 12,
      fontWeight: FontWeight.w400,
      height: 1.5,
      letterSpacing: -0.01,
      color: AppColors.ink3Light,
    ),
    labelLarge: TextStyle(
      fontFamily: 'Geist',
      fontSize: 14,
      fontWeight: FontWeight.w500,
      height: 1.4,
      letterSpacing: -0.01,
      color: AppColors.inkLight,
    ),
    labelMedium: TextStyle(
      fontFamily: 'Geist',
      fontSize: 12,
      fontWeight: FontWeight.w500,
      height: 1.4,
      letterSpacing: -0.01,
      color: AppColors.ink2Light,
    ),
    labelSmall: TextStyle(
      fontFamily: 'Geist',
      fontSize: 11,
      fontWeight: FontWeight.w500,
      height: 1.4,
      letterSpacing: 0.01,
      color: AppColors.ink3Light,
    ),
  ),
  
  elevatedButtonTheme: ElevatedButtonThemeData(
    style: ElevatedButton.styleFrom(
      backgroundColor: AppColors.honeyDark,
      foregroundColor: AppColors.honeyInk,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      elevation: 0,
      textStyle: const TextStyle(
        fontFamily: 'Geist',
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.01,
      ),
    ),
  ),
  
  filledButtonTheme: FilledButtonThemeData(
    style: FilledButton.styleFrom(
      backgroundColor: AppColors.honeyDark,
      foregroundColor: AppColors.honeyInk,
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: const TextStyle(
        fontFamily: 'Geist',
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.01,
      ),
    ),
  ),
  
  outlinedButtonTheme: OutlinedButtonThemeData(
    style: OutlinedButton.styleFrom(
      foregroundColor: AppColors.honeyDark,
      side: const BorderSide(color: AppColors.borderLight, width: 1),
      padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      textStyle: const TextStyle(
        fontFamily: 'Geist',
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.01,
      ),
    ),
  ),
  
  textButtonTheme: TextButtonThemeData(
    style: TextButton.styleFrom(
      foregroundColor: AppColors.honeyDark,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      textStyle: const TextStyle(
        fontFamily: 'Geist',
        fontSize: 14,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.01,
      ),
    ),
  ),
  
  cardTheme: CardTheme(
    color: AppColors.surfaceLight,
    elevation: 0,
    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
    margin: const EdgeInsets.all(0),
  ),
  
  inputDecorationTheme: InputDecorationTheme(
    filled: true,
    fillColor: AppColors.surface2Light,
    contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
    border: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.borderLight, width: 1),
    ),
    enabledBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.borderLight, width: 1),
    ),
    focusedBorder: OutlineInputBorder(
      borderRadius: BorderRadius.circular(8),
      borderSide: const BorderSide(color: AppColors.honeyDark, width: 2),
    ),
    hintStyle: const TextStyle(color: AppColors.ink3Light),
    labelStyle: const TextStyle(color: AppColors.ink2Light),
  ),
  
  appBarTheme: const AppBarTheme(
    backgroundColor: AppColors.bgLight,
    foregroundColor: AppColors.inkLight,
    elevation: 0,
    centerTitle: false,
    titleTextStyle: TextStyle(
      fontFamily: 'Geist',
      fontSize: 18,
      fontWeight: FontWeight.w600,
      letterSpacing: -0.01,
      color: AppColors.inkLight,
    ),
  ),
  
  bottomNavigationBarTheme: const BottomNavigationBarThemeData(
    backgroundColor: AppColors.surfaceLight,
    selectedItemColor: AppColors.honeyDark,
    unselectedItemColor: AppColors.ink3Light,
    elevation: 0,
    type: BottomNavigationBarType.fixed,
  ),
  
  dividerTheme: const DividerThemeData(
    color: AppColors.borderLight,
    thickness: 1,
    space: 16,
  ),
  
  extensions: [
    _BeeColorExtension(
      green: AppColors.greenLight,
      red: AppColors.redLight,
      blue: AppColors.blueLight,
      violet: AppColors.violetLight,
      pink: AppColors.pinkLight,
      honeySoft: AppColors.honeySoft,
      ink4: AppColors.ink4Light,
      border: AppColors.borderLight,
      borderHi: AppColors.borderHiLight,
      hairline: AppColors.hairlineLight,
    ),
  ],
);

// BorderRadius constants
class AppRadius {
  static const double r1 = 8;
  static const double r2 = 12;
  static const double r3 = 16;
  static const double r4 = 20;
  static const double r5 = 28;
}

// Shortcuts
class AppBorderRadius {
  static final BorderRadius r1 = BorderRadius.circular(AppRadius.r1);
  static final BorderRadius r2 = BorderRadius.circular(AppRadius.r2);
  static final BorderRadius r3 = BorderRadius.circular(AppRadius.r3);
  static final BorderRadius r4 = BorderRadius.circular(AppRadius.r4);
  static final BorderRadius r5 = BorderRadius.circular(AppRadius.r5);
}

// Custom color extension for theme
class _BeeColorExtension extends ThemeExtension<_BeeColorExtension> {
  final Color green;
  final Color red;
  final Color blue;
  final Color violet;
  final Color pink;
  final Color honeySoft;
  final Color ink4;
  final Color border;
  final Color borderHi;
  final Color hairline;
  
  _BeeColorExtension({
    required this.green,
    required this.red,
    required this.blue,
    required this.violet,
    required this.pink,
    required this.honeySoft,
    required this.ink4,
    required this.border,
    required this.borderHi,
    required this.hairline,
  });
  
  @override
  ThemeExtension<_BeeColorExtension> copyWith({
    Color? green,
    Color? red,
    Color? blue,
    Color? violet,
    Color? pink,
    Color? honeySoft,
    Color? ink4,
    Color? border,
    Color? borderHi,
    Color? hairline,
  }) {
    return _BeeColorExtension(
      green: green ?? this.green,
      red: red ?? this.red,
      blue: blue ?? this.blue,
      violet: violet ?? this.violet,
      pink: pink ?? this.pink,
      honeySoft: honeySoft ?? this.honeySoft,
      ink4: ink4 ?? this.ink4,
      border: border ?? this.border,
      borderHi: borderHi ?? this.borderHi,
      hairline: hairline ?? this.hairline,
    );
  }
  
  @override
  ThemeExtension<_BeeColorExtension> lerp(
    ThemeExtension<_BeeColorExtension>? other,
    double t,
  ) {
    if (other is! _BeeColorExtension) return this;
    return _BeeColorExtension(
      green: Color.lerp(green, other.green, t)!,
      red: Color.lerp(red, other.red, t)!,
      blue: Color.lerp(blue, other.blue, t)!,
      violet: Color.lerp(violet, other.violet, t)!,
      pink: Color.lerp(pink, other.pink, t)!,
      honeySoft: Color.lerp(honeySoft, other.honeySoft, t)!,
      ink4: Color.lerp(ink4, other.ink4, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderHi: Color.lerp(borderHi, other.borderHi, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
    );
  }
}

// Accessor for custom colors in theme
extension BeeColorX on BuildContext {
  _BeeColorExtension get beeColors {
    return Theme.of(this).extension<_BeeColorExtension>()!;
  }
}
```

---

## 3. Animation Curves

```dart
/// Easing functions — mapped from CSS cubic-bezier to Flutter Curves
class AppCurves {
  // Primary easing — bouncy, friendly (used in tap, hover)
  // css: cubic-bezier(0.32, 0.72, 0.24, 1)
  static const Cubic ease = Cubic(0.32, 0.72, 0.24, 1.0);
  
  // Exit easing — snappy, accelerating
  // css: cubic-bezier(0.16, 1, 0.3, 1)
  static const Cubic easeOut = Cubic(0.16, 1.0, 0.3, 1.0);
  
  // Standard durations
  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 200);
  static const Duration slow = Duration(milliseconds: 300);
  static const Duration verySlow = Duration(milliseconds: 600);
}

// Usage: `ScaleTransition(scale: ..., curve: AppCurves.ease)`
// Animations: tap (scale 0.97 + opacity), transition (color/bg), shimmer (1.6s loop)
```

---

## 4. Migration Notes: Web → Flutter

**Web Features NOT Directly Ported (≤10 items):**

1. **CSS Backdrop Filter** (`backdrop-filter: blur()`) — Flutter equivalent: `BackdropFilter` + `ImageFilter.blur()` (more expensive)
2. **Linear Gradient Overlays** (layered `linear-gradient`) — use `ShaderMask` or nested `Container` + `Opacity`
3. **Font Smooth** (`-webkit-font-smoothing`) — handled by Flutter's native text rendering
4. **Custom Scrollbar Styling** (`scrollbar-width: none`) — use `ScrollBehavior` or `Theme.of().scrollbarTheme`
5. **CSS `@keyframes` Animations** (shimmer, pulse, slide-in) — migrate to `AnimationController` + `Tween`
6. **Letter Spacing Edge Cases** (`-0.02em`) — scale based on device, not absolute pixels
7. **Text Variant Numeric** (`font-variant-numeric: tabular-nums`) — use `fontVariations` in `TextStyle`
8. **Box Shadow Stacking** (multiple shadows) — use `BoxShadow` list in `Container.decoration`
9. **Hover States** (`:active`, `:hover`) — implement via `GestureDetector` or `Material` states
10. **Dynamic Theme Injection** via JS — handled by Flutter's `ThemeMode` provider pattern

**Best Practices:**
- Use `pubspec.yaml` to load Google Fonts: `google_fonts: ^x.x.x`
- Wrap app root in `Theme(data: darkTheme/lightTheme, child: ...)`
- Access colors via `Theme.of(context).colorScheme.primary`, custom via `context.beeColors.green`
- Implement dark/light toggle via `Provider` or `ValueNotifier` + `ThemeMode`

---

## 5. Usage Example

```dart
// In main.dart
import 'package:flutter/material.dart';
import 'theme/app_theme.dart';

void main() {
  runApp(const BeeAsset());
}

class BeeAsset extends StatefulWidget {
  const BeeAsset({Key? key}) : super(key: key);
  
  @override
  State<BeeAsset> createState() => _BeeAssetState();
}

class _BeeAssetState extends State<BeeAsset> {
  ThemeMode _themeMode = ThemeMode.dark;
  
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BeeAsset',
      themeMode: _themeMode,
      theme: lightTheme,
      darkTheme: darkTheme,
      home: const DashboardScreen(),
    );
  }
}

// Toggle theme
_themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
setState(() {});

// Use colors in widgets
final colors = Theme.of(context).colorScheme;
Container(
  color: colors.surface,
  child: Text(
    'Total Assets',
    style: Theme.of(context).textTheme.headlineMedium,
  ),
)

// Use custom data color (green for up, red for down)
final beeColors = context.beeColors;
Text('+2.34%', style: TextStyle(color: beeColors.green));
```

---

**End of design tokens documentation**
