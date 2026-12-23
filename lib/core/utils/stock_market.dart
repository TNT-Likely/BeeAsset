// 股票市场分类 —— 用于搜索结果按"沪/深/港/美"过滤 + 显示市场标签。
// 判断依据：symbol 后缀 + Yahoo 返的 exchange 文本。

import '../../l10n/app_localizations.dart';
import '../../services/price/price_models.dart';
import '../enums/asset_category.dart';

enum StockMarket { cnA, hk, us, other }

/// 根据 symbol / exchange 推断市场。
/// - Yahoo 的 A 股代码：`600519.SS` / `000001.SZ`
/// - 港股：`0700.HK`
/// - 美股：无后缀（`AAPL`）或 `.O` / `.N` 之类
StockMarket classifyMarket(SearchResult r) {
  final sym = r.symbol.toUpperCase();
  if (sym.endsWith('.SS') || sym.endsWith('.SH') || sym.endsWith('.SZ')) {
    return StockMarket.cnA;
  }
  if (sym.endsWith('.HK')) return StockMarket.hk;

  final exch = (r.exchange ?? '').toLowerCase();
  if (exch.contains('shanghai') ||
      exch.contains('shenzhen') ||
      exch.contains('sse') ||
      exch.contains('szse') ||
      exch.contains('上海') ||
      exch.contains('深圳')) {
    return StockMarket.cnA;
  }
  if (exch.contains('hong kong') || exch.contains('hkse') || exch == 'hkg') {
    return StockMarket.hk;
  }
  if (exch.contains('nasdaq') ||
      exch.contains('nyse') ||
      exch.contains('amex') ||
      exch.contains('otc') ||
      exch.contains('nms') ||
      exch.contains('nyq')) {
    return StockMarket.us;
  }

  // 没后缀也没明确 exchange 的，按美股兜底（Yahoo 默认）。
  if (!sym.contains('.')) return StockMarket.us;
  return StockMarket.other;
}

String stockMarketLabel(StockMarket m, AppLocalizations l10n) {
  return switch (m) {
    StockMarket.cnA => l10n.stockMarketCnA,
    StockMarket.hk => l10n.stockMarketHk,
    StockMarket.us => l10n.stockMarketUs,
    StockMarket.other => l10n.stockMarketOther,
  };
}

/// 根据 symbol + category 推断报价货币。
/// 用于"用户从搜索/catalog 选了一条带 symbol 但没 currency 的记录"或"用户
/// 跳过搜索手动输 symbol"时填默认货币,免去用户手动选币种。
///
/// 规则:
///   - stock / etf:
///       *.HK              → HKD
///       *.SS / *.SH / *.SZ → CNY
///       6 位纯数字(不带后缀) → CNY (常见 A 股 / ETF 代码)
///       其他(含纯英文 ticker) → USD
///   - fund:    永远 CNY (国内公募基金以人民币计价)
///   - crypto:  永远 USDT (Binance / CoinGecko 报价口径)
///   - commodity:  USD (Yahoo GC=F / SI=F / CL=F 等都按 USD 报价)
///   - cash:    symbol 自身就是币种 (USD / HKD / EUR…)
///   - other:   返 null,让上游用 baseCurrency 回退
String? inferCurrencyFromSymbol(String symbol, AssetCategory category) {
  final sym = symbol.toUpperCase().trim();
  switch (category) {
    case AssetCategory.cash:
      // cash 的 symbol 本身就是币种(用户搜 USD → 选中 USD cash 项)
      return sym.isEmpty ? null : sym;
    case AssetCategory.crypto:
      return 'USDT';
    case AssetCategory.commodity:
      return 'USD';
    case AssetCategory.fund:
      return 'CNY';
    case AssetCategory.stock:
    case AssetCategory.etf:
      if (sym.endsWith('.HK')) return 'HKD';
      if (sym.endsWith('.SS') || sym.endsWith('.SH') || sym.endsWith('.SZ')) {
        return 'CNY';
      }
      if (RegExp(r'^\d{6}$').hasMatch(sym)) return 'CNY';
      // 其他全部按美股兜底(纯英文 ticker / Yahoo 默认)
      return 'USD';
    case AssetCategory.other:
      return null; // 由调用方按 baseCurrency 回退
  }
}
