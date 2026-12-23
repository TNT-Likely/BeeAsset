// 持仓「按币值」排序的口径：必须按折算到基准货币之后的金额排。
//
// 回归背景：以前直接比较原始币种金额，$2 万的美元现金会排在 ¥3 万的人民币
// 现金后面 —— 两个数根本不是一个量级。

import 'package:beeassets/core/enums/asset_category.dart';
import 'package:beeassets/data/database.dart';
import 'package:beeassets/data/repositories/asset_repository.dart';
import 'package:beeassets/features/holdings/providers/holdings_providers.dart';
import 'package:beeassets/services/price/price_providers.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../helpers/app_overrides.dart';
import '../../../helpers/fake_price_service.dart';

/// 订阅并等「列表出数 + 汇率表到位」，再等一拍让依赖它们的 provider 重算。
///
/// 这两个 provider 都是 autoDispose 的，没人听就不会去拿数据。列表会先按
/// 「汇率未加载」（1:1）出数，汇率到位后再重排一次 —— 真实使用中是自动的，
/// 测试里要等到那之后才能断言。最多等 3 秒，超时让断言自己报错。
Future<void> settle(ProviderContainer c) async {
  final subs = [
    c.listen(filteredHoldingsProvider, (_, __) {}),
    c.listen(fxRatesProvider, (_, __) {}),
  ];
  addTearDown(() {
    for (final sub in subs) {
      sub.close();
    }
  });
  for (var i = 0; i < 300; i++) {
    final ready = c.read(filteredHoldingsProvider).valueOrNull != null &&
        c.read(fxRatesProvider).valueOrNull != null;
    if (ready) break;
    await Future<void>.delayed(const Duration(milliseconds: 10));
  }
  await Future<void>.delayed(const Duration(milliseconds: 30));
}

void main() {
  late AppDatabase db;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    final repo = AssetRepository(db);
    // 全是 cash：不需要行情，市值 = 成本。
    await repo.insert(
      symbol: 'USD-CASH',
      displayName: 'USD cash',
      category: AssetCategory.cash,
      quantity: '1',
      costPrice: '20000',
      currency: 'USD',
    );
    await repo.insert(
      symbol: 'CNY-CASH',
      displayName: 'CNY cash',
      category: AssetCategory.cash,
      quantity: '1',
      costPrice: '30000',
      currency: 'CNY',
    );
    await repo.insert(
      symbol: 'HOUSE',
      displayName: 'House',
      category: AssetCategory.other,
      quantity: '1',
      costPrice: '5000',
      currency: 'CNY',
    );
  });

  tearDown(() async => db.close());

  Future<ProviderContainer> newContainer({
    Map<String, String> fx = const {},
  }) async {
    final c = ProviderContainer(
      overrides: [
        ...await appOverrides(db),
        priceServiceProvider
            .overrideWithValue(FakePriceService({}, fxRates: fx)),
      ],
    );
    addTearDown(c.dispose);
    return c;
  }

  List<String> symbols(ProviderContainer c) => c
      .read(filteredHoldingsProvider)
      .valueOrNull!
      .map((h) => h.symbol)
      .toList();

  test('有汇率时按 base 口径排：\$2 万（≈¥14.3 万）排在 ¥3 万前面', () async {
    final c = await newContainer(fx: {'USD': kUsdPerCny});
    await settle(c);

    expect(symbols(c), ['USD-CASH', 'CNY-CASH', 'HOUSE']);
  });

  test('汇率表没加载时（1:1 降级）按原始金额排，且仍然可用', () async {
    final c = await newContainer();
    await settle(c);

    expect(symbols(c), ['CNY-CASH', 'USD-CASH', 'HOUSE']);
  });

  test('切换排序方式不受影响', () async {
    final c = await newContainer(fx: {'USD': kUsdPerCny});
    await settle(c);

    c.read(holdingsSortProvider.notifier).state = HoldingsSort.alphabetical;
    expect(symbols(c), ['CNY-CASH', 'HOUSE', 'USD-CASH']);

    c.read(holdingsSortProvider.notifier).state = HoldingsSort.marketValue;
    expect(symbols(c), ['USD-CASH', 'CNY-CASH', 'HOUSE']);
  });
}
