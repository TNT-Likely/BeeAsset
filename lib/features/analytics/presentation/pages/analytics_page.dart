// Analytics 页：对齐设计稿 screens-more.jsx § ScreenAnalytics。
//
// 范围：
//   ✅ 大标题 "分析" + 副标题 "截至 HH:mm" + 周/月/年 segment
//   ✅ KPI grid 2×2（总市值 / 累计收益 / 收益率 / 持仓数）+ spark
//   ✅ 资产配置 · 目标 vs 当前（横向渐变条 + 类目列表 + 偏离 %）
//   ✅ 日收益热力图 + Top 持仓 + Bee 提示（全部免费，无 Pro 门禁）

import 'dart:math' as math;

import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../../../app/router/routes.dart';
import '../../../../core/enums/asset_category.dart';
import '../../../../core/finance/portfolio_aggregator.dart';
import '../../../../core/utils/asset_category_label.dart';
import '../../../../core/utils/currency_symbol.dart';
import '../../../../core/utils/number_format.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../services/price/price_providers.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/bee_color_tokens.dart';
import '../../../../theme/theme_providers.dart';
import '../../../../widgets/widgets.dart';
import '../../../dashboard/providers/dashboard_providers.dart';
import '../../../portfolio/models/portfolio_holding.dart';
import '../../providers/allocation_target_providers.dart';
import '../../providers/analytics_providers.dart';

class AnalyticsPage extends ConsumerWidget {
  const AnalyticsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    final base = ref.watch(baseCurrencyProvider);
    final baseSym = currencySymbol(base);
    final holdings =
        ref.watch(portfolioHoldingsProvider).valueOrNull ?? const [];
    final total =
        ref.watch(portfolioTotalValueProvider).valueOrNull ?? Decimal.zero;
    final profit =
        ref.watch(portfolioTotalProfitProvider).valueOrNull ?? Decimal.zero;
    final allocation =
        ref.watch(portfolioAllocationProvider).valueOrNull ?? const [];
    final period = ref.watch(analyticsPeriodProvider);

    // Period-aware KPI：snapshot 充足时用周期数据，不足 fallback cumulative
    final periodGain = ref.watch(periodGainProvider).valueOrNull;
    final periodReturn = ref.watch(periodReturnPercentProvider).valueOrNull;
    final periodHoldingsChange =
        ref.watch(periodHoldingsChangeProvider).valueOrNull;
    // 周期数据是否充足（snapshot >= 2）。不足时 KPI fallback cumulative，UI
    // 上挂一行小字让用户知道为何切换 W/M/Y 没差异。
    final hasPeriodData =
        ref.watch(periodHasRealDataProvider).valueOrNull ?? false;

    if (holdings.isEmpty) {
      return BeeScaffold(
        appBar: AppBar(
          title: Text(
            l10n.analyticsTitle,
            style: Theme.of(context).textTheme.titleLarge,
          ),
        ),
        body: BeeEmptyState(
          icon: Icons.analytics_outlined,
          title: l10n.analyticsEmptyTitle,
          subtitle: l10n.analyticsEmptySubtitle,
        ),
      );
    }

    // 累计收益率走 dashboard 的 portfolioCumulativeReturnPercentProvider
    // (内部用 PortfolioAggregator 已折 base,跟 Bee 卡同源)。
    final cumulativeProfitPct =
        ref.watch(portfolioCumulativeReturnPercentProvider).valueOrNull ?? 0.0;
    final now = DateFormat('HH:mm').format(DateTime.now());

    // KPI 显示值：周期数据优先，不足 fallback 累计
    final gainDec = periodGain ?? profit;
    final returnPct = periodReturn ?? cumulativeProfitPct;

