// Bee 色彩 Token 扩展 —— 业务代码访问颜色的唯一入口。
//
// 在 Widget 里：
//   final colors = context.beeColors;
//   Container(color: colors.surface, child: Text(..., style: TextStyle(color: colors.ink)));
//
// 深色/浅色模式自动切换，不需要 if(isDark) 判断。

import 'package:flutter/material.dart';

import 'app_colors.dart';

/// ThemeExtension 承载所有语义化颜色，在 lightTheme / darkTheme 里各注入一份。
@immutable
class BeeColors extends ThemeExtension<BeeColors> {
  // ─── Surfaces (ink 的背面) ───
  final Color bg;
  final Color surface;
  final Color surface2;
  final Color surface3;

  // ─── Ink (文字/图标层级) ───
  final Color ink;
  final Color ink2;
  final Color ink3;
  final Color ink4;

  // ─── Borders ───
  final Color border;
  final Color borderHi;
  final Color hairline;

  // ─── Accents（品牌色 + 数据色）───
  final Color honey;
  final Color honeyDeep;
  final Color honeySoft;
  final Color honeyInk;

  final Color green; // 品牌数据色（不因涨跌方案变；如资产 tint / chip 背景）
  final Color red; // 品牌数据色（同上）
  final Color blue;
  final Color violet;
  final Color pink;

  /// 涨色 —— 随 `priceColorScheme` 切换：红涨绿跌方案下 = red；绿涨红跌下 = green。
  /// 只有涨跌语义的地方用（holding tile 涨跌色 / chart accent / 今日涨幅）。
  final Color gain;

  /// 跌色 —— 同 gain 的对立。
  final Color loss;

  const BeeColors({
    required this.bg,
    required this.surface,
    required this.surface2,
    required this.surface3,
    required this.ink,
    required this.ink2,
    required this.ink3,
    required this.ink4,
    required this.border,
    required this.borderHi,
    required this.hairline,
    required this.honey,
    required this.honeyDeep,
    required this.honeySoft,
    required this.honeyInk,
    required this.green,
    required this.red,
    required this.blue,
    required this.violet,
    required this.pink,
    required this.gain,
    required this.loss,
  });

  /// 构造深色/浅色 BeeColors，并按 `redUp` 决定涨跌色映射。
  /// buildLightTheme / buildDarkTheme 用这个。
  factory BeeColors.dark({required bool redUp}) => BeeColors(
        bg: AppColors.bgDark,
        surface: AppColors.surfaceDark,
        surface2: AppColors.surface2Dark,
        surface3: AppColors.surface3Dark,
        ink: AppColors.inkDark,
        ink2: AppColors.ink2Dark,
        ink3: AppColors.ink3Dark,
        ink4: AppColors.ink4Dark,
        border: AppColors.borderDark,
        borderHi: AppColors.borderHiDark,
        hairline: AppColors.hairlineDark,
        honey: AppColors.honey,
        honeyDeep: AppColors.honeyDeep,
        honeySoft: AppColors.honeySoft,
        honeyInk: AppColors.honeyInk,
        green: AppColors.green,
        red: AppColors.red,
        blue: AppColors.blue,
        violet: AppColors.violet,
        pink: AppColors.pink,
        gain: redUp ? AppColors.red : AppColors.green,
        loss: redUp ? AppColors.green : AppColors.red,
      );

  factory BeeColors.light({required bool redUp}) => BeeColors(
        bg: AppColors.bgLight,
        surface: AppColors.surfaceLight,
        surface2: AppColors.surface2Light,
        surface3: AppColors.surface3Light,
        ink: AppColors.inkLight,
        ink2: AppColors.ink2Light,
        ink3: AppColors.ink3Light,
        ink4: AppColors.ink4Light,
        border: AppColors.borderLight,
        borderHi: AppColors.borderHiLight,
        hairline: AppColors.hairlineLight,
        honey: AppColors.honey,
        honeyDeep: AppColors.honeyDeep,
        honeySoft: AppColors.honeySoft,
        honeyInk: AppColors.honeyInk,
        green: AppColors.greenLight,
        red: AppColors.redLight,
        blue: AppColors.blueLight,
        violet: AppColors.violetLight,
        pink: AppColors.pinkLight,
        gain: redUp ? AppColors.redLight : AppColors.greenLight,
        loss: redUp ? AppColors.greenLight : AppColors.redLight,
      );

