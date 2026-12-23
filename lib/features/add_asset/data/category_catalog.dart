// 各类目的静态目录（preset items）。
//
// 设计稿 screens-more.jsx 里 BCATALOG 的 Dart 版。
// - 现金 / 商品 / 其他：用户在 search 屏看到这个列表，tap 直接选中跳 form
// - 股票 / ETF / 基金 / 加密：网络 search 为主，本文件不提供目录（hot chips
//   在 _category_accent.dart 里）
//
// 商品的 symbol 选的是 Yahoo 期货 ticker（GC=F / SI=F / CL=F 等），
// 下游 fetchYahooQuote 直接能拉到报价，不用单独接 MetalPriceAPI。

import 'package:flutter/material.dart';

import '../../../core/enums/asset_category.dart';
import '../../../core/enums/price_source.dart';
import '../../../l10n/app_localizations.dart';
import '../../../services/price/price_models.dart';
import '../../../theme/bee_color_tokens.dart';

class CatalogItem {
  /// 用户看到的名字 + 存 Drift 的 symbol（例如 "黄金" / "GC=F" / "房产"）
  final String symbol;

  /// 详细展示名，放在 symbol 下面小字
  final String displayName;

  /// 可选标签（市场 / 分类，如 "贵金属" / "能源"），渲染在 displayName 后
  final String? subLabel;

  /// 币种（现金类专用，decide 单位；其他类也可选）
  final String? currency;

  /// 色调。设计稿每条记录手配色；我们按类目默认色，需要特别标亮的单独给
  final Color? tintSeed;

  const CatalogItem({
    required this.symbol,
    required this.displayName,
    this.subLabel,
    this.currency,
    this.tintSeed,
  });

  /// 转成 SearchResult 以便复用 search_screen 的 _ResultTile。
  SearchResult toSearchResult(AssetCategory category) {
    return SearchResult(
      symbol: symbol,
      displayName: displayName,
      category: category,
      currency: currency,
      exchange: subLabel,
      source: PriceSource.manual,
    );
  }
}

/// 当前类目有静态目录要展示吗？（stock/etf/fund/crypto 走网络搜索，返 false）
bool hasCatalog(AssetCategory c) {
  return c == AssetCategory.cash ||
      c == AssetCategory.commodity ||
      c == AssetCategory.other;
}

/// 类目的单位显示（"按品类计量"、"股" 等）；banner 右上角显示。
String? catalogUnit(AssetCategory c, AppLocalizations l10n) {
  return switch (c) {
    AssetCategory.commodity => l10n.catalogCommodityUnit,
    _ => null,
  };
}

/// 商品类目下，每个 symbol 对应的"另一种口径"。amount 屏顶部 ⇄ chip 用：
/// 国际盎司 ↔ 国内克 一键切换。无配对的商品（铂金 / 钯金 / 铜 / 油气）返 null。
String? commodityAlternateSymbol(String symbol) {
  return switch (symbol) {
    'GC=F' => 'XAU.CN',
    'XAU.CN' => 'GC=F',
    'SI=F' => 'XAG.CN',
    'XAG.CN' => 'SI=F',
    _ => null,
  };
}

/// 商品 symbol 的 i18n 显示名。⇄ 切换时 UI 用来把 displayName 也翻到配对值，
/// 否则会出现 "黄金"label 配 "XAU.CN"symbol 的混搭。
String commodityDisplayName(String symbol, AppLocalizations l10n) {
  return switch (symbol) {
    'GC=F' => l10n.catalogCommodityGold,
    'XAU.CN' => l10n.catalogCommodityGoldDomestic,
    'SI=F' => l10n.catalogCommoditySilver,
    'XAG.CN' => l10n.catalogCommoditySilverDomestic,
    'PL=F' => l10n.catalogCommodityPlatinum,
    'PA=F' => l10n.catalogCommodityPalladium,
    'CL=F' => l10n.catalogCommodityWti,
    'BZ=F' => l10n.catalogCommodityBrent,
    'NG=F' => l10n.catalogCommodityGas,
    'HG=F' => l10n.catalogCommodityCopper,
    _ => symbol,
  };
}

/// 派生品种（XAU.CN / XAG.CN）的默认币种 —— 国内口径走人民币。
/// 用于 swap 时一并把 currency 翻到对应口径。
String commodityDefaultCurrency(String symbol) {
  return switch (symbol) {
    'XAU.CN' || 'XAG.CN' => 'CNY',
    _ => 'USD',
  };
}

