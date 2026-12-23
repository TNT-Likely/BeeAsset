// AddAsset 第 2 步：按关键词搜索资产。
// 设计稿：screens-more.jsx step=='search' 分支
//   - 顶部 category accent banner（渐变背景 + 类别色圆点）
//   - 搜索框：accent 色的 search 图标
//   - query 空时显示"热门"chip 行
//   - 结果 list：AssetGlyph + symbol + name + "·" exchange + 右侧市场 tag
//   - 无结果时"无匹配结果" + "手动创建 '{query}'" CTA

import 'dart:async';

import 'package:dio/dio.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/enums/asset_category.dart';
import '../../../../core/utils/asset_category_label.dart';
import '../../../../core/utils/asset_tint.dart';
import '../../../../core/utils/stock_market.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../services/price/price_models.dart';
import '../../../../services/price/price_providers.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/bee_color_tokens.dart';
import '../../../../widgets/widgets.dart';
import '../../data/category_catalog.dart';
import '../../providers/add_asset_provider.dart';
import '_category_accent.dart';

class SearchScreen extends ConsumerStatefulWidget {
  const SearchScreen({super.key});

  @override
  ConsumerState<SearchScreen> createState() => _SearchScreenState();
}

class _SearchScreenState extends ConsumerState<SearchScreen> {
  final _controller = TextEditingController();
  Timer? _debounce;
  CancelToken? _pendingCancel; // 当前 in-flight 请求的取消令牌
  String _lastQuery = '';
  List<SearchResult> _results = const [];
  bool _loading = false;
  String? _errorMsg;
  StockMarket? _marketFilter; // null = 全部

  // 中文 IME（拼音）/ 空格 -> 汉字 中间态容易闪，要等 settle 才发请求。
  static const _debounceDuration = Duration(milliseconds: 500);

  @override
  void dispose() {
    _debounce?.cancel();
    _pendingCancel?.cancel('screen disposed');
    _controller.dispose();
    super.dispose();
  }

  void _onQueryChanged(String q) {
    _debounce?.cancel();
    _debounce = Timer(_debounceDuration, () => _search(q));
    setState(() {}); // 让"×"按钮根据 text 立刻显隐
  }

  Future<void> _search(String q) async {
    final query = q.trim();
    if (query == _lastQuery) return;
    _lastQuery = query;

    // 取消上一轮请求：不再占带宽，不会用老结果覆盖新结果。
    _pendingCancel?.cancel('new query: $query');
    _pendingCancel = null;

    if (query.isEmpty) {
      setState(() {
        _results = const [];
        _loading = false;
        _errorMsg = null;
      });
      return;
    }
    setState(() {
      _loading = true;
      _errorMsg = null;
    });

    final token = CancelToken();
    _pendingCancel = token;
    try {
      final category = ref.read(addAssetProvider).category;
      final svc = ref.read(priceServiceProvider);
      final list = await svc.search(
        query: query,
        category: category,
        cancelToken: token,
      );
      if (!mounted || query != _lastQuery) return;
      setState(() {
        _results = list;
        _loading = false;
      });
    } on DioException catch (e) {
      if (CancelToken.isCancel(e)) return; // 被新一轮搜索取消，静默
      if (!mounted || query != _lastQuery) return;
      setState(() {
        _loading = false;
        _errorMsg = e.toString();
      });
    } catch (e) {
      if (!mounted || query != _lastQuery) return;
      setState(() {
        _loading = false;
        _errorMsg = e.toString();
      });
    }
  }

  /// 用户点"手动创建"CTA —— 用当前 query 作 symbol，跳到 form。
  void _createManually() {
    FocusScope.of(context).unfocus(); // 先关键盘再换步，避免下一屏布局被挤
    final q = _controller.text.trim();
    ref.read(addAssetProvider.notifier).pickSearchResult(
          symbol: q.isEmpty ? '' : q,
          displayName: q.isEmpty ? '' : q,
        );
  }

