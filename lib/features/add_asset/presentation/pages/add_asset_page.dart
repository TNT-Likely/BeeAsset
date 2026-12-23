// AddAsset 主页 —— 三步流程：类别 → 搜索（可跳过）→ 手填 form。
// 每次进页自动 reset notifier，避免上次的步骤 / 字段残留下次打开时看到。

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/routes.dart';
import '../../../../core/enums/asset_category.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/bee_color_tokens.dart';
import '../../../../widgets/widgets.dart';
import '../../providers/add_asset_provider.dart';
import '../widgets/amount_screen.dart';
import '../widgets/category_grid.dart';
import '../widgets/confirm_screen.dart';
import '../widgets/search_screen.dart';

class AddAssetPage extends ConsumerStatefulWidget {
  const AddAssetPage({super.key});

  @override
  ConsumerState<AddAssetPage> createState() => _AddAssetPageState();
}

class _AddAssetPageState extends ConsumerState<AddAssetPage> {
  @override
  void initState() {
    super.initState();
    // 入页就清上一轮残留。WidgetsBinding.addPostFrameCallback 避免在 build
    // 中途改 state 触发 assert。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) ref.read(addAssetProvider.notifier).reset();
    });
  }

  String _titleFor(
    AddAssetStep step,
    AddAssetState s,
    AppLocalizations l10n,
  ) {
    switch (step) {
      case AddAssetStep.confirm:
        return l10n.addAssetConfirmTitle;
      case AddAssetStep.form:
        // 金额步的标题 "{action} · {symbol}"，按类目定不同动词
        if (s.category == null || s.symbol.isEmpty) {
          return l10n.screenAddAsset;
        }
        final action = switch (s.category!) {
          AssetCategory.cash => l10n.addAssetActionDeposit,
          AssetCategory.other => l10n.addAssetActionAdd,
          _ => l10n.addAssetActionBuy,
        };
        return l10n.addAssetAmountHeader(action, s.symbol);
      default:
        return l10n.screenAddAsset;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    final state = ref.watch(addAssetProvider);
    final step = state.step;

    return BeeScaffold(
      appBar: AppBar(
        leading: IconButton(
          icon: Icon(
            step == AddAssetStep.category
                ? Icons.close
                : Icons.arrow_back_ios_new,
            color: colors.ink2,
            size: BeeIconSize.md,
          ),
          onPressed: () {
            if (step == AddAssetStep.category) {
              ref.read(addAssetProvider.notifier).reset();
              Navigator.of(context).pop();
            } else {
              ref.read(addAssetProvider.notifier).back();
            }
          },
        ),
        title: Text(
          _titleFor(step, state, l10n),
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      body: switch (step) {
        AddAssetStep.category => const CategoryGrid(),
        AddAssetStep.search => const SearchScreen(),
        AddAssetStep.form => const AmountScreen(),
        AddAssetStep.confirm => ConfirmScreen(
            onSubmitted: () {
              BeeToast.success(context, l10n.addAssetSubmitSuccess);
              context.goNamed(AppRoutes.nHoldings);
            },
          ),
      },
    );
  }
}
