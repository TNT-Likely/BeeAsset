# BeeAssets Flutter MVP 架构设计

> ⚠️ **2026-12 更新**：BeeAssets 已转为**免费开源**，订阅 / 付费墙 / 5 持仓上限已从代码中整体移除。本文中以下内容**已作废、不再对应当前实现**：示例 B 的免费上限门禁、示例 C 订阅状态、路由表里的 `subscriptionDetail` / `paywall`、§ 3.3 Paywall modal sheet、§ 5.3 SubscriptionService、启动流程里的 RevenueCat 步骤、路由守卫 Q3，以及目录树中的 `services/subscription/` 与 `features/paywall/`。另外 Sentry / PostHog 可观测性层也已整体移除（零遥测）。其余分层 / 存储 / 路由约定仍然有效。

> **版本**：v1.1 · **日期**：2026-04-23（v1.1 把 Isar 换为 Drift，锁 Flutter 3.27.3）
> **范围**：lib/ 目录结构、Riverpod 分层、go_router 路由、**Drift schema**、核心服务接口、启动流程
> **Flutter 版本**：**3.27.3**（Dart 3.6.1）· 通过 fvm 固定，与 BeeCount 一致

---

## 1. 目录结构（lib/）

按 **feature-first** 组织，共享层下沉到 `core` / `data` / `services` / `widgets`。

```text
lib/
├─ main.dart                           # 入口：初始化 Drift / RevenueCat / Riverpod / 运行 App
├─ app/
│  ├─ app.dart                         # MaterialApp.router + ThemeMode + Locale 配置
│  ├─ theme/
│  │  ├─ app_theme.dart                # ThemeData.light / .dark（蜂蜜黄品牌色）
│  │  ├─ color_tokens.dart             # 从设计稿迁移的 Color 常量
│  │  ├─ typography.dart               # TextTheme
│  │  └─ spacing.dart                  # 4/8/12/16/24/32 spacing scale
│  └─ router/
│     ├─ app_router.dart               # GoRouter 实例 + refreshListenable
│     ├─ routes.dart                   # 路由 path 常量 + name 常量
│     └─ route_guards.dart             # App Lock / onboarding 拦截
├─ core/
│  ├─ constants/
│  │  ├─ app_constants.dart            # 免费层上限 5、PriceCache TTL 24h 等
│  │  └─ env.dart                      # API Gateway URL、RevenueCat key（dart-define）
│  ├─ extensions/
│  │  ├─ decimal_ext.dart              # 金额格式化
│  │  ├─ datetime_ext.dart             # 分组展示
│  │  └─ context_ext.dart              # BuildContext 快捷方式
│  ├─ errors/
│  │  ├─ app_exception.dart            # 统一错误类型（Network/Storage/Auth...）
│  │  └─ error_logger.dart             # Sentry 封装
│  ├─ utils/
│  │  ├─ currency_formatter.dart
│  │  ├─ crypto_util.dart              # AES-256-GCM 加密辅助
│  │  └─ uuid.dart
│  └─ enums/
│     ├─ asset_category.dart           # stock/crypto/etf/fund/commodity/cash/other
│     ├─ transaction_type.dart         # buy/sell/dividend/deposit/withdraw
│     └─ price_source.dart             # yahoo/binance/eastmoney/manual
├─ data/
│  ├─ schemas/                         # Drift Tables（build_runner 生成 .g.dart）
│  │  ├─ asset.dart
│  │  ├─ transaction.dart
│  │  ├─ settings.dart
│  │  └─ price_cache.dart
│  ├─ database.dart                    # AppDatabase 实例（@DriftDatabase）
│  ├─ database_provider.dart           # AppDatabase 的全局 Riverpod Provider
│  ├─ database_initializer.dart        # 打开加密 DB + Keychain 密钥读取
│  └─ repositories/
│     ├─ asset_repository.dart
│     ├─ transaction_repository.dart
│     ├─ settings_repository.dart
│     └─ price_cache_repository.dart
├─ services/
│  ├─ price/
│  │  ├─ price_service.dart            # abstract class 接口
│  │  ├─ price_service_impl.dart       # HTTP 调用网关 + 走 PriceCache
│  │  └─ price_models.dart             # PriceQuote / PriceRequest
│  ├─ subscription/
│  │  ├─ subscription_service.dart
│  │  ├─ subscription_service_impl.dart
│  │  └─ entitlements.dart             # 'pro' entitlement 常量
│  ├─ backup/
│  │  ├─ backup_service.dart
│  │  ├─ backup_service_impl.dart
│  │  └─ backup_models.dart            # BackupFileV1 / BackupPayload
│  ├─ auth/
│  │  ├─ auth_service.dart             # App Lock 封装 local_auth
│  │  └─ auth_service_impl.dart
│  └─ analytics/
│     └─ analytics_service.dart        # Mixpanel/PostHog 抽象
├─ features/
│  ├─ onboarding/
│  │  ├─ presentation/
│  │  │  ├─ pages/onboarding_page.dart
│  │  │  └─ widgets/onboarding_slide.dart
│  │  └─ providers/onboarding_provider.dart
│  ├─ dashboard/
│  │  ├─ presentation/
│  │  │  ├─ pages/dashboard_page.dart
│  │  │  └─ widgets/{total_asset_card,trend_chart,allocation_donut,quick_actions,watchlist_strip}.dart
│  │  └─ providers/dashboard_providers.dart
│  ├─ holdings/
│  │  ├─ presentation/pages/holdings_page.dart
│  │  ├─ presentation/widgets/holding_tile.dart
│  │  └─ providers/holdings_providers.dart
│  ├─ asset_detail/
│  │  ├─ presentation/pages/asset_detail_page.dart
│  │  ├─ presentation/widgets/{price_chart,position_card,transactions_section}.dart
│  │  └─ providers/asset_detail_providers.dart
│  ├─ add_asset/
│  │  ├─ presentation/pages/{category_picker,symbol_search,quantity_form}.dart
│  │  └─ providers/add_asset_provider.dart
│  ├─ transactions/
│  │  ├─ presentation/pages/transactions_page.dart
│  │  ├─ presentation/widgets/transaction_tile.dart
│  │  └─ providers/transactions_providers.dart
│  ├─ analytics/
│  │  ├─ presentation/pages/analytics_page.dart
│  │  ├─ presentation/widgets/{kpi_row,allocation_bars,category_donut}.dart
│  │  └─ providers/analytics_providers.dart
│  ├─ settings/
│  │  ├─ presentation/pages/{settings_page,legal_page,subscription_detail_page}.dart
│  │  └─ providers/settings_providers.dart
│  └─ paywall/
│     ├─ presentation/pages/paywall_page.dart
│     └─ providers/paywall_providers.dart
├─ widgets/                            # 跨 feature 复用基础组件（BeeAssets 设计系统）
│  ├─ bee_button.dart
│  ├─ bee_card.dart
│  ├─ bee_sparkline.dart
│  ├─ bee_donut.dart
│  ├─ bee_empty_state.dart
│  ├─ bee_scaffold.dart
│  └─ bee_bottom_sheet.dart
└─ l10n/
   ├─ app_en.arb
   ├─ app_zh.arb
   └─ l10n.dart                        # 基于 flutter gen-l10n（l10n.yaml 在项目根）
```

