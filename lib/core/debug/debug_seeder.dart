// 调试用：给空库塞一组示例数据，便于在模拟器 / debug build 里快速体验 UI。
// 仅在 `kDebugMode` 下调用（Release build 里不会被触发）。
//
// 行情一律走 PriceService（Worker 网关）。网络不可达时 UI 自然 fallback 到
// 成本视图，符合"行情缺失"场景，不塞假数据避免混淆真假。

import 'package:flutter/foundation.dart';

import '../../data/database.dart';
import '../../data/repositories/asset_repository.dart';
import '../../data/repositories/price_cache_repository.dart';
import '../../data/repositories/transaction_repository.dart';
import '../enums/asset_category.dart';
import '../enums/transaction_type.dart';

class DebugSeeder {
  DebugSeeder({
    required AppDatabase db,
    required AssetRepository assetRepo,
    required TransactionRepository txRepo,
    required PriceCacheRepository cacheRepo,
  })  : _db = db,
        _assets = assetRepo,
        _txs = txRepo,
        _cache = cacheRepo;

  final AppDatabase _db;
  final AssetRepository _assets;
  final TransactionRepository _txs;
  final PriceCacheRepository _cache;

  /// 生成 11 条资产覆盖全部 7 类 + 3 种货币（USD / HKD / CNY），每条 1-2 笔交易。
  /// 比例做过手调：每个 category 占组合 8-22%，避免某一类（如房产）压所有饼图。
  /// 已存在相同 (symbol, category) 时插入会抛错 —— 先调 [clearAll] 再调这个。
  ///
  /// 全量塞在一个 transaction 里，避免 Drift 每插一条就触发一次 watchAll 流 ——
  /// 上游 `portfolioHoldingsProvider` 会对每次 emit 做 Stage 2 行情刷新，11
  /// 条分开 emit 会把网络请求放大到 3-5 分钟。
  Future<void> seed() async {
    assert(kDebugMode, 'DebugSeeder only runs in debug builds');

    final now = DateTime.now();
    return _db.transaction(() => _seedInternal(now));
  }

