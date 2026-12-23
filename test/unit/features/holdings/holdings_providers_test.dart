// filteredHoldingsProvider / holdingsTotalValueProvider 的单测。
// W4-5b 起数据源换成 AssetRepository + PriceService，本测试用:
//   - AppDatabase(NativeDatabase.memory()) 做真 DB（绕开 mocktail 对 stream 的踩坑）
//   - FakePriceService（test/helpers/fake_price_service.dart）固定价格，
//     使得总市值 / 涨跌断言可以精确匹配
//
// W4-5c：portfolioHoldingsProvider 改 stale-while-revalidate（先 yield 缓存，再 yield 刷新后），
// 所以 setUp 里要等第二次 emit 完成再开始断言。
//
// 数据集：
//   NVDA (stock) 10 股 × 1000 成本，价 1200 +5%   → 市值 12000
//   AAPL (stock) 20 股 × 150  成本，价 180  +2%   → 市值 3600
//   贵州茅台 (stock) 10 股 × 1500 成本，价 1700 -1% → 市值 17000
//   BTC  (crypto) 0.5 × 300000 成本，价 320000 +3% → 市值 160000
//   USD  (cash) 1000 × 7 成本，quote 失败 → 市值 fallback = 成本 7000
// 总市值：12000 + 3600 + 17000 + 160000 + 7000 = 199600

import 'dart:async';

import 'package:beeassets/core/enums/asset_category.dart';
import 'package:beeassets/data/database.dart';
import 'package:beeassets/data/repositories/asset_repository.dart';
import 'package:beeassets/features/dashboard/providers/dashboard_providers.dart';
import 'package:beeassets/features/holdings/providers/holdings_providers.dart';
import 'package:beeassets/features/portfolio/models/portfolio_holding.dart';
import 'package:beeassets/services/price/price_providers.dart';
import 'package:decimal/decimal.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/app_overrides.dart';
import '../../../helpers/fake_price_service.dart';

Future<void> _seed(AssetRepository repo) async {
  await repo.insert(
    symbol: 'NVDA',
    displayName: 'NVIDIA',
    category: AssetCategory.stock,
    quantity: '10',
    costPrice: '1000',
    currency: 'USD',
  );
  await repo.insert(
    symbol: 'AAPL',
    displayName: 'Apple',
    category: AssetCategory.stock,
    quantity: '20',
    costPrice: '150',
    currency: 'USD',
  );
  await repo.insert(
    symbol: '贵州茅台',
    displayName: '贵州茅台',
    category: AssetCategory.stock,
    quantity: '10',
    costPrice: '1500',
    currency: 'CNY',
  );
  await repo.insert(
    symbol: 'BTC',
    displayName: 'Bitcoin',
    category: AssetCategory.crypto,
    quantity: '0.5',
    costPrice: '300000',
    currency: 'USD',
  );
  await repo.insert(
    symbol: 'USD',
    displayName: '美元现金',
    category: AssetCategory.cash,
    quantity: '1000',
    costPrice: '7',
    currency: 'USD',
  );
}

