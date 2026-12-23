# BeeAssets Flutter MVP 测试策略

> ⚠️ **2026-12 更新**：BeeAssets 已转为**免费开源**，订阅 / 付费墙 / 5 持仓上限已从代码中整体移除。本文中涉及「5 持仓上限」「订阅态映射」「SubscriptionService 状态映射」「PaywallPage golden」「paywall / 沙盒购买 patrol 路径」「付费埋点」的内容**已作废**。现行回归测试见 `test/unit/features/add_asset/add_asset_provider_test.dart`（无持仓上限）与 `test/widgets/{settings_free_access,analytics_page_free}_test.dart`。Sentry / PostHog 相关的 breadcrumb、埋点测试同样已作废（零遥测）。

> **v1.0 · 2026-04-23** · Flutter 3.27.3 · Dart 3.6.1 · Drift 2.20.x · RevenueCat 10.0.1 · Riverpod 2.5.1 · go_router 14.x · local_auth 2.3.x
> **最大风险** 非官方行情接口（Yahoo / Binance / 天天基金网）不稳定；5 持仓上限业务规则；订阅态映射；备份加解密

## 1. 测试金字塔 + 覆盖率门槛

**比例** Unit/Contract ~70%（drift in-memory · mocktail · fixture；其中契约 ≈ 本层 20%）；Widget ~20%（alchemist · 关键屏 + 设计系统）；Integration ~10%（patrol · 5 条核心路径 · merge 全跑）。

**覆盖率**（lcov / codecov）：`services/**` 与 `data/repositories/**` ≥ **80%**；`core/**`（Decimal / Crypto / Formatter）≥ **85%**；`features/**`（Notifier 层）≥ **60%**；**总体 ≥ 60%**（PR 拉低 > 5pp 阻断）。

**关键不变量**：① 5 持仓上限；② PriceCache 24h TTL；③ Decimal 精度；④ 备份 AES-GCM round-trip；⑤ RevenueCat → SubscriptionState 映射。

## 2. 单元测试

### 2.1 Drift Repository（in-memory DB）

```dart
// test/support/db_helper.dart
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:beeassets/data/drift/app_database.dart';
AppDatabase buildTestDb() =>
    AppDatabase(NativeDatabase.memory(logStatements: false));
```

```dart
// test/unit/data/repositories/asset_repository_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:drift/drift.dart';
import 'package:beeassets/core/enums/asset_category.dart';
import 'package:beeassets/data/drift/app_database.dart';
import 'package:beeassets/data/repositories/asset_repository.dart';
import '../../../support/db_helper.dart';
void main() {
  late AppDatabase db; late AssetRepository repo;
  setUp(() { db = buildTestDb(); repo = AssetRepository(db); });
  tearDown(() async => db.close());
  AssetsCompanion sample({String symbol = 'AAPL'}) => AssetsCompanion.insert(
      symbol: symbol, displayName: 'Apple', category: AssetCategory.stock,
      quantity: '10', costPrice: '150.00', currency: 'USD',
      createdAt: DateTime.utc(2026, 4, 23), updatedAt: DateTime.utc(2026, 4, 23));
  test('CRUD：upsert → update → count → watchAll', () async {
    await repo.upsert(sample());
    expect(await repo.count(), 1);
    await repo.upsert(sample().copyWith(quantity: const Value('20')));
    expect(await repo.count(), 1);
    expect((await repo.findAll()).first.quantity, '20');
    expect(await repo.watchAll().first, hasLength(1));
  });
  test('仓储纯数据语义，不限 5 条（业务规则在 Notifier）', () async {
    for (var i = 0; i < 7; i++) await repo.upsert(sample(symbol: 'S$i'));
    expect(await repo.count(), 7);
  });
}
```

