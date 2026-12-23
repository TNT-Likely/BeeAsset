// Dashboard 的 provider 层 —— W4-5b 起从 AssetRepository + PriceService 合成。
// W4-5c 迭代：stale-while-revalidate —— 先用缓存（哪怕过期）秒渲染，再后台刷新。
//
// 行情拉取失败时 PortfolioHolding.quote = null；UI 兜底到成本展示。

import 'dart:async';

import 'package:decimal/decimal.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/bootstrap.dart';
import '../../../core/enums/asset_category.dart';
import '../../../core/finance/fx_converter.dart' as finance;
import '../../../core/finance/period_calculator.dart' as finance;
import '../../../core/finance/portfolio_aggregator.dart' as finance;
import '../../../core/finance/range_mapping.dart';
import '../../../core/finance/trend_aggregator.dart' as finance;
import '../../../core/finance/trend_synthesizer.dart' as finance;
import '../../../core/finance/types.dart' as finance;
import '../../../data/database.dart';
import '../../../data/providers.dart';
import '../../../data/settings_stream_provider.dart';
import '../../../services/price/price_history_provider.dart';
import '../../../services/price/price_models.dart';
import '../../../services/price/price_providers.dart';
import '../../../theme/theme_providers.dart';
import '../../portfolio/models/portfolio_holding.dart';

// Re-export DashboardRange so existing `import 'dashboard_providers.dart'`
// callers continue to see it without changing their imports.
export '../../../core/finance/range_mapping.dart' show DashboardRange;

/// 全部持仓 + 当下行情(failed 时 quote=null)。Dashboard / Holdings / Detail 都读它。
///
/// Last-known-good + 静默刷新:
///   1. Stage 1(秒渲染):Drift 流推 assets,立即用 priceCache(可能 stale)拼好
///      holdings 并 yield 一次 → UI 首帧立即显示数据(老数据),不等任何网络。
///   2. Stage 2(静默后台刷新):并行拉新 quote。**期间不 yield**(避免上方
///      总值/收益数字跟着 N 个 quote 落地反复闪烁)。整批完成后 yield 1 次最终
///      结果 → UI 静默替换为新数据。失败的 holding 保留 Stage 1 的 stale。
///   3. 外层若在 Stage 2 过程中收到新的 assets 列表(比如批量 seed),当前 Stage 2
///      立即中止(generation 比对)并用新的列表重来。
final portfolioHoldingsProvider = StreamProvider<List<PortfolioHolding>>((ref) {
  final repo = ref.watch(assetRepositoryProvider);
  final priceSvc = ref.watch(priceServiceProvider);
  final cacheRepo = ref.watch(priceCacheRepositoryProvider);

  final output = StreamController<List<PortfolioHolding>>();
  List<Asset>? latest;
  var running = false;
  var generation = 0; // 自增标记;Stage 2 开始前记下,过程中变化就放弃当前批

  Future<void> processLatest() async {
    if (running) return;
    running = true;
    try {
      while (latest != null && !output.isClosed) {
        final current = latest!;
        latest = null;
        final myGen = ++generation;

        // Stage 1:秒渲染缓存(立即 yield 老数据,UI 首帧显示)
        final stale = await Future.wait(
          current.map((a) async {
            final cached = await cacheRepo.find(a.symbol, a.category);
            return PortfolioHolding(
              asset: a,
              quote: cached == null ? null : _quoteFromCache(cached),
            );
          }),
        );
        if (output.isClosed || myGen != generation) continue;
        if (kDebugMode) {
          debugPrint('[Dashboard] stage1 yield ${stale.length} holdings');
        }
        final working = [...stale];
        output.add(List.unmodifiable(working));

        if (current.isEmpty) continue;

        // Stage 2:静默刷新,期间不 yield。每条 quote 落地只更新 working
        // 数组,UI 不会感知,避免数字反复闪。
        if (kDebugMode) {
          debugPrint(
            '[Dashboard] stage2 silent refresh ${current.length} assets',
          );
        }
        await Future.wait(
          [
            for (var i = 0; i < current.length; i++)
              () async {
                final idx = i;
                final a = current[idx];
                try {
                  final q = await priceSvc.fetchQuote(
                    symbol: a.symbol,
                    category: a.category,
                  );
                  if (output.isClosed || myGen != generation) return;
                  working[idx] = PortfolioHolding(asset: a, quote: q);
                } catch (_) {
                  // 保留 Stage 1 的 stale,不更新 working[idx]
                }
              }(),
          ],
        );

        // Stage 2 全部完成 → yield 1 次最终结果,UI 无声替换为新数据。
        if (!output.isClosed && myGen == generation) {
          if (kDebugMode) {
            debugPrint('[Dashboard] stage2 final yield');
          }
          output.add(List.unmodifiable(working));
        }
      }
    } finally {
      running = false;
    }
  }

  final sub = repo.watchAll().listen((assets) {
    latest = assets;
    unawaited(processLatest());
  });

  ref.onDispose(() {
    sub.cancel();
    output.close();
  });

  return output.stream;
});

