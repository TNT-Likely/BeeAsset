// 类别到 accent 色 + 热门搜索建议的映射。
// 搜索屏 / amount 屏都用这个拿 category 专属 tint。

import 'package:flutter/material.dart';

import '../../../../core/enums/asset_category.dart';
import '../../../../theme/bee_color_tokens.dart';

Color categoryAccent(AssetCategory c, BeeColors colors) {
  return switch (c) {
    AssetCategory.stock => colors.honey,
    AssetCategory.crypto => colors.violet,
    AssetCategory.etf => colors.blue,
    AssetCategory.fund => colors.honeySoft,
    AssetCategory.commodity => colors.honeyDeep,
    AssetCategory.cash => colors.green,
    AssetCategory.other => colors.ink3,
  };
}

/// 热门搜索建议。Query 为空时以 chip 形式展示。
/// - stock/etf/fund/crypto：tap 填入搜索框，触发远端 search
/// - cash/commodity/other：无网络源，tap 直接作为选中结果 → 跳 form
List<String> hotSuggestionsFor(AssetCategory c) {
  return switch (c) {
    AssetCategory.stock => const [
        'NVDA',
        'AAPL',
        'TSLA',
        '600519',
        '0700',
        '9988',
      ],
    AssetCategory.crypto => const ['BTC', 'ETH', 'SOL', 'BNB', 'DOGE', 'XRP'],
    AssetCategory.etf => const ['QQQ', 'SPY', 'VOO', '510300', '513500'],
    AssetCategory.fund => const [
        '217005',
        '000001',
        '005827',
        '110022',
        '161725',
      ],
    AssetCategory.commodity => const ['黄金', '白银', '铂金', '原油', '铜'],
    AssetCategory.cash => const ['CNY', 'USD', 'HKD', 'EUR', 'JPY', 'GBP'],
    AssetCategory.other => const [],
  };
}

/// 是否该类目"点 hot chip = 直接选中"（没有网络源）；否则填输入框触发 search。
bool hotPicksDirect(AssetCategory c) {
  return switch (c) {
    AssetCategory.cash ||
    AssetCategory.commodity ||
    AssetCategory.other =>
      true,
    _ => false,
  };
}
