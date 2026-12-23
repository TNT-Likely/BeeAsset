// 分析页「高级模块全开放」回归测试。
//
// 付费墙移除前，非 Pro 用户在分析页看到的是一张「升级解锁高级分析」门禁卡；
// 现在日收益热力图 / Top 持仓 / Bee 提示对所有用户直接可见。
//
// 另外覆盖 Top 持仓的口径：必须按「折算到基准货币之后」的金额排序和显示。
// 回归背景：以前直接拿原始币种金额排，还配上基准货币的符号 —— 多币种持仓下
// 名次和金额都是错的。

import 'package:beeassets/core/enums/asset_category.dart';
import 'package:beeassets/data/database.dart';
import 'package:beeassets/data/repositories/asset_repository.dart';
import 'package:beeassets/features/analytics/presentation/pages/analytics_page.dart';
import 'package:beeassets/l10n/app_localizations.dart';
import 'package:beeassets/services/price/price_providers.dart';
import 'package:beeassets/theme/accent_palettes.dart';
import 'package:beeassets/theme/app_theme.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

import '../helpers/app_overrides.dart';
import '../helpers/fake_price_service.dart';
import '../helpers/widget_teardown.dart';

Future<void> _seed(AppDatabase db) async {
  final repo = AssetRepository(db);
  await repo.insert(
    symbol: '贵州茅台',
    displayName: '贵州茅台',
    category: AssetCategory.stock,
    quantity: '10',
    costPrice: '1500',
    currency: 'CNY',
  );
  await repo.insert(
    symbol: '公积金',
    displayName: '公积金',
    category: AssetCategory.cash,
    quantity: '1',
    costPrice: '20000',
    currency: 'CNY',
  );
  await repo.insert(
    symbol: '北京房产',
    displayName: '北京房产',
    category: AssetCategory.other,
    quantity: '1',
    costPrice: '1000000',
    currency: 'CNY',
  );
}

void main() {
  /// 渲染分析页。[fx] 是汇率表（1 CNY 能换多少外币），省略 = 只有 base 自己。
  Future<void> pumpAnalytics(
    WidgetTester tester,
    AppDatabase db, {
    Map<String, String> fx = const {},
  }) async {
    useTallViewport(tester);
    await tester.pumpWidget(
      ProviderScope(
        overrides: [
          ...await appOverrides(db),
          priceServiceProvider.overrideWithValue(
            FakePriceService(
              {
                '贵州茅台': fakeQuote(
                  '贵州茅台',
                  AssetCategory.stock,
                  '1700',
                  '-1',
                ),
              },
              fxRates: fx,
            ),
          ),
        ],
        child: MaterialApp(
          theme: buildLightTheme(BeeAccentPalette.honey),
          locale: const Locale('zh'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: AnalyticsPage()),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('热力图 / Top 持仓 / Bee 提示直接可见，没有升级门禁卡', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await _seed(db);

    await pumpAnalytics(tester, db);

    // 三个曾经 Pro 专属的模块都在
    expect(find.text('日收益热力图'), findsOneWidget);
    expect(find.text('Top 持仓'), findsOneWidget);
    expect(find.text('Bee 提示'), findsOneWidget);

    // 没有付费墙残留
    expect(find.textContaining('升级'), findsNothing);
    expect(find.text('PRO'), findsNothing);

    await disposeWidgetTree(tester);
  });

  testWidgets('Top 持仓：按基准货币口径排名，金额也用基准货币显示', (tester) async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    await _seed(db);
    // 一笔美元现金：原始金额 $2 万（和公积金的 ¥2 万「数字相同」），折算后 ≈ ¥14.29 万。
    await AssetRepository(db).insert(
      symbol: 'USD-CASH',
      displayName: 'USD cash',
      category: AssetCategory.cash,
      quantity: '1',
      costPrice: '20000',
      currency: 'USD',
    );

    await pumpAnalytics(tester, db, fx: {'USD': kUsdPerCny});

    // ─── 排名：北京房产 ¥100 万 > 美元现金 ≈¥14.29 万 > 公积金 ¥2 万 > 茅台 ¥1.7 万 ───
    // （按原始币种金额排的话，美元现金的 20000 会和公积金并列、被压在后面）
    double topOf(String symbol) => tester.getTopLeft(find.text(symbol)).dy;
    expect(topOf('北京房产'), lessThan(topOf('USD-CASH')));
    expect(topOf('USD-CASH'), lessThan(topOf('公积金')));
    expect(topOf('公积金'), lessThan(topOf('贵州茅台')));

    // ─── 金额：美元现金那一行显示的是折算后的人民币，不是 $2.00 万 ───
    expect(find.textContaining('¥14.29万'), findsOneWidget);
    expect(find.textContaining(r'$2.00万'), findsNothing);

    await disposeWidgetTree(tester);
  });
}
