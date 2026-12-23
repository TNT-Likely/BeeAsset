// PriceService 的数据模型。
// 金额字段用 String（Decimal 的字符串表示），避免 double 精度损失。

import 'package:decimal/decimal.dart';

import '../../core/enums/asset_category.dart';
import '../../core/enums/price_source.dart';

/// 单个报价结果。
class PriceQuote {
  final String symbol;
  final AssetCategory category;
  final Decimal price;
  final String currency;
  final Decimal? dayChangePercent;
  final DateTime fetchedAt;
  final PriceSource source;

  const PriceQuote({
    required this.symbol,
    required this.category,
    required this.price,
    required this.currency,
    required this.fetchedAt,
    required this.source,
    this.dayChangePercent,
  });

  /// 从 Worker GET /quote 的 JSON 构造。
  factory PriceQuote.fromJson(Map<String, dynamic> json) {
    final priceStr = json['price'];
    if (priceStr is! String) {
      throw const PriceParseException('missing_price');
    }
    final symbol = json['symbol'];
    if (symbol is! String || symbol.isEmpty) {
      throw const PriceParseException('missing_symbol');
    }
    final category = json['category'];
    if (category is! String) {
      throw const PriceParseException('missing_category');
    }
    final source = json['source'];
    if (source is! String) {
      throw const PriceParseException('missing_source');
    }
    final currency = json['currency'];
    if (currency is! String) {
      throw const PriceParseException('missing_currency');
    }

    final fetchedAtStr = json['fetchedAt'];
    final fetchedAt = fetchedAtStr is String
        ? DateTime.tryParse(fetchedAtStr) ?? DateTime.now()
        : DateTime.now();

    final change = json['dayChangePercent'];
    final changeDec = change is String ? Decimal.tryParse(change) : null;

    return PriceQuote(
      symbol: symbol,
      category: AssetCategoryKey.fromKey(category),
      price: Decimal.parse(priceStr),
      currency: currency,
      dayChangePercent: changeDec,
      fetchedAt: fetchedAt,
      source: _parseSource(source),
    );
  }

  static PriceSource _parseSource(String raw) {
    for (final s in PriceSource.values) {
      if (s.name == raw) return s;
    }
    return PriceSource.manual;
  }
}

class PriceRequest {
  final String symbol;
  final AssetCategory category;
  const PriceRequest(this.symbol, this.category);
}

/// 历史 K 线区间。Yahoo 兼容枚举值（1mo / 3mo / 6mo / 1y / 2y / 5y / max）。
enum HistoryRange {
  m1('1mo'),
  m3('3mo'),
  m6('6mo'),
  y1('1y'),
  y2('2y'),
  y5('5y'),
  all('max');

  final String value;
  const HistoryRange(this.value);
}

/// 汇率表。base 是基准币，rates 是 base → 各目标币的汇率字符串。
/// 约定：`rate = amount(target) / amount(base)`，即 1 base = rate target。
/// base 自己 = '1'，客户端统一查 rates[ccy]。
class FxRates {
  final String base;
  final Map<String, Decimal> rates;
  final DateTime fetchedAt;
  const FxRates({
    required this.base,
    required this.rates,
    required this.fetchedAt,
  });

  factory FxRates.fromJson(Map<String, dynamic> json) {
    final base = json['base'] as String?;
    final fetchedAt = json['fetchedAt'] as String?;
    final rawRates = json['rates'] as Map<String, dynamic>?;
    if (base == null || fetchedAt == null || rawRates == null) {
      throw const PriceParseException('missing_fx_fields');
    }
    final rates = <String, Decimal>{};
    for (final e in rawRates.entries) {
      final v = e.value;
      if (v is String) {
        final d = Decimal.tryParse(v);
        if (d != null && d > Decimal.zero) rates[e.key.toUpperCase()] = d;
      } else if (v is num) {
        final d = Decimal.tryParse(v.toString());
        if (d != null && d > Decimal.zero) rates[e.key.toUpperCase()] = d;
      }
    }
    return FxRates(
      base: base.toUpperCase(),
      rates: rates,
      fetchedAt: DateTime.parse(fetchedAt),
    );
  }