PriceQuote _quoteFromCache(PriceCache c) {
  return PriceQuote(
    symbol: c.symbol,
    category: c.category,
    price: Decimal.parse(c.price),
    currency: c.currency,
    dayChangePercent: c.dayChangePercent == null
        ? null
        : Decimal.tryParse(c.dayChangePercent!),
    fetchedAt: c.fetchedAt,
    source: c.source,
  );
}

/// 帮助函数:从当前 ref 构造 PortfolioAggregator(已含 FxConverter)。
/// 多个 provider 内复用,避免每个 provider 都重复 watch fxRates / baseCurrency。
finance.PortfolioAggregator _aggregator(
  Ref ref,
  List<PortfolioHolding> holdings,
) {
  final rates = ref.watch(fxRatesProvider).valueOrNull;
  final baseCcy = ref.watch(baseCurrencyProvider);
  final fx = finance.FxConverter(rates: rates, baseCurrency: baseCcy);
  return finance.PortfolioAggregator(holdings, fx);
}

/// 组合总市值(折算到当前 baseCurrency)。
final portfolioTotalValueProvider = Provider<AsyncValue<Decimal>>((ref) {
  return ref.watch(portfolioHoldingsProvider).whenData((list) {
    return _aggregator(ref, list).totalValueInBase.amount;
  });
});

/// 组合总收益(quote 缺失的 holding 跳过;多币种已折 base)。
/// 全部缺失返 0(沿用旧行为,UI 用 != 0 判断有效)。
final portfolioTotalProfitProvider = Provider<AsyncValue<Decimal>>((ref) {
  return ref.watch(portfolioHoldingsProvider).whenData((list) {
    return _aggregator(ref, list).totalProfitInBase?.amount ?? Decimal.zero;
  });
});

/// 组合累计收益率(profit / totalCost × 100,多币种已折 base)。
/// 数据不足返 null(UI 显示 "--" 或 fallback)。
final portfolioCumulativeReturnPercentProvider =
    Provider<AsyncValue<double?>>((ref) {
  return ref.watch(portfolioHoldingsProvider).whenData((list) {
    return _aggregator(ref, list).cumulativeReturnPercent;
  });
});

/// 组合今日涨跌:金额(base)+ 百分比。
/// 旧 PortfolioTodayChange class 保留,UI 在用。
class PortfolioTodayChange {
  final Decimal amount;
  final double percent;
  const PortfolioTodayChange(this.amount, this.percent);
}

final portfolioTodayChangeProvider =
    Provider<AsyncValue<PortfolioTodayChange?>>((ref) {
  return ref.watch(portfolioHoldingsProvider).whenData((list) {
    final tc = _aggregator(ref, list).todayChange;
    if (tc == null) return null;
    return PortfolioTodayChange(tc.amount.amount, tc.percent);
  });
});

/// 按 category 聚合的配置比例(百分比,多币种已折 base)。
final portfolioAllocationProvider =
    Provider<AsyncValue<List<PortfolioAllocation>>>((ref) {
  return ref.watch(portfolioHoldingsProvider).whenData((list) {
    return _aggregator(ref, list)
        .allocation
        .map(
          (c) => PortfolioAllocation(
            category: c.category,
            percent: c.percent,
          ),
        )
        .toList();
  });
});

/// 是否隐藏金额。
final hideAmountsProvider = StateProvider<bool>((ref) => false);

/// Dashboard 顶部周期选择器。
///
/// 持久化:bootstrapSettings 读初值 → settingsStream 监听后续 DB 改动 →
/// 用户切 chip 时调 `.set(r)` 写 DB + 乐观更新 state。冷启动恢复上次选择。
///
/// DashboardRange enum 在 lib/core/finance/range_mapping.dart,文件顶部 re-export。
class DashboardRangeNotifier extends Notifier<DashboardRange> {
  @override
  DashboardRange build() {
    final bootstrap = ref.watch(bootstrapSettingsProvider);
    ref.listen<AsyncValue<AppSettingsTableData>>(
      settingsStreamProvider,
      (_, next) {
        next.whenData((s) {
          final parsed = _parse(s.dashboardRange);
          if (parsed != state) state = parsed;
        });
      },
    );
    return _parse(bootstrap.dashboardRange);
  }

