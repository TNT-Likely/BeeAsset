// trend_synthesizer 测试:不同 range 的 length / drift / 终点强制对齐 / seed 确定性。

import 'package:beeassets/core/finance/range_mapping.dart';
import 'package:beeassets/core/finance/trend_synthesizer.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('w1 → 28 个点,起点 ≈ current × 0.97', () {
    final out = synthesizeTrend(10000, DashboardRange.w1);
    expect(out.length, 28);
    expect(out.first, closeTo(10000 * 0.97, 200)); // ±200 噪声范围内
  });

  test('m1 → 30 个点,drift 6%', () {
    final out = synthesizeTrend(10000, DashboardRange.m1);
    expect(out.length, 30);
    expect(out.first, closeTo(10000 * 0.94, 200));
  });

  test('m3 → 45 个点,drift 12%', () {
    final out = synthesizeTrend(10000, DashboardRange.m3);
    expect(out.length, 45);
    expect(out.first, closeTo(10000 * 0.88, 200));
  });

  test('y1 → 52 个点,drift 25%', () {
    final out = synthesizeTrend(10000, DashboardRange.y1);
    expect(out.length, 52);
    expect(out.first, closeTo(10000 * 0.75, 200));
  });

  test('all → 60 个点,drift 45%', () {
    final out = synthesizeTrend(10000, DashboardRange.all);
    expect(out.length, 60);
    expect(out.first, closeTo(10000 * 0.55, 200));
  });

  test('终点严格 = current(强制对齐)', () {
    for (final range in DashboardRange.values) {
      final out = synthesizeTrend(12345.67, range);
      expect(out.last, 12345.67);
    }
  });

  test('固定 seed → 同输入产生同输出(deterministic)', () {
    final a = synthesizeTrend(10000, DashboardRange.m1);
    final b = synthesizeTrend(10000, DashboardRange.m1);
    expect(a, b); // List<double> 内容比较
  });

  test('current=0 → 全是噪声乘 0(终点 0)', () {
    final out = synthesizeTrend(0, DashboardRange.m1);
    expect(out.last, 0);
  });
}
