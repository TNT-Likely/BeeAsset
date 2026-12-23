// 设计稿 token.js 的 1:1 Dart 迁移。禁止在业务代码里直接用这些常量，
// 请通过 `context.beeColors.xxx`（见 bee_color_tokens.dart）访问。
// 完整映射见 docs/research/design-tokens.md。

import 'package:flutter/material.dart';

/// BeeAssets 色彩调色板 —— 蜂蜜黄 + 深石墨
///
/// 命名规则：
/// - `xxxDark` / `xxxLight` 对应深/浅色模式；
/// - 无后缀的常量为不随主题变化的强品牌色（如 `honey`）。
class AppColors {
  AppColors._();

  // ─── Dark surfaces ───
  static const Color bgDark = Color(0xFF0E0E0C);
  static const Color surfaceDark = Color(0xFF171714);
  static const Color surface2Dark = Color(0xFF1F1F1B);
  static const Color surface3Dark = Color(0xFF2A2A25);

  // ─── Dark ink (text) ───
  static const Color inkDark = Color(0xFFF7F4EA);
  static const Color ink2Dark = Color(0xFFD9D4C2);
  static const Color ink3Dark = Color(0xFF9B9787);
  static const Color ink4Dark = Color(0xFF6A6758);

  // ─── Light surfaces ───
  static const Color bgLight = Color(0xFFFBF8EF);
  static const Color surfaceLight = Color(0xFFFFFFFF);
  static const Color surface2Light = Color(0xFFF2EEE2);
  static const Color surface3Light = Color(0xFFE8E3D3);

  // ─── Light ink (text) ───
  static const Color inkLight = Color(0xFF1A1713);
  static const Color ink2Light = Color(0xFF3D362A);
  static const Color ink3Light = Color(0xFF7A7465);
  static const Color ink4Light = Color(0xFFACA593);

  // ─── Honey accent (brand) ───
  static const Color honey = Color(0xFFF7C23B);
  static const Color honeyDeep = Color(0xFFE39A12);
  static const Color honeySoft = Color(0xFFFCE69A);
  static const Color honeyInk = Color(0xFF2A1F03);

  // ─── Data accents (深色模式饱和版) ───
  static const Color green = Color(0xFF4ED8A1); // up
  static const Color red = Color(0xFFF06A5A); // down
  static const Color blue = Color(0xFF6AB5E8); // info
  static const Color violet = Color(0xFFB49CFF); // secondary
  static const Color pink = Color(0xFFF09DC8);

  // ─── Data accents (浅色模式) ───
  static const Color greenLight = Color(0xFF2FAE6F);
  static const Color redLight = Color(0xFFD9543C);
  static const Color blueLight = Color(0xFF2F7FC8);
  static const Color violetLight = Color(0xFF7B63DA);
  static const Color pinkLight = Color(0xFFC85A8E);

  // ─── Borders ───
  static const Color borderDark = Color(0xFF2A2924);
  static const Color borderHiDark = Color(0xFF3A382F);
  static const Color borderLight = Color(0xFFE6E1D1);
  static const Color borderHiLight = Color(0xFFD4CDB8);

  // ─── Hairlines (subtle dividers) ───
  static const Color hairlineDark = Color.fromRGBO(255, 220, 120, 0.08);
  static const Color hairlineLight = Color.fromRGBO(0, 0, 0, 0.06);
}

/// 圆角尺度（设计稿 tokens.js: r1–r5）
class BeeRadius {
  BeeRadius._();
  static const double xs = 2; // badge dot / legend chip 微小圆角
  static const double r0 = 4; // category badge / pill 小圆角
  static const double r1 = 8;
  static const double r2 = 12;
  static const double r3 = 16;
  static const double r4 = 20;
  static const double r5 = 28;
}

/// 间距尺度（4 倍数网格）
class BeeSpacing {
  BeeSpacing._();
  static const double xxs = 2; // 紧凑行间 / 2px 微间距
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double xxl = 32;
}

/// 动画曲线与时长（设计稿: cubic-bezier(0.32,0.72,0.24,1)）
class BeeMotion {
  BeeMotion._();
  // 对应设计稿 B.ease
  static const Cubic ease = Cubic(0.32, 0.72, 0.24, 1.0);
  // 对应设计稿 B.easeOut
  static const Cubic easeOut = Cubic(0.16, 1.0, 0.3, 1.0);

  static const Duration fast = Duration(milliseconds: 150);
  static const Duration normal = Duration(milliseconds: 250);
  static const Duration slow = Duration(milliseconds: 400);
}

/// 图标 / 加载指示器的尺寸（区别于 BeeSpacing —— 那个只放间距）。
class BeeIconSize {
  BeeIconSize._();
  static const double xs = 14; // 内联极小图标（chip 前缀箭头等）
  static const double sm = 16; // loading spinner、内联小图标
  static const double md = 18; // 按钮前缀图标
  static const double lg = 24; // 列表 leading、主操作图标
  static const double xl = 32; // empty state、大面积图标
  static const double xxl = 48; // onboarding hero 图标
  static const double glyph = 40; // 列表行首字母方块（stock/crypto avatar）
  static const double hero = 96; // onboarding badge / hero 图形容器
}

/// 描边 / 分割线线宽。
class BeeStroke {
  BeeStroke._();
  static const double hairline = 0.5; // Divider
  static const double thin = 1.0;
  static const double normal = 1.5; // sparkline 默认
  static const double bold = 2.0;
}