  Future<void> set(DashboardRange r) async {
    if (state == r) return;
    state = r;
    await ref.read(settingsRepositoryProvider).setDashboardRange(r.name);
  }

  static DashboardRange _parse(String? raw) {
    if (raw == null) return DashboardRange.w1;
    for (final r in DashboardRange.values) {
      if (r.name == raw) return r;
    }
    return DashboardRange.w1;
  }
}

final dashboardRangeProvider =
    NotifierProvider<DashboardRangeNotifier, DashboardRange>(
  DashboardRangeNotifier.new,
);

/// 组合净值曲线。
///
/// 三级数据源（优先级从高到低）：
///
/// 1. **真实 snapshot**（`snapshots.length >= 2`）—— 从 portfolio_snapshots
///    表拉。用户连续用 app 几天后的稳态。
///
/// 2. **真实历史合成**（snapshot 不足时）—— 各 holding 的 Yahoo /history ×
///    当前 quantity 加权聚合。真实价格 + "假设当前持仓不变"的回放，比单纯
///    随机游走更有意义，新用户首日也能看到走势。
///
/// 3. **平滑示意 fallback**（历史接口全部失败时）—— 基于当前总值合成一段
///    drift+noise 走势。极端兜底，UI 通过 [trendIsSyntheticProvider] 挂"示例"。
///
/// 切换主货币时：snapshot/history 的 currency != 当前 → 用 fxRates 折算。
/// 全部 transactions 中最早的日期 —— "最大" 周期下用作 cutoff,让 chip
/// 端点差 ≈ 真实持有期 P&L,跟分析页 profit/totalCost 对得上。
///
/// StreamProvider:跟着 transactions 表 watchAll 实时重算 —— 删流水后这里
/// 会立即 yield 新的 earliest,下游 trendSeriesProvider 自动 recompute。
/// 之前用 FutureProvider + watchAll().first 只取首帧值,删流水后值卡住不变。
final earliestTransactionDateProvider = StreamProvider<DateTime?>((ref) {
  final repo = ref.watch(transactionRepositoryProvider);
  return repo.watchAll().map((all) {
    if (all.isEmpty) return null;
    return all.map((t) => t.date).reduce((a, b) => a.isBefore(b) ? a : b);
  });
});

/// 持久化的趋势曲线 cache(每个 (range, baseCurrency) 一份)。
/// 冷启动时 dashboard 直接用它秒渲染,等 trendSeriesProvider 真值出来再替换。
/// 不写 cache,只读;写由 trendSeriesProvider 计算完后 fire-and-forget 完成。
final cachedTrendSeriesProvider =
    FutureProvider.autoDispose.family<List<double>?, DashboardRange>(
  (ref, range) async {
    ref.keepAlive();
    final repo = ref.watch(trendSeriesCacheRepositoryProvider);
    final base = ref.watch(baseCurrencyProvider);
    return repo.find(range: range, baseCurrency: base);
  },
);