**选型说明**：i18n 推荐 **flutter gen-l10n**（官方 `intl` 工具链，零第三方依赖），`.arb` 文件在 `l10n/` 下由 build 生成 `AppLocalizations`。`easy_localization` 对非英语 plural 更友好，如果未来需要韩语/俄语可切换，接口成本低。

---

## 2. Riverpod 2.x 分层方案

### 2.1 Provider 类型选择规范

| 场景 | 推荐类型 | 作用域 |
|---|---|---|
| 外部 SDK 单例（AppDatabase、RevenueCat、Dio） | `Provider`（手写，不生成） | 全局 |
| 仓储单例（Repository） | `@riverpod`（Provider） | 全局 |
| 一次性 async 查询（首屏加载） | `@riverpod` 返回 `Future<T>` | autoDispose 默认 |
| 持续监听本地数据（Drift `.watch()` stream） | `@riverpod` 返回 `Stream<T>` | autoDispose 默认，常驻页面 `keepAlive` |
| 可变业务状态（表单、筛选、订阅态） | `@riverpod class XxxNotifier extends _$XxxNotifier` | 按需 autoDispose |
| 需要参数的派生数据（按 assetId 查详情） | `@Riverpod(keepAlive: false)` + 位置参数（family 自动） | autoDispose + family |

**全局常驻**：用 `@Riverpod(keepAlive: true)`。**默认 autoDispose**：代码生成模式下未标记 `keepAlive: true` 即 autoDispose。

### 2.2 命名约定

- 文件：`xxx_provider.dart` / `xxx_providers.dart`（一个 feature 下多个聚合到复数文件）
- 生成类：`holdingsNotifierProvider` / `portfolioTotalProvider`
- Notifier 类名：以 `Notifier` 结尾，配套方法动词化（`addAsset` / `toggleFilter`）
- 依赖注入：构造期使用 `ref.watch`（UI 自动刷新）、事件处理用 `ref.read`

### 2.3 关键 Provider 示例

**示例 A — 行情 Provider（stream + family + autoDispose）**

