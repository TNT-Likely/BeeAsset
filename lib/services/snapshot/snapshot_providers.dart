// PortfolioSnapshotService 的 Riverpod provider。
//
// 启动时（main.dart）调一次 captureIfNeeded(); 持仓变动后调 captureNow()。

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../data/providers.dart';
import '../price/price_providers.dart';
import 'portfolio_snapshot_service.dart';

final portfolioSnapshotServiceProvider =
    Provider<PortfolioSnapshotService>((ref) {
  return PortfolioSnapshotService(
    assetRepo: ref.watch(assetRepositoryProvider),
    snapshotRepo: ref.watch(portfolioSnapshotRepositoryProvider),
    priceService: ref.watch(priceServiceProvider),
    fxService: ref.watch(fxServiceProvider),
  );
});