/// 趋势曲线 family —— 按 DashboardRange 参数化。Dashboard / Analytics 都用,
/// 各自传不同 range。每个 range 是独立 cache 单元(切换时不会重算其他)。
///
/// 计算成功后 fire-and-forget 写 trend_series_cache,让下次冷启动 UI 直接
/// 用持久化 cache 秒渲染(`cachedTrendSeriesProvider`)。
final trendSeriesProvider =
    FutureProvider.family<List<double>, DashboardRange>(
        (ref, range) async {
  // keepAlive:Riverpod FutureProvider.family 默认 autoDispose,切走 dashboard
  // tab 后 5 个 range cache 全丢,回来要重算。常驻让 dashboard 进入时预热的
  // 5 个 range 缓存稳定可用,切 range 时 cached 命中率接近 100%。
  ref.keepAlive();
  final baseCcy = ref.watch(baseCurrencyProvider);
  final rates = ref.watch(fxRatesProvider).valueOrNull;
  final repo = ref.watch(portfolioSnapshotRepositoryProvider);
  final trendCacheRepo = ref.watch(trendSeriesCacheRepositoryProvider);

  // 计算结果出来后统一写 cache(非空才写,避免空覆盖好数据)。
  void persist(List<double> series) {
    if (series.isEmpty) return;
    Future(() async {
      try {
        await trendCacheRepo.upsert(
          range: range,
          baseCurrency: baseCcy,
          series: series,
        );
      } catch (_) {/* silent */}
    });
  }

  // === cutoff 计算 ===
  // range == all 时优先用最早交易日,这样 chip 端点差 = 真实持有期 P&L,
  // 跟分析页 cumulative profit/cost 对得上。其他 range 按 duration 推算。
  DateTime since;
  if (range == DashboardRange.all) {
    final earliestTx = await ref.watch(earliestTransactionDateProvider.future);
    since = earliestTx ?? DateTime.now().subtract(range.duration);
  } else {
    since = DateTime.now().subtract(range.duration);
  }

  // === Tier 1: 真实 snapshot ===
  // 命中条件:snapshot 密度 >= range_days / 3(平均每 3 天至少 1 条)。
  // 稀疏数据 fall through 到 Tier 2(真实 history × 当前持仓)。
  final snapshots = await repo.readSince(since);
  final effectiveRangeDays = range == DashboardRange.all
      ? DateTime.now().difference(since).inDays.clamp(1, 1 << 30)
      : range.duration.inDays;
  final minSnapshots = (effectiveRangeDays / 3).ceil().clamp(2, 1 << 30);
  if (snapshots.length >= minSnapshots) {
    final fxConverter =
        finance.FxConverter(rates: rates, baseCurrency: baseCcy);
    final result = snapshots.map((s) {
      final v = Decimal.tryParse(s.totalValue) ?? Decimal.zero;
      // snapshot.baseCurrency 可能跟当前 baseCcy 不同(用户切过基准币),走 FX
      return fxConverter
          .toBase(finance.Money(v, s.baseCurrency))
          .amount
          .toDouble();
    }).toList();
    persist(result);
    return result;
  }

  // === Tier 2: 真实历史加权聚合(委托给 finance.aggregateHistoryToTrend)===
  // 阻塞模式:await 所有 holdings 的 history future 完成后再返回。
  // 之前用 valueOrNull 非阻塞 + 等数据到 trend 自动重算 = 每个 history 落地
  // 都让 trendSeriesProvider 重算一次,chart 数据反复变化 N 次,体验差。
  // 现在等所有 history 都到位再 yield 一次最终结果,首次出图慢几秒(网络
  // 决定),但视觉上"等都计算好了再刷新"。
  final holdings = ref.watch(portfolioHoldingsProvider).valueOrNull ?? const [];
  if (holdings.isEmpty) return const [];

  final histRange = range.historyRange;
  final perHist = await Future.wait(holdings.map((h) async {
    final isCash = h.category == AssetCategory.cash;
    final isOther = h.category == AssetCategory.other;
    final differentCcy = h.currency.toUpperCase() != baseCcy.toUpperCase();
    try {
      if (isCash && differentCcy) {
        return await ref.watch(
          fxHistoryProvider(
            FxHistoryKey(
              h.currency.toUpperCase(),
              baseCcy,
              histRange,
            ),
          ).future,
        );
      }
      if (isCash || isOther) return const <HistoryPoint>[];
      return await ref.watch(
        historyProvider(HistoryKey(h.symbol, h.category, histRange)).future,
      );
    } catch (_) {
      // 单个 history 拉失败 → 该 holding 走 baseline,不阻塞整体
      return const <HistoryPoint>[];
    }
  }),);

  final allDates = <DateTime>{};
  for (final list in perHist) {
    for (final p in list) {
      allDates.add(DateTime(p.time.year, p.time.month, p.time.day));
    }
  }
  if (allDates.length >= 2) {
    final result = finance.aggregateHistoryToTrend(
      holdings: holdings,
      perHist: perHist,
      sortedDates: allDates.toList()..sort(),
      cutoff: since,
      fx: finance.FxConverter(rates: rates, baseCurrency: baseCcy),
    );
    persist(result);
    return result;
  }

  // === Tier 3: 平滑示意 fallback ===
  final total = ref.watch(portfolioTotalValueProvider).valueOrNull;
  if (total == null || total == Decimal.zero) return const [];
  final result = finance.synthesizeTrend(total.toDouble(), range);
  persist(result);
  return result;
});

/// Dashboard 用 —— 转发到 family,使用当前 dashboardRange。
final portfolioTrendSeriesProvider = FutureProvider<List<double>>((ref) {
  final range = ref.watch(dashboardRangeProvider);
  return ref.watch(trendSeriesProvider(range).future);
});

