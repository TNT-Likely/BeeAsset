// 通用货币选择 sheet。
// 复用同一份候选列表(原本散在 settings 主货币 picker / add_asset 确认页),
// 改一处全局生效,不必两处对齐。
//
// 用法:
//   final chosen = await pickCurrency(
//     context,
//     current: state.currency,
//     title: l10n.addAssetConfirmRowCurrency,  // 可选
//     includeCrypto: false,                    // 默认不含 USDT
//   );

import 'package:flutter/material.dart';

import '../../features/settings/presentation/widgets/picker_sheet.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/bee_color_tokens.dart';
import 'currency_symbol.dart';

/// (ISO code, 中文名, English name) —— 主理人主战场覆盖的 10 种法币。
/// 加币种回这里改一处 → settings 主货币 + add_asset 确认页 两处自动同步。
const List<(String, String, String)> kCommonFiatCurrencies = [
  ('CNY', '人民币', 'Chinese Yuan'),
  ('USD', '美元', 'US Dollar'),
  ('HKD', '港币', 'HK Dollar'),
  ('EUR', '欧元', 'Euro'),
  ('JPY', '日元', 'Japanese Yen'),
  ('GBP', '英镑', 'British Pound'),
  ('SGD', '新加坡元', 'Singapore Dollar'),
  ('AUD', '澳元', 'Australian Dollar'),
  ('CAD', '加元', 'Canadian Dollar'),
  ('TWD', '新台币', 'Taiwan Dollar'),
];

/// 加密相关币种,只在 crypto 类目触发时加入。
const List<(String, String, String)> kCryptoQuoteCurrencies = [
  ('USDT', 'Tether', 'Tether'),
];

/// 弹货币选择 sheet,返回选中的 ISO code(用户取消则 null)。
///
/// [includeCrypto] = true 时,选项里追加 USDT 等加密相关 quote 币种,适合
/// crypto 资产 confirm 屏复用。默认 false 只展示 10 种法币。
Future<String?> pickCurrency(
  BuildContext context, {
  required String current,
  String? title,
  bool includeCrypto = false,
}) async {
  final l10n = AppLocalizations.of(context);
  final colors = context.beeColors;
  final isZh = Localizations.localeOf(context).languageCode == 'zh';
  final list = <(String, String, String)>[
    ...kCommonFiatCurrencies,
    if (includeCrypto) ...kCryptoQuoteCurrencies,
  ];
  return showPickerSheet<String>(
    context: context,
    title: title ?? l10n.addAssetConfirmRowCurrency,
    current: current,
    options: [
      for (final (code, zh, en) in list)
        PickerOption(
          value: code,
          label: code,
          subtitle: isZh ? zh : en,
          trailing: Container(
            width: 32,
            height: 32,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: colors.honey.withValues(alpha: 0.14),
              borderRadius: BorderRadius.circular(8),
            ),
            child: Text(
              currencySymbol(code).trim(),
              style: TextStyle(
                fontSize: 13,
                fontWeight: FontWeight.w700,
                color: colors.honey,
              ),
            ),
          ),
        ),
    ],
  );
}
