// PriceService / FxService 的 Riverpod providers。

import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/constants/env.dart';
import '../../core/finance/fx_converter.dart';
import '../../core/utils/gateway_url.dart';
import '../../data/providers.dart';
import '../../data/repositories/fx_rates_cache_repository.dart';
import '../../theme/theme_providers.dart';
import 'fx_service.dart';
import 'gateway_health_check.dart';
import 'price_models.dart';
import 'price_service.dart';
import 'price_service_impl.dart';

final dioProvider = Provider<Dio>((ref) {
  // 给 CF Worker 冷启动 + 海外 TCP 握手留足够余量。
  // Worker 冷启 + Yahoo 慢响应单次可以到 30-45s，TCP 握手本身海外也常 3-5s。
  // 具体每次请求的 receive/send 仍然可以在 fetchQuote 里 Options 覆盖。
  return Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 45),
      sendTimeout: const Duration(seconds: 15),
    ),
  );
});

/// 实际生效的行情网关地址：用户在设置里填了自建网关就用它，否则用
/// `Env.quoteGatewayBaseUrl`（官方公共网关）。
///
/// debug 构建放行本机 / 模拟器上的 http 地址，方便连本地 `wrangler dev`；
/// 正式版只认 https。
final effectiveQuoteGatewayUrlProvider = Provider<String>((ref) {
  final custom = ref.watch(quoteGatewayUrlProvider);
  return effectiveGatewayUrl(
    custom,
    fallback: Env.quoteGatewayBaseUrl,
    allowInsecure: kDebugMode,
  );
});

final priceServiceProvider = Provider<PriceService>((ref) {
  // 依赖「实际生效的网关地址」：用户切换自建网关后这里会重建，所有 watch 了
  // 本 provider 的下游（行情 / 汇率 / 快照 / 历史曲线）自动跟着用新地址刷新，
  // 不需要重启 App。
  final gateway = ref.watch(effectiveQuoteGatewayUrlProvider);
  return PriceServiceImpl(
    dio: ref.watch(dioProvider),
    cache: ref.watch(priceCacheRepositoryProvider),
    gatewayBaseUrl: gateway,
  );
});

final fxServiceProvider = Provider<FxService>((ref) {
  return FxServiceImpl(ref.watch(priceServiceProvider));
});

/// 「设置 → 行情网关 → 测试连接」用的连通性检测。单例、无状态。
final gatewayHealthCheckProvider = Provider<GatewayHealthCheck>(
  (ref) => GatewayHealthCheckImpl(),
);

/// 当前基准货币下的汇率换算器。
///
/// 给需要「按基准货币口径比较 / 排序 / 算占比」的 UI 用（持仓排序、分析页的
/// Top 持仓……）。汇率表还没加载时 `toBase` 按 1:1 降级，所以汇率到位前后
/// 都能出数，不会白屏；到位后 watch 它的 provider 会自动重算。
final fxConverterProvider = Provider<FxConverter>((ref) {
  return FxConverter(
    rates: ref.watch(fxRatesProvider).valueOrNull,
    baseCurrency: ref.watch(baseCurrencyProvider),
  );
});

/// 组合用的汇率表 FutureProvider。base 跟随 `baseCurrencyProvider`；切基准
/// 货币会重新拉一次。
///
/// SWR(Stale-While-Revalidate)持久化:
///   1. Drift fx_rates_cache 命中且 < 6h → 立即返回 + 后台静默刷新
///   2. cache 命中但 > 6h → 仍立即返回老 rates(避免冷启动空白),后台拉新
///   3. cache 未命中 → 等网络
final fxRatesProvider = FutureProvider<FxRates>((ref) async {
  final svc = ref.watch(fxServiceProvider);
  final base = ref.watch(baseCurrencyProvider);
  final cacheRepo = ref.watch(fxRatesCacheRepositoryProvider);

  final cached = await cacheRepo.find(base);
  if (cached != null && cached.rates.isNotEmpty) {
    _refreshFxRatesInBackground(svc, cacheRepo, base);
    return cached;
  }

  final fresh = await svc.fetchRates(base: base);
  if (fresh.rates.isNotEmpty) {
    await cacheRepo.upsert(fresh);
  }
  return fresh;
});

void _refreshFxRatesInBackground(
  FxService svc,
  FxRatesCacheRepository repo,
  String base,
) {
  Future(() async {
    try {
      final fresh = await svc.fetchRates(base: base);
      if (fresh.rates.isNotEmpty) {
        await repo.upsert(fresh);
      }
    } catch (_) {/* 静默 */}
  });
}