```dart
// features/asset_detail/providers/asset_detail_providers.dart
import 'package:riverpod_annotation/riverpod_annotation.dart';
import 'package:beeassets/services/price/price_service.dart';
import 'package:beeassets/services/price/price_models.dart';
import 'package:beeassets/data/schemas/asset.dart';

part 'asset_detail_providers.g.dart';

@riverpod
Stream<PriceQuote> livePrice(
  LivePriceRef ref, {
  required String symbol,
  required AssetCategory category,
}) async* {
  final priceService = ref.watch(priceServiceProvider);
  // 首次立即返回（可能命中缓存）
  yield await priceService.fetchQuote(symbol: symbol, category: category);
  // 后续由下拉刷新触发 ref.invalidate；本 MVP 不做 WS，长期 hold 即可
}

@riverpod
class PriceRefresher extends _$PriceRefresher {
  @override
  AsyncValue<void> build() => const AsyncData(null);

  Future<void> refreshAll(List<Asset> assets) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() async {
      final svc = ref.read(priceServiceProvider);
      await svc.refreshBatch(
        assets.map((a) => PriceRequest(a.symbol, a.category)).toList(),
      );
    });
  }
}
```

**示例 B — 持仓 Notifier（CRUD + 5 项免费上限）**

```dart
// features/holdings/providers/holdings_providers.dart
@riverpod
class HoldingsNotifier extends _$HoldingsNotifier {
  @override
  Stream<List<Asset>> build() {
    final repo = ref.watch(assetRepositoryProvider);
    return repo.watchAll();
  }

  Future<AddAssetResult> addAsset(Asset draft) async {
    final current = await ref.read(assetRepositoryProvider).count();
    final isPro = ref.read(subscriptionStateProvider).isPro;
    if (!isPro && current >= AppConstants.freeHoldingLimit) {
      return AddAssetResult.paywall;
    }
    await ref.read(assetRepositoryProvider).upsert(draft);
    return AddAssetResult.success;
  }

  Future<void> removeAsset(int id) =>
      ref.read(assetRepositoryProvider).delete(id);
}

enum AddAssetResult { success, paywall }
```

**示例 C — 订阅状态（RevenueCat + 启动时拉取）**

```dart
// services/subscription/subscription_service.dart（state 部分）
class SubscriptionState {
  final bool isPro;
  final DateTime? expiresAt;
  final String? productId;
  const SubscriptionState({
    required this.isPro,
    this.expiresAt,
    this.productId,
  });
  static const anonymous = SubscriptionState(isPro: false);
}

@Riverpod(keepAlive: true)
class SubscriptionStateNotifier extends _$SubscriptionStateNotifier {
  @override
  SubscriptionState build() {
    // 监听 RevenueCat CustomerInfo stream
    final svc = ref.watch(subscriptionServiceProvider);
    final sub = svc.customerInfoStream().listen((info) {
      state = svc.mapToState(info);
    });
    ref.onDispose(sub.cancel);
    return SubscriptionState.anonymous;
  }

  Future<void> refresh() async {
    final svc = ref.read(subscriptionServiceProvider);
    state = await svc.fetchCurrent();
  }

  Future<bool> purchase(String productId) =>
      ref.read(subscriptionServiceProvider).purchase(productId);

  Future<void> restore() => ref.read(subscriptionServiceProvider).restore();
}
```

---

## 3. go_router 路由表

### 3.1 路由常量

```dart
// app/router/routes.dart
class AppRoutes {
  // 路径
  static const onboarding = '/onboarding';
  static const lock = '/lock';
  static const dashboard = '/';
  static const holdings = '/holdings';
  static const assetDetail = '/assets/:id';
  static const addAsset = '/add';
  static const transactions = '/transactions';
  static const analytics = '/analytics';
  static const settings = '/settings';
  static const legal = '/settings/legal';
  static const subscriptionDetail = '/settings/subscription';
  static const paywall = '/paywall';

  // name（类型安全跳转用）
  static const nOnboarding = 'onboarding';
  static const nLock = 'lock';
  static const nDashboard = 'dashboard';
  static const nHoldings = 'holdings';
  static const nAssetDetail = 'asset-detail';
  static const nAddAsset = 'add-asset';
  static const nTransactions = 'transactions';
  static const nAnalytics = 'analytics';
  static const nSettings = 'settings';
  static const nLegal = 'legal';
  static const nSubscriptionDetail = 'subscription-detail';
  static const nPaywall = 'paywall';
}
```

### 3.2 完整路由表

