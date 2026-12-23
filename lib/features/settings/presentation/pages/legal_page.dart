// 用户协议 / 隐私 / 免责声明 汇总页。
//
// 点条目用系统浏览器打开 `Env.termsUrl` / `Env.privacyUrl`。打开失败（无浏览器
// 等极端场景）会把链接复制到剪贴板并弹 toast 兜底。

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../core/constants/env.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/bee_color_tokens.dart';
import '../../../../widgets/widgets.dart';

class LegalPage extends StatelessWidget {
  const LegalPage({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    // 跟随当前 locale：zh → /zh/{terms,privacy}，en → /{terms,privacy}
    final lang = Localizations.localeOf(context).languageCode;
    return BeeScaffold(
      appBar: AppBar(
        title: Text(
          l10n.settingsLegal,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(BeeSpacing.lg),
        children: [
          _Section(title: l10n.legalDisclaimerTitle, body: l10n.legalBody),
          const SizedBox(height: BeeSpacing.lg),
          _LinkTile(
            title: l10n.legalTermsTitle,
            url: Env.termsUrl(lang),
            color: colors.blue,
          ),
          _LinkTile(
            title: l10n.legalPrivacyTitle,
            url: Env.privacyUrl(lang),
            color: colors.violet,
          ),
        ],
      ),
    );
  }
}

class _Section extends StatelessWidget {
  final String title;
  final String body;
  const _Section({required this.title, required this.body});

  @override
  Widget build(BuildContext context) {
    final colors = context.beeColors;
    return Container(
      padding: const EdgeInsets.all(BeeSpacing.lg),
      decoration: BoxDecoration(
        color: colors.surface2,
        borderRadius: BorderRadius.circular(BeeRadius.r2),
        border: Border.all(color: colors.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: BeeSpacing.sm),
          Text(
            body,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: colors.ink2, height: 1.55),
          ),
        ],
      ),
    );
  }
}

class _LinkTile extends StatelessWidget {
  final String title;
  final String url;
  final Color color;
  const _LinkTile({
    required this.title,
    required this.url,
    required this.color,
  });

  Future<void> _open(BuildContext context) async {
    final l10n = AppLocalizations.of(context);
    final uri = Uri.parse(url);
    bool ok;
    try {
      ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      ok = false;
    }
    if (!ok && context.mounted) {
      await Clipboard.setData(ClipboardData(text: url));
      if (context.mounted) {
        BeeToast.show(context, l10n.linkCopiedToClipboard(url));
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.beeColors;
    return InkWell(
      borderRadius: BorderRadius.circular(BeeRadius.r2),
      onTap: () => _open(context),
      child: Padding(
        padding: const EdgeInsets.symmetric(
          vertical: BeeSpacing.sm,
          horizontal: BeeSpacing.xs,
        ),
        child: Row(
          children: [
            Container(
              width: 32,
              height: 32,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: color.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(BeeRadius.r2),
              ),
              child: Icon(
                Icons.open_in_new,
                size: BeeIconSize.sm,
                color: color,
              ),
            ),
            const SizedBox(width: BeeSpacing.md),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  const SizedBox(height: 2),
                  Text(
                    Env.stripScheme(url),
                    style: Theme.of(context)
                        .textTheme
                        .labelSmall
                        ?.copyWith(color: colors.ink4),
                  ),
                ],
              ),
            ),
            Icon(
              Icons.chevron_right,
              size: BeeIconSize.sm,
              color: colors.ink4,
            ),
          ],
        ),
      ),
    );
  }
}