  /// legacy 兜底，不带涨跌方案（仅 `context.beeColors` fallback 时用）
  static const darkDefault = BeeColors(
    bg: AppColors.bgDark,
    surface: AppColors.surfaceDark,
    surface2: AppColors.surface2Dark,
    surface3: AppColors.surface3Dark,
    ink: AppColors.inkDark,
    ink2: AppColors.ink2Dark,
    ink3: AppColors.ink3Dark,
    ink4: AppColors.ink4Dark,
    border: AppColors.borderDark,
    borderHi: AppColors.borderHiDark,
    hairline: AppColors.hairlineDark,
    honey: AppColors.honey,
    honeyDeep: AppColors.honeyDeep,
    honeySoft: AppColors.honeySoft,
    honeyInk: AppColors.honeyInk,
    green: AppColors.green,
    red: AppColors.red,
    blue: AppColors.blue,
    violet: AppColors.violet,
    pink: AppColors.pink,
    gain: AppColors.green,
    loss: AppColors.red,
  );

  @override
  BeeColors copyWith({
    Color? bg,
    Color? surface,
    Color? surface2,
    Color? surface3,
    Color? ink,
    Color? ink2,
    Color? ink3,
    Color? ink4,
    Color? border,
    Color? borderHi,
    Color? hairline,
    Color? honey,
    Color? honeyDeep,
    Color? honeySoft,
    Color? honeyInk,
    Color? green,
    Color? red,
    Color? blue,
    Color? violet,
    Color? pink,
    Color? gain,
    Color? loss,
  }) {
    return BeeColors(
      bg: bg ?? this.bg,
      surface: surface ?? this.surface,
      surface2: surface2 ?? this.surface2,
      surface3: surface3 ?? this.surface3,
      ink: ink ?? this.ink,
      ink2: ink2 ?? this.ink2,
      ink3: ink3 ?? this.ink3,
      ink4: ink4 ?? this.ink4,
      border: border ?? this.border,
      borderHi: borderHi ?? this.borderHi,
      hairline: hairline ?? this.hairline,
      honey: honey ?? this.honey,
      honeyDeep: honeyDeep ?? this.honeyDeep,
      honeySoft: honeySoft ?? this.honeySoft,
      honeyInk: honeyInk ?? this.honeyInk,
      green: green ?? this.green,
      red: red ?? this.red,
      blue: blue ?? this.blue,
      violet: violet ?? this.violet,
      pink: pink ?? this.pink,
      gain: gain ?? this.gain,
      loss: loss ?? this.loss,
    );
  }

  @override
  BeeColors lerp(ThemeExtension<BeeColors>? other, double t) {
    if (other is! BeeColors) return this;
    return BeeColors(
      bg: Color.lerp(bg, other.bg, t)!,
      surface: Color.lerp(surface, other.surface, t)!,
      surface2: Color.lerp(surface2, other.surface2, t)!,
      surface3: Color.lerp(surface3, other.surface3, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      ink2: Color.lerp(ink2, other.ink2, t)!,
      ink3: Color.lerp(ink3, other.ink3, t)!,
      ink4: Color.lerp(ink4, other.ink4, t)!,
      border: Color.lerp(border, other.border, t)!,
      borderHi: Color.lerp(borderHi, other.borderHi, t)!,
      hairline: Color.lerp(hairline, other.hairline, t)!,
      honey: Color.lerp(honey, other.honey, t)!,
      honeyDeep: Color.lerp(honeyDeep, other.honeyDeep, t)!,
      honeySoft: Color.lerp(honeySoft, other.honeySoft, t)!,
      honeyInk: Color.lerp(honeyInk, other.honeyInk, t)!,
      green: Color.lerp(green, other.green, t)!,
      red: Color.lerp(red, other.red, t)!,
      blue: Color.lerp(blue, other.blue, t)!,
      violet: Color.lerp(violet, other.violet, t)!,
      pink: Color.lerp(pink, other.pink, t)!,
      gain: Color.lerp(gain, other.gain, t)!,
      loss: Color.lerp(loss, other.loss, t)!,
    );
  }
}

/// `context.beeColors` 快捷访问。
extension BeeColorsX on BuildContext {
  BeeColors get beeColors {
    final BeeColors? ext = Theme.of(this).extension<BeeColors>();
    // 理论上永远被注入；兜底深色避免空指针。
    return ext ?? BeeColors.darkDefault;
  }
}