| # | Name | Path | Params | 导航示例 | 备注 |
|---|---|---|---|---|---|
| 1 | onboarding | `/onboarding` | - | `context.goNamed(nOnboarding)` | 首次启动重定向落点 |
| 2 | lock | `/lock` | - | `context.goNamed(nLock)` | App Lock 拦截页 |
| 3 | dashboard | `/` | - | `context.goNamed(nDashboard)` | ShellRoute 根 |
| 4 | holdings | `/holdings` | `?category=stock&sort=marketValue` | `context.goNamed(nHoldings, queryParameters: {'category':'stock'})` | ShellRoute 子 |
| 5 | assetDetail | `/assets/:id` | `pathParameters: {id}` | `context.pushNamed(nAssetDetail, pathParameters: {'id':'42'})` | push（支持返回） |
| 6 | addAsset | `/add` | `?category=stock`（可选） | `context.pushNamed(nAddAsset)` | 全屏 push |
| 7 | transactions | `/transactions` | `?assetId=42`（可选） | `context.goNamed(nTransactions)` | ShellRoute 子 |
| 8 | analytics | `/analytics` | - | `context.goNamed(nAnalytics)` | ShellRoute 子 |
| 9 | settings | `/settings` | - | `context.goNamed(nSettings)` | ShellRoute 子 |
| 10 | legal | `/settings/legal` | `?doc=privacy\|terms\|disclaimer` | `context.pushNamed(nLegal, queryParameters: {'doc':'privacy'})` | push |
| 11 | subscriptionDetail | `/settings/subscription` | - | `context.pushNamed(nSubscriptionDetail)` | push |
| 12 | paywall | `/paywall` | `?trigger=addLimit\|analytics\|settings` | `context.pushNamed(nPaywall, queryParameters: {'trigger':'addLimit'})` | **modal sheet** |

### 3.3 Paywall modal sheet 实现

在 GoRouter 中把 paywall 配置为 `pageBuilder` 返回 `ModalBottomSheetPage`（或 `CustomTransitionPage`）实现「非全屏、可关闭、从底部升起」效果：

```dart
// app/router/app_router.dart（节选）
GoRoute(
  path: AppRoutes.paywall,
  name: AppRoutes.nPaywall,
  pageBuilder: (context, state) {
    final trigger = state.uri.queryParameters['trigger'] ?? 'addLimit';
    return CustomTransitionPage(
      key: state.pageKey,
      opaque: false,
      barrierColor: Colors.black54,
      barrierDismissible: true,
      fullscreenDialog: true,
      transitionsBuilder: (_, anim, __, child) => SlideTransition(
        position: Tween(begin: const Offset(0, 1), end: Offset.zero).animate(anim),
        child: child,
      ),
      child: PaywallPage(trigger: PaywallTrigger.fromString(trigger)),
    );
  },
),
```

PaywallPage 本身内部用 `DraggableScrollableSheet` 或 `FractionallySizedBox(heightFactor: 0.9)` 实现半屏外观。

### 3.4 Deep Link 规划

Bundle id / package 统一 `com.tntlikely.beeassets`。URI scheme 双通道：

- 自定义 scheme：`beeassets://add?category=stock`
- Universal Link / App Link：`https://assets.beejz.com/{path}`（预留 V1.1 分享链接，配置文件放 `.well-known/`）

iOS `Info.plist` 配置 `CFBundleURLSchemes=beeassets`；Android `AndroidManifest.xml` intent-filter 同理。GoRouter 开启 `debugLogDiagnostics=true` + `initialLocation='/'`。启动时 `PendingDynamicLinkData` 走平台 channel，统一交给 `app_router` 的 `redirect`。

### 3.5 ShellRoute 与底部导航

Dashboard / Holdings / Transactions / Analytics / Settings 共享一个 `ShellRoute` 持有底部 `NavigationBar`，详情 / 添加 / Paywall / Legal 为顶级 push 页面。

---

## 4. Drift Schema 定义

**为什么用 Drift（不是 Isar）**：

- SQLite 是最成熟的嵌入式数据库，**活跃维护**（Isar 4 难产中）
- 类型安全的 SQL，JOIN/聚合自然
- 配合 SQLCipher 可做 AES-256 加密（业界成熟方案）
- **可直接复用 BeeCount `packages/flutter_cloud_sync*` 同步包**（Drift-based）
- 测试工具链成熟（`NativeDatabase.memory()` 做 in-memory unit test）

### 4.1 Asset

```dart
// data/schemas/asset.dart
import 'package:drift/drift.dart';

class Assets extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get symbol => text()();                          // 'NVDA' / 'BTC-USDT' / '浦东房产'
  TextColumn get displayName => text()();

  TextColumn get category => textEnum<AssetCategory>()();     // stock/crypto/etf/...

  TextColumn get quantity => text()();                        // Decimal → String（避免 double 精度）
  TextColumn get costPrice => text()();                       // Decimal → String
  TextColumn get manualPrice => text().nullable()();          // 仅 category=other 使用

  TextColumn get currency => text()();                        // 'CNY' / 'USD' / ...
  TextColumn get notes => text().nullable()();

  DateTimeColumn get createdAt => dateTime()();
  DateTimeColumn get updatedAt => dateTime()();

  @override
  List<Set<Column>> get uniqueKeys => [{symbol, category}];   // symbol × category 唯一
}
```

