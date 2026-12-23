// BeeToast —— 统一的顶部/底部短提示。
//
// **产品规范**：App 内所有短通知都走 `BeeToast.show(ctx, ...)`，**禁止**
// 直接调 `ScaffoldMessenger.showSnackBar` —— 否则样式 / 色彩 / 生命周期会
// 各处走偏。theme-guard agent 在 CI 会扫 `ScaffoldMessenger` 直接调用。
//
// 支持四种语义：info / success / error / warning，自动取色 + 图标。
// 可选 action 按钮（"重试" / "查看" 等）。
//
// 内部实现用 Flutter 的 ScaffoldMessenger SnackBar —— 这是个封装细节，
// 业务代码只应看到 `BeeToast.show` 这一个入口。

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';
import '../theme/bee_color_tokens.dart';

enum BeeToastKind { info, success, error, warning }

class BeeToast {
  BeeToast._();

  /// 显示一条通知。
  ///
  /// - [message]：主文案，必填
  /// - [kind]：info / success / error / warning；决定图标色 + 左侧 icon
  /// - [duration]：默认 3s；error 默认拉长到 4s
  /// - [actionLabel] + [onAction]：可选次操作（"重试"等）
  static void show(
    BuildContext context,
    String message, {
    BeeToastKind kind = BeeToastKind.info,
    Duration? duration,
    String? actionLabel,
    VoidCallback? onAction,
  }) {
    final colors = context.beeColors;

    final (icon, tint) = switch (kind) {
      BeeToastKind.success => (Icons.check_circle_outline, colors.green),
      BeeToastKind.error => (Icons.error_outline, colors.red),
      BeeToastKind.warning => (Icons.warning_amber_outlined, colors.honey),
      BeeToastKind.info => (Icons.info_outline, colors.ink2),
    };

    final snack = SnackBar(
      backgroundColor: colors.surface2,
      behavior: SnackBarBehavior.floating,
      margin: const EdgeInsets.all(BeeSpacing.lg),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(BeeRadius.r2),
        side: BorderSide(color: tint.withValues(alpha: 0.3)),
      ),
      duration: duration ??
          (kind == BeeToastKind.error
              ? const Duration(seconds: 4)
              : const Duration(seconds: 3)),
      content: Row(
        children: [
          Icon(icon, size: BeeIconSize.sm, color: tint),
          const SizedBox(width: BeeSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.ink,
                  ),
            ),
          ),
        ],
      ),
      action: (actionLabel != null && onAction != null)
          ? SnackBarAction(
              label: actionLabel,
              textColor: tint,
              onPressed: onAction,
            )
          : null,
    );

    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(snack);
  }

  /// 快捷：成功。
  static void success(BuildContext context, String message) =>
      show(context, message, kind: BeeToastKind.success);

  /// 快捷：错误。
  static void error(BuildContext context, String message) =>
      show(context, message, kind: BeeToastKind.error);

  /// 快捷：警告。
  static void warning(BuildContext context, String message) =>
      show(context, message, kind: BeeToastKind.warning);

  /// 立即隐藏当前 toast（极少用）。
  static void dismiss(BuildContext context) {
    ScaffoldMessenger.of(context).hideCurrentSnackBar();
  }
}
