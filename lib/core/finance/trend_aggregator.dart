// Tier 2 真实历史加权聚合:把每个 holding 的 history × 当前 quantity 折 base,
// 按日累加得到组合每日总市值序列。
//
// 关键假设(必须文档化让 caller 知情):
// - 持仓数量从 cutoff 至今**不变**,因此回放出的"历史"反映的是市场价格
//   变化下的当前持仓估值,而非真实账户净值
// - 这跟 portfolio_snapshot Tier 1(真实净值快照)语义不同,稀疏 snapshot
//   下退到 Tier 2 是 trade-off
//
// FX 路径分流(对每个 holding):
// - cash + 跨 base 币种 → history 的 close 直接是汇率,value = qty × close
// - cash 同币种 → history 没数据,降级到 baseline(当前 marketValueOrCost)
// - 普通资产(stock/etf/...)→ history.close 是原币价,value = qty × close × FX
// - other / quote 缺失 → 降级到 baseline

import 'package:decimal/decimal.dart';

import '../../features/portfolio/models/portfolio_holding.dart';
import '../../services/price/price_models.dart';
import '../enums/asset_category.dart';
import 'fx_converter.dart';
import 'types.dart';

/// 把每个 holding 的历史点 × 当前 quantity 折算到 base,按日聚合。
///
/// 输入:
/// - [holdings]:当前持仓列表
/// - [perHist]:跟 [holdings] 等长,每项是该 holding 的 history 序列(可能为空)
/// - [sortedDates]:全部 holding 涉及的日期并集,升序
/// - [cutoff]:只输出 cutoff 之后(含)的天数,前面的日期仅用于 lastClose 前向填充
/// - [fx]:FX 折算器
///
/// 输出:每天一个 base 币种的总市值 double,按 sortedDates 顺序裁切到 cutoff 之后。
List<double> aggregateHistoryToTrend({
  required List<PortfolioHolding> holdings,
  required List<List<HistoryPoint>> perHist,
  required List<DateTime> sortedDates,
  required DateTime cutoff,
  required FxConverter fx,
}) {
  assert(holdings.length == perHist.length);

  // 把每个 holding 的 history 转成 {date → close} 映射,O(1) 日期查询
  final dateMaps = perHist.map((list) {
    final m = <DateTime, double>{};
    for (final p in list) {
      m[_truncateDay(p.time)] = p.close;
    }
    return m;
  }).toList();

  // baselines: 没历史时每天加这个常量(holding 当前市值 / 成本折 base)
  final baselines = holdings.map((h) {
    final mv = Money(h.marketValueOrCost, h.currency);
    return fx.toBase(mv).amount.toDouble();
  }).toList();

  // 路径标志:cash + 跨币种走 fx history(close = 汇率,无需再 FX)
  final isFxRoute = holdings.map((h) {
    return h.category == AssetCategory.cash &&
        fx.requiresFx(h.currency);
  }).toList();

  final out = <double>[];
  final lastClose = List<double?>.filled(holdings.length, null);
  final cutoffKey = _truncateDay(cutoff);
  for (final d in sortedDates) {
    final dKey = _truncateDay(d);
    var dayTotal = 0.0;
    for (var i = 0; i < holdings.length; i++) {
      final h = holdings[i];
      final c = dateMaps[i][dKey];
      if (c != null) lastClose[i] = c;
      final close = lastClose[i];
      if (close == null) {
        // 该 holding 还没碰到第一个有数据的日期 → 用 baseline 当当日价值
        dayTotal += baselines[i];
        continue;
      }
      final qty = h.quantity.toDouble();
      var v = qty * close;
      if (!isFxRoute[i] && fx.requiresFx(h.currency)) {
        // 普通资产:history.close 是原币价,需折 base
        v = fx
            .toBase(Money(Decimal.parse(v.toString()), h.currency))
            .amount
            .toDouble();
      }
      dayTotal += v;
    }
    // 维护 lastClose 用全量数据,但只在 cutoff 之后输出 → 该 range 的子序列
    if (!dKey.isBefore(cutoffKey)) {
      out.add(dayTotal);
    }
  }
  return out;
}

DateTime _truncateDay(DateTime dt) => DateTime(dt.year, dt.month, dt.day);