```dart
// test/unit/data/repositories/price_cache_repository_test.dart（复用上方 import）
import 'package:beeassets/core/enums/price_source.dart';
import 'package:beeassets/data/repositories/price_cache_repository.dart';
void main() {
  late AppDatabase db; late PriceCacheRepository repo;
  final now = DateTime.utc(2026, 4, 23, 12);
  setUp(() { db = buildTestDb();
             repo = PriceCacheRepository(db, clock: () => now); });
  tearDown(() async => db.close());
  PriceCachesCompanion row(String s, Duration age) => PriceCachesCompanion.insert(
      symbol: s, category: AssetCategory.stock, price: '1', currency: 'USD',
      fetchedAt: now.subtract(age), source: PriceSource.yahoo);
  test('> 24h 未命中 + purgeExpired 只清过期', () async {
    await db.batch((b) => b.insertAll(db.priceCaches, [
      row('OLD',   const Duration(hours: 48)),
      row('FRESH', const Duration(hours: 2)),
    ]));
    expect(await repo.hit(symbol: 'OLD', category: AssetCategory.stock), isNull);
    expect(await repo.purgeExpired(), 1);
    expect((await db.select(db.priceCaches).get()).single.symbol, 'FRESH');
  });
}
```

### 2.2 PriceService 失败分支（12 种，mocktail + Dio）

**失败/成功分支对照表**（每行一个 `test(...)`，结构如下方模板）：

| # | 场景 | Dio 行为 | 期望 |
|---|---|---|---|
| 1 | 网络错 | `SocketException` | `NetworkException` |
| 2 | 429 限流 | `status=429` | `RateLimitException` |
| 3 | 字段重命名 | `{marketPrice:170}`（本应 `regularMarketPrice`） | `ContractException` |
| 4 | JSON 字段丢失 | `result:[]` | `ContractException` |
| 5 | 非 200（500） | `status=500` | `UpstreamException` |
| 6 | 超时 | `DioExceptionType.receiveTimeout` | `NetworkException(isTimeout)` |
| 7 | 空数据 | `{}` | `ContractException` |
| 8 | HTML 风控页 | `<html>...`, `Content-Type:text/html` | `ContractException` |
| 9 | 重定向 | `status=302` | `UpstreamException` |
| 10 | CORS / Handshake（Binance 被墙） | `HandshakeException('reset')` | `NetworkException` |
| 11 | jsonpgz 括号不匹配（天天基金） | `'jsonpgz({"fundcode":"110011"'` | `ContractException` |
| 12 | 成功对照 | `regularMarketPrice:170.23` | `price==170.23` + `cache.upsert()` 被调用 |

```dart
// test/unit/services/price/price_service_failure_test.dart
import 'dart:io';
import 'package:decimal/decimal.dart';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:beeassets/core/enums/asset_category.dart';
import 'package:beeassets/core/errors/app_exception.dart';
import 'package:beeassets/services/price/price_service_impl.dart';
import 'package:beeassets/data/repositories/price_cache_repository.dart';
class _MockDio   extends Mock implements Dio {}
class _MockCache extends Mock implements PriceCacheRepository {}
class _FakeReq   extends Fake implements RequestOptions {}
void main() {
  setUpAll(() => registerFallbackValue(_FakeReq()));
  late _MockDio dio; late _MockCache cache; late PriceServiceImpl svc;
  setUp(() {
    dio = _MockDio(); cache = _MockCache();
    svc = PriceServiceImpl(dio: dio, cache: cache);
    when(() => cache.hit(symbol: any(named: 'symbol'),
        category: any(named: 'category'))).thenAnswer((_) async => null);
    when(() => cache.upsert(any())).thenAnswer((_) async {});
  });
  // 模板：#2 429 → RateLimitException（其它 10 条按同样结构 arrange + expect）
  test('#2 429 → RateLimitException', () async {
    when(() => dio.get<dynamic>(any(),
            queryParameters: any(named: 'queryParameters'),
            options: any(named: 'options')))
        .thenThrow(DioException(requestOptions: RequestOptions(path: '/'),
            type: DioExceptionType.badResponse,
            response: Response(requestOptions: RequestOptions(path: '/'), statusCode: 429)));
    await expectLater(
        () => svc.fetchQuote(symbol: 'AAPL', category: AssetCategory.stock),
        throwsA(isA<RateLimitException>()));
  });
  test('#12 成功：Decimal 解析 + cache.upsert 被调用', () async {
    when(() => dio.get<dynamic>(any(),
            queryParameters: any(named: 'queryParameters'),
            options: any(named: 'options')))
        .thenAnswer((_) async => Response<dynamic>(
            requestOptions: RequestOptions(path: '/'), statusCode: 200,
            data: {'quoteResponse':{'result':[
                {'symbol':'AAPL','regularMarketPrice':170.23,'currency':'USD'}]}}));
    final q = await svc.fetchQuote(symbol: 'AAPL', category: AssetCategory.stock);
    expect(q.price, Decimal.parse('170.23'));
    verify(() => cache.upsert(any())).called(1);
  });
}
```

