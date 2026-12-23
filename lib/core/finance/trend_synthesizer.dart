// Tier 3 平滑示意 fallback:基于当前总值反向合成一段曲线。
//
// 触发场景:portfolio_snapshot 稀疏 + holdings 历史拿不到(全 cash 同币种 /
// other 无报价 / 网络失败)。趋势图至少有一条线,UI 通过"示例"提示这是合
// 成数据,不是真实历史。
//
// 终点严格对齐当前总值 → "现在的数字"准;中间是 drift + 噪声的随机游走,
// 固定 seed 保证 rebuild 不闪。

import 'dart:math' as math;

import 'range_mapping.dart';

/// 根据当前总值 + range 生成 fallback 曲线。
///
/// 不同 range 的 drift(模拟从过去到现在的整体涨跌幅)和 points(数据点数):
/// - w1: 28 点, drift 3%
/// - m1: 30 点, drift 6%
/// - m3: 45 点, drift 12%
/// - y1: 52 点, drift 25%
/// - all: 60 点, drift 45%
List<double> synthesizeTrend(double current, DashboardRange range) {
  final (points, drift) = _paramsFor(range);
  final start = current * (1 - drift);
  final rng = math.Random(42); // 固定 seed,UI rebuild 一致
  final out = <double>[];
  for (var i = 0; i < points; i++) {
    final t = i / (points - 1);
    final target = start + (current - start) * t;
    final noise = (rng.nextDouble() - 0.5) * current * 0.015;
    out.add(target + noise);
  }
  out[out.length - 1] = current; // 强制终点 = 当前
  return out;
}

(int points, double drift) _paramsFor(DashboardRange range) => switch (range) {
      DashboardRange.w1 => (28, 0.03),
      DashboardRange.m1 => (30, 0.06),
      DashboardRange.m3 => (45, 0.12),
      DashboardRange.y1 => (52, 0.25),
      DashboardRange.all => (60, 0.45),
    };
