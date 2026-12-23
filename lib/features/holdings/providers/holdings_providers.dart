// Holdings 列表的查询 / 分类 / 排序状态 + 派生过滤列表。

import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/enums/asset_category.dart';
import '../../../core/finance/fx_converter.dart';
import '../../../core/finance/portfolio_aggregator.dart';
import '../../../services/price/price_providers.dart';
import '../../../theme/theme_providers.dart';
import '../../dashboard/providers/dashboard_providers.dart';
import '../../portfolio/models/portfolio_holding.dart';

/// 搜索关键词（symbol 或 displayName 的不区分大小写 contains）。
final holdingsQueryProvider = StateProvider<String>((_) => '');

/// 当前选中的资产类别；`null` 表示"全部"。
final holdingsCategoryProvider = StateProvider<AssetCategory?>((_) => null);

enum HoldingsSort { marketValue, changePercent, alphabetical }

final holdingsSortProvider =
    StateProvider<HoldingsSort>((_) => HoldingsSort.marketValue);

/// 过滤 + 排序后的 holdings。`portfolioHoldingsProvider` 是单一真实源。
///
/// 市值排序按「折算到基准货币之后」的金额（`PortfolioAggregator.baseValueOf`，
/// 行情缺失时回退成本）—— 原始币种金额不能直接比，$2 万和 ¥3 万不是一个量级。
/// 今日涨跌排序时缺失 quote 的 holding 记作 0% 排到末尾，避免 null 把列表打乱。
///
/// 依赖汇率表和基准货币：汇率到位或换基准货币时会重新排一次。汇率还没加载时
/// 换算器按 1:1 降级，列表照样出数。
final filteredHoldingsProvider =
    Provider<AsyncValue<List<PortfolioHolding>>>((ref) {
  final async = ref.watch(portfolioHoldingsProvider);
  final query = ref.watch(holdingsQueryProvider).trim().toLowerCase();
  final category = ref.watch(holdingsCategoryProvider);
  final sort = ref.watch(holdingsSortProvider);
  final fx = ref.watch(fxConverterProvider);

  return async.whenData((holdings) {
    final list = holdings.where((h) {
      if (category != null && h.category != category) return false;
      if (query.isEmpty) return true;
      return h.symbol.toLowerCase().contains(query) ||
          h.displayName.toLowerCase().contains(query);
    }).toList();

    switch (sort) {
      case HoldingsSort.marketValue:
        return PortfolioAggregator(list, fx).sortedByBaseValueDesc();
      case HoldingsSort.changePercent:
        list.sort(
          (a, b) =>
              (b.dayChangePercent ?? 0).compareTo(a.dayChangePercent ?? 0),
        );
      case HoldingsSort.alphabetical:
        list.sort((a, b) => a.symbol.compareTo(b.symbol));
    }
    return list;
  });
});

/// 过滤后列表的总市值(各 holding 折算到 base 币;行情缺失回退成本)。
/// 内部用 PortfolioAggregator 复用 dashboard 同款多币种累加逻辑。
final holdingsTotalValueProvider = Provider<Decimal>((ref) {
  final list = ref.watch(filteredHoldingsProvider).valueOrNull ?? const [];
  final fx = FxConverter(
    rates: ref.watch(fxRatesProvider).valueOrNull,
    baseCurrency: ref.watch(baseCurrencyProvider),
  );
  return PortfolioAggregator(list, fx).totalValueInBase.amount;
});
