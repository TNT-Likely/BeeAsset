// PortfolioHolding —— UI 消费的视图模型。
//
// 把 Drift 的 `Asset` 行和可选的 `PriceQuote` 合成一个 widget-friendly 对象。
// 金额字段暴露为 Decimal（从 String 转换），便于 UI 格式化；衍生字段
// （marketValue / profit / profitPercent）在行情缺失时返回 null，UI 应回退到
// 基于成本的展示。

import 'package:decimal/decimal.dart';

import '../../../core/enums/asset_category.dart';
import '../../../data/database.dart';
import '../../../services/price/price_models.dart';

class PortfolioHolding {
  final Asset asset;
  final PriceQuote? quote;

  const PortfolioHolding({required this.asset, this.quote});

  // ─── 基础属性透传 ───
  int get id => asset.id;
  String get symbol => asset.symbol;
  String get displayName => asset.displayName;
  AssetCategory get category => asset.category;
  String get currency => asset.currency;

  Decimal get quantity => Decimal.parse(asset.quantity);
  Decimal get costPrice => Decimal.parse(asset.costPrice);
  Decimal get totalCost => quantity * costPrice;

  // ─── 当前价：优先 quote；"其他"类用 manualPrice ───
  Decimal? get currentPrice {
    if (asset.category == AssetCategory.other && asset.manualPrice != null) {
      return Decimal.tryParse(asset.manualPrice!);
    }
    return quote?.price;
  }

  // ─── 衍生 ───
  Decimal? get marketValue {
    final p = currentPrice;
    return p == null ? null : quantity * p;
  }

  Decimal? get profit {
    final m = marketValue;
    return m == null ? null : m - totalCost;
  }

  /// 累计收益百分比；无 quote 或 cost=0 时返回 null。
  /// 用 double 做百分比计算，UI 显示精度足够。
  double? get profitPercent {
    final cost = totalCost.toDouble();
    if (cost == 0) return null;
    final p = profit?.toDouble();
    if (p == null) return null;
    return (p / cost) * 100;
  }

  /// 今日涨跌 %（quote 没有时返回 null）。
  double? get dayChangePercent => quote?.dayChangePercent?.toDouble();

  /// UI 用来决定上涨 / 下跌色。true=涨（或平），false=跌。
  bool get isUp => (dayChangePercent ?? 0) >= 0;

  /// 市值在 UI 需要兜底（行情缺时）时回退到 totalCost。
  Decimal get marketValueOrCost => marketValue ?? totalCost;
}

/// 资产配置饼图一段。
class PortfolioAllocation {
  final AssetCategory category;
  final double percent; // 0-100
  const PortfolioAllocation({required this.category, required this.percent});
}