### 2.3 HoldingsNotifier 5 持仓上限（ProviderContainer + override）

```dart
// test/unit/features/holdings/holdings_notifier_test.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:drift/drift.dart';
import 'package:beeassets/core/constants/app_constants.dart';
import 'package:beeassets/core/enums/asset_category.dart';
import 'package:beeassets/data/drift/app_database.dart';
import 'package:beeassets/data/repositories/asset_repository.dart';
import 'package:beeassets/features/holdings/providers/holdings_providers.dart';
import 'package:beeassets/services/subscription/subscription_service.dart';
class _MockRepo extends Mock implements AssetRepository {}
void main() {
  late _MockRepo repo;
  AssetsCompanion draft(String s) => AssetsCompanion.insert(
      symbol: s, displayName: s, category: AssetCategory.stock,
      quantity: '1', costPrice: '1', currency: 'USD',
      createdAt: DateTime.utc(2026, 4, 23), updatedAt: DateTime.utc(2026, 4, 23));
  setUp(() {
    repo = _MockRepo();
    when(() => repo.upsert(any())).thenAnswer((_) async => 1);
    when(() => repo.watchAll()).thenAnswer((_) => const Stream.empty());
  });
  ProviderContainer mk({required int count, required bool isPro}) {
    when(() => repo.count()).thenAnswer((_) async => count);
    return ProviderContainer(overrides: [
      assetRepositoryProvider.overrideWithValue(repo),
      subscriptionStateProvider.overrideWith((ref) =>
          isPro ? const SubscriptionState(isPro: true)
                : SubscriptionState.anonymous),
    ]);
  }
  Future<AddAssetResult> add(ProviderContainer c, String s) =>
      c.read(holdingsNotifierProvider.notifier).addAsset(draft(s));
  test('free+4 → 第 5 个 success', () async {
    final c = mk(count: 4, isPro: false); addTearDown(c.dispose);
    expect(await add(c, 'AAPL'), AddAssetResult.success);
  });
  test('free+5 → 第 6 个 paywall，不写库', () async {
    final c = mk(count: AppConstants.freeHoldingLimit, isPro: false);
    addTearDown(c.dispose);
    expect(await add(c, 'TSLA'), AddAssetResult.paywall);
    verifyNever(() => repo.upsert(any()));
  });
  test('Pro 无上限', () async {
    final c = mk(count: 20, isPro: true); addTearDown(c.dispose);
    expect(await add(c, 'XYZ'), AddAssetResult.success);
  });
}
```

### 2.4 Decimal / 货币格式化（`package:decimal`，边缘值）

```dart
// test/unit/core/decimal_and_format_test.dart
import 'package:decimal/decimal.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:beeassets/core/utils/currency_formatter.dart';
// 单 test 覆盖断言（double 会 0.1+0.2 == 0.30000000000000004，Decimal 精确得 '0.3'）：
//   (Decimal.parse('0.1') + Decimal.parse('0.2')).toString() == '0.3'
//   Decimal.parse('999999999999') * Decimal.parse('123456.7890')  不溢出
//   CurrencyFormatter.format:
//     CNY 1234567.89 → '¥1,234,567.89' / JPY 1234 → '¥1,234' /
//     USD 0 → '$0.00' / USD -0.01 → '-$0.01' / USD 0.001 → '$0.00'（四舍五入）
```

