// 资产色盘 —— AssetGlyph / 列表 sparkline 等用色统一。
//
// 推荐用 [assetCategoryTint]:同类资产同色,看持仓列表更整齐(股票一片黄、
// 加密一片紫、ETF 一片蓝),用户能 3 秒认出资产类型。
//
// [assetTintFor] 是早期 symbol 哈希撒色,留作 fallback(纯文字 brand 列表
// 没有 category 上下文时)。新代码不要再调。

import 'package:flutter/painting.dart';

import '../enums/asset_category.dart';
import '../../theme/bee_color_tokens.dart';

/// 按资产类别取色 —— 与 add_asset / analytics / allocation_donut 的色卡一致。
/// 同类资产同色,所以 NVDA / AAPL / 0700.HK 都是蜂蜜黄(stock),
/// BTC / ETH 都是紫(crypto),USD / HKD 都是绿(cash)。
Color assetCategoryTint(AssetCategory c, BeeColors colors) {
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

/// 按 symbol 稳定取一个色(8 色轮转)。早期实现,新代码用 [assetCategoryTint]。
/// 色来自 BeeColors —— 不是 Material 原色,支持深浅主题。
Color assetTintFor(String symbol, BeeColors colors) {
  // FNV-1a 32-bit hash —— 比 hashCode 稳定(跨 Dart 版本一致),足够分散 7-9 字符的 symbol
  var h = 2166136261;
  for (final c in symbol.codeUnits) {
    h ^= c;
    h = (h * 16777619) & 0xFFFFFFFF;
  }
  final palette = [
    colors.honey,
    colors.violet,
    colors.blue,
    colors.green,
    colors.red,
    colors.pink,
    colors.honeyDeep,
    colors.honeySoft,
  ];
  return palette[h % palette.length];
}
