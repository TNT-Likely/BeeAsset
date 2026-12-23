// Dashboard 资产趋势图 —— fl_chart LineChart + 底部日期 axis（按 range 推算）+
// 切 range 时 spinner 体验。
// 数据源 portfolioTrendSeriesProvider 三级 fallback;冷启动 cachedTrendSeriesProvider
// 提供持久化垫底,首屏秒渲染。

import 'dart:async';

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/intl.dart';

import '../../../../core/finance/range_mapping.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/bee_color_tokens.dart';
import '../../providers/dashboard_providers.dart';

class TrendChart extends ConsumerStatefulWidget {
  /// 外部可显式传 data 覆盖；否则走 `portfolioTrendSeriesProvider`。
  /// 真实历史数据仓库（W5 daily snapshot）实装前，provider 在 release 模式返回 []，
  /// debug 模式合成一段伪历史以便视觉调试。
  final List<double>? data;
  final double height;

  const TrendChart({super.key, this.data, this.height = 160});

  @override
  ConsumerState<TrendChart> createState() => _TrendChartState();
}

class _TrendChartState extends ConsumerState<TrendChart> {
  // 按 range 缓存每条最近一次有效曲线(会话内)。冷启动由 cachedTrendSeriesProvider
  // (Drift trend_series_cache 表)秒填进来,UI 首屏不空白。
  final Map<DashboardRange, List<double>> _seriesByRange = {};
  List<double>? _lastSeries;

  // 用户切 chip 时,启动一个最小 600ms spinner timer,确保有明确的视觉反馈,
  // 即便 cache 命中导致 provider isLoading 一闪而过(否则 user 完全看不到反馈)。
  Timer? _switchSpinnerTimer;
  bool _switchSpinnerActive = false;
  DashboardRange? _trackedRange;

  @override
  void dispose() {
    _switchSpinnerTimer?.cancel();
    super.dispose();
  }

