// PriceService 抽象接口。上层（Notifier / UI）通过接口调用；测试时可自行 mock。
// 具体实现见 price_service_impl.dart（Dio + Worker 网关 + PriceCache）。
//
// 设计上允许 Dio 的 CancelToken 泄漏到接口 —— CancelToken 是跨 HTTP 库通用
// 概念，比自己包一层轻。Fake 实现无视 token 即可。

import 'package:dio/dio.dart';

import '../../core/enums/asset_category.dart';
import 'price_models.dart';

abstract class PriceService {
  /// 返回最新报价。
  ///
  /// 流程：优先从 PriceCache 读；未过期（24h 内）直接返回；
  /// 过期或强制刷新则打 Worker 拉新，成功后 upsert 回 cache。
  ///
  /// 可能抛出 [PriceException] 子类。
  Future<PriceQuote> fetchQuote({
    required String symbol,
    required AssetCategory category,
    bool forceRefresh = false,
  });

  /// 批量刷新（下拉刷新时调）。失败的项返回在 errors 里，不影响其他项。
  Future<BatchRefreshResult> refreshBatch(List<PriceRequest> requests);

  /// 按关键词搜索资产。category 可选：null = 所有可识别类型。
  ///
  /// 不本地缓存（结果变化太快，也不值得占 Drift 空间）。Worker 层会加 60s 边缘缓存。
  /// 无结果返回空 list；网络/HTTP/解析错抛 [PriceException] 子类。
  /// 调用方给 cancelToken 可以在新一次搜索开始时取消旧的请求（防止多次
  /// 飞去 worker + 避免老结果覆盖新结果）。
  Future<List<SearchResult>> search({
    required String query,
    AssetCategory? category,
    CancelToken? cancelToken,
  });

  /// 拉 N 天历史收盘点（K 线 sparkline 用）。走 Worker /history；
  /// stock/etf/commodity → Yahoo；crypto → CoinGecko；fund → eastmoney；
  /// cash/other → 无源返空。
  /// 不在 Drift 持久化（太大，且 CF 已 5min 边缘缓存）。
  Future<List<HistoryPoint>> fetchHistory({
    required String symbol,
    required AssetCategory category,
    HistoryRange range = HistoryRange.m3,
    CancelToken? cancelToken,
  });

  /// 拉一次 base 到各主要货币的汇率（约 30 种 frankfurter 覆盖）。
  /// Worker KV 6h 缓存；客户端 Provider 再本地缓 24h 已足够（汇率日更）。
  Future<FxRates> fetchFxRates({
    String base = 'CNY',
    CancelToken? cancelToken,
  });

  /// 拉 base → target 的历史汇率点（工作日收盘）。cash 类资产详情的走势用。
  /// source = frankfurter / ECB。range 对齐 HistoryRange。
  Future<List<HistoryPoint>> fetchFxHistory({
    required String base,
    required String target,
    HistoryRange range = HistoryRange.m3,
    CancelToken? cancelToken,
  });
}

class BatchRefreshResult {
  final List<PriceQuote> succeeded;
  final Map<PriceRequest, PriceException> errors;

  const BatchRefreshResult({
    required this.succeeded,
    required this.errors,
  });

  bool get hasErrors => errors.isNotEmpty;
}
