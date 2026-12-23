// Drift 表：每日组合快照。Trend chart 的真历史数据源。
//
// 写入策略（PortfolioSnapshotService）：
//   - app 启动时若今日没快照 → captureIfNeeded() 写一条
//   - 持仓 / 交易变动后 → captureNow() 覆盖当天（保持当天数据是最新的）
//
// 读取策略（portfolioTrendSeriesProvider）：
//   - 按 range 拉最近 N 天快照
//   - 切换主货币时：snapshot.baseCurrency != 当前 base → 用 fxRates 换算
//
// date 字段每天唯一（unique），保证一天最多一条。

import 'package:drift/drift.dart';

class PortfolioSnapshots extends Table {
  IntColumn get id => integer().autoIncrement()();

  /// 快照日期（截断到 00:00 本地时间）。每天唯一。
  DateTimeColumn get date => dateTime().unique()();

  /// 折算到 baseCurrency 的总市值（quote 缺时回退到 cost basis）。Decimal 字符串。
  TextColumn get totalValue => text()();

  /// 折算到 baseCurrency 的总成本。Decimal 字符串。
  TextColumn get totalCost => text()();

  /// 写入这条 snapshot 时的主货币。后续主货币切换时 UI 用 FX 换算。
  TextColumn get baseCurrency => text().withLength(min: 3, max: 8)();

  /// 持仓数（诊断用，方便排查"为什么这一天数值跳变"）。
  IntColumn get holdingCount => integer()();
}