  void _onRangeSwitched() {
    _switchSpinnerTimer?.cancel();
    setState(() => _switchSpinnerActive = true);
    _switchSpinnerTimer = Timer(const Duration(milliseconds: 600), () {
      if (!mounted) return;
      setState(() => _switchSpinnerActive = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    final range = ref.watch(dashboardRangeProvider);

    // 检测到 range 真的换了(非首次 build) → 启动 600ms spinner timer。
    if (_trackedRange != null && _trackedRange != range) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _onRangeSwitched();
      });
    }
    _trackedRange = range;

    final asyncSeries = widget.data == null
        ? ref.watch(portfolioTrendSeriesProvider)
        : null;
    final latest = asyncSeries?.valueOrNull;
    if (latest != null && latest.isNotEmpty) {
      _seriesByRange[range] = latest;
      _lastSeries = latest;
    }

    // 冷启动垫底:从 trend_series_cache 表 yield 出来的持久化曲线,
    // 让 dashboard 一进来即刻有图,然后等 trendSeriesProvider 真值替换。
    if (widget.data == null && _seriesByRange[range] == null) {
      final persisted =
          ref.watch(cachedTrendSeriesProvider(range)).valueOrNull;
      if (persisted != null && persisted.isNotEmpty) {
        _seriesByRange[range] = persisted;
        _lastSeries ??= persisted;
      }
    }

    // 数据回退:
    //   1. 当前 range 有 latest → 用 latest
    //   2. 当前 range 有同 range 缓存(包括持久化 cache)→ 静默用
    //   3. 当前 range 没缓存但有任意上次曲线 → 用旧 range 曲线 + overlay spinner
    //   4. 完全空 → _Placeholder 显示居中 spinner
    final List<double> series;
    final bool isStaleFromOtherRange;
    if (latest != null && latest.isNotEmpty) {
      series = latest;
      isStaleFromOtherRange = false;
    } else if (_seriesByRange[range] != null) {
      series = _seriesByRange[range]!;
      isStaleFromOtherRange = false;
    } else if (_lastSeries != null) {
      series = _lastSeries!;
      isStaleFromOtherRange = true;
    } else {
      series = widget.data ?? const <double>[];
      isStaleFromOtherRange = false;
    }
    final placeholderLoading = series.length < 2 &&
        widget.data == null &&
        (asyncSeries?.isLoading ?? false);

    // 右上 overlay spinner 触发条件(任一):
    //   - 切 chip 后 600ms 视觉反馈窗口
    //   - cold range 拿旧 range 曲线垫底(provider 还在算)
    //   - cache 命中显示但 provider 仍在拉新真值(SWR 后台刷新中)
    final providerLoading = asyncSeries?.isLoading ?? false;
    final showOverlaySpinner = series.length >= 2 &&
        (_switchSpinnerActive ||
            isStaleFromOtherRange ||
            (providerLoading && _seriesByRange[range] != null));

    final ranges = <(DashboardRange, String)>[
      (DashboardRange.w1, l10n.range1W),
      (DashboardRange.m1, l10n.range1M),
      (DashboardRange.m3, l10n.range3M),
      (DashboardRange.y1, l10n.range1Y),
      (DashboardRange.all, l10n.rangeAll),
    ];

    return Column(
      children: [
        SizedBox(
          height: widget.height,
          // 静默更新策略:同 range 重算时用 _seriesByRange[range] 垫底,UI 不闪烁。
          // overlay spinner 仅在"切到无缓存的 cold range,但有旧图垫底"时显示,
          // 视觉提示 user 新数据加载中(避免直接空白)。
          child: series.length < 2
              ? _Placeholder(l10n: l10n, loading: placeholderLoading)
              : Stack(
                  children: [
                    _Chart(data: series, range: range),
                    if (showOverlaySpinner)
                      Positioned(
                        top: 6,
                        right: 6,
                        child: SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: colors.honey,
                          ),
                        ),
                      ),
                  ],
                ),
        ),
        // 之前这里显示 "示例 · 从今天起开始记录真实走势"(trendIsSyntheticProvider
        // 为 true 时)。但 trendSeriesProvider 三级 fallback 在 history 还没
        // cache 时会临时走 Tier 3 → isSynthetic 首屏闪现一下,体验差。
        // 持仓为空已经在 dashboard_page 走 BeeEmptyState 处理,这里不需要
        // 再警示用户曲线是合成的。analytics heatmap 的"示例"提示保留(那是
        // 真 Tier 3 时显示,对 heatmap cells 视觉提示有价值)。
        const SizedBox(height: BeeSpacing.md),
        Container(
          padding: const EdgeInsets.all(BeeSpacing.xs),
          decoration: BoxDecoration(
            color: colors.surface2,
            borderRadius: BorderRadius.circular(BeeRadius.r2),
          ),
          child: Row(
            children: [
              for (final entry in ranges)
                Expanded(
                  child: GestureDetector(
                    onTap: () => ref
                        .read(dashboardRangeProvider.notifier)
                        .set(entry.$1),
                    child: AnimatedContainer(
                      duration: BeeMotion.fast,
                      padding:
                          const EdgeInsets.symmetric(vertical: BeeSpacing.xs),
                      decoration: BoxDecoration(
                        color: range == entry.$1
                            ? colors.honey
                            : Colors.transparent,
                        borderRadius: BorderRadius.circular(BeeRadius.r1),
                      ),
                      alignment: Alignment.center,
                      child: Text(
                        entry.$2,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                              color: range == entry.$1
                                  ? colors.honeyInk
                                  : colors.ink3,
                              fontWeight: range == entry.$1
                                  ? FontWeight.w600
                                  : FontWeight.w500,
                            ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// 首页趋势图空数据状态:dashed wave skeleton + 图标 + 文案。
/// 与详情页 _ChartEmptyState 视觉一致(只是文案泛用一些)。
class _Placeholder extends StatelessWidget {
  final AppLocalizations l10n;
  final bool loading;
  const _Placeholder({required this.l10n, this.loading = false});

  @override
  Widget build(BuildContext context) {
    final colors = context.beeColors;
    return Container(
      decoration: BoxDecoration(
        color: colors.surface2,
        borderRadius: BorderRadius.circular(BeeRadius.r2),
        border: Border.all(color: colors.border),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: CustomPaint(
              painter: _SkeletonWavePainter(color: colors.hairline),
            ),
          ),
          if (loading)
            Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: colors.honey,
                ),
              ),
            )
          else
            Center(
              child: Padding(
                padding:
                    const EdgeInsets.symmetric(horizontal: BeeSpacing.lg),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Icon(
                      Icons.show_chart_rounded,
                      size: 26,
                      color: colors.ink4,
                    ),
                    const SizedBox(height: BeeSpacing.sm),
                    Text(
                      l10n.dashboardTrendPlaceholder,
                      style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                            color: colors.ink3,
                          ),
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }
}

/// 与 price_chart.dart 同款 dashed wave painter,首页 + 详情页 skeleton 复用。
/// (复制一份避免跨 feature 依赖;以后可以提取到 widgets/。)
class _SkeletonWavePainter extends CustomPainter {
  final Color color;
  _SkeletonWavePainter({required this.color});

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = BeeStroke.hairline
      ..style = PaintingStyle.stroke;

    final path = Path();
    final midY = size.height * 0.7;
    final amp = size.height * 0.18;
    const steps = 60;
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final x = t * size.width;
      final v = (t * 4 - (t * 4).floorToDouble()) * 2 - 1;
      final y = midY - amp * (i % 2 == 0 ? 0.6 : 1.0) * v;
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    final metrics = path.computeMetrics();
    for (final m in metrics) {
      var distance = 0.0;
      var draw = true;
      while (distance < m.length) {
        final next = distance + (draw ? 4.0 : 4.0);
        if (draw) {
          canvas.drawPath(
            m.extractPath(distance, next.clamp(0, m.length)),
            paint,
          );
        }
        distance = next;
        draw = !draw;
      }
    }
  }

  @override
  bool shouldRepaint(_SkeletonWavePainter old) => old.color != color;
}

class _Chart extends ConsumerWidget {
  final List<double> data;
  final DashboardRange range;
  const _Chart({required this.data, required this.range});

  /// 把数据点 index 映射到 (cutoff, today) 区间内的日期（前后端开闭对称）。
  DateTime _dateAt(int idx, DateTime cutoff, DateTime today) {
    if (data.length <= 1) return today;
    final t = idx / (data.length - 1);
    final span = today.difference(cutoff).inMilliseconds;
    return cutoff.add(Duration(milliseconds: (span * t).round()));
  }

  String _fmt(DateTime d, DashboardRange r) {
    if (r == DashboardRange.y1 || r == DashboardRange.all) {
      return DateFormat('yy/M').format(d);
    }
    return DateFormat('M/d').format(d);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.beeColors;
    final minY = data.reduce((a, b) => a < b ? a : b) * 0.98;
    final maxY = data.reduce((a, b) => a > b ? a : b) * 1.02;

    final today = DateTime.now();
    // all 周期下 cutoff 用最早交易日,避免 axis 显示 10 年前的错位日期
    final DateTime cutoff;
    if (range == DashboardRange.all) {
      final earliestTx =
          ref.watch(earliestTransactionDateProvider).valueOrNull;
      cutoff = earliestTx ?? today.subtract(range.duration);
    } else {
      cutoff = today.subtract(range.duration);
    }

    return LineChart(
      LineChartData(
        minY: minY,
        maxY: maxY,
        gridData: FlGridData(
          show: true,
          drawVerticalLine: false,
          horizontalInterval: (maxY - minY) / 3,
          getDrawingHorizontalLine: (_) => FlLine(
            color: colors.hairline,
            strokeWidth: BeeStroke.hairline,
            dashArray: const [2, 4],
          ),
        ),
        titlesData: FlTitlesData(
          leftTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          rightTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          topTitles: const AxisTitles(
            sideTitles: SideTitles(showTitles: false),
          ),
          // 底部 4 个均匀分布的日期 label
          bottomTitles: AxisTitles(
            sideTitles: SideTitles(
              showTitles: true,
              reservedSize: 18,
              interval: ((data.length - 1) / 3).clamp(1, double.infinity),
              getTitlesWidget: (value, meta) {
                final idx = value.round();
                if (idx < 0 || idx >= data.length) {
                  return const SizedBox.shrink();
                }
                final d = _dateAt(idx, cutoff, today);
                return Padding(
                  padding: const EdgeInsets.only(top: 4),
                  child: Text(
                    _fmt(d, range),
                    style: TextStyle(
                      fontSize: 9.5,
                      color: colors.ink4,
                      letterSpacing: 0.2,
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        borderData: FlBorderData(show: false),
        lineTouchData: const LineTouchData(enabled: false),
        lineBarsData: [
          LineChartBarData(
            spots: [
              for (var i = 0; i < data.length; i++)
                FlSpot(i.toDouble(), data[i]),
            ],
            isCurved: true,
            preventCurveOverShooting: true,
            barWidth: BeeStroke.bold,
            color: colors.honey,
            dotData: const FlDotData(show: false),
            belowBarData: BarAreaData(
              show: true,
              gradient: LinearGradient(
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
                colors: [
                  colors.honey.withValues(alpha: 0.35),
                  colors.honey.withValues(alpha: 0.0),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

// _durationFor 已删除,改用 lib/core/finance/range_mapping.dart 的
// DashboardRangeMapping.duration extension(直接 range.duration)。
