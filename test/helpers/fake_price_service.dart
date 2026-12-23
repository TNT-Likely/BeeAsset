// 测试用 PriceService：按 symbol 返回预设报价，不打网络。
//
// 用法：
//   priceServiceProvider.overrideWithValue(
//     FakePriceService({'NVDA': fakeQuote('NVDA', AssetCategory.stock, '1200', '5')}),
//   );
//   // value 为 null / 缺省 → 抛 PriceSourceException（模拟「这只没有行情」）
//   // 第二个参数给汇率表（1 单位 base 能换多少外币）；不给则只有 base 自己，
//   // 也就是 1:1 降级。跨币种折算的测试要传，例如：
//   FakePriceService({}, fxRates: {'USD': kUsdPerCny})

import 'package:beeassets/core/enums/asset_category.dart';
import 'package:beeassets/core/enums/price_source.dart';
import 'package:beeassets/services/price/price_models.dart';
import 'package:beeassets/services/price/price_service.dart';
import 'package:decimal/decimal.dart';
import 'package:dio/dio.dart';

/// 测试用汇率：1 CNY = 0.14 USD（即 1 USD ≈ 7.142857 CNY）。取个好除的数。
const kUsdPerCny = '0.14';

class FakePriceService implements PriceService {
  /// key: symbol；value: 报价（null = 故意让 fetchQuote 抛错）。
  final Map<String, PriceQuote?> quotes;

  /// 汇率表里除 base 以外的币种：`{'USD': '0.14'}` 表示 1 base = 0.14 USD。
  final Map<String, String> fxRates;
  FakePriceService(this.quotes, {this.fxRates = const {}});

  @override
  Future<PriceQuote> fetchQuote({
    required String symbol,
    required AssetCategory category,
    bool forceRefresh = false,
  }) async {
    final q = quotes[symbol];
    if (q == null) {
      throw const PriceSourceException('no_quote');
    }
    return q;
  }

  @override
  Future<BatchRefreshResult> refreshBatch(List<PriceRequest> requests) async {
    return const BatchRefreshResult(succeeded: [], errors: {});
  }

  @override
  Future<List<SearchResult>> search({
    required String query,
    AssetCategory? category,
    CancelToken? cancelToken,
  }) async =>
      const [];

  @override
  Future<List<HistoryPoint>> fetchHistory({
    required String symbol,
    required AssetCategory category,
    HistoryRange range = HistoryRange.m3,
    CancelToken? cancelToken,
  }) async =>
      const [];

  /// 汇率表：base 自己恒为 1，再加上构造时传进来的 [fxRates]。
  @override
  Future<FxRates> fetchFxRates({
    String base = 'CNY',
    CancelToken? cancelToken,
  }) async =>
      FxRates(
        base: base,
        rates: {
          base: Decimal.one,
          for (final e in fxRates.entries) e.key: Decimal.parse(e.value),
        },
        fetchedAt: DateTime(2026, 4, 23, 12),
      );

  @override
  Future<List<HistoryPoint>> fetchFxHistory({
    required String base,
    required String target,
    HistoryRange range = HistoryRange.m3,
    CancelToken? cancelToken,
  }) async =>
      const [];
}

PriceQuote fakeQuote(
  String symbol,
  AssetCategory category,
  String price,
  String changePct,
) {
  return PriceQuote(
    symbol: symbol,
    category: category,
    price: Decimal.parse(price),
    currency: category == AssetCategory.crypto ? 'USD' : 'CNY',
    dayChangePercent: Decimal.parse(changePct),
    fetchedAt: DateTime(2026, 4, 23, 12),
    source: PriceSource.manual,
  );
}
