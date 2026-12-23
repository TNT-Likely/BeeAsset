// Debug 工具的 Riverpod provider。仅在 kDebugMode 下调用。

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import 'debug_seeder.dart';

final debugSeederProvider = Provider<DebugSeeder>((ref) {
  return DebugSeeder(
    db: ref.watch(appDatabaseProvider),
    assetRepo: ref.watch(assetRepositoryProvider),
    txRepo: ref.watch(transactionRepositoryProvider),
    cacheRepo: ref.watch(priceCacheRepositoryProvider),
  );
});
