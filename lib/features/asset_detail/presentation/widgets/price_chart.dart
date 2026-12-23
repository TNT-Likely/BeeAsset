// Asset Detail 中间的折线图（相对 Dashboard TrendChart 更大的图）。
// W5-6 起数据源 = PriceService.fetchHistory（走 Worker /history → Yahoo chart）。
// W8 polish：加底部日期 axis，按 range 分布 4 个均匀 tick。

import 'package:fl_chart/fl_chart.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../../../core/enums/transaction_type.dart';
import '../../../../core/finance/range_mapping.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../services/price/price_models.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/bee_color_tokens.dart';

/// chart 上一个交易标记点(已聚合到 chart 数据 index)。
class TxMarker {
  final int chartIndex;
  final TransactionType type;
  const TxMarker({required this.chartIndex, required this.type});
}

class PriceChart extends StatelessWidget {
  final List<double> data;
  final double height;
  final Color accent;

  /// 数据正在加载（首次进入 / 切 range）。true 时显示静音 spinner，避免
  /// 先闪现"持有一段时间..."占位文案，再切换到走势图的体验。
  final bool loading;

  /// 当前 range，用于推算底部日期 axis 标签。null → 不画日期。
  final HistoryRange? range;

  /// chart 数据起点时间(对应 data[0])。Max range 必传以避免 _durationFor
  /// 默认 10 年的偏差;其他 range 可省略,自动按 _durationFor 推算。
  final DateTime? startTime;

  /// 已按周聚合好的 buy/sell/dividend 标记。chartIndex 必须在 [0, data.length)。
  /// null/empty → 不画点。
  final List<TxMarker>? markers;

