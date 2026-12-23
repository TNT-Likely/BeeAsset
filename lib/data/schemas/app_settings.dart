// Drift 表：单例 Settings（id 永远 = 1）。
// 承载主题、语言、币种、App Lock、备份状态等。

import 'package:drift/drift.dart';

class AppSettingsTable extends Table {
  @override
  String get tableName => 'app_settings';

  // 固定 1，保证单例
  IntColumn get id => integer().withDefault(const Constant(1))();

  TextColumn get theme =>
      text().withDefault(const Constant('system'))(); // dark / light / system
  TextColumn get accentPalette => text()
      .withDefault(const Constant('honey'))(); // honey/green/violet/blue/pink
  TextColumn get language =>
      text().withDefault(const Constant('en'))(); // zh / en (英文默认，国际化友好)
  TextColumn get baseCurrency =>
      text().withDefault(const Constant('CNY'))(); // 基准币种

  /// 涨跌配色方案：`follow_locale` / `red_up_green_down` / `green_up_red_down`
  /// - follow_locale: zh_CN/zh_HK → 红涨绿跌；其他 → 绿涨红跌（默认）
  /// - red_up_green_down: 国内惯例
  /// - green_up_red_down: 欧美惯例
  TextColumn get priceColorScheme =>
      text().withDefault(const Constant('follow_locale'))();

  BoolColumn get appLockEnabled =>
      boolean().withDefault(const Constant(false))();
  // 自动云盘备份开关（V1.1 预留，尚未实装）。历史上是 Pro 专属开关，
  // 订阅体系移除后不再绑定任何权益；列保留以免做 schema 迁移。
  BoolColumn get autoBackupEnabled =>
      boolean().withDefault(const Constant(false))();
  TextColumn get backupDirectory => text().nullable()();
  DateTimeColumn get lastBackupAt => dateTime().nullable()();

  BoolColumn get onboardingCompleted =>
      boolean().withDefault(const Constant(false))();
  BoolColumn get disclaimerAcknowledged =>
      boolean().withDefault(const Constant(false))();

  /// Dashboard 顶部时间周期选择（DashboardRange.name：w1/m1/m3/y1/all）。
  /// null 代表用户从未切过 → UI 默认 w1。冷启动持久化用。
  TextColumn get dashboardRange => text().nullable()();

  /// 用户自建的行情网关地址（Worker）。null = 用官方默认网关。
  /// 只存归一化之后的值（见 `core/utils/gateway_url.dart`）；读取方仍会再
  /// 归一化一次，万一规则变了或 debug 构建存的本地地址被带进正式版，会自动
  /// 回退到官方网关而不是发不出请求。
  TextColumn get quoteGatewayUrl => text().nullable()();

  @override
  Set<Column> get primaryKey => {id};
}