/// 商品类目下，按 Yahoo 期货 ticker 返回业内通用计量单位：
/// - 贵金属 (GC/SI/PL/PA=F) → 盎司 (troy oz)
/// - 原油 (CL/BZ=F) → 桶 (bbl)
/// - 天然气 (NG=F) → MMBtu
/// - 铜 (HG=F) → 磅 (lb)
/// - 国内贵金属 (XAU.CN/XAG.CN) → 克（克/CNY 派生品种）
/// 未识别的 symbol（包括用户手动创建）回落到 addAssetUnitUnit "单位"。
///
/// 单位与缓存里的报价口径一致：qty × cost 直接得到目标币种总值，无需再换算。
String commodityUnit(String symbol, AppLocalizations l10n) {
  return switch (symbol) {
    'GC=F' || 'SI=F' || 'PL=F' || 'PA=F' => l10n.addAssetUnitOunce,
    'CL=F' || 'BZ=F' => l10n.addAssetUnitBarrel,
    'NG=F' => l10n.addAssetUnitMMBtu,
    'HG=F' => l10n.addAssetUnitPound,
    'XAU.CN' || 'XAG.CN' => l10n.addAssetUnitGram,
    _ => l10n.addAssetUnitUnit,
  };
}

List<CatalogItem> buildCatalog(
  AssetCategory c,
  AppLocalizations l10n,
  BeeColors colors,
) {
  switch (c) {
    case AssetCategory.cash:
      // 26 种常见法币，按大致使用频次分 Tier 排序。同一 Tier 内的 tint 由
      // 8 色调色盘按索引循环分配，保证每条视觉可区分但不用硬编码。
      final palette = [
        colors.red,
        colors.blue,
        colors.honey,
        colors.violet,
        colors.pink,
        colors.green,
        colors.honeyDeep,
        colors.honeySoft,
      ];
      final cashList = <({String code, String name})>[
        // Tier 1 —— 十大常用
        (code: 'CNY', name: l10n.catalogCashCny),
        (code: 'USD', name: l10n.catalogCashUsd),
        (code: 'HKD', name: l10n.catalogCashHkd),
        (code: 'EUR', name: l10n.catalogCashEur),
        (code: 'JPY', name: l10n.catalogCashJpy),
        (code: 'GBP', name: l10n.catalogCashGbp),
        (code: 'CHF', name: l10n.catalogCashChf),
        (code: 'AUD', name: l10n.catalogCashAud),
        (code: 'CAD', name: l10n.catalogCashCad),
        (code: 'SGD', name: l10n.catalogCashSgd),
        // Tier 2 —— 亚太 / 大洋洲
        (code: 'KRW', name: l10n.catalogCashKrw),
        (code: 'TWD', name: l10n.catalogCashTwd),
        (code: 'THB', name: l10n.catalogCashThb),
        (code: 'INR', name: l10n.catalogCashInr),
        (code: 'NZD', name: l10n.catalogCashNzd),
        (code: 'MYR', name: l10n.catalogCashMyr),
        (code: 'PHP', name: l10n.catalogCashPhp),
        (code: 'VND', name: l10n.catalogCashVnd),
        (code: 'IDR', name: l10n.catalogCashIdr),
        // Tier 3 —— 新兴 / 中东
        (code: 'AED', name: l10n.catalogCashAed),
        (code: 'SAR', name: l10n.catalogCashSar),
        (code: 'RUB', name: l10n.catalogCashRub),
        (code: 'BRL', name: l10n.catalogCashBrl),
        (code: 'MXN', name: l10n.catalogCashMxn),
        (code: 'TRY', name: l10n.catalogCashTry),
        (code: 'ZAR', name: l10n.catalogCashZar),
      ];
      return [
        for (var i = 0; i < cashList.length; i++)
          CatalogItem(
            symbol: cashList[i].code,
            displayName: cashList[i].name,
            subLabel: l10n.catalogCashSub,
            currency: cashList[i].code,
            tintSeed: palette[i % palette.length],
          ),
      ];

    case AssetCategory.commodity:
      // symbol 用 Yahoo 期货 ticker，下游 fetchYahooQuote 直接能拿价。
      // XAU.CN / XAG.CN 是派生品种：取 GC=F / SI=F USD/oz × FX(USD→CNY) ÷ 31.1035
      // 得到 CNY/g 价，方便国内用户用克 + 人民币口径记账（详见 PriceServiceImpl）。
      return [
        CatalogItem(
          symbol: 'GC=F',
          displayName: l10n.catalogCommodityGold,
          subLabel: l10n.catalogCommoditySubMetal,
          currency: 'USD',
          tintSeed: colors.honey,
        ),
        CatalogItem(
          symbol: 'XAU.CN',
          displayName: l10n.catalogCommodityGoldDomestic,
          subLabel: l10n.catalogCommoditySubMetalCny,
          currency: 'CNY',
          tintSeed: colors.honeyDeep,
        ),
        CatalogItem(
          symbol: 'SI=F',
          displayName: l10n.catalogCommoditySilver,
          subLabel: l10n.catalogCommoditySubMetal,
          currency: 'USD',
          tintSeed: colors.ink3,
        ),
        CatalogItem(
          symbol: 'XAG.CN',
          displayName: l10n.catalogCommoditySilverDomestic,
          subLabel: l10n.catalogCommoditySubMetalCny,
          currency: 'CNY',
          tintSeed: colors.ink2,
        ),
        CatalogItem(
          symbol: 'PL=F',
          displayName: l10n.catalogCommodityPlatinum,
          subLabel: l10n.catalogCommoditySubMetal,
          currency: 'USD',
          tintSeed: colors.violet,
        ),
        CatalogItem(
          symbol: 'PA=F',
          displayName: l10n.catalogCommodityPalladium,
          subLabel: l10n.catalogCommoditySubMetal,
          currency: 'USD',
          tintSeed: colors.honeySoft,
        ),
        CatalogItem(
          symbol: 'CL=F',
          displayName: l10n.catalogCommodityWti,
          subLabel: l10n.catalogCommoditySubEnergy,
          currency: 'USD',
          tintSeed: colors.red,
        ),
        CatalogItem(
          symbol: 'BZ=F',
          displayName: l10n.catalogCommodityBrent,
          subLabel: l10n.catalogCommoditySubEnergy,
          currency: 'USD',
          tintSeed: colors.red,
        ),
        CatalogItem(
          symbol: 'NG=F',
          displayName: l10n.catalogCommodityGas,
          subLabel: l10n.catalogCommoditySubEnergy,
          currency: 'USD',
          tintSeed: colors.green,
        ),
        CatalogItem(
          symbol: 'HG=F',
          displayName: l10n.catalogCommodityCopper,
          subLabel: l10n.catalogCommoditySubIndustrial,
          currency: 'USD',
          tintSeed: colors.honeyDeep,
        ),
        // 没有预设想要的？search_screen 的本地过滤 + _EmptyWithManual CTA
        // 已经覆盖"手动创建"路径：输入任意关键词（如 "玉米"/"ZC=F"）→ 本地
        // 过滤返空 → 出"手动创建 '{query}'"按钮 → 用 query 作 symbol 跳 form。
      ];

    case AssetCategory.other:
      // "其他"类目 catalog item 的 displayName 直接复用 symbol（如"房产"
      // / "汽车"），AmountScreen 会在 submit 前让用户改成具体名字（如
      // "北京朝阳房产" / "LA House"）—— 这样可以同时管理多套不同名 / 不同
      // 货币的房产 / 车辆 / 收藏(symbol+category 唯一约束生效)。
      return [
        CatalogItem(
          symbol: l10n.catalogOtherRealEstate,
          displayName: l10n.catalogOtherRealEstate,
          subLabel: l10n.catalogOtherSubRealEstate,
          tintSeed: colors.red,
        ),
        CatalogItem(
          symbol: l10n.catalogOtherVehicle,
          displayName: l10n.catalogOtherVehicle,
          subLabel: l10n.catalogOtherSubVehicle,
          tintSeed: colors.blue,
        ),
        CatalogItem(
          symbol: l10n.catalogOtherArt,
          displayName: l10n.catalogOtherArt,
          subLabel: l10n.catalogOtherSubArt,
          tintSeed: colors.violet,
        ),
        CatalogItem(
          symbol: l10n.catalogOtherPE,
          displayName: l10n.catalogOtherPE,
          subLabel: l10n.catalogOtherSubPE,
          tintSeed: colors.honey,
        ),
        CatalogItem(
          symbol: l10n.catalogOtherBond,
          displayName: l10n.catalogOtherBond,
          subLabel: l10n.catalogOtherSubBond,
          tintSeed: colors.green,
        ),
        CatalogItem(
          symbol: l10n.catalogOtherInsurance,
          displayName: l10n.catalogOtherInsurance,
          subLabel: l10n.catalogOtherSubInsurance,
          tintSeed: colors.blue,
        ),
        CatalogItem(
          symbol: l10n.catalogOtherReceivable,
          displayName: l10n.catalogOtherReceivable,
          subLabel: l10n.catalogOtherSubReceivable,
          tintSeed: colors.pink,
        ),
        CatalogItem(
          symbol: l10n.catalogOtherCustom,
          displayName: l10n.catalogOtherCustomName,
          subLabel: l10n.catalogOtherSubCustom,
          tintSeed: colors.ink3,
        ),
      ];

    default:
      return const [];
  }
}
