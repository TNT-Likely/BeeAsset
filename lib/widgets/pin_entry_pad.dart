// PIN 输入组件 —— 4 位圆点指示器 + 3×4 数字键盘。
//
// 移植自 BeeCount 的 pin_entry_pad（保留 150ms 圆点填充动画 + Haptic
// feedback），换成 BeeAssets 的 honey 主题色和 design tokens。
//
// 不暴露 biometric 图标按钮 —— 我们 LockScreen 设计是按设备能力静态
// 选 biometric / pin 视图，永远不在 PIN 视图里再放一个 biometric 入口。

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/bee_color_tokens.dart';

/// PIN 圆点指示器 —— 显示已输入了几位。
///
/// 输入中：填充态用 honey 色 + 边框；未输入：透明 + 边框 ink4。
/// 错误态：所有圆点变 loss 色（红）+ 实心，配合外部抖动动画。
class PinDotIndicator extends StatelessWidget {
  final int length;
  final int filledCount;
  final bool isError;

  const PinDotIndicator({
    super.key,
    this.length = 4,
    required this.filledCount,
    this.isError = false,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.beeColors;
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: List.generate(length, (i) {
        final filled = i < filledCount;
        final color =
            isError ? colors.loss : (filled ? colors.honey : colors.ink4);
        return AnimatedContainer(
          duration: const Duration(milliseconds: 150),
          margin: const EdgeInsets.symmetric(horizontal: 10),
          width: 14,
          height: 14,
          decoration: BoxDecoration(
            shape: BoxShape.circle,
            color: filled || isError ? color : Colors.transparent,
            border: Border.all(color: color, width: 2),
          ),
        );
      }),
    );
  }
}

/// 数字键盘 —— 3×4 grid（1-9 / 占位 / 0 / del）。
///
/// 每按 1 次触发 HapticFeedback.lightImpact() 给触觉反馈。
/// 圆按钮 surface2 背景 + ink2 文字，按下不变色（haptic 已经够反馈）。
class NumberPad extends StatelessWidget {
  final ValueChanged<String> onNumberTap;
  final VoidCallback onDelete;

  const NumberPad({
    super.key,
    required this.onNumberTap,
    required this.onDelete,
  });

  static const _rows = [
    ['1', '2', '3'],
    ['4', '5', '6'],
    ['7', '8', '9'],
    ['', '0', 'del'],
  ];

  @override
  Widget build(BuildContext context) {
    final colors = context.beeColors;
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        for (final row in _rows)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: BeeSpacing.xs),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                for (final key in row) _buildKey(colors, key),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildKey(BeeColors colors, String key) {
    if (key.isEmpty) {
      // 左下角占位（和 BeeCount 一样保留 grid 对称）
      return const SizedBox(width: 72, height: 72);
    }
    Widget child;
    VoidCallback? onTap;
    if (key == 'del') {
      child = Icon(
        Icons.backspace_outlined,
        size: 24,
        color: colors.ink2,
      );
      onTap = onDelete;
    } else {
      child = Text(
        key,
        style: TextStyle(
          fontSize: 28,
          fontWeight: FontWeight.w400,
          color: colors.ink,
        ),
      );
      onTap = () => onNumberTap(key);
    }
    return GestureDetector(
      onTap: () {
        HapticFeedback.lightImpact();
        onTap?.call();
      },
      child: Container(
        width: 72,
        height: 72,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: colors.surface2,
        ),
        child: child,
      ),
    );
  }
}
