// Drift 表:Dashboard 已计算好的趋势曲线 cache。
// 让冷启动跳过 Tier 1/2/3 全套合成 + per-holding history 拉取流程,首屏直接
// 用上一次结果秒渲染,后台再用真数据计算并替换。
//
// 关键设计:
//   - PK = (range, baseCurrency)。换币种或换 range 各自独立 cache。
//   - payload 是 JSON list of doubles。
//   - 写时机:`trendSeriesProvider` 每次 compute 成功后 fire-and-forget upsert。

import 'package:drift/drift.dart';

class TrendSeriesCaches extends Table {
  TextColumn get range => text()(); // DashboardRange.name
  TextColumn get baseCurrency => text().withLength(min: 3, max: 8)();

  /// JSON: [v0, v1, v2, ...]
  TextColumn get payload => text()();
  DateTimeColumn get fetchedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {range, baseCurrency};
}