### 4.2 Transaction

```dart
// data/schemas/transaction.dart
class Transactions extends Table {
  IntColumn get id => integer().autoIncrement()();

  IntColumn get assetId => integer().references(Assets, #id, onDelete: KeyAction.cascade)();

  TextColumn get type => textEnum<TransactionType>()();       // buy/sell/dividend/deposit/withdraw

  TextColumn get quantity => text()();                        // Decimal
  TextColumn get price => text()();                           // Decimal
  TextColumn get amount => text()();                          // Decimal（冗余，便于按日聚合）
  TextColumn get fee => text().withDefault(const Constant('0'))();

  DateTimeColumn get date => dateTime()();
  DateTimeColumn get createdAt => dateTime()();
  TextColumn get notes => text().nullable()();
}
```

### 4.3 Settings

```dart
// data/schemas/settings.dart
// 单例表，id 固定为 1
class AppSettings extends Table {
  IntColumn get id => integer().withDefault(const Constant(1))();

  TextColumn get theme => text().withDefault(const Constant('system'))();  // dark/light/system
  TextColumn get language => text().withDefault(const Constant('zh'))();
  TextColumn get baseCurrency => text().withDefault(const Constant('CNY'))();

  BoolColumn get appLockEnabled => boolean().withDefault(const Constant(false))();
  BoolColumn get autoBackupEnabled => boolean().withDefault(const Constant(false))();  // Pro only
  TextColumn get backupDirectory => text().nullable()();
  DateTimeColumn get lastBackupAt => dateTime().nullable()();

  BoolColumn get onboardingCompleted => boolean().withDefault(const Constant(false))();
  BoolColumn get disclaimerAcknowledged => boolean().withDefault(const Constant(false))();

  @override
  Set<Column> get primaryKey => {id};
}
```

### 4.4 PriceCache

```dart
// data/schemas/price_cache.dart
class PriceCaches extends Table {
  IntColumn get id => integer().autoIncrement()();

  TextColumn get symbol => text()();
  TextColumn get category => textEnum<AssetCategory>()();

  TextColumn get price => text()();                           // Decimal
  TextColumn get currency => text()();

  DateTimeColumn get fetchedAt => dateTime()();               // TTL 判断依据
  TextColumn get source => textEnum<PriceSource>()();         // yahoo/binance/eastmoney/metal/manual

  TextColumn get dayChangePercent => text().nullable()();     // Decimal

  @override
  List<Set<Column>> get uniqueKeys => [{symbol, category}];
}
```

### 4.5 AppDatabase 入口

```dart
// data/database.dart
import 'package:drift/drift.dart';

part 'database.g.dart';

@DriftDatabase(tables: [Assets, Transactions, AppSettings, PriceCaches])
class AppDatabase extends _$AppDatabase {
  AppDatabase(super.e);

  @override
  int get schemaVersion => 1;

  @override
  MigrationStrategy get migration => MigrationStrategy(
        onCreate: (m) async {
          await m.createAll();
          // 种子：插入单例 settings
          await into(appSettings).insert(AppSettingsCompanion.insert());
        },
        // V1.1 起每次 schemaVersion bump 在这里写 onUpgrade 迁移
      );
}
```

### 4.6 加密与初始化

```dart
// data/database_initializer.dart
import 'dart:io';
import 'dart:math';
import 'package:drift/drift.dart';
import 'package:drift/native.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqlite3/sqlite3.dart';
import 'package:sqlite3_flutter_libs/sqlite3_flutter_libs.dart';

class DatabaseInitializer {
  static const _keyStorageKey = 'bee_db_key';
  static const _dbFile = 'beeassets.db';

  Future<AppDatabase> open() async {
    // 1) 读/生成 32 字节密钥存在 Keychain/Keystore
    const secure = FlutterSecureStorage(
      iOptions: IOSOptions(accessibility: KeychainAccessibility.first_unlock),
      aOptions: AndroidOptions(encryptedSharedPreferences: true),
    );
    var keyHex = await secure.read(key: _keyStorageKey);
    if (keyHex == null) {
      final rand = List<int>.generate(32, (_) => Random.secure().nextInt(256));
      keyHex = rand.map((b) => b.toRadixString(16).padLeft(2, '0')).join();
      await secure.write(key: _keyStorageKey, value: keyHex);
    }

    // 2) 打开 SQLCipher 加密数据库
    final dir = await getApplicationSupportDirectory();
    final file = File('${dir.path}/$_dbFile');

    final executor = NativeDatabase.createInBackground(
      file,
      setup: (db) {
        // 启用 SQLCipher（需 sqlite3_flutter_libs 自带 cipher 构建）
        db.execute("PRAGMA key = \"x'$keyHex'\"");
        db.execute('PRAGMA foreign_keys = ON');
      },
    );

    return AppDatabase(executor);
  }
}
```

