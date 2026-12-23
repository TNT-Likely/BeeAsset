// 周期范围 ↔ 时长 / 历史 range / 自适应映射。
//
// 之前 _durationFor 在 trend_chart / price_chart / price_hero 各复制 1 份;
// _rangeForHoldingDays 在 holding_tile / position_card 各复制 1 份。
// 这里集中,避免改一处忘改别处。
//
// DashboardRange 之前在 dashboard_providers.dart 内,搬到 finance 层让 core
// 能引用(按分层规范 core ↛ features)。

import '../../services/price/price_models.dart';

/// 主页 / 分析页 / 资产详情共用的周期范围。
/// w1=1 周, m1=1 月, m3=3 月, y1=1 年, all=最大(实际 cutoff 由调用方决定)。
enum DashboardRange { w1, m1, m3, y1, all }

extension DashboardRangeMapping on DashboardRange {
  /// 默认时长(用于 cutoff 推算)。range==all 实际 cutoff 由 earliestTx 决定,
  /// 这里返回的 10 年只是"找不到 earliestTx 时的兜底"。
  Duration get duration => switch (this) {
        DashboardRange.w1 => const Duration(days: 7),
        DashboardRange.m1 => const Duration(days: 30),
        DashboardRange.m3 => const Duration(days: 90),
        DashboardRange.y1 => const Duration(days: 365),
        DashboardRange.all => const Duration(days: 365 * 10),
      };

  /// 映射到 Yahoo /history 支持的最近 range。
  /// w1/m1 都用 m1(Yahoo 不支持 1 周;UI 端按 cutoff 切片)。
  HistoryRange get historyRange => switch (this) {
        DashboardRange.w1 || DashboardRange.m1 => HistoryRange.m1,
        DashboardRange.m3 => HistoryRange.m3,
        DashboardRange.y1 => HistoryRange.y1,
        DashboardRange.all => HistoryRange.all,
      };
}

/// HistoryRange duration 映射 —— price_chart / price_hero 共用,避免各自维护
/// 7 个值的 switch 副本。
extension HistoryRangeMapping on HistoryRange {
  Duration get duration => switch (this) {
        HistoryRange.m1 => const Duration(days: 30),
        HistoryRange.m3 => const Duration(days: 90),
        HistoryRange.m6 => const Duration(days: 180),
        HistoryRange.y1 => const Duration(days: 365),
        HistoryRange.y2 => const Duration(days: 365 * 2),
        HistoryRange.y5 => const Duration(days: 365 * 5),
        HistoryRange.all => const Duration(days: 365 * 10),
      };
}

/// 持有 [days] 天的资产应该拉多长的历史(避免对短持有用户拉一年数据浪费)。
///
/// 用于 holdings_tile sparkline / position_card 累计收益的 history range 选择。
/// 上界覆盖到 5 年,超过用 all 兜底。
HistoryRange historyRangeForHoldingDays(int days) {
  if (days <= 30) return HistoryRange.m1;
  if (days <= 90) return HistoryRange.m3;
  if (days <= 365) return HistoryRange.y1;
  if (days <= 365 * 2) return HistoryRange.y2;
  if (days <= 365 * 5) return HistoryRange.y5;
  return HistoryRange.all;
}