### 2.5 BackupService AES-GCM Round-Trip

```dart
// test/unit/services/backup/backup_service_test.dart
import 'dart:convert'; import 'dart:typed_data';
import 'package:flutter_test/flutter_test.dart';
import 'package:beeassets/core/errors/app_exception.dart';
import 'package:beeassets/services/backup/backup_service_impl.dart';
// 单 test 覆盖 6 条断言（setUp: svc = BackupServiceImpl.inMemory()）：
//   1) round-trip：seed → exportEncrypted('pw') → importEncrypted(bytes,'pw') == 恢复数据一致
//   2) 错密码：importEncrypted(bytes, 'wrong')       → DecryptionException
//   3) 篡改 1 字节（bytes[len-5] ^= 0xFF）           → ChecksumMismatchException
//   4) 截断（Uint8List.fromList([0,1,2])）           → FormatException
//   5) 空密码 exportEncrypted('')                    → ArgumentError
//   6) version=99 的手造 JSON                        → UnsupportedVersionException
```

### 2.6 SubscriptionService 状态映射

```dart
// test/unit/services/subscription/subscription_service_test.dart
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:purchases_flutter/purchases_flutter.dart';
import 'package:beeassets/services/subscription/entitlements.dart';
import 'package:beeassets/services/subscription/subscription_service_impl.dart';
class _MInfo extends Mock implements CustomerInfo {}
class _MEs   extends Mock implements EntitlementInfos {}
class _ME    extends Mock implements EntitlementInfo {}
// fakeInfo({active, pid, expires, willRenew}) 构造函数（在 test 内 stub 三个 Mock 的 getters，
//   返回 CustomerInfo，其 entitlements.active 为 {'pro': EntitlementInfo} 或 {}）。
// 单 test 覆盖 5 场景（断言要点）：
//   svc.mapToState(fakeInfo()).isPro == false                                           // anonymous
//   fakeInfo(active:true, pid:'bee.pro.monthly', expires:exp) → isPro/pid/expiresAt     // active
//   fakeInfo(active:true, expires:<过去>)  → isPro == true                              // grace period
//   fakeInfo(active:true, willRenew:false) → isPro == true                              // willRenew=false 不影响
//   fakeInfo(active:true, expires:null)    → isPro == true, expiresAt == null
```

## 3. 契约测试（对行情接口的核心防线）

**动机**：行情源随时换字段 / 加验证码 / 被墙。真实响应凝固为 fixture，改代码时 replay，配合 §6 定时 smoke 即时告警。

### 3.1 目录 + 命名规范

```text
test/fixtures/price_sources/
├─ yahoo/{stock_aapl_success,stock_empty_result,etf_510300_success,
│         rate_limit_429,html_challenge}_2026-04-23.{json|txt|html}
├─ binance/{crypto_btcusdt_success,crypto_ethusdt_success,
│           invalid_symbol_400,rate_limit_418}_2026-04-23.json
└─ eastmoney/{fund_110011_success(jsonpgz包裹),fund_000001_weekend,
              fund_notfound,fund_html}_2026-04-23.{txt|html}
```

命名：`{hint}_{symbol|scenario}_{case}_{yyyy-mm-dd}.{json|txt|html}`

### 3.2 契约测试 + Fixture 刷新脚本

