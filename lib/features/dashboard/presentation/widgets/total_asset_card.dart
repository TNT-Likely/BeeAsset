// Dashboard 顶部：总资产大数字 + 涨跌 chip + 隐藏金额按钮。
// W4-5b 起：从 `portfolioTotalValueProvider` / `portfolioTodayChangeProvider`
// 读数据；loading/error 时都降级为 "--" 占位，不 blocking 整个首屏。
//
// chip 文案 + 数值跟 dashboardRange chip 联动:
//   - 有 period(trend series 端点差可算)→ "近 1 周/月/年" + period 数据
//   - 无 period(数据不足)→ 回退"今日" + quote.dayChange

import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/currency_symbol.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/bee_color_tokens.dart';
import '../../../../theme/theme_providers.dart';
import '../../providers/dashboard_providers.dart';

class TotalAssetCard extends ConsumerStatefulWidget {
  const TotalAssetCard({super.key});

  @override
  ConsumerState<TotalAssetCard> createState() => _TotalAssetCardState();
}

class _TotalAssetCardState extends ConsumerState<TotalAssetCard> {
  // 缓存上次 period + 它对应的 range。
  // periodChangeProvider watch trendSeriesProvider,后者内部 watch 各 holding
  // 的 historyProvider,history 增量到达会让 period 反复 invalidate。期间
  // valueOrNull 短暂 null,我们用 _lastPeriod(同 range)垫底,UI 静默不闪。
  PortfolioPeriodChange? _lastPeriod;
  DashboardRange? _lastPeriodRange;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    final totalAsync = ref.watch(portfolioTotalValueProvider);
    final todayAsync = ref.watch(portfolioTodayChangeProvider);
    final periodAsync = ref.watch(portfolioPeriodChangeProvider);
    final range = ref.watch(dashboardRangeProvider);
    final hidden = ref.watch(hideAmountsProvider);
    final baseSym = currencySymbol(ref.watch(baseCurrencyProvider));

    final total = totalAsync.valueOrNull ?? Decimal.zero;

    // chip 数据三级回退:
    //   1. 当前 range 有非空 latest → 用 latest
    //   2. 同 range 的上次缓存 → 静默用,UI 不闪
    //   3. 真没数据 / 切到没缓存的 range → 回退 today(quote.dayChange)
    final latestPeriod = periodAsync.valueOrNull;
    if (latestPeriod != null) {
      _lastPeriod = latestPeriod;
      _lastPeriodRange = range;
    }
    final period = latestPeriod ??
        (_lastPeriodRange == range ? _lastPeriod : null);
    final today = todayAsync.valueOrNull;
    final useToday = period == null;
    final hasChange = useToday ? today != null : true;
    final changeAbs =
        useToday ? (today?.amount.toDouble() ?? 0.0) : period.absAmount.abs();
    final changePct = useToday ? (today?.percent ?? 0.0) : period.percent;
    final up = useToday
        ? (today != null && today.amount >= Decimal.zero)
        : period.percent >= 0;
    final accent = hasChange ? (up ? colors.gain : colors.loss) : colors.ink3;

    final periodLabel = _periodLabel(l10n, range, useToday);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 标签单独一行 —— 隐藏金额按钮已上移到 AppBar 右侧（符合设计稿）
        Text(
          l10n.dashboardTotalAssets,
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: colors.ink3,
                letterSpacing: 0.4,
              ),
        ),
        const SizedBox(height: BeeSpacing.xs),
        Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Text(
              hidden ? '•••••••' : '$baseSym${_fmtInt(total.toDouble())}',
              style: Theme.of(context).textTheme.displayLarge?.copyWith(
                    color: colors.ink,
                    height: 1.0,
                  ),
            ),
            if (!hidden)
              Padding(
                padding: const EdgeInsets.only(bottom: BeeSpacing.sm),
                child: Text(
                  '.${_fmtCents(total.toDouble())}',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        color: colors.ink3,
                      ),
                ),
              ),
          ],
        ),
        const SizedBox(height: BeeSpacing.md),
        // 静默更新:不再对 periodLoading 半透明。chip 数据走 _lastPeriod 同
        // range 垫底,trendSeriesProvider 反复 invalidate 期间 UI 看不出。
        Row(
          children: [
            Container(
              padding: const EdgeInsets.symmetric(
                horizontal: BeeSpacing.md,
                vertical: BeeSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(BeeRadius.r5),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  if (hasChange) ...[
                    Icon(
                      up ? Icons.arrow_upward : Icons.arrow_downward,
                      size: BeeIconSize.xs,
                      color: accent,
                    ),
                    const SizedBox(width: BeeSpacing.xs),
                  ],
                  Text(
                    hidden
                        ? '•••'
                        : hasChange
                            ? '${up ? '+' : '-'}$baseSym${_fmtInt(changeAbs.abs())} · ${changePct.toStringAsFixed(2)}%'
                            : '--',
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: accent,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ],
              ),
            ),
            const SizedBox(width: BeeSpacing.sm),
            Text(
              periodLabel,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: colors.ink4,
                  ),
            ),
          ],
        ),
      ],
    );
  }

  /// 决定 chip 右侧文案。useToday=true 时(range=w1 或回退路径)用"今日";
  /// 否则按 range 切"近 N 月/年" / "全部"。
  String _periodLabel(
    AppLocalizations l10n,
    DashboardRange range,
    bool useToday,
  ) {
    if (useToday) return l10n.dashboardToday;
    return switch (range) {
      DashboardRange.w1 => l10n.chartPeriodPast1W,
      DashboardRange.m1 => l10n.chartPeriodPast1M,
      DashboardRange.m3 => l10n.chartPeriodPast3M,
      DashboardRange.y1 => l10n.chartPeriodPast1Y,
      DashboardRange.all => l10n.chartPeriodAll,
    };
  }
}

String _fmtInt(double v) {
  final s = v.toStringAsFixed(2).split('.').first;
  final buf = StringBuffer();
  for (var i = 0; i < s.length; i++) {
    if (i > 0 && (s.length - i) % 3 == 0) buf.write(',');
    buf.write(s[i]);
  }
  return buf.toString();
}

String _fmtCents(double v) {
  return v.toStringAsFixed(2).split('.').last;
}
