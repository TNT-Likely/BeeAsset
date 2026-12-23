// 删除资产确认对话框 + 执行。
//
// 调用方：
//   - HoldingsPage Dismissible swipe-to-delete confirmDismiss 回调
//
// 语义：软删不做，级联 cascade 删 asset 行 + 所有 transactions（schema 已配）。
// 成功后 invalidate portfolioHoldingsProvider；若传 onDeleted 回调，让页面决定
// 是否 pop（详情页需要 pop，列表页不用）。

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/enums/asset_category.dart';
import '../../../../data/cleanup/data_cleanup_service.dart';
import '../../../../data/providers.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/bee_color_tokens.dart';
import '../../../../widgets/widgets.dart';

/// 弹确认 dialog；用户点"删除"后真正执行。返回 true 表示删除成功。
Future<bool> confirmDeleteAsset(
  BuildContext context,
  WidgetRef ref, {
  required int assetId,
  required String symbol,
  required AssetCategory category,
}) async {
  final l10n = AppLocalizations.of(context);
  final colors = context.beeColors;
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (ctx) => AlertDialog(
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(BeeRadius.r3),
      ),
      title: Text(
        l10n.holdingsDeleteTitle,
        style: Theme.of(ctx).textTheme.titleMedium?.copyWith(
              color: colors.ink,
              fontWeight: FontWeight.w700,
            ),
      ),
      content: Text(
        l10n.holdingsDeleteSubtitle(symbol),
        style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
              color: colors.ink2,
              height: 1.5,
            ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(false),
          child: Text(
            l10n.commonCancel,
            style: TextStyle(color: colors.ink2),
          ),
        ),
        TextButton(
          onPressed: () => Navigator.of(ctx).pop(true),
          child: Text(
            l10n.commonDelete,
            style: TextStyle(
              color: colors.red,
              fontWeight: FontWeight.w700,
            ),
          ),
        ),
      ],
    ),
  );
  if (confirmed != true || !context.mounted) return false;

  try {
    await ref.read(assetRepositoryProvider).delete(assetId);
    // 清掉 quote/history/trend cache + invalidate 一票 dashboard provider
    await ref.read(dataCleanupServiceProvider).afterAssetDeleted(
          symbol: symbol,
          category: category,
        );
    if (context.mounted) {
      BeeToast.success(context, l10n.holdingsDeleteSuccess);
    }
    return true;
  } catch (_) {
    if (context.mounted) {
      BeeToast.error(context, l10n.holdingsDeleteFailed);
    }
    return false;
  }
}