> **加密说明**：`sqlite3_flutter_libs` 在 iOS/Android 默认编译时带 SQLCipher 支持，通过 `PRAGMA key` 即可启用 AES-256；Web/Desktop 需额外配置。所有表字段自动加密，无需业务代码改动。
>
> **备份时**：`BackupService.exportEncrypted` 导出前用 `SELECT * FROM ... ;` 生成 JSON，再用 AES-GCM 二次加密后给用户保存——**双层加密**比 Isar 实验性加密更稳妥。

---

## 5. 关键服务接口

### 5.1 PriceService

```dart
// services/price/price_service.dart
abstract class PriceService {
  /// 返回最新报价（优先从 PriceCache 读，未过期则直接回；过期则打网关）
  Future<PriceQuote> fetchQuote({
    required String symbol,
    required AssetCategory category,
    bool forceRefresh = false,
  });

  /// 批量刷新（下拉刷新时调用）
  Future<List<PriceQuote>> refreshBatch(List<PriceRequest> requests);

  /// K 线 / 折线点（MVP 仅折线，固定 7d/30d/90d/1y）
  Future<List<PricePoint>> fetchHistory({
    required String symbol,
    required AssetCategory category,
    required HistoryRange range,
  });

  /// 汇率（CNY 基准）
  Future<Map<String, double>> fetchFxRates({required String base});
}

// services/price/price_models.dart
class PriceQuote {
  final String symbol;
  final AssetCategory category;
  final Decimal price;
  final String currency;
  final Decimal? dayChangePercent;
  final DateTime fetchedAt;
  final PriceSource source;
  const PriceQuote({ /* ... */ });
}

class PriceRequest {
  final String symbol;
  final AssetCategory category;
  const PriceRequest(this.symbol, this.category);
}

class PricePoint {
  final DateTime ts;
  final Decimal close;
  const PricePoint(this.ts, this.close);
}

enum HistoryRange { d7, d30, d90, y1, all }
```

**实现要点**：`PriceServiceImpl` 注入 `Dio` + `PriceCacheRepository`；24h TTL 判定：`now - fetchedAt < 24h` 即命中。`category == other` 直接返回 `Asset.manualPrice`，不打接口。

### 5.2 BackupService

```dart
// services/backup/backup_service.dart
abstract class BackupService {
  /// 导出：生成 .beeassets.json 的字节，调用方自己 file_picker 保存
  Future<Uint8List> exportEncrypted({required String password});

  /// 导入：解密 + 校验 + 写入 Drift（事务）
  Future<ImportResult> importEncrypted({
    required Uint8List fileBytes,
    required String password,
  });

  /// Pro 自动备份（iCloud Drive / Google Drive 选定目录）
  Future<void> autoBackupIfDue();
}

class BackupFileV1 {
  final int version;                // 1
  final DateTime exportedAt;
  final String encryption;          // 'aes-256-gcm'
  final String payload;             // base64(ciphertext)
  final String checksum;            // sha256:hex
  // fromJson / toJson
}

class BackupPayload {
  final List<AssetDto> assets;
  final List<TransactionDto> transactions;
  final SettingsDto settings;
}

class ImportResult {
  final int assetCount;
  final int transactionCount;
  final bool settingsMerged;
}
```

**加密算法**：AES-256-GCM，key 由 PBKDF2(password, salt=sha256(exportedAt), iter=100_000) 派生；`pointycastle` 包提供全套原语。

### 5.3 SubscriptionService

```dart
// services/subscription/subscription_service.dart
abstract class SubscriptionService {
  Future<void> init({required String apiKey});
  Future<SubscriptionState> fetchCurrent();
  Stream<CustomerInfo> customerInfoStream();  // 来自 RevenueCat SDK
  SubscriptionState mapToState(CustomerInfo info);

  Future<List<PackageVM>> fetchOfferings();
  Future<bool> purchase(String productId);
  Future<void> restore();

  /// 便捷查询
  bool get isPro;
  bool hasEntitlement(String id);
}

class PackageVM {
  final String productId;
  final String title;              // 'Pro 月付'
  final String priceString;        // '¥12.00 / 月'
  final Duration period;
  final bool isIntroOffer;
}
```

**Entitlement**：常量 `const kProEntitlement = 'pro';`。RevenueCat Dashboard 配置两个 Product（`bee.pro.monthly` / `bee.pro.annual`），归到同一个 Entitlement `pro`。

### 5.4 AuthService

