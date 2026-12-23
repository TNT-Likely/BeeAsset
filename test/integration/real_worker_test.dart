// 真实 Worker 端到端测试 —— 打已部署的 gw.beejz.com(Cloudflare custom domain
// 绑 bee-gateway worker)。
//
// 默认 skip，需要跑时：
//   fvm flutter test test/integration/real_worker_test.dart \
//     --dart-define=BEE_RUN_NETWORK_TESTS=1
//
// 目的：验证 per-category 搜索 + 行情 + 历史 都能拿到真实数据。网络抖动时
// 这个 suite 会飘红；CI 不默认跑，线下手动巡检。
//
// 每类选一个代表 symbol：
//   stock/etf  → NVDA / QQQ（Yahoo）
//   crypto     → BTC（CoinGecko）
//   fund       → 217005（eastmoney）
//   commodity  → GC=F（Yahoo 期货）

import 'package:beeassets/core/enums/asset_category.dart';
import 'package:beeassets/data/database.dart';
import 'package:beeassets/data/repositories/price_cache_repository.dart';
import 'package:beeassets/services/price/price_models.dart';
import 'package:beeassets/services/price/price_service_impl.dart';
import 'package:decimal/decimal.dart';
import 'package:dio/dio.dart';
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

const _runNetwork = bool.fromEnvironment('BEE_RUN_NETWORK_TESTS');
const _gateway = 'https://gw.beejz.com';

PriceServiceImpl buildService() {
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(db.close);
  final cache = PriceCacheRepository(db);
  final dio = Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 30),
      receiveTimeout: const Duration(seconds: 45),
      sendTimeout: const Duration(seconds: 15),
    ),
  );
  return PriceServiceImpl(
    dio: dio,
    cache: cache,
    gatewayBaseUrl: _gateway,
  );
}

void main() {
  group(
    'real worker (BEE_RUN_NETWORK_TESTS=1 才跑)',
    skip: !_runNetwork,
    () {
      group('fetchQuote per-category', () {
        test('stock NVDA → 有 price', () async {
          final svc = buildService();
          final q = await svc.fetchQuote(
            symbol: 'NVDA',
            category: AssetCategory.stock,
            forceRefresh: true,
          );
          expect(q.price > Decimal.zero, isTrue, reason: 'NVDA 价格应 > 0');
          expect(q.currency, anyOf('USD', 'usd'));
        });

        test('etf QQQ → 有 price', () async {
          final svc = buildService();
          final q = await svc.fetchQuote(
            symbol: 'QQQ',
            category: AssetCategory.etf,
            forceRefresh: true,
          );
          expect(q.price > Decimal.zero, isTrue);
        });

        test('fund 217005 → 有 price', () async {
          final svc = buildService();
          final q = await svc.fetchQuote(
            symbol: '217005',
            category: AssetCategory.fund,
            forceRefresh: true,
          );
          expect(q.price > Decimal.zero, isTrue);
          expect(q.currency, 'CNY');
        });

        test('commodity GC=F（黄金期货）→ 有 price', () async {
          final svc = buildService();
          final q = await svc.fetchQuote(
            symbol: 'GC=F',
            category: AssetCategory.commodity,
            forceRefresh: true,
          );
          expect(q.price > Decimal.zero, isTrue);
        });
      });

      group('search per-category', () {
        test('stock "apple" 返至少 1 条含 AAPL', () async {
          final svc = buildService();
          final list = await svc.search(
            query: 'apple',
            category: AssetCategory.stock,
          );
          expect(
            list.any((r) => r.symbol.toUpperCase().contains('AAPL')),
            isTrue,
            reason: '搜 apple 应能找到 AAPL，实际: ${list.map((r) => r.symbol)}',
          );
        });

        test('stock 中文"茅台" 返 A 股结果', () async {
          final svc = buildService();
          final list = await svc.search(
            query: '茅台',
            category: AssetCategory.stock,
          );
          expect(list, isNotEmpty);
          // eastmoney 路径会返 600519.SS
          expect(
            list.any((r) => r.symbol.contains('600519')),
            isTrue,
            reason: '结果: ${list.map((r) => r.symbol)}',
          );
        });

        test('crypto "bit" 返含 BTC', () async {
          final svc = buildService();
          final list = await svc.search(
            query: 'bit',
            category: AssetCategory.crypto,
          );
          expect(list, isNotEmpty);
          expect(
            list.any((r) => r.symbol.toUpperCase() == 'BTC'),
            isTrue,
            reason: '结果: ${list.map((r) => r.symbol)}',
          );
        });

        test('fund 搜 "华夏" 返 eastmoney 基金', () async {
          final svc = buildService();
          final list = await svc.search(
            query: '华夏',
            category: AssetCategory.fund,
          );
          expect(list, isNotEmpty);
        });
      });

      group('fetchHistory per-category', () {
        test('stock NVDA 1mo → 至少 10 个点', () async {
          final svc = buildService();
          final h = await svc.fetchHistory(
            symbol: 'NVDA',
            category: AssetCategory.stock,
            range: HistoryRange.m1,
          );
          expect(h.length >= 10, isTrue, reason: '点数: ${h.length}');
        });

        test('crypto BTC 1mo → 至少 20 个点', () async {
          final svc = buildService();
          final h = await svc.fetchHistory(
            symbol: 'BTC',
            category: AssetCategory.crypto,
            range: HistoryRange.m1,
          );
          // CoinGecko free 档 1mo 给日线，~30 点
          expect(h.length >= 20, isTrue, reason: '点数: ${h.length}');
        });

        test('fund 217005 3mo → 至少 30 个点', () async {
          final svc = buildService();
          final h = await svc.fetchHistory(
            symbol: '217005',
            category: AssetCategory.fund,
            range: HistoryRange.m3,
          );
          expect(h.length >= 30, isTrue, reason: '点数: ${h.length}');
        });

        test('cash 无源 → 直接返空', () async {
          final svc = buildService();
          final h = await svc.fetchHistory(
            symbol: 'USD',
            category: AssetCategory.cash,
          );
          expect(h, isEmpty);
        });
      });
    },
  );
}
