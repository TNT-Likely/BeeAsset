// 资产配置目标编辑页 —— 7 类目 slider + 实时和值校验。
//
// 入口：analytics 页 _AllocationCard 右上角 edit icon → push。
// 保存：和值 ≤ 100 时保存；> 100 时按钮禁用。重置：清空回 kDefaultAllocationTargets。

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/enums/asset_category.dart';
import '../../../../core/utils/asset_category_label.dart';
import '../../../../data/providers.dart';
import '../../../../data/repositories/allocation_target_repository.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/bee_color_tokens.dart';
import '../../../../widgets/widgets.dart';
import '../../providers/allocation_target_providers.dart';

class AllocationTargetPage extends ConsumerStatefulWidget {
  const AllocationTargetPage({super.key});

  @override
  ConsumerState<AllocationTargetPage> createState() =>
      _AllocationTargetPageState();
}

class _AllocationTargetPageState extends ConsumerState<AllocationTargetPage> {
  Map<AssetCategory, int>? _draft;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    final async = ref.watch(allocationTargetsProvider);

    // 从 provider 同步首次值到 draft；之后用户改 draft 不会被 provider stream 覆盖
    final loaded = async.valueOrNull;
    if (_draft == null && loaded != null) {
      _draft = Map<AssetCategory, int>.from(loaded);
      // 补齐缺类（理论上 onUpgrade 已 seed 全 7 类）
      for (final c in AssetCategory.values) {
        _draft!.putIfAbsent(c, () => 0);
      }
    }

    if (_draft == null) {
      return BeeScaffold(
        appBar: AppBar(title: Text(l10n.allocationTargetTitle)),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    final draft = _draft!;
    final total = draft.values.fold<int>(0, (a, b) => a + b);
    final overflow = total > 100;
    final saveEnabled = !overflow;

    return BeeScaffold(
      appBar: AppBar(
        titleSpacing: BeeSpacing.lg,
        title: Text(
          l10n.allocationTargetTitle,
          style: Theme.of(context).textTheme.titleLarge,
        ),
        actions: [
          IconButton(
            tooltip: l10n.allocationTargetReset,
            icon: const Icon(Icons.refresh),
            onPressed: () async {
              await ref
                  .read(allocationTargetRepositoryProvider)
                  .resetToDefault();
              setState(() {
                _draft = Map<AssetCategory, int>.from(
                  kDefaultAllocationTargets,
                );
              });
            },
          ),
          const SizedBox(width: BeeSpacing.xs),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(BeeSpacing.lg),
        children: [
          Text(
            l10n.allocationTargetSubtitle,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: colors.ink3,
                ),
          ),
          const SizedBox(height: BeeSpacing.lg),
          for (final c in AssetCategory.values)
            _CategoryRow(
              category: c,
              percentage: draft[c] ?? 0,
              onChanged: (v) =>
                  setState(() => draft[c] = v.round().clamp(0, 100)),
            ),
          const SizedBox(height: BeeSpacing.md),
          // 底部和值 + overflow hint
          Container(
            padding: const EdgeInsets.all(BeeSpacing.md),
            decoration: BoxDecoration(
              color: overflow
                  ? colors.red.withValues(alpha: 0.1)
                  : colors.surface2,
              borderRadius: BorderRadius.circular(BeeRadius.r2),
              border: Border.all(
                color: overflow ? colors.red : colors.border,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  overflow ? Icons.error_outline : Icons.check_circle_outline,
                  size: BeeIconSize.sm,
                  color: overflow ? colors.red : colors.gain,
                ),
                const SizedBox(width: BeeSpacing.sm),
                Expanded(
                  child: Text(
                    overflow
                        ? l10n.allocationTargetOverflow
                        : l10n.allocationTargetTotal('$total'),
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: overflow ? colors.red : colors.ink2,
                          fontWeight: FontWeight.w600,
                        ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
      bottomNavigationBar: SafeArea(
        top: false,
        child: Padding(
          padding: const EdgeInsets.all(BeeSpacing.lg),
          child: BeeButton(
            label: l10n.allocationTargetSave,
            fullWidth: true,
            onPressed: saveEnabled
                ? () async {
                    await ref
                        .read(allocationTargetRepositoryProvider)
                        .upsertAll(draft);
                    if (!context.mounted) return;
                    BeeToast.success(context, l10n.allocationTargetSaved);
                    Navigator.of(context).pop();
                  }
                : null,
          ),
        ),
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  final AssetCategory category;
  final int percentage;
  final ValueChanged<double> onChanged;
  const _CategoryRow({
    required this.category,
    required this.percentage,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: BeeSpacing.xs),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(
                  color: _categoryColor(category, colors),
                  borderRadius: BorderRadius.circular(3),
                ),
              ),
              const SizedBox(width: BeeSpacing.sm),
              Expanded(
                child: Text(
                  assetCategoryLabel(category, l10n),
                  style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                        color: colors.ink,
                        fontWeight: FontWeight.w600,
                      ),
                ),
              ),
              SizedBox(
                width: 52,
                child: Text(
                  '$percentage%',
                  textAlign: TextAlign.right,
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        color: colors.honey,
                        fontWeight: FontWeight.w700,
                      ),
                ),
              ),
            ],
          ),
          SliderTheme(
            data: SliderTheme.of(context).copyWith(
              trackHeight: 4,
              thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 9),
              overlayShape: const RoundSliderOverlayShape(overlayRadius: 18),
            ),
            child: Slider(
              value: percentage.toDouble(),
              min: 0,
              max: 100,
              divisions: 100,
              activeColor: _categoryColor(category, colors),
              inactiveColor: colors.surface3,
              onChanged: onChanged,
            ),
          ),
        ],
      ),
    );
  }
}

Color _categoryColor(AssetCategory c, BeeColors colors) {
  return switch (c) {
    AssetCategory.stock => colors.honey,
    AssetCategory.etf => colors.blue,
    AssetCategory.fund => colors.honeySoft,
    AssetCategory.crypto => colors.violet,
    AssetCategory.commodity => colors.honeyDeep,
    AssetCategory.cash => colors.green,
    AssetCategory.other => colors.ink3,
  };
}
