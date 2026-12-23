// 通知的 services 层常量：代码内默认配置。
// 类型 key 见 core/constants/notification_kinds.dart（data 层也要用，故在 core）。

import '../../core/enums/asset_category.dart';

/// 代码内默认配置（DB 无记录时用）。用户可在设置里覆盖开关/时间。
/// MVP 阶段阈值/条数/冷却用默认值（不开放编辑 UI，P1 再做）。
class NotificationDefaults {
  NotificationDefaults._();

  /// 每日汇总默认时刻（收盘后晚间，本地时间）。
  static const dailySummaryTime = '21:00';

  /// 周报默认时刻（周日晚）。
  static const weeklyReportTime = '20:00';

  /// 波动提醒每日条数上限。
  static const moveAlertDailyCap = 3;

  /// 同一资产波动提醒冷却（小时）。
  static const moveAlertCooldownHours = 6;

  /// 免打扰时段（22:00–08:00 不弹定时类）。
  static const quietHoursStart = 22;
  static const quietHoursEnd = 8;

  /// 波动提醒的**分类别阈值**（当日涨跌绝对值超过即提醒）。
  /// 单位与 `PortfolioHolding.dayChangePercent` 一致 = **百分数值**（5 = 5%）。
  static const Map<AssetCategory, double> moveThresholdByCategory = {
    AssetCategory.crypto: 8,
    AssetCategory.stock: 5,
    AssetCategory.etf: 5,
    AssetCategory.fund: 3,
    AssetCategory.commodity: 5,
    AssetCategory.cash: 100, // 现金不波动，给不可能触发的值
    AssetCategory.other: 5,
  };

  static double thresholdFor(AssetCategory c) =>
      moveThresholdByCategory[c] ?? 5;
}