  Future<void> _seedInternal(DateTime now) async {
    Future<int> addAsset({
      required String symbol,
      required String name,
      required AssetCategory category,
      required String qty,
      required String cost,
      String currency = 'CNY',
      String? manualPrice,
    }) {
      return _assets.insert(
        symbol: symbol,
        displayName: name,
        category: category,
        quantity: qty,
        costPrice: cost,
        currency: currency,
        manualPrice: manualPrice,
      );
    }

    // 价格基准：2026 年 4 月（NVDA 已 10:1 split 后；BTC 9 万 / 茅台 1996 二级
    // 市场约 5-6 万一瓶 / GC=F 黄金现货 ~$2450/oz）。
    // 全部资产都设小幅浮盈或浮亏，避免清一色绿色不真实。

    // ── 股票 stock × 2（USD 美股 + HKD 港股）─────────────────────────
    final nvda = await addAsset(
      symbol: 'NVDA',
      name: 'NVIDIA',
      category: AssetCategory.stock,
      qty: '80',
      cost: '115', // post-split 入手；现价 ~$135
      currency: 'USD',
    );
    final tencent = await addAsset(
      symbol: '0700.HK',
      name: '腾讯控股',
      category: AssetCategory.stock,
      qty: '200',
      cost: '340', // 港股长持；现价 ~HK$390
      currency: 'HKD',
    );

    // ── ETF × 2（USD 纳指 + CNY 沪深 300）────────────────────────────
    final qqq = await addAsset(
      symbol: 'QQQ',
      name: 'Invesco QQQ Trust',
      category: AssetCategory.etf,
      qty: '15',
      cost: '530', // 高位入手；现价 ~$510，小幅浮亏
      currency: 'USD',
    );
    final etf300 = await addAsset(
      symbol: '510300.SS',
      name: '沪深 300 ETF',
      category: AssetCategory.etf,
      qty: '30000',
      cost: '3.85', // 现价 ~¥4.05，小幅浮盈
    );

    // ── 基金 fund × 1（CNY）─────────────────────────────────────────
    // 217005 是真实在售的招商先锋混合 A，eastmoney fundgz 能拿到净值。
    // 之前用中文名 "招商先锋" 当 symbol，quote 路永远失败 —— 基金必须 6 位码。
    final fund = await addAsset(
      symbol: '217005',
      name: '招商先锋混合 A',
      category: AssetCategory.fund,
      qty: '80000',
      cost: '1.55', // 现净值 ~¥1.50，略浮亏
    );

    // ── 加密 crypto × 2（USD）───────────────────────────────────────
    // Binance adapter 会把 'BTC' 自动拼成 'BTCUSDT' 查询 —— 不要传 'BTC-USDT'。
    final btc = await addAsset(
      symbol: 'BTC',
      name: 'Bitcoin',
      category: AssetCategory.crypto,
      qty: '0.15',
      cost: '65000', // 现价 ~$92000
      currency: 'USD',
    );
    final eth = await addAsset(
      symbol: 'ETH',
      name: 'Ethereum',
      category: AssetCategory.crypto,
      qty: '4',
      cost: '2500', // 现价 ~$3800
      currency: 'USD',
    );

    // ── 大宗 commodity × 1（USD 黄金期货）────────────────────────────
    final gold = await addAsset(
      symbol: 'GC=F',
      name: '黄金期货',
      category: AssetCategory.commodity,
      qty: '5',
      cost: '2000', // 现价 ~$2450/oz
      currency: 'USD',
    );

    // ── 现金 cash × 2（USD + HKD；cost = 该币对 base 的汇率）─────────
    final usdCash = await addAsset(
      symbol: 'USD',
      name: '美元现金',
      category: AssetCategory.cash,
      qty: '8000',
      cost: '7.20',
      currency: 'USD',
    );
    final hkdCash = await addAsset(
      symbol: 'HKD',
      name: '港币现金',
      category: AssetCategory.cash,
      qty: '50000',
      cost: '0.92',
      currency: 'HKD',
    );

    // ── 其他 other × 1（CNY 茅台 1996 飞天 2 瓶；二级市场 5-6 万一瓶）─
    final maotai = await addAsset(
      symbol: 'MAOTAI-1996',
      name: '茅台珍藏 1996（飞天）',
      category: AssetCategory.other,
      qty: '1', // other 单金额模型:qty 恒 1(2 瓶合并成一个估值条目)
      cost: '90000', // 总成本 = 2 瓶 × 4.5 万
      manualPrice: '110000', // 总现值 = 2 瓶 × 5.5 万
    );

    Future<void> addTx({
      required int assetId,
      required TransactionType type,
      required String qty,
      required String price,
      required String amount,
      required DateTime date,
    }) async {
      await _txs.insert(
        assetId: assetId,
        type: type,
        quantity: qty,
        price: price,
        amount: amount,
        date: date,
      );
    }

    // 交易流水：成本和数量与上面 addAsset 对齐（多笔买入合计 = 总持仓）。
    // 时间分布在 1-2.5 年前，体现长持 + 给趋势图足够历史点。
    await addTx(
      assetId: nvda,
      type: TransactionType.buy,
      qty: '50',
      price: '105',
      amount: '5250',
      date: now.subtract(const Duration(days: 540)),
    );
    await addTx(
      assetId: nvda,
      type: TransactionType.buy,
      qty: '30',
      price: '132',
      amount: '3960',
      date: now.subtract(const Duration(days: 240)),
    );
    await addTx(
      assetId: tencent,
      type: TransactionType.buy,
      qty: '200',
      price: '340',
      amount: '68000',
      date: now.subtract(const Duration(days: 700)),
    );
    await addTx(
      assetId: tencent,
      type: TransactionType.dividend,
      qty: '200',
      price: '4.50',
      amount: '900',
      date: now.subtract(const Duration(days: 120)),
    );
    await addTx(
      assetId: qqq,
      type: TransactionType.buy,
      qty: '15',
      price: '530',
      amount: '7950',
      date: now.subtract(const Duration(days: 180)),
    );
    await addTx(
      assetId: etf300,
      type: TransactionType.buy,
      qty: '30000',
      price: '3.85',
      amount: '115500',
      date: now.subtract(const Duration(days: 480)),
    );
    await addTx(
      assetId: fund,
      type: TransactionType.buy,
      qty: '80000',
      price: '1.55',
      amount: '124000',
      date: now.subtract(const Duration(days: 600)),
    );
    await addTx(
      assetId: btc,
      type: TransactionType.buy,
      qty: '0.15',
      price: '65000',
      amount: '9750',
      date: now.subtract(const Duration(days: 420)),
    );
    await addTx(
      assetId: eth,
      type: TransactionType.buy,
      qty: '4',
      price: '2500',
      amount: '10000',
      date: now.subtract(const Duration(days: 540)),
    );
    await addTx(
      assetId: gold,
      type: TransactionType.buy,
      qty: '5',
      price: '2000',
      amount: '10000',
      date: now.subtract(const Duration(days: 380)),
    );
    await addTx(
      assetId: usdCash,
      type: TransactionType.deposit,
      qty: '8000',
      price: '7.20',
      amount: '57600',
      date: now.subtract(const Duration(days: 180)),
    );
    await addTx(
      assetId: hkdCash,
      type: TransactionType.deposit,
      qty: '50000',
      price: '0.92',
      amount: '46000',
      date: now.subtract(const Duration(days: 240)),
    );
    await addTx(
      assetId: maotai,
      type: TransactionType.deposit, // other 类用 deposit(投入估值),不是 buy
      qty: '1',
      price: '90000',
      amount: '90000',
      date: now.subtract(const Duration(days: 1100)),
    );
  }

  /// 清空 assets（级联删除 transactions）+ 清 PriceCache。settings 表不动。
  Future<void> clearAll() async {
    assert(kDebugMode, 'DebugSeeder only runs in debug builds');
    await _db.transaction(() async {
      final all = await _assets.watchAll().first;
      for (final a in all) {
        await _assets.delete(a.id);
      }
      await _cache.clear();
    });
  }
}