```dart
// test/unit/services/price/contract/yahoo_contract_test.dart
import 'dart:convert'; import 'dart:io';
import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:beeassets/core/enums/asset_category.dart';
import 'package:beeassets/core/errors/app_exception.dart';
import 'package:beeassets/services/price/price_service_impl.dart';
class _MockDio extends Mock implements Dio {}
Response<dynamic> fromFixture(String p) {
  final raw = File('test/fixtures/price_sources/$p').readAsStringSync();
  return Response<dynamic>(requestOptions: RequestOptions(path: '/'),
      statusCode: 200, data: p.endsWith('.json') ? jsonDecode(raw) : raw);
}
PriceServiceImpl svcWith(String fixturePath) {
  final dio = _MockDio();
  when(() => dio.get<dynamic>(any(),
          queryParameters: any(named: 'queryParameters'),
          options: any(named: 'options')))
      .thenAnswer((_) async => fromFixture(fixturePath));
  return PriceServiceImpl.withMemoryCache(dio: dio);
}
void main() {
  test('yahoo AAPL 正常解析 (fixture)', () async {
    final q = await svcWith('yahoo/stock_aapl_success_2026-04-23.json')
        .fetchQuote(symbol: 'AAPL', category: AssetCategory.stock);
    expect(q.symbol, 'AAPL');
    expect(q.currency, 'USD');
    expect(q.price.toDouble(), greaterThan(0));
  });
  test('yahoo HTML 风控页 → ContractException', () =>
      expect(() => svcWith('yahoo/html_challenge_2026-04-23.html')
              .fetchQuote(symbol: 'AAPL', category: AssetCategory.stock),
          throwsA(isA<ContractException>())));
}
```

```dart
// scripts/refresh_fixtures.dart
// 用法：dart run scripts/refresh_fixtures.dart --source yahoo --symbol AAPL
// 真调线上接口保存到 test/fixtures/price_sources/，人工 review 后 commit
import 'dart:io';
import 'package:args/args.dart';
import 'package:dio/dio.dart';
Future<void> main(List<String> argv) async {
  final a = (ArgParser()..addOption('source', allowed: ['yahoo','binance','eastmoney'])
      ..addOption('symbol') ..addOption('category', defaultsTo: 'stock')).parse(argv);
  final today = DateTime.now().toIso8601String().substring(0, 10);
  final s = a['symbol'] as String;
  final url = switch (a['source']) {
    'yahoo'     => 'https://query1.finance.yahoo.com/v7/finance/quote?symbols=$s',
    'binance'   => 'https://api.binance.com/api/v3/ticker/price?symbol=$s',
    'eastmoney' => 'https://fundgz.1234567.com.cn/js/$s.js',
    _ => throw ArgumentError('unknown source')
  };
  final resp = await Dio().get<dynamic>(url,
      options: Options(responseType: ResponseType.plain));
  final ext = (resp.headers.value('content-type') ?? '').contains('html') ? 'html' : 'json';
  final path = 'test/fixtures/price_sources/${a['source']}/'
      '${a['category']}_${s.toLowerCase()}_success_$today.$ext';
  await File(path).create(recursive: true);
  await File(path).writeAsString(resp.data.toString());
  stdout.writeln('Saved $path (status=${resp.statusCode})');
}
```

配套 agent `.claude/agents/price-fixture-refresher.md`，触发：① 定时 smoke 报警；② 季度例行；③ 改 PriceService 解析前。

### 3.3 覆盖矩阵（每源 1 success + ≥ 3 错误 = 合计 ≥ 12 fixture）

- **Yahoo**（AAPL / 600519.SS / 510300.SS）：success + 429 / HTML 风控 / empty result / 字段重命名
- **Binance**（BTCUSDT / ETHUSDT）：success + 400 invalid symbol / 418 / 429
- **天天基金**（110011 / 000001 周末）：success + 404 / jsonpgz 断裂 / HTML 风控

## 4. Widget 测试（Alchemist Golden）

**选 alchemist 理由**：`ci/platform` goldens 分离，Linux CI 下不受字体抗锯齿差异影响；一次产出多变体。**生成环境统一 Linux**（GitHub Actions `ubuntu-latest`）。

```dart
// test/flutter_test_config.dart
import 'dart:async';
import 'package:alchemist/alchemist.dart';
Future<void> testExecutable(FutureOr<void> Function() testMain) =>
    AlchemistConfig.runWithConfig(
      config: const AlchemistConfig(
        ciGoldensConfig: CiGoldensConfig(enabled: true),
        platformGoldensConfig: PlatformGoldensConfig(enabled: false),
      ),
      run: testMain,
    );
```