  /// 主流美元稳定币 —— 1:1 锚定 USD,法币汇率表里查不到,内部当 USD 处理。
  /// 误差 < 0.5%(脱锚事件除外),持仓总值精度足够。
  static const _stablecoinToUsd = {
    'USDT',
    'USDC',
    'BUSD',
    'DAI',
    'TUSD',
    'FDUSD',
    'USDP',
    'PYUSD',
  };

  /// 从 fromCcy 的 `amount` 换算到 base。
  /// 约定：1 base = rates[fromCcy] fromCcy → amount(base) = amount / rates[fromCcy]。
  Decimal? convertToBase(Decimal amount, String fromCcy) {
    var ccy = fromCcy.toUpperCase();
    // 稳定币别名:用 USD 汇率换算。crypto 类资产默认 currency = USDT,法币
    // rates 表里没有,会导致换算失败 fallback 到原值。
    if (_stablecoinToUsd.contains(ccy)) ccy = 'USD';
    if (ccy == base) return amount;
    final r = rates[ccy];
    if (r == null || r <= Decimal.zero) return null;
    return (amount.toRational() / r.toRational())
        .toDecimal(scaleOnInfinitePrecision: 8);
  }
}

/// 一条历史收盘点。timestamp 是秒级 Unix。
class HistoryPoint {
  final DateTime time;
  final double close;
  const HistoryPoint({required this.time, required this.close});

  factory HistoryPoint.fromJson(Map<String, dynamic> json) {
    final t = json['t'];
    final c = json['c'];
    if (t is! num || c is! num) {
      throw const PriceParseException('missing_history_field');
    }
    return HistoryPoint(
      time: DateTime.fromMillisecondsSinceEpoch((t * 1000).toInt()),
      close: c.toDouble(),
    );
  }
}

/// 搜索结果单条。UI 点一下就能 autofill AddAsset 的 symbol + displayName + currency。
class SearchResult {
  final String symbol;
  final String displayName;
  final AssetCategory category;
  final String? currency;
  final String? exchange;
  final PriceSource source;

  const SearchResult({
    required this.symbol,
    required this.displayName,
    required this.category,
    required this.source,
    this.currency,
    this.exchange,
  });

  factory SearchResult.fromJson(Map<String, dynamic> json) {
    final symbol = json['symbol'];
    final displayName = json['displayName'];
    final category = json['category'];
    final source = json['source'];
    if (symbol is! String || symbol.isEmpty) {
      throw const PriceParseException('missing_symbol');
    }
    if (displayName is! String) {
      throw const PriceParseException('missing_displayName');
    }
    if (category is! String) {
      throw const PriceParseException('missing_category');
    }
    if (source is! String) {
      throw const PriceParseException('missing_source');
    }
    return SearchResult(
      symbol: symbol,
      displayName: displayName,
      category: AssetCategoryKey.fromKey(category),
      currency: json['currency'] is String ? json['currency'] as String : null,
      exchange: json['exchange'] is String ? json['exchange'] as String : null,
      source: _parseSource(source),
    );
  }

  static PriceSource _parseSource(String raw) {
    for (final s in PriceSource.values) {
      if (s.name == raw) return s;
    }
    return PriceSource.manual;
  }
}

// ─── Exceptions ───

sealed class PriceException implements Exception {
  final String code;
  final String? detail;
  const PriceException(this.code, [this.detail]);

  @override
  String toString() =>
      'PriceException($code${detail == null ? '' : ': $detail'})';
}

class PriceNetworkException extends PriceException {
  const PriceNetworkException(super.code, [super.detail]);
}

class PriceHttpException extends PriceException {
  final int statusCode;
  const PriceHttpException(this.statusCode, [String? detail])
      : super('http_$statusCode', detail);
}

class PriceParseException extends PriceException {
  const PriceParseException(super.code, [super.detail]);
}

class PriceSourceException extends PriceException {
  // Worker 返回 2xx 但 body 是 { error: ... }
  const PriceSourceException(super.code, [super.detail]);
}