  void _pickResult(SearchResult r) {
    FocusScope.of(context).unfocus();
    ref.read(addAssetProvider.notifier).pickSearchResult(
          symbol: r.symbol,
          displayName: r.displayName,
          currency: r.currency,
        );
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    final category = ref.watch(addAssetProvider).category;
    final accent =
        category != null ? categoryAccent(category, colors) : colors.ink3;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (category != null)
          _CategoryBanner(
            category: category,
            accent: accent,
            l10n: l10n,
            itemCount: hasCatalog(category)
                ? buildCatalog(category, l10n, colors).length
                : null,
          ),

        // 搜索框
        Padding(
          padding: const EdgeInsets.fromLTRB(
            BeeSpacing.lg,
            0,
            BeeSpacing.lg,
            BeeSpacing.sm,
          ),
          child: Container(
            padding: const EdgeInsets.symmetric(
              horizontal: BeeSpacing.md,
              vertical: BeeSpacing.sm,
            ),
            decoration: BoxDecoration(
              color: colors.surface2,
              borderRadius: BorderRadius.circular(BeeRadius.r2),
              border: Border.all(color: colors.border),
            ),
            child: Row(
              children: [
                Icon(Icons.search, size: BeeIconSize.sm, color: accent),
                const SizedBox(width: BeeSpacing.sm),
                Expanded(
                  child: TextField(
                    controller: _controller,
                    autofocus: true,
                    onChanged: _onQueryChanged,
                    onSubmitted: _search,
                    decoration: InputDecoration(
                      hintText: category == null
                          ? l10n.addAssetSearchHint
                          : l10n.addAssetSearchHintByCategory(
                              assetCategoryLabel(category, l10n),
                            ),
                      hintStyle: Theme.of(context)
                          .textTheme
                          .bodyMedium
                          ?.copyWith(color: colors.ink3),
                      border: InputBorder.none,
                      enabledBorder: InputBorder.none,
                      focusedBorder: InputBorder.none,
                      isDense: true,
                      contentPadding: EdgeInsets.zero,
                    ),
                    style: Theme.of(context)
                        .textTheme
                        .bodyMedium
                        ?.copyWith(color: colors.ink),
                  ),
                ),
                if (_loading)
                  SizedBox(
                    width: BeeIconSize.sm,
                    height: BeeIconSize.sm,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: accent,
                    ),
                  )
                else if (_controller.text.isNotEmpty)
                  GestureDetector(
                    onTap: () {
                      _controller.clear();
                      _onQueryChanged('');
                    },
                    child: Icon(
                      Icons.close,
                      size: BeeIconSize.sm,
                      color: colors.ink3,
                    ),
                  ),
              ],
            ),
          ),
        ),

        // 股票 / ETF 类目都有市场概念（A/港/美），显示市场筛选 chip 行。
        // 基金（公募）几乎都是境内，不分市场。
        if (category == AssetCategory.stock || category == AssetCategory.etf)
          _MarketFilterRow(
            selected: _marketFilter,
            onSelect: (m) => setState(() => _marketFilter = m),
          ),

        Expanded(
          child: _buildBody(context, l10n, colors, category, accent),
        ),
      ],
    );
  }

  Widget _buildBody(
    BuildContext context,
    AppLocalizations l10n,
    BeeColors colors,
    AssetCategory? category,
    Color accent,
  ) {
    final q = _controller.text.trim();

    // 网络 / HTTP / parse error
    if (_errorMsg != null) {
      return BeeEmptyState(
        icon: Icons.cloud_off,
        title: l10n.commonErrorTitle,
        subtitle: l10n.commonErrorSubtitle,
        actionLabel: l10n.commonRetry,
        onAction: () => _search(_controller.text),
      );
    }

    // cash / commodity / other：展示静态目录（query 会本地过滤）
    if (category != null && hasCatalog(category)) {
      final items = buildCatalog(category, l10n, colors);
      final filtered = q.isEmpty
          ? items
          : items.where((it) {
              final ql = q.toLowerCase();
              return it.symbol.toLowerCase().contains(ql) ||
                  it.displayName.toLowerCase().contains(ql) ||
                  (it.subLabel?.toLowerCase().contains(ql) ?? false);
            }).toList();

      if (filtered.isEmpty) {
        return _EmptyWithManual(
          query: q,
          accent: accent,
          l10n: l10n,
          onCreate: _createManually,
        );
      }

      return ListView.separated(
        itemCount: filtered.length,
        padding: const EdgeInsets.only(bottom: BeeSpacing.xl),
        separatorBuilder: (_, __) => Divider(
          height: BeeStroke.hairline,
          color: colors.hairline,
          indent: BeeSpacing.lg,
          endIndent: BeeSpacing.lg,
        ),
        itemBuilder: (_, i) {
          final item = filtered[i];
          return _ResultTile(
            result: item.toSearchResult(category),
            glyphTint: item.tintSeed,
            onTap: () => _pickResult(item.toSearchResult(category)),
          );
        },
      );
    }

    // stock / etf / fund / crypto —— query 空：展示热门 chips
    if (q.isEmpty) {
      final hot =
          category != null ? hotSuggestionsFor(category) : const <String>[];
      if (hot.isEmpty) {
        return Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: BeeSpacing.xl),
            child: Text(
              l10n.addAssetSearchPrompt,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: colors.ink3,
                  ),
              textAlign: TextAlign.center,
            ),
          ),
        );
      }
      return _HotSuggestions(
        title: l10n.addAssetSearchHot,
        suggestions: hot,
        onPick: (s) {
          _controller.text = s;
          _onQueryChanged(s);
        },
      );
    }

    // 股票 / ETF 类目下：过滤识别不了市场的结果 + 窄化到 chip 市场
    final List<SearchResult> visible;
    if (category == AssetCategory.stock || category == AssetCategory.etf) {
      visible = _results.where((r) {
        final m = classifyMarket(r);
        if (m == StockMarket.other) return false;
        if (_marketFilter != null && m != _marketFilter) return false;
        return true;
      }).toList();
    } else {
      visible = _results;
    }

    if (visible.isEmpty && !_loading) {
      return _EmptyWithManual(
        query: q,
        accent: accent,
        l10n: l10n,
        onCreate: _createManually,
      );
    }

    return ListView.separated(
      itemCount: visible.length,
      padding: const EdgeInsets.only(bottom: BeeSpacing.xl),
      separatorBuilder: (_, __) => Divider(
        height: BeeStroke.hairline,
        color: colors.hairline,
        indent: BeeSpacing.lg,
        endIndent: BeeSpacing.lg,
      ),
      itemBuilder: (_, i) {
        final r = visible[i];
        return _ResultTile(
          result: r,
          onTap: () => _pickResult(r),
        );
      },
    );
  }
}

