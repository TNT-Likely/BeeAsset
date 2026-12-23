// PriceService 的生产实现 —— Dio 打 Worker 网关 + Drift PriceCache。

import 'package:decimal/decimal.dart';
import 'package:dio/dio.dart';
import 'package:flutter/foundation.dart';

import '../../core/enums/asset_category.dart';
import '../../core/enums/price_source.dart';
import '../../data/repositories/price_cache_repository.dart';
import 'price_models.dart';
import 'price_service.dart';

/// 商品派生品种 → 底层 Yahoo 期货 ticker。
/// 派生品种本身没有原始数据源，价格由 Worker 拿到的 USD/oz 报价 + FX 换算而来。
const Map<String, String> _commodityDerivedSource = {
  'XAU.CN': 'GC=F', // 黄金 国内 (CNY/g)
  'XAG.CN': 'SI=F', // 白银 国内 (CNY/g)
};

/// 1 troy ounce = 31.1034768 g（国际通用换算）。
final Decimal _gramsPerTroyOunce = Decimal.parse('31.1034768');

class PriceServiceImpl implements PriceService {
  final Dio _dio;
  final PriceCacheRepository _cache;
  final String _gatewayBaseUrl;

  /// 方便测试：可注入"现在"。
  final DateTime Function() _now;

  PriceServiceImpl({
    required Dio dio,
    required PriceCacheRepository cache,
    required String gatewayBaseUrl,
    DateTime Function()? now,
  })  : _dio = dio,
        _cache = cache,
        _gatewayBaseUrl = gatewayBaseUrl,
        _now = now ?? DateTime.now;

  @override
  Future<PriceQuote> fetchQuote({
    required String symbol,
    required AssetCategory category,
    bool forceRefresh = false,
  }) async {
    final sw = Stopwatch()..start();

    // 1) 尝试读缓存
    if (!forceRefresh) {
      final cached = await _cache.find(symbol, category);
      if (cached != null && _cache.isFresh(cached, now: _now())) {
        if (kDebugMode) {
          debugPrint(
            '[PriceService] cache-hit $symbol/${category.key} '
            'age=${_now().difference(cached.fetchedAt).inMinutes}min',
          );
        }
        return PriceQuote(
          symbol: cached.symbol,
          category: cached.category,
          price: _parseOrThrow(cached.price),
          currency: cached.currency,
          dayChangePercent: cached.dayChangePercent == null
              ? null
              : _parseOrThrow(cached.dayChangePercent!),
          fetchedAt: cached.fetchedAt,
          source: cached.source,
        );
      }
    }

    // 1b) 派生商品（XAU.CN / XAG.CN 等）走"取底层 + FX 换算"分支，不直接打 /quote
    final base = _commodityDerivedSource[symbol];
    if (base != null && category == AssetCategory.commodity) {
      return _fetchDerivedCommodityQuote(
        derivedSymbol: symbol,
        baseSymbol: base,
        forceRefresh: forceRefresh,
        elapsed: sw,
      );
    }

    // 2) 打网关
    final url = '$_gatewayBaseUrl/quote';
    if (kDebugMode) {
      debugPrint(
          '[PriceService] GET $url?symbol=$symbol&category=${category.key}',);
    }
    final Response<dynamic> res;
    try {
      res = await _dio.get<dynamic>(
        url,
        queryParameters: {
          'symbol': symbol,
          'category': category.key,
        },
        options: Options(
          responseType: ResponseType.json,
          // Worker 冷启动 + Yahoo/Binance 偶尔很慢，给它长一点。
          receiveTimeout: const Duration(seconds: 45),
          sendTimeout: const Duration(seconds: 15),
        ),
      );
    } on DioException catch (e) {
      if (kDebugMode) {
        debugPrint(
          '[PriceService] dio-error $symbol/${category.key} '
          'type=${e.type} status=${e.response?.statusCode} '
          'elapsed=${sw.elapsedMilliseconds}ms msg=${e.message}',
        );
      }
      throw _mapDioError(e);
    }

    // 3) 校验响应
    final status = res.statusCode ?? 0;
    if (status < 200 || status >= 300) {
      if (kDebugMode) {
        debugPrint(
          '[PriceService] http-err $symbol/${category.key} '
          'status=$status elapsed=${sw.elapsedMilliseconds}ms',
        );
      }
      throw PriceHttpException(status, '${res.statusMessage}');
    }
    final data = res.data;
    final Map<String, dynamic> json;
    if (data is Map<String, dynamic>) {
      json = data;
    } else if (data is String) {
      throw const PriceParseException('invalid_response_type', 'got string');
    } else {
      throw PriceParseException('invalid_response_type', '${data.runtimeType}');
    }

    // Worker 2xx + { error: ... } 这种情况
    if (json.containsKey('error')) {
      final err = json['error'];
      if (kDebugMode) {
        debugPrint(
          '[PriceService] source-err $symbol/${category.key} err=$err '
          'elapsed=${sw.elapsedMilliseconds}ms',
        );
      }
      throw PriceSourceException(
        'source_error',
        err is String ? err : err.toString(),
      );
    }

    final quote = PriceQuote.fromJson(json);
    if (kDebugMode) {
      debugPrint(
        '[PriceService] ok $symbol/${category.key} '
        'price=${quote.price} chg=${quote.dayChangePercent}% '
        'src=${quote.source.name} elapsed=${sw.elapsedMilliseconds}ms',
      );
    }

    // 4) Upsert 缓存
    await _cache.upsert(
      symbol: quote.symbol,
      category: quote.category,
      price: quote.price.toString(),
      currency: quote.currency,
      source: quote.source,
      dayChangePercent: quote.dayChangePercent?.toString(),
      fetchedAt: quote.fetchedAt,
    );

    return quote;
  }