    return BeeScaffold(
      appBar: AppBar(toolbarHeight: 0),
      body: ListView(
        padding: const EdgeInsets.only(bottom: BeeSpacing.xxl),
        children: [
          // ─── 大标题 ───
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 4),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.analyticsTitle,
                        style: Theme.of(context)
                            .textTheme
                            .displayMedium
                            ?.copyWith(height: 1.1),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        l10n.analyticsSubtitleAsOf(now),
                        style: Theme.of(context)
                            .textTheme
                            .labelSmall
                            ?.copyWith(color: colors.ink3),
                      ),
                    ],
                  ),
                ),
                _PeriodToggle(
                  current: period,
                  onChange: (p) =>
                      ref.read(analyticsPeriodProvider.notifier).state = p,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // 周期数据不足提示（snapshot < 2 时切 W/M/Y 都 fallback cumulative
          // 没差异，给用户一行说明）
          if (!hasPeriodData)
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 0, 20, 10),
              child: Text(
                l10n.analyticsPeriodAccumulating,
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: colors.ink4,
                      letterSpacing: 0.2,
                    ),
              ),
            ),

          // ─── KPI grid 2×2 ───
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: GridView.count(
              crossAxisCount: 2,
              crossAxisSpacing: 10,
              mainAxisSpacing: 10,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              childAspectRatio: 2.1,
              children: [
                _KpiTile(
                  label: l10n.analyticsKpiTotalValue,
                  value:
                      '$baseSym${formatCompactAmount(total.toDouble(), l10n)}',
                  tint: colors.honey,
                  sparkKind: _SparkKind.value,
                ),
                _KpiTile(
                  label: l10n.analyticsKpiTotalProfit,
                  value:
                      '${gainDec >= Decimal.zero ? '+' : ''}$baseSym${formatCompactAmount(gainDec.toDouble(), l10n)}',
                  tint: gainDec >= Decimal.zero ? colors.gain : colors.loss,
                  sparkKind: _SparkKind.gain,
                ),
                _KpiTile(
                  label: l10n.analyticsKpiProfitPct,
                  value:
                      '${returnPct >= 0 ? '+' : ''}${returnPct.toStringAsFixed(2)}%',
                  tint: returnPct >= 0 ? colors.gain : colors.loss,
                  sparkKind: _SparkKind.returnPct,
                ),
                _KpiTile(
                  label: l10n.analyticsKpiHoldings,
                  // 持仓数 + 周期内变化（snapshot 不足时不显示变化）
                  value: periodHoldingsChange == null ||
                          periodHoldingsChange == 0
                      ? holdings.length.toString()
                      : '${holdings.length} (${periodHoldingsChange > 0 ? '+' : ''}$periodHoldingsChange)',
                  tint: colors.blue,
                  sparkKind: _SparkKind.holdings,
                ),
              ],
            ),
          ),
          const SizedBox(height: 14),

          // ─── 资产配置 · 目标 vs 当前（基础，免费可见）───
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _AllocationCard(
              allocation: allocation,
              targets:
                  ref.watch(allocationTargetsProvider).valueOrNull ?? const {},
              onEdit: () => context.pushNamed(AppRoutes.nAllocationTarget),
            ),
          ),
          const SizedBox(height: 14),

          // ─── 日收益热力图 + Top 持仓 + Bee 提示 ───
          // 全部免费开放（曾为 Pro 专属，随项目转为免费开源解除）。
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _HeatmapWidget(holdings: holdings),
          ),
          const SizedBox(height: 14),
          if (holdings.length > 1)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: _TopHoldingsCard(
                holdings: holdings,
                baseSym: baseSym,
              ),
            ),
          const SizedBox(height: 14),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: _BeeInsightCard(
              profitPct: cumulativeProfitPct,
              hasEnoughHistory: holdings.length >= 3,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── 周/月/年 Segment ───
class _PeriodToggle extends StatelessWidget {
  final AnalyticsPeriod current;
  final ValueChanged<AnalyticsPeriod> onChange;
  const _PeriodToggle({required this.current, required this.onChange});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    final items = [
      (AnalyticsPeriod.month, l10n.analyticsPeriodMonth),
      (AnalyticsPeriod.year, l10n.analyticsPeriodYear),
      (AnalyticsPeriod.all, l10n.analyticsPeriodAll),
    ];
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: colors.surface2,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (p, label) in items)
            GestureDetector(
              onTap: () => onChange(p),
              child: AnimatedContainer(
                duration: BeeMotion.fast,
                padding: const EdgeInsets.symmetric(horizontal: 9, vertical: 4),
                decoration: BoxDecoration(
                  color: current == p ? colors.honey : Colors.transparent,
                  borderRadius: BorderRadius.circular(7),
                ),
                child: Text(
                  label,
                  style: TextStyle(
                    fontSize: 11.5,
                    fontWeight:
                        current == p ? FontWeight.w600 : FontWeight.w500,
                    color: current == p ? colors.honeyInk : colors.ink3,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// KPI spark 数据来源:都基于 periodTrendSeries(已走过 3 级 fallback)。
/// value: 市值序列原值
/// gain: 市值序列减起点(累计涨跌轨迹)
/// returnPct: 市值序列除以起点(收益率轨迹)
/// holdings: 退化为占位 — 持仓数变化是离散的,sparkline 无意义,显示直线
enum _SparkKind { value, gain, returnPct, holdings }

class _KpiTile extends ConsumerWidget {
  final String label;
  final String value;
  final Color tint;
  final _SparkKind sparkKind;
  const _KpiTile({
    required this.label,
    required this.value,
    required this.tint,
    required this.sparkKind,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.beeColors;
    final series =
        ref.watch(periodTrendSeriesProvider).valueOrNull ?? const <double>[];
    final sparkData = _sparkData(series, sparkKind);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(fontSize: 11, color: colors.ink3),
            overflow: TextOverflow.ellipsis,
          ),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Expanded(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  alignment: Alignment.centerLeft,
                  child: Text(
                    value,
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.w700,
                      color: tint,
                      letterSpacing: -0.5,
                    ),
                  ),
                ),
              ),
              if (sparkData.length >= 2)
                BeeSparkline(
                  data: sparkData,
                  width: 50,
                  height: 22,
                  color: tint,
                ),
            ],
          ),
        ],
      ),
    );
  }

  static List<double> _sparkData(List<double> series, _SparkKind kind) {
    if (series.length < 2) return const [];
    switch (kind) {
      case _SparkKind.value:
        return series;
      case _SparkKind.gain:
        final start = series.first;
        return series.map((v) => v - start).toList();
      case _SparkKind.returnPct:
        final start = series.first;
        if (start == 0) return const [];
        return series.map((v) => (v - start) / start * 100).toList();
      case _SparkKind.holdings:
        // 持仓数是离散值,sparkline 没意义。返回空让 spark 不显示。
        return const [];
    }
  }
}

