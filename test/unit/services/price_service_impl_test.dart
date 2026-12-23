// PriceServiceImpl 单测。
// 覆盖 12 种分支：缓存命中、过期、强制刷新、各种 Dio 错误、HTTP 错、解析错、
// Worker 返回 error、成功上行 upsert 回缓存。

import 'package:beeassets/core/enums/asset_category.dart';
import 'package:beeassets/core/enums/price_source.dart';
import 'package:beeassets/data/database.dart';
import 'package:beeassets/data/repositories/price_cache_repository.dart';
import 'package:beeassets/services/price/price_models.dart';
import 'package:beeassets/services/price/price_service_impl.dart';
import 'package:decimal/decimal.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';

class MockDio extends Mock implements Dio {}

const _gw = 'https://bee-gw.test';

void main() {
  late AppDatabase db;
  late PriceCacheRepository cache;
  late MockDio dio;
  late PriceServiceImpl svc;
  late DateTime fixedNow;

  setUpAll(() {
    registerFallbackValue(Options());
  });

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    cache = PriceCacheRepository(db);
    dio = MockDio();
    fixedNow = DateTime(2026, 4, 23, 12);
    svc = PriceServiceImpl(
      dio: dio,
      cache: cache,
      gatewayBaseUrl: _gw,
      now: () => fixedNow,
    );
  });

  tearDown(() async => db.close());

  Response<Map<String, dynamic>> okResponse(
    Map<String, dynamic> body, [
    int status = 200,
  ]) {
    return Response<Map<String, dynamic>>(
      requestOptions: RequestOptions(path: '/quote'),
      statusCode: status,
      data: body,
    );
  }

  Map<String, dynamic> okBody({
    String symbol = 'NVDA',
    String category = 'stock',
    String price = '1364.31',
    String? change = '5.81',
    String currency = 'USD',
    String source = 'yahoo',
  }) =>
      {
        'symbol': symbol,
        'category': category,
        'price': price,
        'currency': currency,
        'dayChangePercent': change,
        'fetchedAt': fixedNow.toIso8601String(),
        'source': source,
      };

  void stubDio(Response<dynamic> response) {
    when(
      () => dio.get<dynamic>(
        any(),
        queryParameters: any(named: 'queryParameters'),
        options: any(named: 'options'),
      ),
    ).thenAnswer((_) async => response);
  }

  void stubDioThrow(DioException e) {
    when(
      () => dio.get<dynamic>(
        any(),
        queryParameters: any(named: 'queryParameters'),
        options: any(named: 'options'),
      ),
    ).thenThrow(e);
  }

  group('缓存命中 / 过期', () {
    test('缓存新鲜（<24h）→ 不打 dio', () async {
      await cache.upsert(
        symbol: 'NVDA',
        category: AssetCategory.stock,
        price: '1000',
        currency: 'USD',
        source: PriceSource.yahoo,
        fetchedAt: fixedNow.subtract(const Duration(hours: 1)),
      );

      final q = await svc.fetchQuote(
        symbol: 'NVDA',
        category: AssetCategory.stock,
      );
      expect(q.price, Decimal.parse('1000'));
      verifyNever(() => dio.get<dynamic>(any()));
    });

    test('缓存过期 → 走网络', () async {
      await cache.upsert(
        symbol: 'NVDA',
        category: AssetCategory.stock,
        price: '1000',
        currency: 'USD',
        source: PriceSource.yahoo,
        fetchedAt: fixedNow.subtract(const Duration(hours: 30)),
      );
      stubDio(okResponse(okBody(price: '1500')));
      final q = await svc.fetchQuote(
        symbol: 'NVDA',
        category: AssetCategory.stock,
      );
      expect(q.price, Decimal.parse('1500'));
    });

    test('forceRefresh=true 即使有新鲜缓存也打网络', () async {
      await cache.upsert(
        symbol: 'NVDA',
        category: AssetCategory.stock,
        price: '1000',
        currency: 'USD',
        source: PriceSource.yahoo,
        fetchedAt: fixedNow,
      );
      stubDio(okResponse(okBody(price: '1500')));
      final q = await svc.fetchQuote(
        symbol: 'NVDA',
        category: AssetCategory.stock,
        forceRefresh: true,
      );
      expect(q.price, Decimal.parse('1500'));
    });
  });

  group('成功路径 → 回写缓存', () {
    test('fetch 成功后 cache 里有记录', () async {
      stubDio(okResponse(okBody()));
      await svc.fetchQuote(
        symbol: 'NVDA',
        category: AssetCategory.stock,
      );
      final cached = await cache.find('NVDA', AssetCategory.stock);
      expect(cached, isNotNull);
      expect(cached!.price, '1364.31');
      expect(cached.source, PriceSource.yahoo);
    });
  });

  group('Dio 错误映射', () {
    test('connectionTimeout → PriceNetworkException(timeout)', () async {
      stubDioThrow(
        DioException(
          requestOptions: RequestOptions(path: '/quote'),
          type: DioExceptionType.connectionTimeout,
        ),
      );
      expect(
        () => svc.fetchQuote(symbol: 'X', category: AssetCategory.stock),
        throwsA(
          isA<PriceNetworkException>().having(
            (e) => e.code,
            'code',
            'timeout',
          ),
        ),
      );
    });

    test('receiveTimeout → timeout', () async {
      stubDioThrow(
        DioException(
          requestOptions: RequestOptions(path: '/quote'),
          type: DioExceptionType.receiveTimeout,
        ),
      );
      expect(
        () => svc.fetchQuote(symbol: 'X', category: AssetCategory.stock),
        throwsA(isA<PriceNetworkException>()),
      );
    });

    test('connectionError → connection_error', () async {
      stubDioThrow(
        DioException(
          requestOptions: RequestOptions(path: '/quote'),
          type: DioExceptionType.connectionError,
        ),
      );
      expect(
        () => svc.fetchQuote(symbol: 'X', category: AssetCategory.stock),
        throwsA(
          isA<PriceNetworkException>()
              .having((e) => e.code, 'code', 'connection_error'),
        ),
      );
    });

    test('badResponse(429) → PriceHttpException(429)', () async {
      stubDioThrow(
        DioException(
          requestOptions: RequestOptions(path: '/quote'),
          type: DioExceptionType.badResponse,
          response: Response<void>(
            requestOptions: RequestOptions(path: '/quote'),
            statusCode: 429,
          ),
        ),
      );
      expect(
        () => svc.fetchQuote(symbol: 'X', category: AssetCategory.stock),
        throwsA(
          isA<PriceHttpException>().having((e) => e.statusCode, 'status', 429),
        ),
      );
    });
  });

  group('HTTP / 响应体错误', () {
    test('状态 500 → PriceHttpException(500)', () async {
      stubDio(okResponse(okBody(), 500));
      expect(
        () => svc.fetchQuote(symbol: 'X', category: AssetCategory.stock),
        throwsA(
          isA<PriceHttpException>().having((e) => e.statusCode, 'status', 500),
        ),
      );
    });

    test('body 是 string（非 json）→ PriceParseException', () async {
      when(
        () => dio.get<dynamic>(
          any(),
          queryParameters: any(named: 'queryParameters'),
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response<dynamic>(
          requestOptions: RequestOptions(path: '/quote'),
          statusCode: 200,
          data: 'not a json',
        ),
      );
      expect(
        () => svc.fetchQuote(symbol: 'X', category: AssetCategory.stock),
        throwsA(isA<PriceParseException>()),
      );
    });

    test('body 缺 price 字段 → PriceParseException(missing_price)', () async {
      final badBody = okBody()..remove('price');
      stubDio(okResponse(badBody));
      expect(
        () => svc.fetchQuote(symbol: 'X', category: AssetCategory.stock),
        throwsA(
          isA<PriceParseException>()
              .having((e) => e.code, 'code', 'missing_price'),
        ),
      );
    });

    test('body price 是非法 decimal → PriceParseException', () async {
      stubDio(okResponse(okBody(price: 'not-a-number')));
      expect(
        () => svc.fetchQuote(symbol: 'X', category: AssetCategory.stock),
        throwsA(isA<FormatException>().or(isA<PriceParseException>())),
      );
    });

    test('Worker 2xx + body.error → PriceSourceException', () async {
      stubDio(
        okResponse({
          'error': 'yahoo_rate_limit',
          'detail': 'try again later',
        }),
      );
      expect(
        () => svc.fetchQuote(symbol: 'X', category: AssetCategory.stock),
        throwsA(isA<PriceSourceException>()),
      );
    });
  });

  group('search', () {
    Map<String, dynamic> searchOk(List<Map<String, dynamic>> results) => {
          'query': 'AAP',
          'results': results,
        };

    Map<String, dynamic> hit({
      String symbol = 'AAPL',
      String name = 'Apple Inc.',
      String category = 'stock',
      String source = 'yahoo',
      String? currency,
    }) =>
        {
          'symbol': symbol,
          'displayName': name,
          'category': category,
          if (currency != null) 'currency': currency,
          'exchange': 'NASDAQ',
          'source': source,
        };

    test('空 query → 直接返 []，不打网络', () async {
      final results = await svc.search(query: '   ');
      expect(results, isEmpty);
      verifyNever(() => dio.get<dynamic>(any()));
    });

    test('正常返多条 → 解析成 SearchResult', () async {
      stubDio(
        okResponse(
          searchOk([
            hit(symbol: 'AAPL', name: 'Apple Inc.'),
            hit(symbol: 'AAPW', name: 'AAP Wrapper ETF', category: 'etf'),
          ]),
        ),
      );
      final list = await svc.search(query: 'AAP');
      expect(list, hasLength(2));
      expect(list[0].symbol, 'AAPL');
      expect(list[0].category, AssetCategory.stock);
      expect(list[1].category, AssetCategory.etf);
    });

    test('结果空 list → 返空', () async {
      stubDio(okResponse(searchOk([])));
      final list = await svc.search(query: 'xxx');
      expect(list, isEmpty);
    });

    test('Worker 2xx + { error } → PriceSourceException', () async {
      stubDio(okResponse({'error': 'yahoo_rate_limit'}));
      expect(
        () => svc.search(query: 'AAP'),
        throwsA(isA<PriceSourceException>()),
      );
    });

    test('HTTP 500 → PriceHttpException', () async {
      stubDioThrow(
        DioException(
          requestOptions: RequestOptions(path: '/search'),
          type: DioExceptionType.badResponse,
          response: Response<dynamic>(
            requestOptions: RequestOptions(path: '/search'),
            statusCode: 500,
          ),
        ),
      );
      expect(
        () => svc.search(query: 'AAP'),
        throwsA(isA<PriceHttpException>()),
      );
    });

    test('timeout → PriceNetworkException', () async {
      stubDioThrow(
        DioException(
          requestOptions: RequestOptions(path: '/search'),
          type: DioExceptionType.connectionTimeout,
        ),
      );
      expect(
        () => svc.search(query: 'AAP'),
        throwsA(isA<PriceNetworkException>()),
      );
    });

    test('results 不是 list → PriceParseException', () async {
      stubDio(okResponse({'query': 'x', 'results': 'oops'}));
      expect(
        () => svc.search(query: 'AAP'),
        throwsA(isA<PriceParseException>()),
      );
    });

    test('单条缺 symbol → 被跳过，不影响其他条', () async {
      stubDio(
        okResponse(
          searchOk([
            {
              'displayName': 'no symbol here',
              'category': 'stock',
              'source': 'yahoo',
            },
            hit(symbol: 'AAPL'),
          ]),
        ),
      );
      final list = await svc.search(query: 'AAP');
      expect(list, hasLength(1));
      expect(list.single.symbol, 'AAPL');
    });

    test('category 传入会带进 query params', () async {
      stubDio(okResponse(searchOk([hit()])));
      await svc.search(query: 'AAP', category: AssetCategory.stock);
      final captured = verify(
        () => dio.get<dynamic>(
          any(),
          queryParameters: captureAny(named: 'queryParameters'),
          options: any(named: 'options'),
        ),
      ).captured;
      final params = captured.single as Map<String, dynamic>;
      expect(params['q'], 'AAP');
      expect(params['category'], 'stock');
    });
  });

  group('fetchHistory', () {
    test('正常返回 → 解析成 HistoryPoint 列表', () async {
      stubDio(
        okResponse({
          'symbol': 'NVDA',
          'range': '3mo',
          'points': [
            {'t': 1700000000, 'c': 300.5},
            {'t': 1700086400, 'c': 302.1},
          ],
        }),
      );
      final list =
          await svc.fetchHistory(symbol: 'NVDA', category: AssetCategory.stock);
      expect(list, hasLength(2));
      expect(list.first.close, 300.5);
    });

    test('空 symbol → 直接返 []，不打网络', () async {
      final list =
          await svc.fetchHistory(symbol: '  ', category: AssetCategory.stock);
      expect(list, isEmpty);
      verifyNever(() => dio.get<dynamic>(any()));
    });

    test('points 不是 list → PriceParseException', () async {
      stubDio(okResponse({'points': 'oops'}));
      expect(
        () => svc.fetchHistory(symbol: 'NVDA', category: AssetCategory.stock),
        throwsA(isA<PriceParseException>()),
      );
    });

    test('HTTP 500 → PriceHttpException', () async {
      stubDioThrow(
        DioException(
          requestOptions: RequestOptions(path: '/history'),
          type: DioExceptionType.badResponse,
          response: Response<dynamic>(
            requestOptions: RequestOptions(path: '/history'),
            statusCode: 500,
          ),
        ),
      );
      expect(
        () => svc.fetchHistory(symbol: 'NVDA', category: AssetCategory.stock),
        throwsA(isA<PriceHttpException>()),
      );
    });

    test('单条缺 close → 被跳过', () async {
      stubDio(
        okResponse({
          'points': [
            {'t': 1, 'c': 100},
            {'t': 2}, // 缺 c
            {'t': 3, 'c': 102},
          ],
        }),
      );
      final list =
          await svc.fetchHistory(symbol: 'NVDA', category: AssetCategory.stock);
      expect(list, hasLength(2));
    });
  });

  group('refreshBatch', () {
    test('混合成功/失败 → 都在结果里', () async {
      // 第一次返回 NVDA 成功，第二次返回 timeout
      var callCount = 0;
      when(
        () => dio.get<dynamic>(
          any(),
          queryParameters: any(named: 'queryParameters'),
          options: any(named: 'options'),
        ),
      ).thenAnswer((_) async {
        callCount++;
        if (callCount == 1) {
          return Response<dynamic>(
            requestOptions: RequestOptions(path: '/quote'),
            statusCode: 200,
            data: okBody(symbol: 'NVDA'),
          );
        }
        throw DioException(
          requestOptions: RequestOptions(path: '/quote'),
          type: DioExceptionType.connectionTimeout,
        );
      });

      final result = await svc.refreshBatch([
        const PriceRequest('NVDA', AssetCategory.stock),
        const PriceRequest('XXX', AssetCategory.stock),
      ]);

      expect(result.succeeded, hasLength(1));
      expect(result.errors, hasLength(1));
      expect(result.hasErrors, isTrue);
    });
  });

  group('派生商品 (XAU.CN / XAG.CN) → 底层 + FX 换算', () {
    // Worker /quote 和 /fx 有不同 path，按 path 分流 stub
    void stubByPath({
      required Map<String, dynamic> quoteBody,
      required Map<String, dynamic> fxBody,
    }) {
      when(
        () => dio.get<dynamic>(
          any(),
          queryParameters: any(named: 'queryParameters'),
          options: any(named: 'options'),
        ),
      ).thenAnswer((inv) async {
        final path = inv.positionalArguments.first as String;
        if (path.endsWith('/fx')) {
          return Response<Map<String, dynamic>>(
            requestOptions: RequestOptions(path: '/fx'),
            statusCode: 200,
            data: fxBody,
          );
        }
        return Response<Map<String, dynamic>>(
          requestOptions: RequestOptions(path: '/quote'),
          statusCode: 200,
          data: quoteBody,
        );
      });
    }

    test('XAU.CN: USD/oz × FX(USD→CNY) ÷ 31.1035 → CNY/g', () async {
      // 黄金 2000 USD/oz, USD→CNY = 7.2 → CNY/g ≈ 462.97
      stubByPath(
        quoteBody: okBody(
          symbol: 'GC=F',
          category: 'commodity',
          price: '2000',
          currency: 'USD',
          source: 'yahoo',
          change: '1.0',
        ),
        fxBody: {
          'base': 'USD',
          'rates': {'CNY': '7.2', 'USD': '1.0'},
          'fetchedAt': fixedNow.toIso8601String(),
        },
      );
      final q = await svc.fetchQuote(
        symbol: 'XAU.CN',
        category: AssetCategory.commodity,
      );
      expect(q.symbol, 'XAU.CN');
      expect(q.currency, 'CNY');
      // 2000 * 7.2 / 31.1034768 = 462.9707...（4 位精度截断）
      expect(q.price.toString(), '462.9707');
      // 日涨跌% 沿用底层
      expect(q.dayChangePercent, Decimal.parse('1.0'));
    });

    test('派生品种回写自身缓存（不污染底层 GC=F 缓存）', () async {
      stubByPath(
        quoteBody: okBody(
          symbol: 'GC=F',
          category: 'commodity',
          price: '2000',
          currency: 'USD',
          source: 'yahoo',
        ),
        fxBody: {
          'base': 'USD',
          'rates': {'CNY': '7.0'},
          'fetchedAt': fixedNow.toIso8601String(),
        },
      );
      await svc.fetchQuote(
        symbol: 'XAU.CN',
        category: AssetCategory.commodity,
      );
      final cachedXau =
          await cache.find('XAU.CN', AssetCategory.commodity);
      final cachedBase =
          await cache.find('GC=F', AssetCategory.commodity);
      expect(cachedXau?.currency, 'CNY');
      expect(cachedBase?.currency, 'USD');
      expect(cachedXau!.symbol, isNot(cachedBase!.symbol));
    });

    test('FX 表里无 CNY → derived_missing_fx', () async {
      stubByPath(
        quoteBody: okBody(
          symbol: 'GC=F',
          category: 'commodity',
          price: '2000',
          currency: 'USD',
          source: 'yahoo',
        ),
        fxBody: {
          'base': 'USD',
          'rates': {'EUR': '0.92'}, // 没 CNY
          'fetchedAt': fixedNow.toIso8601String(),
        },
      );
      expect(
        () => svc.fetchQuote(
          symbol: 'XAU.CN',
          category: AssetCategory.commodity,
        ),
        throwsA(
          isA<PriceParseException>().having(
            (e) => e.code,
            'code',
            'derived_missing_fx',
          ),
        ),
      );
    });

    test('底层币种不是 USD → derived_unexpected_base_currency', () async {
      stubByPath(
        quoteBody: okBody(
          symbol: 'GC=F',
          category: 'commodity',
          price: '2000',
          currency: 'EUR', // 异常情况
          source: 'yahoo',
        ),
        fxBody: {
          'base': 'USD',
          'rates': {'CNY': '7.2'},
          'fetchedAt': fixedNow.toIso8601String(),
        },
      );
      expect(
        () => svc.fetchQuote(
          symbol: 'XAU.CN',
          category: AssetCategory.commodity,
        ),
        throwsA(
          isA<PriceParseException>().having(
            (e) => e.code,
            'code',
            'derived_unexpected_base_currency',
          ),
        ),
      );
    });

    test('XAU.CN 缓存新鲜 → 不打网络', () async {
      await cache.upsert(
        symbol: 'XAU.CN',
        category: AssetCategory.commodity,
        price: '462.9648',
        currency: 'CNY',
        source: PriceSource.metal,
        fetchedAt: fixedNow.subtract(const Duration(hours: 1)),
      );
      final q = await svc.fetchQuote(
        symbol: 'XAU.CN',
        category: AssetCategory.commodity,
      );
      expect(q.price, Decimal.parse('462.9648'));
      verifyNever(() => dio.get<dynamic>(any()));
    });
  });
}

// `isA<A>().or(isA<B>())` 便捷组合
extension _Or on Matcher {
  Matcher or(Matcher other) => anyOf(this, other);
}
