// 资产类别枚举。对应设计稿里的 7 种分类。
// Drift 用 `textEnum<AssetCategory>()` 持久化为字符串（`name` 字段）。
// W4-5 切换真数据时，mock 的 String key（'stock'、'crypto' 等）会被这里替换。

enum AssetCategory {
  stock,
  crypto,
  etf,
  fund,
  commodity,
  cash,
  other,
}

extension AssetCategoryKey on AssetCategory {
  /// 用于和 mock data 的 String key / Drift 存储互通。
  String get key => name;

  static AssetCategory fromKey(String key) {
    for (final c in AssetCategory.values) {
      if (c.name == key) return c;
    }
    return AssetCategory.other;
  }
}