// ─── 资产配置 · 目标 vs 当前 ───
class _AllocationCard extends StatelessWidget {
  final List<PortfolioAllocation> allocation;
  final Map<AssetCategory, int> targets;
  final VoidCallback onEdit;
  const _AllocationCard({
    required this.allocation,
    required this.targets,
    required this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    if (allocation.isEmpty) return const SizedBox.shrink();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  '${l10n.analyticsSectionAllocation} · ${l10n.analyticsAllocationTargetVsCurrent}',
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: colors.ink,
                  ),
                ),
              ),
              IconButton(
                tooltip: l10n.allocationTargetTitle,
                icon: Icon(Icons.tune, size: 18, color: colors.ink3),
                visualDensity: VisualDensity.compact,
                padding: EdgeInsets.zero,
                constraints: const BoxConstraints(minWidth: 32, minHeight: 32),
                onPressed: onEdit,
              ),
            ],
          ),
          const SizedBox(height: 14),

          // 渐变分段条
          ClipRRect(
            borderRadius: BorderRadius.circular(5),
            child: Container(
              height: 10,
              color: colors.surface2,
              child: Row(
                children: [
                  for (final seg in allocation)
                    Expanded(
                      flex: seg.percent.round().clamp(1, 100),
                      child: Container(
                        color: _categoryColor(seg.category, colors),
                      ),
                    ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 14),

          // 类目详情行
          for (final seg in allocation)
            _AllocationRow(
              label: assetCategoryLabel(seg.category, l10n),
              current: seg.percent,
              target: targets[seg.category]?.toDouble() ?? 0,
              color: _categoryColor(seg.category, colors),
              isLast: seg == allocation.last,
            ),
        ],
      ),
    );
  }
}

