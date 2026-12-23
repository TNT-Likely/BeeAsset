// Drift 表：用户自定义的资产配置目标百分比。
// 每个 AssetCategory 一条；首次启动 onUpgrade 用 _defaultAllocationTargets seed。
//
// 用 category 作主键（每类目一条）；percentage 0-100。

import 'package:drift/drift.dart';

import '../../core/enums/asset_category.dart';

class AllocationTargets extends Table {
  TextColumn get category => textEnum<AssetCategory>()();

  /// 0-100。所有类目和值不强制 = 100（剩余 = "其他/未分配"）。
  IntColumn get percentage => integer()();

  DateTimeColumn get updatedAt => dateTime()();

  @override
  Set<Column> get primaryKey => {category};
}
