// 通用选项选择 bottom sheet。选中一项即 pop(value)。
//
// 用法：
//   final chosen = await showPickerSheet<ThemeMode>(
//     context: ctx,
//     title: '主题',
//     current: currentMode,
//     options: [
//       PickerOption(value: ThemeMode.system, label: '跟随系统'),
//       PickerOption(value: ThemeMode.light, label: '浅色'),
//       PickerOption(value: ThemeMode.dark, label: '深色'),
//     ],
//   );

import 'package:flutter/material.dart';

import '../../../../theme/app_colors.dart';
import '../../../../theme/bee_color_tokens.dart';

class PickerOption<T> {
  final T value;
  final String label;
  final String? subtitle;
  final Widget? trailing;
  const PickerOption({
    required this.value,
    required this.label,
    this.subtitle,
    this.trailing,
  });
}

Future<T?> showPickerSheet<T>({
  required BuildContext context,
  required String title,
  required T current,
  required List<PickerOption<T>> options,
}) {
  return showModalBottomSheet<T>(
    context: context,
    backgroundColor: Theme.of(context).colorScheme.surfaceContainerLow,
    // 关键：基准货币 26 项以上时，sheet 必须能滚动 + 限高在 80% 屏幕。
    isScrollControlled: true,
    shape: const RoundedRectangleBorder(
      borderRadius: BorderRadius.vertical(top: Radius.circular(BeeRadius.r4)),
    ),
    constraints: BoxConstraints(
      maxHeight: MediaQuery.of(context).size.height * 0.8,
    ),
    builder: (ctx) {
      final colors = ctx.beeColors;
      return SafeArea(
        top: false,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // 顶部小拖拽指示条 + 标题
            Center(
              child: Container(
                margin: const EdgeInsets.only(top: BeeSpacing.sm),
                width: 36,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.ink4.withValues(alpha: 0.4),
                  borderRadius: BorderRadius.circular(2),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(
                BeeSpacing.lg,
                BeeSpacing.md,
                BeeSpacing.lg,
                BeeSpacing.sm,
              ),
              child: Text(
                title,
                style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
                      color: colors.ink,
                      fontWeight: FontWeight.w700,
                    ),
              ),
            ),
            Flexible(
              child: ListView.builder(
                shrinkWrap: true,
                padding: const EdgeInsets.only(bottom: BeeSpacing.sm),
                itemCount: options.length,
                itemBuilder: (_, i) {
                  final opt = options[i];
                  return InkWell(
                    onTap: () => Navigator.of(ctx).pop(opt.value),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(
                        horizontal: BeeSpacing.lg,
                        vertical: BeeSpacing.md,
                      ),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Text(
                                  opt.label,
                                  style: Theme.of(ctx)
                                      .textTheme
                                      .bodyMedium
                                      ?.copyWith(
                                        color: colors.ink,
                                        fontWeight: opt.value == current
                                            ? FontWeight.w700
                                            : FontWeight.w500,
                                      ),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                if (opt.subtitle != null) ...[
                                  const SizedBox(height: 2),
                                  Text(
                                    opt.subtitle!,
                                    style: Theme.of(ctx)
                                        .textTheme
                                        .labelSmall
                                        ?.copyWith(color: colors.ink3),
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                ],
                              ],
                            ),
                          ),
                          // 选中 ✓ 放在 trailing 之前，且每行都预留固定位置
                          // —— 避免没选中行的 trailing 因为没 ✓ 而往右串位，
                          // 导致 trailing（货币符号 chip）每行不对齐。
                          SizedBox(
                            width: BeeIconSize.sm,
                            child: opt.value == current
                                ? Icon(
                                    Icons.check,
                                    size: BeeIconSize.sm,
                                    color: colors.honey,
                                  )
                                : null,
                          ),
                          if (opt.trailing != null) ...[
                            const SizedBox(width: BeeSpacing.sm),
                            opt.trailing!,
                          ],
                        ],
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        ),
      );
    },
  );
}
