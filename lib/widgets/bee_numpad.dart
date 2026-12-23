// BeeNumpad —— 自定义数字键盘。替换 iOS 的系统数字键盘，给 AddAsset / 编辑
// 金额等场景更舒适的触摸体验（大按键 + 快捷金额 chip）。
//
// 设计意图：
//   - 3x4 网格：1-9、0、点、退格
//   - 点在有小数时禁用；首位点 "." 自动补 "0."
//   - 最大小数位限制（通过 `maxDecimals` 参数）
//   - 最大整数位限制（通过 `maxIntegerDigits` 参数，防输错 99999999）
//   - 顶部可选 quickAmounts chip row（"+100" / "+1k" 等）
//
// 不绑定文本控件；调用方拿 `value` 和 `onChanged` 管状态。

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_colors.dart';
import '../theme/bee_color_tokens.dart';

class BeeNumpad extends StatelessWidget {
  final String value;
  final ValueChanged<String> onChanged;

  /// 允许小数点（成本价 / 数量 = true；股数 = false）。
  final bool allowDecimal;

  /// 最大小数位数（decimal 模式生效）。
  final int maxDecimals;

  /// 最大整数位数（防 overflow）。
  final int maxIntegerDigits;

  /// 顶部快捷金额 chips（点击 = 把该值累加到当前 value）。
  /// 传空列表不渲染该 row。
  final List<String> quickAmounts;

  const BeeNumpad({
    super.key,
    required this.value,
    required this.onChanged,
    this.allowDecimal = true,
    this.maxDecimals = 4,
    this.maxIntegerDigits = 12,
    this.quickAmounts = const [],
  });

  void _append(String char) {
    HapticFeedback.selectionClick();
    if (char == '.') {
      if (!allowDecimal) return;
      if (value.contains('.')) return;
      onChanged(value.isEmpty ? '0.' : '$value.');
      return;
    }
    // digit
    if (value == '0' && char != '.') {
      // 避免 00、05 等前导零；直接替换
      onChanged(char);
      return;
    }
    if (value.contains('.')) {
      final decimals = value.split('.').last.length;
      if (decimals >= maxDecimals) return;
    } else {
      if (value.length >= maxIntegerDigits) return;
    }
    onChanged(value + char);
  }

  void _backspace() {
    HapticFeedback.selectionClick();
    if (value.isEmpty) return;
    onChanged(value.substring(0, value.length - 1));
  }

  void _applyQuick(String q) {
    HapticFeedback.lightImpact();
    // q 是 "+100" 或 "100"；简单做加法如果都能 parse
    final cleanQ = q.startsWith('+') ? q.substring(1) : q;
    final base = double.tryParse(value.isEmpty ? '0' : value) ?? 0;
    final inc = double.tryParse(cleanQ) ?? 0;
    final sum = base + inc;
    // 只在整数时不带 .0；否则 toString 可能带无用零
    final out =
        sum == sum.truncateToDouble() ? sum.toStringAsFixed(0) : sum.toString();
    onChanged(out);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.beeColors;

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        if (quickAmounts.isNotEmpty) ...[
          Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: BeeSpacing.lg,
              vertical: BeeSpacing.sm,
            ),
            child: Row(
              children: [
                for (final q in quickAmounts) ...[
                  Expanded(
                    child: GestureDetector(
                      onTap: () => _applyQuick(q),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          vertical: BeeSpacing.sm,
                        ),
                        decoration: BoxDecoration(
                          color: colors.surface2,
                          borderRadius: BorderRadius.circular(BeeRadius.r2),
                          border: Border.all(color: colors.border),
                        ),
                        alignment: Alignment.center,
                        child: Text(
                          q,
                          style:
                              Theme.of(context).textTheme.bodyMedium?.copyWith(
                                    color: colors.ink2,
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                      ),
                    ),
                  ),
                  if (q != quickAmounts.last)
                    const SizedBox(width: BeeSpacing.sm),
                ],
              ],
            ),
          ),
        ],
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: BeeSpacing.xs),
          child: Column(
            children: [
              for (final row in const [
                ['1', '2', '3'],
                ['4', '5', '6'],
                ['7', '8', '9'],
              ])
                _KeyRow(
                  children: [
                    for (final k in row) _DigitKey(char: k, onTap: _append),
                  ],
                ),
              _KeyRow(
                children: [
                  if (allowDecimal)
                    _DigitKey(char: '.', onTap: _append)
                  else
                    const _Placeholder(),
                  _DigitKey(char: '0', onTap: _append),
                  _BackspaceKey(onTap: _backspace),
                ],
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _KeyRow extends StatelessWidget {
  final List<Widget> children;
  const _KeyRow({required this.children});

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final c in children) Expanded(child: c),
      ],
    );
  }
}

class _DigitKey extends StatelessWidget {
  final String char;
  final ValueChanged<String> onTap;
  const _DigitKey({required this.char, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.beeColors;
    return InkWell(
      onTap: () => onTap(char),
      borderRadius: BorderRadius.circular(BeeRadius.r2),
      child: Container(
        height: 56,
        margin: const EdgeInsets.all(BeeSpacing.xs),
        alignment: Alignment.center,
        child: Text(
          char,
          style: Theme.of(context).textTheme.displaySmall?.copyWith(
                color: colors.ink,
                fontWeight: FontWeight.w500,
              ),
        ),
      ),
    );
  }
}

class _BackspaceKey extends StatelessWidget {
  final VoidCallback onTap;
  const _BackspaceKey({required this.onTap});

  @override
  Widget build(BuildContext context) {
    final colors = context.beeColors;
    return InkWell(
      onTap: onTap,
      onLongPress: onTap, // 快按退格
      borderRadius: BorderRadius.circular(BeeRadius.r2),
      child: Container(
        height: 56,
        margin: const EdgeInsets.all(BeeSpacing.xs),
        alignment: Alignment.center,
        child: Icon(
          Icons.backspace_outlined,
          size: BeeIconSize.lg,
          color: colors.ink3,
        ),
      ),
    );
  }
}

class _Placeholder extends StatelessWidget {
  const _Placeholder();
  @override
  Widget build(BuildContext context) => const SizedBox.shrink();
}