  @override
  Future<List<SearchResult>> search({
    required String query,
    AssetCategory? category,
    CancelToken? cancelToken,
  }) async {
    final q = query.trim();
    if (q.isEmpty) return const [];

    final sw = Stopwatch()..start();
    final url = '$_gatewayBaseUrl/search';
    if (kDebugMode) {
      debugPrint(
        '[PriceService] SEARCH $url?q=$q&category=${category?.key ?? ''}',
      );
    }

    final Response<dynamic> res;
    try {
      res = await _dio.get<dynamic>(
        url,
        queryParameters: {
          'q': q,
          if (category != null) 'category': category.key,
        },
        cancelToken: cancelToken,
        options: Options(
          responseType: ResponseType.json,
          receiveTimeout: const Duration(seconds: 15),
          sendTimeout: const Duration(seconds: 10),
        ),
      );
    } on DioException catch (e) {
      // 取消：交还给调用方判断，不当错误上报 / 日志
      if (CancelToken.isCancel(e)) {
        if (kDebugMode) {
          debugPrint('[PriceService] search cancelled q=$q');
        }
        rethrow;
      }
      if (kDebugMode) {
        debugPrint(
          '[PriceService] search dio-err q=$q '
          'type=${e.type} status=${e.response?.statusCode} '
          'elapsed=${sw.elapsedMilliseconds}ms',
        );
      }
      throw _mapDioError(e);
    }

    final status = res.statusCode ?? 0;
    if (status < 200 || status >= 300) {
      throw PriceHttpException(status, '${res.statusMessage}');
    }
    final data = res.data;
    if (data is! Map<String, dynamic>) {
      throw PriceParseException('invalid_response_type', '${data.runtimeType}');
    }
    if (data.containsKey('error')) {
      final err = data['error'];
      throw PriceSourceException(
        'source_error',
        err is String ? err : err.toString(),
      );
    }
    final raw = data['results'];
    if (raw is! List) {
      throw const PriceParseException('missing_results');
    }

    final out = <SearchResult>[];
    for (final item in raw) {
      if (item is! Map<String, dynamic>) continue;
      try {
        out.add(SearchResult.fromJson(item));
      } on PriceParseException {
        // 单条解析失败不拖累其他结果
        continue;
      }
    }
    if (kDebugMode) {
      debugPrint(
        '[PriceService] search ok q=$q results=${out.length} '
        'elapsed=${sw.elapsedMilliseconds}ms',
      );
    }
    return out;
  }

