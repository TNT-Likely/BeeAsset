// BeeCard —— 设计系统的"卡片"基础单元。
// surface + border + radius + 可选 onTap 动效。
//
// 不要用 Flutter 自带 Card —— 它的默认 elevation / margin / shape 和我们设计稿不符。

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/bee_color_tokens.dart';

class BeeCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;

  /// 可用来显式覆盖 surface 色（如用 surface2 代替默认 surface）。
  final Color? color;

  /// 自定义圆角；默认 BeeRadius.r3（16）。
  final double? radius;

  /// 是否显示描边。默认 true（deep/shallow 的 hairline）。
  final bool showBorder;

  const BeeCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(BeeSpacing.lg),
    this.onTap,
    this.color,
    this.radius,
    this.showBorder = true,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.beeColors;
    final r = radius ?? BeeRadius.r3;

    final content = Padding(padding: padding, child: child);
    final decoration = BoxDecoration(
      color: color ?? colors.surface,
      borderRadius: BorderRadius.circular(r),
      border: showBorder ? Border.all(color: colors.border) : null,
    );

    if (onTap == null) {
      return DecoratedBox(decoration: decoration, child: content);
    }

    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(r),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(r),
        splashColor: colors.honey.withValues(alpha: 0.08),
        highlightColor: colors.honey.withValues(alpha: 0.04),
        child: Ink(
          decoration: decoration,
          child: content,
        ),
      ),
    );
  }
}