class _AllocationRow extends StatelessWidget {
  final String label;
  final double current;
  final double target;
  final Color color;
  final bool isLast;
  const _AllocationRow({
    required this.label,
    required this.current,
    required this.target,
    required this.color,
    required this.isLast,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    final diff = current - target;
    final up = diff >= 0;
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        border: Border(
          bottom: isLast
              ? BorderSide.none
              : BorderSide(color: colors.border, width: 0.5),
        ),
      ),
      child: Row(
        children: [
          Container(
            width: 10,
            height: 10,
            decoration: BoxDecoration(
              color: color,
              borderRadius: BorderRadius.circular(3),
            ),
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13,
                color: colors.ink,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          SizedBox(
            width: 54,
            child: Text(
              l10n.analyticsAllocationTarget(target.round()),
              style: TextStyle(fontSize: 11.5, color: colors.ink4),
              textAlign: TextAlign.right,
            ),
          ),
          SizedBox(
            width: 46,
            child: Text(
              '${current.toStringAsFixed(1)}%',
              style: TextStyle(
                fontSize: 13,
                color: colors.ink,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.right,
            ),
          ),
          SizedBox(
            width: 50,
            child: Text(
              '${up ? '+' : ''}${diff.toStringAsFixed(1)}%',
              style: TextStyle(
                fontSize: 11,
                color: up ? colors.gain : colors.loss,
                fontWeight: FontWeight.w600,
              ),
              textAlign: TextAlign.right,
            ),
          ),
        ],
      ),
    );
  }
}

Color _categoryColor(AssetCategory c, BeeColors colors) {
  return switch (c) {
    AssetCategory.stock => colors.honey,
    AssetCategory.etf => colors.blue,
    AssetCategory.fund => colors.honeySoft,
    AssetCategory.crypto => colors.violet,
    AssetCategory.commodity => colors.honeyDeep,
    AssetCategory.cash => colors.green,
    AssetCategory.other => colors.ink3,
  };
}

// ─── Top 持仓 ───
/// Top 持仓：排名、金额、占比全部按「折算到基准货币之后」的口径，和页面顶部的
/// 总市值同源（`PortfolioAggregator`）。原始币种金额不能直接比 —— $2 万和 ¥2 万
/// 不是一个量级，直接排会给出错误的名次和金额。
class _TopHoldingsCard extends ConsumerWidget {
  final List<PortfolioHolding> holdings;
  final String baseSym;
  const _TopHoldingsCard({required this.holdings, required this.baseSym});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    final agg = PortfolioAggregator(holdings, ref.watch(fxConverterProvider));
    final top = agg.sortedByBaseValueDesc().take(5).toList();
    final total = agg.totalValueInBase.amount;

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.analyticsSectionTopHoldings,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: colors.ink,
            ),
          ),
          const SizedBox(height: 12),
          for (final h in top)
            _TopHoldingRow(
              holding: h,
              value: agg.baseValueOf(h),
              total: total,
              baseSym: baseSym,
            ),
        ],
      ),
    );
  }
}

/// [value] 与 [total] 都已经是基准货币口径的金额。
class _TopHoldingRow extends StatelessWidget {
  final PortfolioHolding holding;
  final Decimal value;
  final Decimal total;
  final String baseSym;
  const _TopHoldingRow({
    required this.holding,
    required this.value,
    required this.total,
    required this.baseSym,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    final ratio = total == Decimal.zero
        ? 0.0
        : (value / total).toDouble().clamp(0.0, 1.0);
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 7),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  holding.symbol,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: colors.ink,
                  ),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              Text(
                '$baseSym${formatCompactAmount(value.toDouble(), l10n)} · ${(ratio * 100).toStringAsFixed(1)}%',
                style: TextStyle(fontSize: 11.5, color: colors.ink3),
              ),
            ],
          ),
          const SizedBox(height: 5),
          Container(
            height: 6,
            decoration: BoxDecoration(
              color: colors.surface2,
              borderRadius: BorderRadius.circular(3),
            ),
            child: FractionallySizedBox(
              alignment: Alignment.centerLeft,
              widthFactor: ratio == 0 ? 0.02 : ratio,
              child: Container(
                decoration: BoxDecoration(
                  color: colors.honey,
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// ─── Bee 洞察 ───
class _BeeInsightCard extends StatelessWidget {
  final double profitPct;
  final bool hasEnoughHistory;
  const _BeeInsightCard({
    required this.profitPct,
    required this.hasEnoughHistory,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;

    final String body;
    if (!hasEnoughHistory) {
      body = l10n.analyticsBeeInsightComing;
    } else if (profitPct >= 0) {
      body = l10n.analyticsBeeInsightPositive(profitPct.toStringAsFixed(2));
    } else {
      body = l10n.analyticsBeeInsightNegative(profitPct.toStringAsFixed(2));
    }

    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            colors.honey.withValues(alpha: 0.125),
            colors.surface,
          ],
          stops: const [0, 0.65],
        ),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.honey.withValues(alpha: 0.27)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 26,
                height: 26,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: colors.honey,
                  shape: BoxShape.circle,
                ),
                child: Text(
                  'AI',
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w700,
                    color: colors.honeyInk,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                l10n.analyticsBeeInsightTitle,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: colors.ink,
                ),
              ),
              const Spacer(),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                decoration: BoxDecoration(
                  color: colors.honey,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  l10n.analyticsBeeInsightBadge,
                  style: TextStyle(
                    fontSize: 10,
                    fontWeight: FontWeight.w600,
                    color: colors.honeyInk,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(
            body,
            style: TextStyle(
              fontSize: 13.5,
              color: colors.ink2,
              height: 1.6,
            ),
          ),
        ],
      ),
    );
  }
}