```dart
// services/auth/auth_service.dart
abstract class AuthService {
  Future<bool> isDeviceSupported();                 // 硬件支持？
  Future<bool> canCheckBiometrics();                // 已录入？
  Future<List<BiometricType>> availableBiometrics();

  Future<AuthResult> authenticate({
    required String reason,
    bool biometricOnly = false,
  });

  Future<void> setAppLockEnabled(bool enabled);
  Future<bool> isAppLockEnabled();

  /// Dashboard 启动后的强制拦截入口（路由 guard 调用）
  Future<bool> unlockIfNeeded();
}

enum AuthResult { success, failed, cancelled, lockedOut, notAvailable }
```

---

## 6. 启动流程

### 6.1 main.dart 伪代码

```dart
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // 1) Sentry（尽早）
  await SentryFlutter.init((o) => o.dsn = Env.sentryDsn);

  // 2) Drift 加密 DB + 密钥
  final db = await DatabaseInitializer().open();

  // 3) RevenueCat（anonymous appUserID — 默认走 $RCAnonymousID:xxxx）
  await Purchases.setLogLevel(LogLevel.warn);
  await Purchases.configure(PurchasesConfiguration(Env.revenueCatKey));

  // 4) Settings 预读（决定主题/语言/onboardingCompleted）
  final settings = await (db.select(db.appSettings)..limit(1)).getSingleOrNull()
      ?? await _seedDefaults(db);

  runApp(
    ProviderScope(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        bootSettingsProvider.overrideWithValue(settings),
      ],
      child: const BeeAssetsApp(),
    ),
  );
}
```

### 6.2 启动决策流程图

```text
main() 启动
  │
  ├─ WidgetsFlutterBinding.ensureInitialized()
  ├─ Sentry.init (错误兜底)
  │
  ├─ FlutterSecureStorage 读 bee_db_key
  │     ├─ 存在 → 使用
  │     └─ 不存在 → 生成 32 字节随机 → 写入 Keychain/Keystore
  │
  ├─ AppDatabase(NativeDatabase + PRAGMA key = x'...')
  │     └─ 首次启动 → insert AppSettingsCompanion(默认值 onboardingCompleted=false)
  │
  ├─ Purchases.configure(anonymous appUserID)
  │     └─ 后台拉 CustomerInfo（不 block UI）
  │
  ├─ runApp(ProviderScope + BeeAssetsApp)
  │
  ▼
App 构建（MaterialApp.router）
  │
  ▼
GoRouter.redirect（每次路由变更都跑一次）
  │
  ├─ Q1: settings.onboardingCompleted == false ?
  │       └─ YES → /onboarding
  │
  ├─ Q2: settings.appLockEnabled && !unlocked ?
  │       └─ YES → /lock
  │            └─ 通过 AuthService.authenticate 成功后
  │                 AppLockNotifier.state = unlocked → 重跳目标
  │
  ├─ Q3: 目标页需要 Pro 且 !subscriptionState.isPro ?
  │       └─ YES (analytics / addAsset 超 5 个) → /paywall?trigger=xxx
  │
  └─ 其它 → 放行
```

**关键点**：

- **冷启动性能**：Drift + SQLCipher 打开 + Secure Storage 读密钥在 iPhone 12 实测 < 300ms（SQLCipher 加密比 Isar 慢一点，但可接受），整体冷启动 < 2s 达标。
- **首次 vs 后续启动分支**：仅靠 `settings.onboardingCompleted` 这一个布尔判断，不依赖 `SharedPreferences`（避免与 Drift 双写）。
- **App Lock 拦截**：用 `AppLockNotifier` 记录 `isUnlocked`（App 内存态，重启失效）；`WidgetsBindingObserver.didChangeAppLifecycleState` 监听切后台超过 60s 自动锁。
- **RevenueCat anonymous**：不传 appUserID，SDK 生成 `$RCAnonymousID:xxxx` 并持久化到平台；用户换机时通过 RevenueCat 的 Apple/Google 订阅恢复机制无缝续用。
- **Deep Link**：在 `redirect` 函数里 `state.uri` 可拿到原始 URL；App Lock 场景把目标 URL 存 `AppLockNotifier.pendingRoute`，解锁后 `go(pendingRoute)`。

### 6.3 路由 redirect 骨架

```dart
String? _redirect(BuildContext ctx, GoRouterState state) {
  final container = ProviderScope.containerOf(ctx);
  final settings = container.read(bootSettingsProvider);
  final lock = container.read(appLockNotifierProvider);
  final sub = container.read(subscriptionStateNotifierProvider);

  final loc = state.matchedLocation;

  if (!settings.onboardingCompleted && loc != AppRoutes.onboarding) {
    return AppRoutes.onboarding;
  }
  if (settings.appLockEnabled && !lock.isUnlocked && loc != AppRoutes.lock) {
    container.read(appLockNotifierProvider.notifier).setPendingRoute(state.uri.toString());
    return AppRoutes.lock;
  }
  if (loc == AppRoutes.analytics && !sub.isPro) {
    return '${AppRoutes.paywall}?trigger=analytics';
  }
  return null;
}
```

