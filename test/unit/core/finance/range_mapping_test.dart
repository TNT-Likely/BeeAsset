// DashboardRange 映射 + 持有天数自适应 range 测试。

import 'package:beeassets/core/finance/range_mapping.dart';
import 'package:beeassets/services/price/price_models.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('DashboardRangeMapping.duration', () {
    test('w1 = 7 天', () {
      expect(DashboardRange.w1.duration.inDays, 7);
    });
    test('m1 = 30 天', () {
      expect(DashboardRange.m1.duration.inDays, 30);
    });
    test('m3 = 90 天', () {
      expect(DashboardRange.m3.duration.inDays, 90);
    });
    test('y1 = 365 天', () {
      expect(DashboardRange.y1.duration.inDays, 365);
    });
    test('all = 10 年(兜底,实际由 earliestTx 覆盖)', () {
      expect(DashboardRange.all.duration.inDays, 365 * 10);
    });
  });

  group('DashboardRangeMapping.historyRange', () {
    test('w1 → m1(Yahoo 不支持 1 周,UI 端按 cutoff 切片)', () {
      expect(DashboardRange.w1.historyRange, HistoryRange.m1);
    });
    test('m1 → m1', () {
      expect(DashboardRange.m1.historyRange, HistoryRange.m1);
    });
    test('m3 → m3', () {
      expect(DashboardRange.m3.historyRange, HistoryRange.m3);
    });
    test('y1 → y1', () {
      expect(DashboardRange.y1.historyRange, HistoryRange.y1);
    });
    test('all → all', () {
      expect(DashboardRange.all.historyRange, HistoryRange.all);
    });
  });

  group('HistoryRangeMapping.duration', () {
    test('m1 = 30 天', () {
      expect(HistoryRange.m1.duration.inDays, 30);
    });
    test('m3 = 90 天', () {
      expect(HistoryRange.m3.duration.inDays, 90);
    });
    test('m6 = 180 天', () {
      expect(HistoryRange.m6.duration.inDays, 180);
    });
    test('y1 = 365 天', () {
      expect(HistoryRange.y1.duration.inDays, 365);
    });
    test('y2 = 730 天', () {
      expect(HistoryRange.y2.duration.inDays, 730);
    });
    test('y5 = 1825 天', () {
      expect(HistoryRange.y5.duration.inDays, 1825);
    });
    test('all = 10 年(price_chart 时间轴默认 cutoff)', () {
      expect(HistoryRange.all.duration.inDays, 365 * 10);
    });
  });

  group('historyRangeForHoldingDays', () {
    test('≤ 30 天 → m1', () {
      expect(historyRangeForHoldingDays(0), HistoryRange.m1);
      expect(historyRangeForHoldingDays(15), HistoryRange.m1);
      expect(historyRangeForHoldingDays(30), HistoryRange.m1);
    });

    test('31-90 天 → m3', () {
      expect(historyRangeForHoldingDays(31), HistoryRange.m3);
      expect(historyRangeForHoldingDays(60), HistoryRange.m3);
      expect(historyRangeForHoldingDays(90), HistoryRange.m3);
    });

    test('91-365 天 → y1', () {
      expect(historyRangeForHoldingDays(91), HistoryRange.y1);
      expect(historyRangeForHoldingDays(180), HistoryRange.y1);
      expect(historyRangeForHoldingDays(365), HistoryRange.y1);
    });

    test('366-730 天 → y2', () {
      expect(historyRangeForHoldingDays(366), HistoryRange.y2);
      expect(historyRangeForHoldingDays(730), HistoryRange.y2);
    });

    test('731-1825 天 → y5', () {
      expect(historyRangeForHoldingDays(731), HistoryRange.y5);
      expect(historyRangeForHoldingDays(1825), HistoryRange.y5);
    });

    test('> 1825 天 → all', () {
      expect(historyRangeForHoldingDays(1826), HistoryRange.all);
      expect(historyRangeForHoldingDays(10000), HistoryRange.all);
    });
  });
}
