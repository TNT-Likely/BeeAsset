// 金额简写（compact）格式化。
//
// CN：¥15000 → "1.50万"；¥234 → "234"
// EN：$15000 → "15.00K"；$1_234_567 → "1.23M"
//
// 金额 unit 走 l10n：zh-* 用"万"，en-* 用 "K/M"。之所以封装成一个函数、
// 而不是让各组件分别 `if (v >= 10000) ...` + l10n.unitWan，是因为 CN 的
// 10⁴ 进位和 EN 的 10³ 进位逻辑不一样，不能只换 suffix。

import '../../l10n/app_localizations.dart';

String formatCompactAmount(double value, AppLocalizations l10n) {
  final abs = value.abs();
  final neg = value < 0 ? '-' : '';

  // CJK locales（zh / zh_TW）用 10⁴ 进位；其余按国际 K/M 进位。
  final isCjk = l10n.localeName.startsWith('zh');

  if (isCjk) {
    if (abs >= 10000) {
      return '$neg${(abs / 10000).toStringAsFixed(2)}${l10n.unitWan}';
    }
    return '$neg${abs.toStringAsFixed(0)}';
  }

  if (abs >= 1000000) {
    return '$neg${(abs / 1000000).toStringAsFixed(2)}${l10n.unitM}';
  }
  if (abs >= 1000) {
    return '$neg${(abs / 1000).toStringAsFixed(2)}${l10n.unitK}';
  }
  return '$neg${abs.toStringAsFixed(0)}';
}
