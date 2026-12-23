// FxConverter:统一 FX 换算入口。
//
// 之前 dashboard_providers / analytics / holdings_providers / 多个 widget 都
// 直接调 fxRates.convertToBase + null fallback,逻辑散落且 fallback 行为不一
// (有的 ?? amount,有的 ?? null)。这里收口为单一入口 + 一致的降级策略。
//
// 加密类资产默认 currency=USDT/USDC,法币汇率表里没有,FxRates.convertToBase
// 内部已含稳定币别名(→ USD)。FxConverter 透传这个行为。

import 'package:decimal/decimal.dart';

import '../../services/price/price_models.dart';
import 'types.dart';

class FxConverter {
  /// 当前 FX 表(可能为 null,例:网络失败 / 首次启动还没拉到)。
  final FxRates? rates;

  /// 当前主货币 ISO code(CNY / USD / ...)。
  final String baseCurrency;

  const FxConverter({this.rates, required this.baseCurrency});

  /// 把 [m] 折算到 base 货币。
  ///
  /// 降级策略(跟现有行为完全一致):
  /// 1. 同币种(含稳定币别名 USDT→USD) → amount 不变,只换 currency 标签
  /// 2. rates 为 null(汇率表未加载) → 1:1 返回(amount 数值不变,标签换 base)
  /// 3. rates 找不到该币种(rate=null 或 ≤0) → 同上 1:1 降级
  ///
  /// 1:1 降级让 UI 至少能展示一个数字,user 拿着错误数字也比白屏强;
  /// 真正的"汇率有可能错"在 UI 层用 ≈ 前缀提示(见 holdings_page)。
  Money toBase(Money m) {
    if (m.currency.toUpperCase() == baseCurrency.toUpperCase()) {
      return Money(m.amount, baseCurrency);
    }
    final converted = rates?.convertToBase(m.amount, m.currency);
    return Money(converted ?? m.amount, baseCurrency);
  }

  /// 是否需要走 FX 换算。
  ///
  /// 同币种(含稳定币别名)返回 false,UI 可以省去 ≈ 前缀和 FX 副行。
  bool requiresFx(String currency) {
    if (currency.toUpperCase() == baseCurrency.toUpperCase()) return false;
    // 稳定币(USDT/USDC 等)虽然币种代号不同,但跟 USD 1:1 锚定,如果 base
    // 是 USD 则也算"同源",不需要可见的 FX 副行。
    if (baseCurrency.toUpperCase() == 'USD' &&
        _stablecoinAliases.contains(currency.toUpperCase())) {
      return false;
    }
    return true;
  }

  /// 当前 1 单位 [fromCurrency] 换多少 base。
  ///
  /// 用于 cash 跨币种实时市值显示("1 USD ≈ ¥7.20"),以及计算 FX 视角下
  /// 的累计收益(amount × Δrate)。
  /// 同币种返 1.0;rates 缺失或币种未知 → null(调用方决定怎么处理)。
  Decimal? rateNow(String fromCurrency) {
    if (fromCurrency.toUpperCase() == baseCurrency.toUpperCase()) {
      return Decimal.one;
    }
    return rates?.convertToBase(Decimal.one, fromCurrency);
  }

  // 跟 FxRates._stablecoinToUsd 保持一致。这里不直接依赖 FxRates 的 private
  // 集合是因为 Money 类需要在没拿到 FxRates 时也能判断 requiresFx。
  static const _stablecoinAliases = {
    'USDT',
    'USDC',
    'BUSD',
    'DAI',
    'TUSD',
    'FDUSD',
    'USDP',
    'PYUSD',
  };
}
