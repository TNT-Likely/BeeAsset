// BeeEmptyState —— 空状态 / 错误状态 / 未完成状态的统一展示。
//
// 组件内不硬编码文案；所有文案由调用方通过 AppLocalizations 传入。
// 这符合 i18n 规范 —— widget 层无文案债务。

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/bee_color_tokens.dart';
import 'bee_button.dart';

class BeeEmptyState extends StatelessWidget {
  /// 图标（如 `Icons.inbox_outlined`）。
  final IconData icon;

  final String title;

  /// 可选详细说明。
  final String? subtitle;

  /// 可选主 CTA 按钮（点击跳去"添加第一个"等）。
  final String? actionLabel;
  final VoidCallback? onAction;

  /// 可选次 CTA（比主 CTA 轻一级，如 text / ghost 变体）。
  /// 典型场景：主按钮"添加第一个" + 次按钮"DEBUG 填充示例数据"。
  final String? secondaryActionLabel;
  final VoidCallback? onSecondaryAction;

  const BeeEmptyState({
    super.key,
    required this.icon,
    required this.title,
    this.subtitle,
    this.actionLabel,
    this.onAction,
    this.secondaryActionLabel,
    this.onSecondaryAction,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.beeColors;
    final text = Theme.of(context).textTheme;

    return Center(
      child: Padding(
        padding: const EdgeInsets.all(BeeSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 72,
              height: 72,
              decoration: BoxDecoration(
                color: colors.surface2,
                shape: BoxShape.circle,
              ),
              child: Icon(icon, size: BeeIconSize.xl, color: colors.ink3),
            ),
            const SizedBox(height: BeeSpacing.lg),
            Text(
              title,
              style: text.titleMedium,
              textAlign: TextAlign.center,
            ),
            if (subtitle != null) ...[
              const SizedBox(height: BeeSpacing.sm),
              Text(
                subtitle!,
                style: text.bodyMedium?.copyWith(color: colors.ink3),
                textAlign: TextAlign.center,
              ),
            ],
            if (actionLabel != null && onAction != null) ...[
              const SizedBox(height: BeeSpacing.xl),
              BeeButton(label: actionLabel!, onPressed: onAction),
            ],
            if (secondaryActionLabel != null && onSecondaryAction != null) ...[
              const SizedBox(height: BeeSpacing.sm),
              BeeButton(
                label: secondaryActionLabel!,
                variant: BeeButtonVariant.text,
                onPressed: onSecondaryAction,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