// ═══════════════════ 日收益热力图 ═══════════════════
//
// 设计稿 screens-more.jsx 用 HexHeatmap (cols=7, cells=30, size=32, gap=4)
// 平顶六边形蜂窝排列。MVP 阶段没有 portfolio daily snapshot，用 holdings 的
// dayChangePercent 当种子合成 30 天示意 cells —— 用户能看到设计稿同款视觉，
// 同时卡上标 "示例 · 数据积累中" 不误导。W8 接快照后换真值。

class _HeatCell {
  /// 0-1 的强度（驱动 alpha）；越接近 1 越饱和
  final double intensity;

  /// 当日是涨还是跌
  final bool gain;
  const _HeatCell({required this.intensity, required this.gain});
}

List<_HeatCell> _synthesizeHeatmap(List<PortfolioHolding> holdings) {
  // 种子从 holdings symbols + dayChange 派生，让"数据"看上去和实际持仓相关
  var seed = 1469598103;
  for (final h in holdings) {
    for (final c in h.symbol.codeUnits) {
      seed = (seed * 16777619) ^ c;
    }
    final pct = h.dayChangePercent ?? 0;
    seed = (seed * 16777619) ^ (pct * 100).round();
  }
  final rng = math.Random(seed.toUnsigned(31));
  // 留一点偏向涨，反映"持有者正经历正收益"的观感（如果整体亏，也会随机翻面）
  final overallUp = holdings.fold<double>(
        0,
        (a, h) => a + (h.dayChangePercent ?? 0),
      ) >=
      0;
  return List.generate(30, (i) {
    final raw = rng.nextDouble();
    final gain = overallUp ? raw > 0.35 : raw > 0.55;
    return _HeatCell(
      intensity: 0.25 + rng.nextDouble() * 0.7,
      gain: gain,
    );
  });
}

/// 热力图外壳：watch dailyPnlSeriesProvider(m1 trend series 的日差)。
/// 数据源是合成(Tier 3)时挂"示例"提示;真实 trend(Tier 1/2)时不提示。
class _HeatmapWidget extends ConsumerWidget {
  final List<PortfolioHolding> holdings;
  const _HeatmapWidget({required this.holdings});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final pnlAsync = ref.watch(dailyPnlSeriesProvider);
    final realPnl = pnlAsync.valueOrNull ?? const <DailyPnl>[];
    final isSynthetic =
        ref.watch(heatmapIsSyntheticProvider).valueOrNull ?? false;
    final cells = realPnl.length >= 2
        ? _pnlToCells(realPnl)
        : _synthesizeHeatmap(holdings);
    return _HeatmapCard(cells: cells, isSynthetic: isSynthetic);
  }
}

/// 真实日盈亏 → _HeatCell 强度色阶：abs/maxAbs 归一到 [0.25, 0.95]。
List<_HeatCell> _pnlToCells(List<DailyPnl> series) {
  final maxAbs = series.fold<double>(0, (a, d) => math.max(a, d.pnl.abs()));
  return series.map((d) {
    final intensity = maxAbs == 0
        ? 0.25
        : (0.25 + 0.7 * (d.pnl.abs() / maxAbs)).clamp(0.25, 0.95);
    return _HeatCell(intensity: intensity, gain: d.pnl >= 0);
  }).toList();
}