/// 组合"这段窗口"的涨跌:用 portfolioTrendSeriesProvider 端点差(end - start)。
/// 数据 < 2 点 → null,UI 回退到 portfolioTodayChangeProvider 显示"今日"语义。
class PortfolioPeriodChange {
  /// 当前 range 端点差(base 货币单位绝对值)
  final double absAmount;
  /// 当前 range 涨跌百分比(end / start - 1) * 100,可负
  final double percent;
  const PortfolioPeriodChange(this.absAmount, this.percent);
}

final portfolioPeriodChangeProvider =
    Provider<AsyncValue<PortfolioPeriodChange?>>((ref) {
  final range = ref.watch(dashboardRangeProvider);
  final holdings = ref.watch(portfolioHoldingsProvider).valueOrNull ?? const [];
  final series = ref.watch(portfolioTrendSeriesProvider);

  PortfolioPeriodChange? compute(List<double> list) {
    final agg = _aggregator(ref, holdings);
    final calc = finance.PeriodCalculator(
      trendSeries: list,
      portfolio: agg,
      range: range,
    );
    final pc = calc.computeChange();
    if (pc == null) return null;
    return PortfolioPeriodChange(
      pc.rate.delta.amount.toDouble(),
      pc.rate.percent,
    );
  }

  // 冷启动 fallback:live trend 还在 loading 时,用 cachedTrendSeriesProvider
  // 持久化曲线先算 chip 数字,真值到了再 whenData 替换。否则首屏 chip 一直 "--"。
  if (series.isLoading) {
    final cached = ref.watch(cachedTrendSeriesProvider(range)).valueOrNull;
    if (cached != null && cached.length >= 2) {
      final pc = compute(cached);
      if (pc != null) return AsyncValue.data(pc);
    }
  }

  return series.whenData((list) {
    final pc = compute(list);
    if (pc == null) return null;
    return pc;
  });
});

/// 是否是 Tier 3 平滑示意 family —— 跟 trendSeriesProvider 同款判断。
final trendIsSyntheticProviderFamily =
    FutureProvider.family<bool, DashboardRange>((ref, range) async {
  final repo = ref.watch(portfolioSnapshotRepositoryProvider);
  // all 周期下用 earliestTx 作 since,跟 trendSeriesProvider 保持一致
  DateTime since;
  if (range == DashboardRange.all) {
    final earliestTx = await ref.watch(earliestTransactionDateProvider.future);
    since = earliestTx ?? DateTime.now().subtract(range.duration);
  } else {
    since = DateTime.now().subtract(range.duration);
  }
  final snapshots = await repo.readSince(since);
  final effectiveRangeDays = range == DashboardRange.all
      ? DateTime.now().difference(since).inDays.clamp(1, 1 << 30)
      : range.duration.inDays;
  final minSnapshots = (effectiveRangeDays / 3).ceil().clamp(2, 1 << 30);
  if (snapshots.length >= minSnapshots) return false; // Tier 1

  final holdings = ref.watch(portfolioHoldingsProvider).valueOrNull ?? const [];
  if (holdings.isEmpty) return false;
  final histRange = range.historyRange;
  final baseCcy = ref.watch(baseCurrencyProvider);
  for (final h in holdings) {
    final isCash = h.category == AssetCategory.cash;
    final isOther = h.category == AssetCategory.other;
    final differentCcy = h.currency.toUpperCase() != baseCcy.toUpperCase();
    List<HistoryPoint> list;
    if (isCash && differentCcy) {
      list = ref
              .watch(
                fxHistoryProvider(
                  FxHistoryKey(
                    h.currency.toUpperCase(),
                    baseCcy,
                    histRange,
                  ),
                ),
              )
              .valueOrNull ??
          const [];
    } else if (isCash || isOther) {
      continue;
    } else {
      list = ref
              .watch(
                historyProvider(
                  HistoryKey(h.symbol, h.category, histRange),
                ),
              )
              .valueOrNull ??
          const [];
    }
    if (list.length >= 2) return false; // Tier 2 命中
  }
  return true; // 真没数据
});

/// Dashboard 用 —— 转发到 family。
final trendIsSyntheticProvider = FutureProvider<bool>((ref) {
  final range = ref.watch(dashboardRangeProvider);
  return ref.watch(trendIsSyntheticProviderFamily(range).future);
});

// _aggregateHistoryToTrend / _synthesizeTrend 已搬到 lib/core/finance/。
// _durationOf / _dashboardToHistoryRange / _truncateDay 已删除,改用
// DashboardRangeMapping extension 和 finance.aggregateHistoryToTrend 内部
// helper(都在 range_mapping.dart / trend_aggregator.dart)。
