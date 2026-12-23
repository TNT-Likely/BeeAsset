// BeeButton —— 三档设计系统按钮（primary / secondary / text）。
//
// 特性：
// - 按下时缩放到 0.97（设计稿 `tap:active { transform: scale(0.97) }` 的迁移）
// - 圆角、间距、色彩走 BeeColors token
// - 无 SplashEffect，只有轻微的 opacity 过渡

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/bee_color_tokens.dart';

enum BeeButtonVariant { primary, secondary, text }

class BeeButton extends StatefulWidget {
  final String label;
  final VoidCallback? onPressed;
  final BeeButtonVariant variant;

  /// 可选前缀图标。
  final IconData? icon;

  /// 是否撑满父容器宽度（默认 false = 内容撑）。
  final bool fullWidth;

  /// 加载态：显示 CircularProgressIndicator，禁用点击。
  final bool loading;

  const BeeButton({
    super.key,
    required this.label,
    this.onPressed,
    this.variant = BeeButtonVariant.primary,
    this.icon,
    this.fullWidth = false,
    this.loading = false,
  });

  @override
  State<BeeButton> createState() => _BeeButtonState();
}

class _BeeButtonState extends State<BeeButton> {
  bool _pressed = false;

  bool get _disabled => widget.onPressed == null || widget.loading;

  @override
  Widget build(BuildContext context) {
    final colors = context.beeColors;
    final scheme = Theme.of(context).colorScheme;

    final (bg, fg, border) = switch (widget.variant) {
      BeeButtonVariant.primary => (
          scheme.primary,
          scheme.onPrimary,
          null as Color?,
        ),
      BeeButtonVariant.secondary => (
          colors.surface2,
          colors.ink,
          colors.border,
        ),
      BeeButtonVariant.text => (Colors.transparent, scheme.primary, null),
    };

    final effectiveBg = _disabled ? bg.withValues(alpha: 0.5) : bg;
    final effectiveFg = _disabled ? fg.withValues(alpha: 0.5) : fg;

    final child = AnimatedScale(
      scale: _pressed ? 0.97 : 1.0,
      duration: BeeMotion.fast,
      curve: BeeMotion.ease,
      child: AnimatedOpacity(
        opacity: _pressed ? 0.85 : 1.0,
        duration: BeeMotion.fast,
        child: Container(
          padding: const EdgeInsets.symmetric(
            horizontal: BeeSpacing.xl,
            vertical: BeeSpacing.md + 2,
          ),
          decoration: BoxDecoration(
            color: effectiveBg,
            borderRadius: BorderRadius.circular(BeeRadius.r2),
            border: border != null ? Border.all(color: border) : null,
          ),
          child: Row(
            mainAxisSize:
                widget.fullWidth ? MainAxisSize.max : MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (widget.loading) ...[
                SizedBox(
                  width: BeeIconSize.sm,
                  height: BeeIconSize.sm,
                  child: CircularProgressIndicator(
                    strokeWidth: BeeStroke.bold,
                    valueColor: AlwaysStoppedAnimation<Color>(effectiveFg),
                  ),
                ),
                const SizedBox(width: BeeSpacing.sm),
              ] else if (widget.icon != null) ...[
                Icon(widget.icon, size: BeeIconSize.md, color: effectiveFg),
                const SizedBox(width: BeeSpacing.sm),
              ],
              Text(
                widget.label,
                style: Theme.of(context).textTheme.titleMedium?.copyWith(
                      color: effectiveFg,
                    ),
              ),
            ],
          ),
        ),
      ),
    );

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: _disabled ? null : (_) => setState(() => _pressed = true),
      onTapCancel: _disabled ? null : () => setState(() => _pressed = false),
      onTapUp: _disabled ? null : (_) => setState(() => _pressed = false),
      onTap: _disabled ? null : widget.onPressed,
      child: child,
    );
  }
}
