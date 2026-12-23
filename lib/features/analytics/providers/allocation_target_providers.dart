// 资产配置目标 provider —— Stream 监听表变化让编辑页保存后 analytics 立即刷新。

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/enums/asset_category.dart';
import '../../../data/providers.dart';

/// 监听 allocation_targets 表，返回 (category → percentage) map。
/// onCreate / onUpgrade 已 seed 默认值，所以第一次启动就能拿到 7 类。
final allocationTargetsProvider =
    StreamProvider<Map<AssetCategory, int>>((ref) {
  return ref.watch(allocationTargetRepositoryProvider).watchAll();
});