void main() {
  late AppDatabase db;
  late AssetRepository repo;
  late FakePriceService price;
  late ProviderContainer container;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    repo = AssetRepository(db);
    price = FakePriceService({
      'NVDA': fakeQuote('NVDA', AssetCategory.stock, '1200', '5'),
      'AAPL': fakeQuote('AAPL', AssetCategory.stock, '180', '2'),
      '贵州茅台': fakeQuote('贵州茅台', AssetCategory.stock, '1700', '-1'),
      'BTC': fakeQuote('BTC', AssetCategory.crypto, '320000', '3'),
      'USD': null, // 让 PriceService 抛错 → quote = null，市值 fallback 到成本
    });
    await _seed(repo);

    container = ProviderContainer(
      overrides: [
        ...await appOverrides(db),
        priceServiceProvider.overrideWithValue(price),
      ],
    );
    // Provider 是 stale-while-revalidate + 渐进式刷新：
    //   - 第一次 data emit = Stage 1 缓存（空库场景下全 null）
    //   - 后续每个 asset 刷新完成都 yield 一次
    // 这里等到所有 非 USD（故意配成 quote 缺失）的 asset 都拿到 quote。
    final settled = Completer<void>();
    final sub = container.listen<AsyncValue<List<PortfolioHolding>>>(
      portfolioHoldingsProvider,
      (_, next) {
        next.whenData((list) {
          final allRefreshed = list.isNotEmpty &&
              list
                  .where((h) => h.symbol != 'USD')
                  .every((h) => h.quote != null);
          if (allRefreshed && !settled.isCompleted) settled.complete();
        });
      },
      fireImmediately: true,
    );
    await settled.future;
    sub.close();
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  group('filteredHoldingsProvider', () {
    test('默认：返回全部 5 条，按市值降序', () {
      final list = container.read(filteredHoldingsProvider).valueOrNull!;
      expect(list, hasLength(5));
      expect(list.first.symbol, 'BTC'); // 市值最高
      for (var i = 0; i < list.length - 1; i++) {
        expect(
          list[i].marketValueOrCost.compareTo(list[i + 1].marketValueOrCost),
          greaterThanOrEqualTo(0),
        );
      }
    });

    group('搜索过滤', () {
      test('精确 symbol 匹配', () {
        container.read(holdingsQueryProvider.notifier).state = 'NVDA';
        final list = container.read(filteredHoldingsProvider).valueOrNull!;
        expect(list, hasLength(1));
        expect(list.single.symbol, 'NVDA');
      });

      test('partial symbol', () {
        container.read(holdingsQueryProvider.notifier).state = 'NV';
        final list = container.read(filteredHoldingsProvider).valueOrNull!;
        expect(list.map((h) => h.symbol), contains('NVDA'));
      });

      test('大小写不敏感', () {
        container.read(holdingsQueryProvider.notifier).state = 'nvda';
        final list = container.read(filteredHoldingsProvider).valueOrNull!;
        expect(list, hasLength(1));
      });

      test('displayName 匹配', () {
        container.read(holdingsQueryProvider.notifier).state = 'Apple';
        final list = container.read(filteredHoldingsProvider).valueOrNull!;
        expect(list.single.symbol, 'AAPL');
      });

      test('中文 displayName 匹配', () {
        container.read(holdingsQueryProvider.notifier).state = '茅台';
        final list = container.read(filteredHoldingsProvider).valueOrNull!;
        expect(list.single.symbol, '贵州茅台');
      });

      test('前后空白被 trim', () {
        container.read(holdingsQueryProvider.notifier).state = '   NVDA  ';
        final list = container.read(filteredHoldingsProvider).valueOrNull!;
        expect(list, hasLength(1));
      });

      test('空字符串 → 全部', () {
        container.read(holdingsQueryProvider.notifier).state = '';
        expect(
          container.read(filteredHoldingsProvider).valueOrNull!,
          hasLength(5),
        );
      });

      test('无匹配 → 空', () {
        container.read(holdingsQueryProvider.notifier).state = 'XYZZZ';
        expect(
          container.read(filteredHoldingsProvider).valueOrNull!,
          isEmpty,
        );
      });
    });

    group('类别过滤', () {
      test('stock 只返回 3 条股票', () {
        container.read(holdingsCategoryProvider.notifier).state =
            AssetCategory.stock;
        final list = container.read(filteredHoldingsProvider).valueOrNull!;
        expect(list, hasLength(3));
        expect(list.every((h) => h.category == AssetCategory.stock), isTrue);
      });

      test('crypto 只返回 BTC', () {
        container.read(holdingsCategoryProvider.notifier).state =
            AssetCategory.crypto;
        final list = container.read(filteredHoldingsProvider).valueOrNull!;
        expect(list.single.symbol, 'BTC');
      });

      test('etf → 空（seed 没有 ETF）', () {
        container.read(holdingsCategoryProvider.notifier).state =
            AssetCategory.etf;
        final list = container.read(filteredHoldingsProvider).valueOrNull!;
        expect(list, isEmpty);
      });

      test('null → 全部', () {
        container.read(holdingsCategoryProvider.notifier).state = null;
        expect(
          container.read(filteredHoldingsProvider).valueOrNull!,
          hasLength(5),
        );
      });
    });

    group('排序', () {
      test('changePercent 降序：quote 缺失的 USD 排最后', () {
        container.read(holdingsSortProvider.notifier).state =
            HoldingsSort.changePercent;
        final list = container.read(filteredHoldingsProvider).valueOrNull!;
        // NVDA +5 最高；USD 无 quote 记作 0%
        expect(list.first.symbol, 'NVDA');
        expect(list.last.symbol, '贵州茅台'); // -1% 最小
      });

      test('alphabetical → symbol 升序', () {
        container.read(holdingsSortProvider.notifier).state =
            HoldingsSort.alphabetical;
        final list = container.read(filteredHoldingsProvider).valueOrNull!;
        for (var i = 0; i < list.length - 1; i++) {
          expect(
            list[i].symbol.compareTo(list[i + 1].symbol),
            lessThanOrEqualTo(0),
          );
        }
      });
    });

    group('组合过滤', () {
      test('stock + "Apple" → AAPL 单条', () {
        container.read(holdingsCategoryProvider.notifier).state =
            AssetCategory.stock;
        container.read(holdingsQueryProvider.notifier).state = 'Apple';
        final list = container.read(filteredHoldingsProvider).valueOrNull!;
        expect(list.single.symbol, 'AAPL');
      });

      test('不匹配的类别 + 搜索 → 空', () {
        container.read(holdingsCategoryProvider.notifier).state =
            AssetCategory.crypto;
        container.read(holdingsQueryProvider.notifier).state = 'NVDA';
        expect(
          container.read(filteredHoldingsProvider).valueOrNull!,
          isEmpty,
        );
      });
    });
  });

  group('holdingsTotalValueProvider', () {
    test('默认 = 所有持仓市值（USD 行情缺失回退成本）之和', () {
      final total = container.read(holdingsTotalValueProvider);
      // 12000 + 3600 + 17000 + 160000 + 7000 = 199600
      expect(total, Decimal.fromInt(199600));
    });

    test('crypto 过滤 → 160000', () {
      container.read(holdingsCategoryProvider.notifier).state =
          AssetCategory.crypto;
      final total = container.read(holdingsTotalValueProvider);
      expect(total, Decimal.fromInt(160000));
    });

    test('空结果 → 0', () {
      container.read(holdingsQueryProvider.notifier).state = 'XYZZZ_NOT_EXIST';
      expect(container.read(holdingsTotalValueProvider), Decimal.zero);
    });
  });
}