```dart
// test/widget/features/dashboard/total_asset_card_golden_test.dart
import 'package:alchemist/alchemist.dart';
import 'package:flutter/material.dart';
import 'package:beeassets/app/theme/app_theme.dart';
import 'package:beeassets/features/dashboard/presentation/widgets/total_asset_card.dart';
void main() {
  goldenTest('TotalAssetCard 深浅 × 中英', fileName: 'total_asset_card',
    builder: () => GoldenTestGroup(
      scenarioConstraints: const BoxConstraints(maxWidth: 360),
      children: [
        GoldenTestScenario(name: 'light/zh', child: Theme(data: AppTheme.light(),
            child: const TotalAssetCard(amount: '1234567.89', currency: 'CNY',
                dayChangePct: 1.23, locale: Locale('zh')))),
        GoldenTestScenario(name: 'dark/en', child: Theme(data: AppTheme.dark(),
            child: const TotalAssetCard(amount: '20000.00', currency: 'USD',
                dayChangePct: -2.5, locale: Locale('en')))),
      ]));
}
```

**必做 golden**：`BeeButton`（primary/secondary/disabled/loading × 深浅）、`BeeCard`、`AllocationDonut`（2/5/7 类 + 空态）、`TrendChart`（涨/跌/平）、`PaywallPage`（国内/国际价）、`EmptyState`。**更新**：`flutter test --tags golden --update-goldens`。CI 失败上传 diff png artifact。

## 5. Integration 测试（Patrol）

**选 patrol 理由**：能穿透原生弹窗（Face ID / StoreKit / 权限对话框）；语法兼容 `flutter_test`。**5 条必测路径**（每条独立文件，文件名见 §10）；完整模板：

```dart
// integration_test/a_onboarding_first_asset_test.dart
import 'package:patrol/patrol.dart';
import 'package:beeassets/main.dart' as app;
void main() {
  patrolTest('a) onboarding → 加第一个家当 → Dashboard', ($) async {
    await app.main(); await $.pumpAndSettle();
    await $('开始').tap(); await $('我知道了').tap();
    await $('去添加第一个家当').tap();
    await $('股票').tap();
    await $(#symbolSearch).enterText('AAPL');
    await $('Apple Inc.').tap();
    await $(#quantity).enterText('10');
    await $(#costPrice).enterText('150');
    await $('确认').tap();
    expect($('总家当'), findsOneWidget);
    expect($('AAPL'), findsOneWidget);
  });
}
```

其余 4 条的关键步骤（structure 同 a)）：

- **b)** 免费用户第 6 个 → paywall：`app.main(preset: TestPreset.fiveHoldings)` → 点 `#addAssetFab` → `expect($('升级到 Pro'), findsOneWidget)`。
- **c)** App Lock → 重启 → 生物认证：开启 App Lock → `$.native.pressHome()` + `openApp()` → `$.native.tap(Selector(text: 'Match'))` 模拟 Face ID → 断言进 Dashboard。
- **d)** 导出 → 换实例 → 导入 → 数据一致：填密码 → 导出 → `app.resetAll(); app.main()` → `$.native.pickFile(path: path!)` → 填密码 → 导入 → 断言 `'5 项家当已恢复'`。
- **e)** 沙盒购买 → Pro 激活 → 6+ 可添加：`$.native.tap(Selector(text: '购买'))` + `enterTextByIndex('sandbox-password', index: 0)` → 断言 `'Pro 已激活'` → 再次点添加家当，不应再弹 paywall（`expect($('升级到 Pro'), findsNothing)`）。

## 6. CI 定时 smoke（`.github/workflows/price-smoke.yml`）

