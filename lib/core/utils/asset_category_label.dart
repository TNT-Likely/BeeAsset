// 资产类别枚举 → 本地化 label 的单点映射。
// Holdings / Asset Detail / Allocation 等多处把 AssetCategory 转成"股票" / "Stocks"。

import '../../l10n/app_localizations.dart';
import '../enums/asset_category.dart';

String assetCategoryLabel(AssetCategory cat, AppLocalizations l10n) {
  return switch (cat) {
    AssetCategory.stock => l10n.categoryStock,
    AssetCategory.crypto => l10n.categoryCrypto,
    AssetCategory.etf => l10n.categoryEtf,
    AssetCategory.fund => l10n.categoryFund,
    AssetCategory.commodity => l10n.categoryCommodity,
    AssetCategory.cash => l10n.categoryCash,
    AssetCategory.other => l10n.categoryOther,
  };
}

/// 类别卡片上的辅助说明（"美股 · A股 · 港股"）。
String assetCategorySubLabel(AssetCategory cat, AppLocalizations l10n) {
  return switch (cat) {
    AssetCategory.stock => l10n.addAssetCategorySubStock,
    AssetCategory.crypto => l10n.addAssetCategorySubCrypto,
    AssetCategory.etf => l10n.addAssetCategorySubEtf,
    AssetCategory.fund => l10n.addAssetCategorySubFund,
    AssetCategory.commodity => l10n.addAssetCategorySubCommodity,
    AssetCategory.cash => l10n.addAssetCategorySubCash,
    AssetCategory.other => l10n.addAssetCategorySubOther,
  };
}
