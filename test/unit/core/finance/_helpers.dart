// Test helper:简化 PortfolioHolding / FxRates 构造,避免每个 test 文件重复。

import 'package:beeassets/core/enums/asset_category.dart';
import 'package:beeassets/core/enums/price_source.dart';
import 'package:beeassets/data/database.dart';
import 'package:beeassets/features/portfolio/models/portfolio_holding.dart';
import 'package:beeassets/services/price/price_models.dart';
import 'package:decimal/decimal.dart';

/// 构造测试用 Asset(Drift 行)。
Asset makeAsset({
  int id = 1,
  String symbol = 'NVDA',
  String displayName = 'NVIDIA',
  AssetCategory category = AssetCategory.stock,
  String quantity = '10',
  String costPrice = '400',
  String? manualPrice,
  String currency = 'USD',
  DateTime? createdAt,
}) {
  return Asset(
    id: id,
    symbol: symbol,
    displayName: displayName,
    category: category,
    quantity: quantity,
    costPrice: costPrice,
    manualPrice: manualPrice,
    currency: currency,
    notes: null,
    createdAt: createdAt ?? DateTime.utc(2026, 1, 1),
    updatedAt: createdAt ?? DateTime.utc(2026, 1, 1),
  );
}

/// 构造 PriceQuote(Yahoo 报价)。
PriceQuote makeQuote({
  String symbol = 'NVDA',
  AssetCategory category = AssetCategory.stock,
  String price = '500',
  String currency = 'USD',
  String? dayChangePercent,
}) {
  return PriceQuote(
    symbol: symbol,
    category: category,
    price: Decimal.parse(price),
    currency: currency,
    dayChangePercent:
        dayChangePercent == null ? null : Decimal.parse(dayChangePercent),
    fetchedAt: DateTime.utc(2026, 4, 28),
    source: PriceSource.yahoo,
  );
}

/// 构造 PortfolioHolding(asset + 可选 quote)。
PortfolioHolding makeHolding({
  Asset? asset,
  PriceQuote? quote,
}) {
  return PortfolioHolding(
    asset: asset ?? makeAsset(),
    quote: quote,
  );
}

/// 标准测试 FxRates(base=CNY)。
FxRates cnyRates({
  Decimal? usdRate,
  Decimal? jpyRate,
  Decimal? hkdRate,
}) {
  return FxRates(
    base: 'CNY',
    rates: {
      'USD': usdRate ?? Decimal.parse('0.139'),
      'JPY': jpyRate ?? Decimal.parse('21.5'),
      'HKD': hkdRate ?? Decimal.parse('1.08'),
    },
    fetchedAt: DateTime.utc(2026, 4, 28),
  );
}
