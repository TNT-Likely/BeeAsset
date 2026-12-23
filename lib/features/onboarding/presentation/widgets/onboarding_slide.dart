// Onboarding 单屏布局：图标 + 大标题 + 副标题。
// 三屏共用这个骨架。Slide 1 用真正的蜂巢 logo（BeeLogoMark），
// Slide 2 / 3 用 Material Icon。

import 'package:flutter/material.dart';

import '../../../../theme/app_colors.dart';
import '../../../../theme/bee_color_tokens.dart';

class OnboardingSlide extends StatelessWidget {
  /// 背景色调：容器 tint + Icon 前景色。Slide 1 传 honey，2 传 violet，3 传 green。
  final Color tint;
  final String title;
  final String subtitle;

  /// 二选一：优先用 logo（自带配色，如 BeeLogoMark），否则落到 icon。
  final Widget? logo;
  final IconData? icon;

  const OnboardingSlide({
    super.key,
    required this.tint,
    required this.title,
    required this.subtitle,
    this.logo,
    this.icon,
  }) : assert(
          logo != null || icon != null,
          'Either logo or icon must be provided',
        );

  @override
  Widget build(BuildContext context) {
    final colors = context.beeColors;
    return Padding(
      padding: const EdgeInsets.symmetric(
        horizontal: BeeSpacing.xl,
        vertical: BeeSpacing.xxl,
      ),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: BeeIconSize.hero,
            height: BeeIconSize.hero,
            decoration: BoxDecoration(
              color: tint.withValues(alpha: 0.14),
              shape: BoxShape.circle,
            ),
            alignment: Alignment.center,
            child: logo ?? Icon(icon, size: BeeIconSize.xxl, color: tint),
          ),
          const SizedBox(height: BeeSpacing.xl),
          Text(
            title,
            style: Theme.of(context).textTheme.displayMedium?.copyWith(
                  color: colors.ink,
                  fontWeight: FontWeight.w700,
                ),
          ),
          const SizedBox(height: BeeSpacing.md),
          Text(
            subtitle,
            // 注：textTheme.bodyLarge 的 height 本身就是 1.5，这里不再 copyWith 覆盖。
            style: Theme.of(context)
                .textTheme
                .bodyLarge
                ?.copyWith(color: colors.ink3),
          ),
        ],
      ),
    );
  }
}
