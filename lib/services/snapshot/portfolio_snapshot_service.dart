// PortfolioSnapshotService —— 每日组合快照采集器。
//
// 触发时机：
//   1. App bootstrap 后调一次 captureIfNeeded()（如今天没快照就写一条）
//   2. 持仓 / 交易变动后调 captureNow()（强制覆盖当天快照让数据最新）
//
// 算法：拿当前所有持仓 + FX rates → 折算到当前主货币 → upsert 一条今日快照。
// 切换主货币时：旧快照保持原样，trend chart 在读取时按当时 baseCurrency
// 用 FX 换算到当前 base（见 portfolioTrendSeriesProvider）。

import 'package:decimal/decimal.dart';
import 'package:flutter/foundation.dart';

import '../../data/repositories/asset_repository.dart';
import '../../data/repositories/portfolio_snapshot_repository.dart';
import '../../services/price/fx_service.dart';
import '../../services/price/price_models.dart';
import '../../services/price/price_service.dart';

class PortfolioSnapshotService {
  PortfolioSnapshotService({
    required this.assetRepo,
    required this.snapshotRepo,
    required this.priceService,
    required this.fxService,
  });

  final AssetRepository assetRepo;
  final PortfolioSnapshotRepository snapshotRepo;
  final PriceService priceService;
  final FxService fxService;

  /// 启动时调用 —— 今天没快照才写。
  Future<void> captureIfNeeded({required String baseCurrency}) async {
    if (await snapshotRepo.hasSnapshotForToday()) return;
    await captureNow(baseCurrency: baseCurrency);
  }

  /// 持仓变动后调用 —— 强制覆盖当天。
  Future<void> captureNow({required String baseCurrency}) async {
    try {
      // watchAll() 是 stream，用 .first 拿一次性快照
      final assets = await assetRepo.watchAll().first;
      if (assets.isEmpty) {
        // 无持仓时仍写一条 0 值快照，让 trend chart 知道"这天用户在线但 0 资产"。
        await snapshotRepo.upsertToday(
          totalValue: '0',
          totalCost: '0',
          baseCurrency: baseCurrency,
          holdingCount: 0,
        );
        return;
      }

      // 拉 FX 表（fxService 内部做缓存，重复调用便宜）
      FxRates? fxRates;
      try {
        fxRates = await fxService.fetchRates(base: baseCurrency);
      } catch (e) {
        debugPrint('[Snapshot] FX fetch failed: $e —— fallback 1:1');
      }

      var totalValue = Decimal.zero;
      var totalCost = Decimal.zero;
      for (final a in assets) {
        final qty = Decimal.tryParse(a.quantity) ?? Decimal.zero;
        final cost = Decimal.tryParse(a.costPrice) ?? Decimal.zero;
        final assetCost = qty * cost;
        // 当前价：先查行情；失败回退到成本基础
        Decimal? currentPrice;
        try {
          final q = await priceService.fetchQuote(
            symbol: a.symbol,
            category: a.category,
          );
          currentPrice = q.price;
        } catch (_) {
          // quote 失败：market value 用 cost basis 兜底
        }
        final value = currentPrice != null ? qty * currentPrice : assetCost;

        totalValue += _convertToBase(value, a.currency, baseCurrency, fxRates);
        totalCost +=
            _convertToBase(assetCost, a.currency, baseCurrency, fxRates);
      }

      await snapshotRepo.upsertToday(
        totalValue: totalValue.toString(),
        totalCost: totalCost.toString(),
        baseCurrency: baseCurrency,
        holdingCount: assets.length,
      );
    } catch (e, st) {
      // 不抛 —— snapshot 失败不应阻塞业务流（add asset / delete asset 等）
      debugPrint('[Snapshot] captureNow failed: $e\n$st');
    }
  }

  static Decimal _convertToBase(
    Decimal amount,
    String fromCcy,
    String baseCcy,
    FxRates? rates,
  ) {
    if (fromCcy.toUpperCase() == baseCcy.toUpperCase()) return amount;
    if (rates == null) return amount;
    return rates.convertToBase(amount, fromCcy) ?? amount;
  }
}