class _HeatmapCard extends StatelessWidget {
  final List<_HeatCell> cells;
  final bool isSynthetic;
  const _HeatmapCard({required this.cells, this.isSynthetic = false});

  @override
  Widget build(BuildContext context) {
    final colors = context.beeColors;
    final l10n = AppLocalizations.of(context);
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      l10n.analyticsHeatmapTitle,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: colors.ink,
                      ),
                    ),
                    if (isSynthetic) ...[
                      const SizedBox(height: 2),
                      Text(
                        l10n.dashboardTrendSyntheticHint,
                        style: TextStyle(
                          fontSize: 10.5,
                          color: colors.ink4,
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              _Legend(colors: colors),
            ],
          ),
          const SizedBox(height: 14),
          Center(
            child: SizedBox(
              width: 220,
              height: 165,
              child: CustomPaint(
                painter: _HoneycombPainter(
                  cells: cells,
                  gainColor: colors.gain,
                  lossColor: colors.loss,
                  hexSize: 28,
                  gap: 4,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _Legend extends StatelessWidget {
  final BeeColors colors;
  const _Legend({required this.colors});

  @override
  Widget build(BuildContext context) {
    final stops = [
      colors.loss.withValues(alpha: 0.55),
      colors.loss.withValues(alpha: 0.22),
      colors.surface3,
      colors.gain.withValues(alpha: 0.22),
      colors.gain.withValues(alpha: 0.55),
      colors.gain,
    ];
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Builder(
          builder: (ctx) => Text(
            AppLocalizations.of(ctx).analyticsHeatmapLoss,
            style: TextStyle(fontSize: 10, color: colors.ink3),
          ),
        ),
        const SizedBox(width: 6),
        Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            for (final c in stops) Container(width: 10, height: 10, color: c),
          ],
        ),
        const SizedBox(width: 6),
        Builder(
          builder: (ctx) => Text(
            AppLocalizations.of(ctx).analyticsHeatmapGain,
            style: TextStyle(fontSize: 10, color: colors.ink3),
          ),
        ),
      ],
    );
  }
}

class _HoneycombPainter extends CustomPainter {
  final List<_HeatCell> cells;
  final Color gainColor;
  final Color lossColor;
  final double hexSize; // 平顶六边形横向直径
  final double gap;

  _HoneycombPainter({
    required this.cells,
    required this.gainColor,
    required this.lossColor,
    required this.hexSize,
    required this.gap,
  });

  static const _cols = 6;
  static const _rows = 5;

  @override
  void paint(Canvas canvas, Size size) {
    // 平顶六边形：W = hexSize, H = sqrt(3)/2 * hexSize
    final w = hexSize;
    final h = math.sqrt(3) / 2 * hexSize;
    // 列间距 = 3/4 * W；行间距 = H；奇数列偏移 H/2
    final colStep = 0.75 * w + gap * 0.7;
    final rowStep = h + gap;
    final totalW = colStep * (_cols - 1) + w;
    final totalH = rowStep * (_rows - 0.5);
    final originX = (size.width - totalW) / 2;
    final originY = (size.height - totalH) / 2;

    var idx = 0;
    for (var c = 0; c < _cols; c++) {
      final cx = originX + c * colStep + w / 2;
      final yOffset = (c.isOdd) ? rowStep / 2 : 0.0;
      for (var r = 0; r < _rows; r++) {
        if (idx >= cells.length) return;
        final cell = cells[idx++];
        final cy = originY + r * rowStep + h / 2 + yOffset;
        final base = cell.gain ? gainColor : lossColor;
        final fill = base.withValues(alpha: cell.intensity);
        _drawHex(canvas, Offset(cx, cy), w / 2, fill);
      }
    }
  }

  void _drawHex(Canvas canvas, Offset center, double radius, Color color) {
    // 平顶六边形：顶点角度 0/60/120/180/240/300
    final path = Path();
    for (var i = 0; i < 6; i++) {
      final angle = math.pi / 3 * i; // 0, 60, ...
      final x = center.dx + radius * math.cos(angle);
      final y = center.dy + radius * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, Paint()..color = color);
  }

  @override
  bool shouldRepaint(_HoneycombPainter old) =>
      old.cells != cells ||
      old.gainColor != gainColor ||
      old.lossColor != lossColor;
}
