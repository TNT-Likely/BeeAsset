// 5 色 Accent 预设 —— 设计稿 Tweaks 组件里的可切换主题色。
// 免费层也能用，作为"美学生活派"调性的个性化支撑。
// 每个 palette 只定义 primary 色；其他 token 都继承自 AppColors。

import 'package:flutter/material.dart';

import 'app_colors.dart';

enum BeeAccent { honey, green, violet, blue, pink }

/// 每个 palette 有：
/// - `primary` 深色模式主色（鲜艳，适合纯黑背景）
/// - `primaryLight` 浅色模式主色（略深版，适合米黄背景）
/// - `onPrimary` primary 上的文字/图标颜色
/// - `label` 用户可见的名称（中英文）
class BeeAccentPalette {
  final BeeAccent id;
  final String labelZh;
  final String labelEn;
  final Color primary;
  final Color primaryLight;
  final Color onPrimary;

  const BeeAccentPalette({
    required this.id,
    required this.labelZh,
    required this.labelEn,
    required this.primary,
    required this.primaryLight,
    required this.onPrimary,
  });

  static const honey = BeeAccentPalette(
    id: BeeAccent.honey,
    labelZh: '蜂蜜黄',
    labelEn: 'Honey',
    primary: AppColors.honey,
    primaryLight: AppColors.honeyDeep,
    onPrimary: AppColors.honeyInk,
  );

  static const green = BeeAccentPalette(
    id: BeeAccent.green,
    labelZh: '森林绿',
    labelEn: 'Forest',
    primary: AppColors.green,
    primaryLight: AppColors.greenLight,
    onPrimary: Color(0xFF0A2418),
  );

  static const violet = BeeAccentPalette(
    id: BeeAccent.violet,
    labelZh: '薰衣草',
    labelEn: 'Lavender',
    primary: AppColors.violet,
    primaryLight: AppColors.violetLight,
    onPrimary: Color(0xFF1A1030),
  );

  static const blue = BeeAccentPalette(
    id: BeeAccent.blue,
    labelZh: '天空蓝',
    labelEn: 'Sky',
    primary: AppColors.blue,
    primaryLight: AppColors.blueLight,
    onPrimary: Color(0xFF06192B),
  );

  static const pink = BeeAccentPalette(
    id: BeeAccent.pink,
    labelZh: '樱花粉',
    labelEn: 'Sakura',
    primary: AppColors.pink,
    primaryLight: AppColors.pinkLight,
    onPrimary: Color(0xFF2E0F1F),
  );

  static const all = <BeeAccentPalette>[honey, green, violet, blue, pink];

  static BeeAccentPalette fromId(BeeAccent id) {
    return all.firstWhere((p) => p.id == id, orElse: () => honey);
  }
}