  const PriceChart({
    super.key,
    required this.data,
    required this.accent,
    this.height = 180,
    this.loading = false,
    this.range,
    this.startTime,
    this.markers,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.beeColors;
    final l10n = AppLocalizations.of(context);

    if (data.length < 2) {
      return _ChartEmptyState(
        height: height,
        accent: accent,
        loading: loading,
        message: l10n.detailHistoryUnavailable,
      );
    }

    final minY = data.reduce((a, b) => a < b ? a : b);
    final maxY = data.reduce((a, b) => a > b ? a : b);
    final span = (maxY - minY) * 0.08;

    final today = DateTime.now();
    final cutoff = startTime ??
        (range == null ? null : today.subtract(range!.duration));

    return SizedBox(
      height: height,
      child: Stack(
        children: [
          LineChart(
            LineChartData(
              minY: minY - span,
              maxY: maxY + span,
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
              titlesData: cutoff == null
                  ? const FlTitlesData(show: false)
                  : FlTitlesData(
                      leftTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      rightTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      topTitles: const AxisTitles(
                        sideTitles: SideTitles(showTitles: false),
                      ),
                      bottomTitles: AxisTitles(
                        sideTitles: SideTitles(
                          showTitles: true,
                          reservedSize: 18,
                          interval:
                              ((data.length - 1) / 3).clamp(1, double.infinity),
                          getTitlesWidget: (value, meta) {
                            final idx = value.round();
                            if (idx < 0 || idx >= data.length) {
                              return const SizedBox.shrink();
                            }
                            final t = idx / (data.length - 1);
                            final span =
                                today.difference(cutoff).inMilliseconds;
                            final d = cutoff.add(
                              Duration(milliseconds: (span * t).round()),
                            );
                            final fmt = (range == HistoryRange.y1 ||
                                    range == HistoryRange.y2 ||
                                    range == HistoryRange.y5 ||
                                    range == HistoryRange.all)
                                ? 'yy/M'
                                : 'M/d';
                            return Padding(
                              padding: const EdgeInsets.only(top: 4),
                              child: Text(
                                DateFormat(fmt).format(d),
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
                  color: accent,
                  dotData: _buildDotData(colors),
                  belowBarData: BarAreaData(
                    show: true,
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [
                        accent.withValues(alpha: 0.35),
                        accent.withValues(alpha: 0.0),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
          // 切 range 重新加载时右上角小 spinner（与首页 trend 一致）
          if (loading)
            Positioned(
              top: 6,
              right: 6,
              child: SizedBox(
                width: 14,
                height: 14,
                child: CircularProgressIndicator(
                  strokeWidth: 1.6,
                  color: accent,
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// 根据 markers 在对应 chart index 画 dot。无 marker 全 hide。
  /// buy / deposit → gain 色;sell / withdraw → loss 色;dividend → honey。
  FlDotData _buildDotData(BeeColors colors) {
    if (markers == null || markers!.isEmpty) {
      return const FlDotData(show: false);
    }
    final byIdx = {for (final m in markers!) m.chartIndex: m.type};
    return FlDotData(
      show: true,
      checkToShowDot: (spot, _) => byIdx.containsKey(spot.x.round()),
      getDotPainter: (spot, _, __, ___) {
        final type = byIdx[spot.x.round()];
        final (color, radius) = switch (type) {
          TransactionType.buy => (colors.gain, 4.5),
          TransactionType.dividend => (colors.honey, 3.5),
          TransactionType.sell => (colors.loss, 4.5),
          TransactionType.deposit => (colors.gain, 4.0),
          TransactionType.withdraw => (colors.loss, 4.0),
          null => (colors.ink3, 3.0),
        };
        return FlDotCirclePainter(
          radius: radius,
          color: color,
          strokeWidth: 2,
          strokeColor: colors.surface,
        );
      },
    );
  }
}

// _durationFor 已删除,改用 lib/core/finance/range_mapping.dart 的
// HistoryRangeMapping.duration extension(直接 range.duration)。

/// 空数据状态:画一条柔和的 dashed wave 暗示"这里以后会有图",
/// 加图标 + 文案。比单纯一行字多 5 倍信息密度。
class _ChartEmptyState extends StatelessWidget {
  final double height;
  final Color accent;
  final bool loading;
  final String message;
  const _ChartEmptyState({
    required this.height,
    required this.accent,
    required this.loading,
    required this.message,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.beeColors;
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: colors.surface2,
        borderRadius: BorderRadius.circular(BeeRadius.r2),
        border: Border.all(color: colors.border),
      ),
      child: Stack(
        children: [
          // dashed 假趋势线背景(贯穿底部 1/3)
          Positioned.fill(
            child: CustomPaint(
              painter: _SkeletonWavePainter(
                color: colors.hairline,
              ),
            ),
          ),
          if (loading)
            Center(
              child: SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(
                  strokeWidth: 2,
                  color: accent,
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
                      size: 28,
                      color: colors.ink4,
                    ),
                    const SizedBox(height: BeeSpacing.sm),
                    Text(
                      message,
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

/// 在容器里画一段柔和的 dashed sine wave 占位。color 用 hairline 级灰
/// (主题感知)。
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
    final midY = size.height * 0.7; // wave 在容器靠下 30% 区
    final amp = size.height * 0.18;
    const steps = 60;
    for (var i = 0; i <= steps; i++) {
      final t = i / steps;
      final x = t * size.width;
      final y = midY - amp * (i % 2 == 0 ? 0.6 : 1.0) *
          // 简单 sine 波形
          _wave(t * 4);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }

    // dashed 效果:每 8px 画 4px 跳 4px
    _drawDashedPath(canvas, path, paint, dash: 4, gap: 4);
  }

  double _wave(double v) {
    // 用 sin 但避免 import dart:math;以可预测的值近似
    final r = (v - v.floorToDouble()) * 2 - 1; // [-1,1] zigzag
    return r;
  }

  void _drawDashedPath(
    Canvas canvas,
    Path path,
    Paint paint, {
    required double dash,
    required double gap,
  }) {
    final metrics = path.computeMetrics();
    for (final m in metrics) {
      var distance = 0.0;
      var draw = true;
      while (distance < m.length) {
        final next = distance + (draw ? dash : gap);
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