  @override
  Future<List<HistoryPoint>> fetchHistory({
    required String symbol,
    required AssetCategory category,
    HistoryRange range = HistoryRange.m3,
    CancelToken? cancelToken,
  }) async {
    if (symbol.trim().isEmpty) return const [];
    // cash / other 没行情源，直接短路不打网络
    if (category == AssetCategory.cash || category == AssetCategory.other) {
      return const [];
    }
    final url = '$_gatewayBaseUrl/history';
    if (kDebugMode) {
      debugPrint(
        '[PriceService] HISTORY $url?symbol=$symbol&category=${category.key}&range=${range.value}',
      );
    }
    final Response<dynamic> res;
    try {
      res = await _dio.get<dynamic>(
        url,
        queryParameters: {
          'symbol': symbol,
          'category': category.key,
          'range': range.value,
        },
        cancelToken: cancelToken,
        options: Options(
          responseType: ResponseType.json,
          receiveTimeout: const Duration(seconds: 20),
          sendTimeout: const Duration(seconds: 10),
        ),
      );
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) rethrow;
      throw _mapDioError(e);
    }
    final status = res.statusCode ?? 0;
    if (status < 200 || status >= 300) {
      throw PriceHttpException(status, '${res.statusMessage}');
    }
    final data = res.data;
    if (data is! Map<String, dynamic>) {
      throw PriceParseException('invalid_response_type', '${data.runtimeType}');
    }
    if (data.containsKey('error')) {
      final err = data['error'];
      throw PriceSourceException(
        'source_error',
        err is String ? err : err.toString(),
      );
    }
    final points = data['points'];
    if (points is! List) throw const PriceParseException('missing_points');
    final out = <HistoryPoint>[];
    for (final p in points) {
      if (p is! Map<String, dynamic>) continue;
      try {
        out.add(HistoryPoint.fromJson(p));
      } on PriceParseException {
        continue;
      }
    }
    return out;
  }

  @override
  Future<BatchRefreshResult> refreshBatch(List<PriceRequest> requests) async {
    final succeeded = <PriceQuote>[];
    final errors = <PriceRequest, PriceException>{};

    await Future.wait(
      requests.map((req) async {
        try {
          final q = await fetchQuote(
            symbol: req.symbol,
            category: req.category,
            forceRefresh: true,
          );
          succeeded.add(q);
        } on PriceException catch (e) {
          errors[req] = e;
        } catch (e) {
          errors[req] = PriceNetworkException('unknown', e.toString());
        }
      }),
    );

    return BatchRefreshResult(succeeded: succeeded, errors: errors);
  }

  @override
  Future<List<HistoryPoint>> fetchFxHistory({
    required String base,
    required String target,
    HistoryRange range = HistoryRange.m3,
    CancelToken? cancelToken,
  }) async {
    final b = base.trim().toUpperCase();
    final t = target.trim().toUpperCase();
    if (b == t) return const [];
    final url = '$_gatewayBaseUrl/fx-history';
    if (kDebugMode) {
      debugPrint(
          '[PriceService] FXHIST $url?base=$b&target=$t&range=${range.value}',);
    }
    final Response<dynamic> res;
    try {
      res = await _dio.get<dynamic>(
        url,
        queryParameters: {'base': b, 'target': t, 'range': range.value},
        options: Options(
          responseType: ResponseType.json,
          receiveTimeout: const Duration(seconds: 30),
          sendTimeout: const Duration(seconds: 15),
        ),
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
    final data = res.data;
    if (data is! Map<String, dynamic>) {
      throw const PriceParseException('fxhist_invalid_shape');
    }
    final pts = data['points'];
    if (pts is! List) {
      throw const PriceParseException('fxhist_points_not_list');
    }
    final out = <HistoryPoint>[];
    for (final item in pts) {
      if (item is! Map<String, dynamic>) continue;
      try {
        out.add(HistoryPoint.fromJson(item));
      } catch (_) {
        // 单条跳过
      }
    }
    return out;
  }

  @override
  Future<FxRates> fetchFxRates({
    String base = 'CNY',
    CancelToken? cancelToken,
  }) async {
    final url = '$_gatewayBaseUrl/fx';
    final normalized = base.trim().toUpperCase();
    if (kDebugMode) {
      debugPrint('[PriceService] FX $url?base=$normalized');
    }
    final Response<dynamic> res;
    try {
      res = await _dio.get<dynamic>(
        url,
        queryParameters: {'base': normalized},
        options: Options(
          responseType: ResponseType.json,
          receiveTimeout: const Duration(seconds: 20),
          sendTimeout: const Duration(seconds: 10),
        ),
        cancelToken: cancelToken,
      );
    } on DioException catch (e) {
      throw _mapDioError(e);
    }
    final data = res.data;
    if (data is! Map<String, dynamic>) {
      throw const PriceParseException('fx_invalid_shape');
    }
    return FxRates.fromJson(data);
  }

  // ─── 辅助 ───

  PriceException _mapDioError(DioException e) {
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
      case DioExceptionType.sendTimeout:
      case DioExceptionType.receiveTimeout:
        return const PriceNetworkException('timeout');
      case DioExceptionType.badResponse:
        final code = e.response?.statusCode ?? 0;
        return PriceHttpException(code, e.message);
      case DioExceptionType.cancel:
        return const PriceNetworkException('cancelled');
      case DioExceptionType.connectionError:
        return const PriceNetworkException('connection_error');
      case DioExceptionType.badCertificate:
        return const PriceNetworkException('bad_certificate');
      case DioExceptionType.unknown:
        return PriceNetworkException('unknown', e.message);
    }
  }

  static Decimal _parseOrThrow(String s) {
    final d = Decimal.tryParse(s);
    if (d == null) throw PriceParseException('invalid_decimal', s);
    return d;
  }

  /// 派生商品（XAU.CN / XAG.CN）：取底层 USD/oz × FX(USD→CNY) ÷ 31.1035 → CNY/g。
  ///
  /// 缓存策略：派生品种独立缓存（key=derivedSymbol），让上层刷新逻辑保持一致。
  /// 底层 (GC=F/SI=F) 的缓存沿用 fetchQuote 自身路径，命中也会被复用。
  Future<PriceQuote> _fetchDerivedCommodityQuote({
    required String derivedSymbol,
    required String baseSymbol,
    required bool forceRefresh,
    required Stopwatch elapsed,
  }) async {
    // (a) 拿底层 USD/oz —— 复用 fetchQuote 缓存 + 拉取逻辑。
    final base = await fetchQuote(
      symbol: baseSymbol,
      category: AssetCategory.commodity,
      forceRefresh: forceRefresh,
    );
    if (base.currency.toUpperCase() != 'USD') {
      // 业务约束：底层 GC=F/SI=F 必为 USD；如果上游返了别的币种，说明数据源有变化。
      throw PriceParseException(
        'derived_unexpected_base_currency',
        'expected USD got ${base.currency} for $baseSymbol',
      );
    }

    // (b) 拉 USD→CNY 汇率（USD-base 表，frankfurter / Worker /fx）。
    final fx = await fetchFxRates(base: 'USD');
    final usdToCny = fx.rates['CNY'];
    if (usdToCny == null || usdToCny <= Decimal.zero) {
      throw const PriceParseException(
        'derived_missing_fx',
        'USD→CNY rate unavailable',
      );
    }

    // (c) 计算 CNY/g：(USD/oz) × (CNY/USD) ÷ (g/oz) = CNY/g
    //   保留 4 位小数，和 amount_screen numpad 的成本字段精度对齐。
    final cnyPerGram = (base.price * usdToCny / _gramsPerTroyOunce)
        .toDecimal(scaleOnInfinitePrecision: 4);
    final fetchedAt = _now();

    if (kDebugMode) {
      debugPrint(
        '[PriceService] derived $derivedSymbol = $cnyPerGram CNY/g '
        '(base=${base.price} USD/oz, fx=$usdToCny, '
        'elapsed=${elapsed.elapsedMilliseconds}ms)',
      );
    }

    await _cache.upsert(
      symbol: derivedSymbol,
      category: AssetCategory.commodity,
      price: cnyPerGram.toString(),
      currency: 'CNY',
      source: PriceSource.metal,
      // 日涨跌% 直接沿用底层（汇率分钟级波动相对金价小，足够近似）。
      dayChangePercent: base.dayChangePercent?.toString(),
      fetchedAt: fetchedAt,
    );

    return PriceQuote(
      symbol: derivedSymbol,
      category: AssetCategory.commodity,
      price: cnyPerGram,
      currency: 'CNY',
      dayChangePercent: base.dayChangePercent,
      fetchedAt: fetchedAt,
      source: PriceSource.metal,
    );
  }
}