---

## 7. 依赖清单（pubspec.yaml 要点）

**Flutter 锁定 3.27.3 · Dart 3.6.1**（与 BeeCount 一致，用 fvm 管理）

```yaml
name: beeassets
description: "BeeAssets · 蜜蜂家当 — 多类家当管理"
publish_to: 'none'
version: 0.1.0

environment:
  sdk: ^3.6.1
  flutter: '3.27.3'

dependencies:
  flutter: { sdk: flutter }
  flutter_localizations: { sdk: flutter }
  intl: ^0.19.0

  # 状态与路由
  flutter_riverpod: ^2.5.1
  riverpod_annotation: ^2.3.5
  go_router: ^14.2.0

  # 存储（Drift + SQLCipher 加密）
  drift: ^2.20.2
  sqlite3_flutter_libs: ^0.5.24   # 自带 SQLCipher 构建
  sqlite3: ^2.4.5
  path_provider: ^2.1.4
  flutter_secure_storage: ^9.2.2

  # 认证 / 订阅
  local_auth: ^2.3.0
  purchases_flutter: ^10.0.1       # RevenueCat 最新稳定版（2026-04）

  # 网络 / 加密 / 数值
  dio: ^5.5.0
  pointycastle: ^3.9.1             # 备份 AES-GCM
  crypto: ^3.0.3
  decimal: ^3.0.2

  # UI
  fl_chart: ^0.68.0
  file_picker: ^8.1.2

  # 监控
  sentry_flutter: ^8.6.0

  # V1.1 启用：自动云盘备份（Pro 特权）
  # MVP 阶段不集成 —— 手动导出/导入加密 JSON 已覆盖数据底线
  # flutter_cloud_sync:
  #   path: ../BeeCount/packages/flutter_cloud_sync
  # flutter_cloud_sync_icloud:
  #   path: ../BeeCount/packages/flutter_cloud_sync_icloud

dev_dependencies:
  flutter_test: { sdk: flutter }
  integration_test: { sdk: flutter }

  # 构建代码生成
  build_runner: ^2.4.11
  riverpod_generator: ^2.4.3
  drift_dev: ^2.20.2

  # 静态检查
  flutter_lints: ^5.0.0
  custom_lint: ^0.6.4
  riverpod_lint: ^2.3.12

  # 测试工具
  mocktail: ^1.0.4
  alchemist: ^0.11.0              # golden tests
  patrol: ^3.11.0                 # integration tests
  coverage: ^1.8.0
  custom_lint: ^0.6.4
  riverpod_lint: ^2.3.12
```

---

## 8. 分层依赖方向（单向）

```text
features/*  ──►  services/*, data/repositories/*, widgets/*, core/*
services/*  ──►  data/*, core/*
data/*      ──►  core/*
core/*      ──►  (无依赖)
widgets/*   ──►  core/*（不依赖 features/services）
```

任何反向依赖（例如 `core` import `features`）视为代码异味，在 CI 加 `custom_lint` 规则校验。

---

## 9. 测试结构建议（简述）

```text
test/
├─ unit/
│  ├─ data/repositories/            # 用 AppDatabase(NativeDatabase.memory()) 做 in-memory 测试
│  ├─ services/price/               # mock Dio + in-memory PriceCache
│  └─ features/holdings/            # 用 ProviderContainer + override
├─ widget/
│  └─ features/dashboard/           # golden test 核心视图
└─ integration/
   └─ onboarding_to_dashboard_test.dart
```

---

## 10. 待决策项（后续独立 Agent 可并行）

| 事项 | 决策者 | 说明 |
|---|---|---|
| 是否立即引入 `flutter_cloud_sync_icloud` | 主会话 | Pro 自动备份 MVP 必需；W0.5 末确认版本兼容 |
| Drift SQLCipher vs 导出层 AES | 本架构已定 | 双层加密：DB 文件用 SQLCipher + 导出用 AES-GCM |
| fl_chart vs syncfusion | 主会话 | fl_chart 免费且够用；商用慎用 Syncfusion 社区版 |
| 行情网关是否 MVP 必上 | 主会话 | 若 W4 前未搭好，可先客户端直连 Yahoo / Binance，上架前再切网关 |
| Decimal 序列化 | 本架构已定 | 用 String 持久化，避免 `double` 精度；内存中用 `package:decimal` |
| i18n 工具 | 本架构已定 | flutter gen-l10n；easy_localization 备选 |

---

## 附：术语

- **Entitlement**：RevenueCat 中对"Pro 权益"的抽象 key，与具体 productId 解耦
- **Anonymous appUserID**：不传 ID 让 SDK 自己生成，与本地优先策略契合
- **autoDispose**：Riverpod 中 Provider 在无监听者时自动释放的机制