class _CategoryBanner extends StatelessWidget {
  final AssetCategory category;
  final Color accent;
  final AppLocalizations l10n;
  final int? itemCount; // 有静态目录时显示"共 N 项可选"
  const _CategoryBanner({
    required this.category,
    required this.accent,
    required this.l10n,
    this.itemCount,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.beeColors;
    final label = assetCategoryLabel(category, l10n);
    final unit = catalogUnit(category, l10n);

    // 主文案优先级：有 count → "股票 · 共 9 项可选"；没 count → 搜索提示
    final String hint;
    if (itemCount != null) {
      hint = l10n.addAssetSearchBannerCount(label, itemCount!);
    } else if (category == AssetCategory.other) {
      hint = l10n.addAssetSearchBannerManual(label);
    } else {
      hint = l10n.addAssetSearchBannerHint(label);
    }

    return Padding(
      padding: const EdgeInsets.fromLTRB(
        BeeSpacing.lg,
        BeeSpacing.md,
        BeeSpacing.lg,
        BeeSpacing.md,
      ),
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: BeeSpacing.md,
          vertical: BeeSpacing.sm,
        ),
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              accent.withValues(alpha: 0.16),
              accent.withValues(alpha: 0.04),
            ],
          ),
          borderRadius: BorderRadius.circular(BeeRadius.r2),
          border: Border.all(color: accent.withValues(alpha: 0.3)),
        ),
        child: Row(
          children: [
            Container(
              width: BeeSpacing.sm,
              height: BeeSpacing.sm,
              decoration: BoxDecoration(
                color: accent,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: BeeSpacing.sm),
            Expanded(
              child: Text(
                hint,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: colors.ink2,
                    ),
              ),
            ),
            if (unit != null) ...[
              const SizedBox(width: BeeSpacing.sm),
              Text(
                l10n.addAssetSearchBannerUnit(unit),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: colors.ink3,
                    ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

class _HotSuggestions extends StatelessWidget {
  final String title;
  final List<String> suggestions;
  final ValueChanged<String> onPick;
  const _HotSuggestions({
    required this.title,
    required this.suggestions,
    required this.onPick,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.beeColors;
    return ListView(
      padding: const EdgeInsets.fromLTRB(
        BeeSpacing.lg,
        BeeSpacing.sm,
        BeeSpacing.lg,
        BeeSpacing.xl,
      ),
      children: [
        Text(
          title.toUpperCase(),
          style: Theme.of(context).textTheme.labelSmall?.copyWith(
                color: colors.ink4,
                letterSpacing: 0.6,
              ),
        ),
        const SizedBox(height: BeeSpacing.sm),
        Wrap(
          spacing: BeeSpacing.xs,
          runSpacing: BeeSpacing.xs,
          children: [
            for (final s in suggestions)
              GestureDetector(
                onTap: () => onPick(s),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: BeeSpacing.md,
                    vertical: BeeSpacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: colors.surface2,
                    borderRadius: BorderRadius.circular(BeeRadius.r2),
                    border: Border.all(color: colors.border),
                  ),
                  child: Text(
                    s,
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.ink2,
                          fontWeight: FontWeight.w500,
                        ),
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _EmptyWithManual extends StatelessWidget {
  final String query;
  final Color accent;
  final AppLocalizations l10n;
  final VoidCallback onCreate;
  const _EmptyWithManual({
    required this.query,
    required this.accent,
    required this.l10n,
    required this.onCreate,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.beeColors;
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(BeeSpacing.xl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.search_off, size: BeeIconSize.xl, color: colors.ink3),
            const SizedBox(height: BeeSpacing.md),
            Text(
              l10n.addAssetSearchEmptyTitle,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    color: colors.ink2,
                  ),
            ),
            const SizedBox(height: BeeSpacing.md),
            GestureDetector(
              onTap: onCreate,
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: BeeSpacing.lg,
                  vertical: BeeSpacing.sm,
                ),
                decoration: BoxDecoration(
                  color: accent,
                  borderRadius: BorderRadius.circular(BeeRadius.r5),
                ),
                child: Text(
                  l10n.addAssetSearchManualCreate(query),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.honeyInk,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MarketFilterRow extends StatelessWidget {
  final StockMarket? selected;
  final ValueChanged<StockMarket?> onSelect;
  const _MarketFilterRow({required this.selected, required this.onSelect});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    final chips = <(StockMarket?, String)>[
      (null, l10n.stockMarketAll),
      (StockMarket.cnA, l10n.stockMarketCnA),
      (StockMarket.hk, l10n.stockMarketHk),
      (StockMarket.us, l10n.stockMarketUs),
    ];
    return SizedBox(
      height: 36,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: BeeSpacing.lg),
        itemCount: chips.length,
        separatorBuilder: (_, __) => const SizedBox(width: BeeSpacing.sm),
        itemBuilder: (_, i) {
          final (m, label) = chips[i];
          final active = selected == m;
          return GestureDetector(
            onTap: () => onSelect(m),
            child: AnimatedContainer(
              duration: BeeMotion.fast,
              padding: const EdgeInsets.symmetric(
                horizontal: BeeSpacing.md,
                vertical: BeeSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: active ? colors.honey : colors.surface2,
                borderRadius: BorderRadius.circular(BeeRadius.r5),
                border: Border.all(
                  color: active ? colors.honey : colors.border,
                ),
              ),
              alignment: Alignment.center,
              child: Text(
                label,
                style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: active ? colors.honeyInk : colors.ink2,
                      fontWeight: FontWeight.w600,
                    ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _ResultTile extends StatelessWidget {
  final SearchResult result;
  final VoidCallback onTap;

  /// 目录项提供自定义 glyph 色（每条不同）；网络结果传 null 用默认 honey。
  final Color? glyphTint;
  const _ResultTile({
    required this.result,
    required this.onTap,
    this.glyphTint,
  });

  /// 股票类用市场色：A 股 red / 港股 blue / 美股 violet
  Color _marketTintFor(
    StockMarket m,
    BeeColors colors,
  ) {
    return switch (m) {
      StockMarket.cnA => colors.red,
      StockMarket.hk => colors.blue,
      StockMarket.us => colors.violet,
      StockMarket.other => colors.ink3,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;

    // 股票 / ETF 都按市场上色（A 股 / 港股 / 美股）；其余类走 category label。
    final hasMarket = result.category == AssetCategory.stock ||
        result.category == AssetCategory.etf;
    final market = hasMarket ? classifyMarket(result) : null;
    final tagLabel = market != null
        ? stockMarketLabel(market, l10n)
        : assetCategoryLabel(result.category, l10n);
    final tagColor =
        market != null ? _marketTintFor(market, colors) : colors.ink3;

    return InkWell(
      onTap: onTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: BeeSpacing.lg,
          vertical: BeeSpacing.md,
        ),
        child: Row(
          children: [
            AssetGlyph(
              symbol: result.symbol,
              tint: glyphTint ?? assetCategoryTint(result.category, colors),
            ),
            const SizedBox(width: BeeSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          result.symbol,
                          style: Theme.of(context).textTheme.titleMedium,
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),
                      const SizedBox(width: BeeSpacing.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: BeeSpacing.sm,
                          vertical: BeeSpacing.xxs,
                        ),
                        decoration: BoxDecoration(
                          color: tagColor.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(BeeRadius.r0),
                        ),
                        child: Text(
                          tagLabel,
                          style:
                              Theme.of(context).textTheme.labelSmall?.copyWith(
                                    color: tagColor,
                                    fontWeight: FontWeight.w600,
                                  ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: BeeSpacing.xxs),
                  Text(
                    [
                      result.displayName,
                      if (result.exchange != null) result.exchange,
                    ].where((x) => x != null).join(' · '),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: colors.ink3,
                        ),
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            // 商品类目：每条单独标注业内通用计量单位（盎司 / 桶 / MMBtu / 磅），
            // 因为不同品类单位差别大，banner 上的全局提示不够。
            if (result.category == AssetCategory.commodity) ...[
              Text(
                commodityUnit(result.symbol, l10n).trim(),
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      color: colors.ink3,
                    ),
              ),
              const SizedBox(width: BeeSpacing.xs),
            ],
            Icon(
              Icons.arrow_forward_ios,
              size: BeeIconSize.xs,
              color: colors.ink4,
            ),
          ],
        ),
      ),
    );
  }
}