```yaml
name: Price Sources Smoke
on:
  schedule: [{ cron: '0 */2 * * *' }]           # UTC 每 2 小时
  workflow_dispatch:
jobs:
  smoke:
    runs-on: ubuntu-latest
    steps:
      - uses: actions/checkout@v4
      - name: Smoke 3 sources
        run: |
          curl -fSsL -H "User-Agent: Mozilla/5.0 (BeeAssetsSmoke)" \
            "https://query1.finance.yahoo.com/v7/finance/quote?symbols=AAPL" \
            | jq -e '.quoteResponse.result[0].regularMarketPrice != null' > /dev/null
          curl -fSsL "https://api.binance.com/api/v3/ticker/price?symbol=BTCUSDT" \
            | jq -e '.price != null' > /dev/null
          body=$(curl -fSsL "https://fundgz.1234567.com.cn/js/110011.js")
          echo "$body" | grep -q '^jsonpgz(' || (echo missing prefix; exit 1)
          echo "$body" | grep -q '"gsz"'    || (echo missing gsz; exit 1)
      - name: Open issue on failure
        if: failure()
        uses: actions/github-script@v7
        with:
          script: |
            const url = `${context.serverUrl}/${context.repo.owner}/${context.repo.repo}/actions/runs/${context.runId}`;
            await github.rest.issues.create({ owner: context.repo.owner, repo: context.repo.repo,
              labels: ['price-source-broken','auto'],
              title: `[price-source-broken] smoke @ ${new Date().toISOString()}`,
              body: `行情源 smoke 失败。\n查 run：${url}\n上游变化时 → dart run scripts/refresh_fixtures.dart，然后修 PriceServiceImpl 解析 + 补契约测试。`});
```

**策略**：smoke 不阻 PR；同一 source 连续 3 次失败触发 agent PR 人工 review。

## 7. 运行时监控

```dart
// Sentry（main.dart 中）
await SentryFlutter.init((o) {
  o.dsn = Env.sentryDsn;
  o.tracesSampleRate = 0.2; o.profilesSampleRate = 0.1;
  o.sendDefaultPii = false;                     // 本地优先，永不收 PII
  o.beforeSend = (e, h) => e.copyWith(user: null);
}, appRunner: () => runApp(const BeeAssetsApp()));
```

**必加 breadcrumb**：go_router observer（route change）；`Dio.interceptors.add(SentryDioInterceptor())`（API call）；`SubscriptionService.purchase` 前后；`BackupService.importEncrypted` 前后；`AuthService.authenticate` 结果。**目标** Crash-free ≥ **99.5%**。

**Mixpanel 漏斗必埋 7 事件**：

| 事件 | 关键属性 |
|---|---|
| `app_opened` | `cold_start`, `platform`, `app_version` |
| `onboarding_completed` | `duration_sec`, `app_lock_enabled` |
| `first_asset_added` | `category`, `has_manual_price` |
| `paywall_shown` | `trigger`（addLimit/analytics/settings）, `holdings_count` |
| `paywall_converted` | `trigger`, `product_id` |
| `subscription_started` | `product_id`, `price_locale` |
| `backup_exported` | `asset_count`, `tx_count` |

**禁埋**：金额数值、symbol 列表、备份密码。

## 8. CI 流水线（`.github/workflows/pr.yml`）

```yaml
name: PR
on:
  pull_request: { branches: [main] }
  push:         { branches: [main] }             # push 触发 patrol-full
env: { FLUTTER_VERSION: '3.27.3' }
jobs:
  analyze-test:
    runs-on: ubuntu-latest
    timeout-minutes: 30
    steps:
      - uses: actions/checkout@v4
        with: { fetch-depth: 2 }
      - uses: subosito/flutter-action@v2
        with: { flutter-version: '${{ env.FLUTTER_VERSION }}', cache: true }
      - run: flutter pub get
      - run: dart run build_runner build --delete-conflicting-outputs
      - run: flutter analyze --fatal-infos --fatal-warnings   # hard fail
      - run: flutter test --coverage --test-randomize-ordering-seed random
      - uses: codecov/codecov-action@v4
        with: { files: coverage/lcov.info, fail_ci_if_error: true }
      - run: ./tool/check_coverage_delta.sh 5                 # fail if -5pp vs main
  golden:
    runs-on: ubuntu-latest
    needs: analyze-test
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with: { flutter-version: '${{ env.FLUTTER_VERSION }}', cache: true }
      - run: flutter pub get && flutter test --tags golden
      - if: failure()
        uses: actions/upload-artifact@v4
        with: { name: golden-diff, path: '**/failures/**.png' }
  patrol:                                         # PR 跑 a) 一条；push 到 main 跑全部
    runs-on: macos-14
    needs: analyze-test
    steps:
      - uses: actions/checkout@v4
      - uses: subosito/flutter-action@v2
        with: { flutter-version: '${{ env.FLUTTER_VERSION }}', cache: true }
      - run: flutter pub get && dart pub global activate patrol_cli
      - run: xcrun simctl boot 'iPhone 15 Pro' || true
      - run: |     # PR 跑 a) 一条；push 到 main 跑全部
          [ "${{ github.event_name }}" = "pull_request" ] \
            && patrol test --target integration_test/a_onboarding_first_asset_test.dart --device 'iPhone 15 Pro' \
            || patrol test --ci
```

