// AssetGlyph —— 资产前 2 字符色块。复用于 Dashboard WatchlistItem、Holdings
// HoldingTile、Asset Detail、AddAsset 流程等。
// 颜色由调用方决定 —— 推荐用 `assetCategoryTint(category, colors)` 让同类资产
// 颜色统一（看上去整齐），早期版本用 `assetTintFor(symbol, ...)` 哈希撒色已废。
//
// 注：`String.characters` 由 flutter/material.dart 间接导出（characters 包），
// 不需要也不应该在这里直接 import characters。

import 'package:flutter/material.dart';

import '../theme/app_colors.dart';

class AssetGlyph extends StatelessWidget {
  final String symbol;
  final Color tint;
  final double size;

  const AssetGlyph({
    super.key,
    required this.symbol,
    required this.tint,
    this.size = BeeIconSize.glyph,
  });

  @override
  Widget build(BuildContext context) {
    final text = _glyphText(symbol);
    // 2 个字符比 1 个字符宽,适当缩字号让两个 ASCII 字母 / 数字也能装下
    final twoChar = text.characters.length >= 2;
    final base = Theme.of(context).textTheme.titleMedium;
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: tint.withValues(alpha: 0.16),
        borderRadius: BorderRadius.circular(BeeRadius.r2),
      ),
      alignment: Alignment.center,
      child: Text(
        text,
        textAlign: TextAlign.center,
        style: base?.copyWith(
          color: tint,
          fontWeight: FontWeight.w700,
          fontSize: twoChar ? 14 : (base.fontSize ?? 16),
          letterSpacing: -0.2,
          fontFeatures: const [FontFeature.tabularFigures()],
        ),
      ),
    );
  }

  /// 取 symbol 前 2 个有意义字符:字母/数字/CJK,跳过分隔符( . - / _ = )。
  /// 例:
  ///   "NVDA"        → "NV"
  ///   "0700.HK"     → "07"
  ///   "MAOTAI-1996" → "MA"
  ///   "GC=F"        → "GC"
  ///   "招商先锋"     → "招商"
  ///   "510300.SS"   → "51"
  static String _glyphText(String symbol) {
    if (symbol.isEmpty) return '?';
    final filtered =
        symbol.replaceAll(RegExp(r'[^A-Za-z0-9\u4e00-\u9fa5]'), '');
    if (filtered.isEmpty) return '?';
    final upper = filtered.toUpperCase();
    final chars = upper.characters;
    return chars.length >= 2
        ? '${chars.elementAt(0)}${chars.elementAt(1)}'
        : chars.first;
  }
}
