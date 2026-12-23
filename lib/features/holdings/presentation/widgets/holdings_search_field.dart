// Holdings 顶部搜索输入框。连到 holdingsQueryProvider；扫描图标占位（W2 智能导入时实装）。

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/bee_color_tokens.dart';
import '../../providers/holdings_providers.dart';

class HoldingsSearchField extends ConsumerStatefulWidget {
  const HoldingsSearchField({super.key});

  @override
  ConsumerState<HoldingsSearchField> createState() =>
      _HoldingsSearchFieldState();
}

class _HoldingsSearchFieldState extends ConsumerState<HoldingsSearchField> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    _controller = TextEditingController(text: ref.read(holdingsQueryProvider));
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: BeeSpacing.md,
        vertical: BeeSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: colors.surface2,
        borderRadius: BorderRadius.circular(BeeRadius.r2),
        border: Border.all(color: colors.border),
      ),
      child: Row(
        children: [
          Icon(Icons.search, size: BeeIconSize.sm, color: colors.ink3),
          const SizedBox(width: BeeSpacing.sm),
          Expanded(
            child: TextField(
              controller: _controller,
              onChanged: (v) =>
                  ref.read(holdingsQueryProvider.notifier).state = v,
              decoration: InputDecoration(
                hintText: l10n.holdingsSearchHint,
                hintStyle: Theme.of(context)
                    .textTheme
                    .bodyMedium
                    ?.copyWith(color: colors.ink3),
                border: InputBorder.none,
                enabledBorder: InputBorder.none,
                focusedBorder: InputBorder.none,
                isDense: true,
                contentPadding: EdgeInsets.zero,
                filled: false,
              ),
              style: Theme.of(context)
                  .textTheme
                  .bodyMedium
                  ?.copyWith(color: colors.ink),
            ),
          ),
          if (_controller.text.isNotEmpty)
            GestureDetector(
              onTap: () {
                _controller.clear();
                ref.read(holdingsQueryProvider.notifier).state = '';
              },
              child: Icon(
                Icons.close,
                size: BeeIconSize.sm,
                color: colors.ink3,
              ),
            ),
        ],
      ),
    );
  }
}