**阻断**：① analyze 任何 info/warning；② 单元/widget 失败；③ 总覆盖比 main 降 > 5pp；④ golden diff 存在；⑤ PR 烟测失败。

## 9. pubspec.yaml dev_dependencies（Flutter 3.27.3）

```yaml
dev_dependencies:
  flutter_test:       { sdk: flutter }
  integration_test:   { sdk: flutter }
  build_runner:       ^2.4.11
  drift_dev:          ^2.20.2           # 对齐 drift 主版本
  riverpod_generator: ^2.4.3
  custom_lint:        ^0.6.4
  riverpod_lint:      ^2.3.12
  mocktail:           ^1.0.4
  http_mock_adapter:  ^0.6.1            # Dio 拦截替代
  fake_async:         ^1.3.1            # 时钟注入
  alchemist:          ^0.11.0           # Golden（对 Flutter 3.27 最稳定）
  patrol:             ^3.11.2           # 兼容 iOS 17 / Android 14 系统弹窗
  patrol_finders:     ^2.5.0
  coverage:           ^1.8.0
```

不引入 `riverpod_test`：Riverpod 2.x 推荐 `ProviderContainer + override`。

## 10. 测试目录结构

```text
test/
├─ flutter_test_config.dart                          # alchemist 全局配置
├─ support/{db_helper,fake_clock,provider_test_helpers,test_preset}.dart
├─ fixtures/
│  ├─ price_sources/{yahoo,binance,eastmoney}/...
│  └─ backup/{valid_v1,tampered_v1}_2026-04-23.beeassets.json
├─ unit/
│  ├─ core/{decimal_and_format,crypto_util,datetime_ext}_test.dart
│  ├─ data/repositories/{asset,transaction,price_cache,settings}_repository_test.dart
│  ├─ services/
│  │  ├─ price/price_service_failure_test.dart
│  │  ├─ price/contract/{yahoo,binance,eastmoney}_contract_test.dart
│  │  └─ {subscription,backup,auth}/*_service_test.dart
│  └─ features/{holdings,add_asset,paywall}/*_test.dart
├─ widget/features/
│  ├─ dashboard/{total_asset_card,trend_chart,allocation_donut}_golden_test.dart
│  ├─ paywall/paywall_page_golden_test.dart
│  └─ shared/{bee_button,bee_empty_state}_golden_test.dart
└─ goldens/ci/                                       # alchemist 产物进 git

integration_test/{a_onboarding_first_asset,b_free_limit_paywall,
  c_app_lock_biometric,d_backup_export_import,e_subscription_sandbox}_test.dart
scripts/refresh_fixtures.dart · tool/check_coverage_delta.sh
.github/workflows/{pr.yml,price-smoke.yml} · .claude/agents/price-fixture-refresher.md
```

## 附录 · 一眼索引 & 不做

**关键最小集**：Drift in-memory + 5 持仓上限 + PriceService 12 失败分支 + 每源 1 success + 3 错误 fixture + Linux CI goldens + 沙盒订阅 patrol + analyze hard fail + coverage -5pp 阻断 + Crash-free ≥ 99.5% + 7 漏斗事件。

**不做**（避免测试债膨胀）：Isar→Drift 迁移测试；Apple/Google Pay UI 测试（信任 RevenueCat）；i18n 文案回归；Figma 像素对比；E2E 超长 patrol（已拆 5 条）。
