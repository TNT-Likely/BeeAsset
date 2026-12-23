// Settings 主屏 —— 对齐设计稿 screens-more.jsx § ScreenSettings。
//
// MVP 调整（对比设计稿）：
//   · Profile hero（原为"订阅状态"卡）已移除 —— 本 app 零账号、免费开源，
//     没有需要展示的账号 / 订阅状态
//   · 智能 / 账户 / 登出 三个 section 移除（MVP 没有 AI / 账号系统）
//   · 保留：偏好 / 数据 / 帮助 / 关于 四个 section

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:package_info_plus/package_info_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/router/routes.dart';
import '../../../../core/constants/env.dart';
import '../../../../core/debug/debug_actions.dart';
import '../../../../core/utils/gateway_url.dart';
import '../../../../core/utils/currency_picker.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../theme/accent_palettes.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/bee_color_tokens.dart';
import '../../../../theme/price_color_scheme.dart';
import '../../../../services/applock/applock_providers.dart';
import '../../../../services/price/price_providers.dart';
import '../../../../theme/theme_providers.dart';
import '../../../../widgets/widgets.dart';
import '../../../dashboard/providers/dashboard_providers.dart';
import '../widgets/picker_sheet.dart';
import '../widgets/settings_tile.dart';

class SettingsPage extends ConsumerWidget {
  const SettingsPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;

    final themeMode = ref.watch(themeModeProvider);
    final palette = ref.watch(accentPaletteProvider);
    final language = ref.watch(languageProvider);
    final baseCcy = ref.watch(baseCurrencyProvider);
    final priceScheme = ref.watch(priceColorSchemeProvider);
    final hidden = ref.watch(hideAmountsProvider);
    final gateway = ref.watch(quoteGatewayUrlProvider);
    final gatewayInUse = ref.watch(effectiveQuoteGatewayUrlProvider);

    return BeeScaffold(
      appBar: AppBar(toolbarHeight: 0),
      body: ListView(
        padding: const EdgeInsets.only(top: 8, bottom: BeeSpacing.xxl),
        children: [
          // ─── 大标题 ───
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 16),
            child: Text(
              l10n.screenSettings,
              style: Theme.of(context)
                  .textTheme
                  .displayMedium
                  ?.copyWith(height: 1.1),
            ),
          ),

          // ─── 偏好 ───
          SettingsSection(
            title: l10n.settingsSectionPrefs,
            children: [
              SettingsRow(
                icon: Icons.dark_mode_outlined,
                iconTint: colors.violet,
                title: l10n.settingsTheme,
                detail: _themeLabel(themeMode, l10n),
                onTap: () => _pickTheme(context, ref, themeMode),
              ),
              SettingsRow(
                icon: Icons.language_outlined,
                iconTint: colors.blue,
                title: l10n.settingsLanguage,
                detail: _languageLabel(language, l10n),
                onTap: () => _pickLanguage(context, ref, language),
              ),
              SettingsRow(
                icon: Icons.monetization_on_outlined,
                iconTint: colors.honey,
                title: l10n.settingsBaseCurrency,
                detail: baseCcy,
                onTap: () => _pickBaseCurrency(context, ref, baseCcy),
              ),
              SettingsRow(
                icon: Icons.swap_vert_outlined,
                iconTint: colors.red,
                title: l10n.settingsPriceColor,
                detail: _priceSchemeLabel(priceScheme, l10n),
                onTap: () => _pickPriceScheme(context, ref, priceScheme),
              ),
              SettingsRow(
                icon: Icons.palette_outlined,
                iconTint: palette.primary,
                title: l10n.settingsAccent,
                detail: _accentLabel(palette, l10n),
                onTap: () => _pickAccent(context, ref, palette),
              ),
              SettingsRow(
                icon: Icons.visibility_off_outlined,
                iconTint: colors.honey,
                title: l10n.settingsPrivacyHide,
                toggle: hidden,
                onToggle: (v) =>
                    ref.read(hideAmountsProvider.notifier).state = v,
              ),
              SettingsRow(
                icon: Icons.notifications_outlined,
                iconTint: colors.blue,
                title: l10n.settingsNotifications,
                onTap: () => context.pushNamed(AppRoutes.nNotifications),
              ),
            ],
          ),

          // ─── 数据 ───
          //
          // 备份导出 / 导入 / App Lock 全部免费可用（曾为 Pro 专属，随项目
          // 转为免费开源解除门禁）。
          SettingsSection(
            title: l10n.settingsSectionData,
            children: [
              // 删除"分析"快捷入口：底部 nav 已有 Analytics tab，重复
              SettingsRow(
                icon: Icons.ios_share_outlined,
                iconTint: colors.green,
                title: l10n.settingsBackupExport,
                onTap: () => context.pushNamed(AppRoutes.nBackupExport),
              ),
              SettingsRow(
                icon: Icons.download_outlined,
                iconTint: colors.violet,
                title: l10n.settingsBackupImport,
                onTap: () => context.pushNamed(AppRoutes.nBackupImport),
              ),
              // App Lock：toggle 写 SettingsRepository.setAppLockEnabled。
              SettingsRow(
                icon: Icons.lock_outline,
                iconTint: colors.pink,
                title: l10n.settingsAppLock,
                subtitle: l10n.settingsAppLockHint,
                toggle: ref.watch(appLockEnabledProvider),
                onToggle: (v) async {
                  // 开启：跳 PinSetupPage 让用户设 4 位 PIN，成功才真 enable
                  // 关闭：跳 PinVerifyPage 验证 PIN，成功才真 disable
                  // 这俩页面内部自己调 controller.setEnabled()
                  if (v) {
                    await context.pushNamed(AppRoutes.nPinSetup);
                  } else {
                    await context.pushNamed(AppRoutes.nPinVerify);
                  }
                },
              ),
              SettingsRow(
                icon: Icons.hub_outlined,
                iconTint: colors.blue,
                title: l10n.settingsQuoteGateway,
                subtitle: gateway == null
                    ? l10n.settingsQuoteGatewayOfficial
                    : l10n.settingsQuoteGatewayCustom(
                        gatewayDisplayHost(gatewayInUse),
                      ),
                onTap: () => context.pushNamed(AppRoutes.nQuoteGateway),
              ),
            ],
          ),

          // ─── 帮助 ───
          SettingsSection(
            title: l10n.settingsSectionHelp,
            children: [
              SettingsRow(
                icon: Icons.help_outline,
                iconTint: colors.blue,
                title: l10n.settingsHelpFeedback,
                onTap: () => _launchSupportEmail(context, l10n),
              ),
              // 「最近更新」入口移除：app 内不维护 changelog（占位无内容），
              // App Store / Google Play 的版本记录已经覆盖这个需求。
              SettingsRow(
                icon: Icons.policy_outlined,
                iconTint: colors.ink3,
                title: l10n.settingsLegal,
                onTap: () => context.pushNamed(AppRoutes.nLegal),
              ),
            ],
          ),

          // ─── 关于 ───
          SettingsSection(
            title: l10n.settingsSectionAbout,
            children: [
              SettingsRow(
                icon: Icons.code_outlined,
                iconTint: colors.honey,
                title: l10n.settingsOpenSource,
                subtitle: l10n.settingsOpenSourceSubtitle,
                onTap: () => launchExternalLink(context, Env.repoUrl),
              ),
            ],
          ),

          // ─── 底部版本 ───
          //
          // 真实读 pubspec.yaml 的 version + build number（package_info_plus）。
          // 不再硬编码，避免 CI 升 build 号时和 app 内显示不一致。
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 20),
            child: Center(child: _AppVersionFooter()),
          ),

          // ─── Debug 入口(只在 kDebugMode 显示)───
          //
          // 之前在 dashboard 顶栏右上,截图时反复要藏。改放设置页最底,
          // 不影响商店截图。Production build kDebugMode=false 自动消失。
          if (kDebugMode)
            Padding(
              padding: const EdgeInsets.only(bottom: 20),
              child: Center(
                child: _DebugMenuButton(l10n: l10n, ref: ref),
              ),
            ),
        ],
      ),
    );
  }

  // ─── labels ───

  String _accentLabel(BeeAccentPalette p, AppLocalizations l10n) {
    return switch (p.id) {
      BeeAccent.honey => l10n.settingsAccentHoney,
      BeeAccent.green => l10n.settingsAccentGreen,
      BeeAccent.violet => l10n.settingsAccentViolet,
      BeeAccent.blue => l10n.settingsAccentBlue,
      BeeAccent.pink => l10n.settingsAccentPink,
    };
  }

  String _priceSchemeLabel(PriceColorScheme s, AppLocalizations l10n) =>
      switch (s) {
        PriceColorScheme.followLocale => l10n.settingsPriceColorFollow,
        PriceColorScheme.redUpGreenDown => l10n.settingsPriceColorRedUp,
        PriceColorScheme.greenUpRedDown => l10n.settingsPriceColorGreenUp,
      };

  String _languageLabel(String raw, AppLocalizations l10n) => switch (raw) {
        'zh' => l10n.settingsLanguageZh,
        'en' => l10n.settingsLanguageEn,
        _ => l10n.settingsLanguageSystem,
      };

  // ─── pickers ───

  Future<void> _pickAccent(
    BuildContext ctx,
    WidgetRef ref,
    BeeAccentPalette current,
  ) async {
    final l10n = AppLocalizations.of(ctx);
    final chosen = await showPickerSheet<BeeAccentPalette>(
      context: ctx,
      title: l10n.settingsAccent,
      current: current,
      options: [
        for (final p in BeeAccentPalette.all)
          PickerOption(
            value: p,
            label: _accentLabel(p, l10n),
            trailing: Container(
              width: 18,
              height: 18,
              decoration: BoxDecoration(
                color: p.primary,
                shape: BoxShape.circle,
              ),
            ),
          ),
      ],
    );
    if (chosen != null) ref.read(accentPaletteProvider.notifier).set(chosen);
  }

  Future<void> _pickPriceScheme(
    BuildContext ctx,
    WidgetRef ref,
    PriceColorScheme current,
  ) async {
    final l10n = AppLocalizations.of(ctx);
    final chosen = await showPickerSheet<PriceColorScheme>(
      context: ctx,
      title: l10n.settingsPriceColor,
      current: current,
      options: [
        PickerOption(
          value: PriceColorScheme.followLocale,
          label: l10n.settingsPriceColorFollow,
        ),
        PickerOption(
          value: PriceColorScheme.redUpGreenDown,
          label: l10n.settingsPriceColorRedUp,
        ),
        PickerOption(
          value: PriceColorScheme.greenUpRedDown,
          label: l10n.settingsPriceColorGreenUp,
        ),
      ],
    );
    if (chosen != null) {
      ref.read(priceColorSchemeProvider.notifier).set(chosen);
    }
  }

  String _themeLabel(ThemeMode mode, AppLocalizations l10n) {
    return switch (mode) {
      ThemeMode.system => l10n.settingsThemeSystem,
      ThemeMode.light => l10n.settingsThemeLight,
      ThemeMode.dark => l10n.settingsThemeDark,
    };
  }

  Future<void> _pickTheme(
    BuildContext ctx,
    WidgetRef ref,
    ThemeMode current,
  ) async {
    final l10n = AppLocalizations.of(ctx);
    final chosen = await showPickerSheet<ThemeMode>(
      context: ctx,
      title: l10n.settingsTheme,
      current: current,
      options: [
        PickerOption(value: ThemeMode.system, label: l10n.settingsThemeSystem),
        PickerOption(value: ThemeMode.light, label: l10n.settingsThemeLight),
        PickerOption(value: ThemeMode.dark, label: l10n.settingsThemeDark),
      ],
    );
    if (chosen != null) ref.read(themeModeProvider.notifier).set(chosen);
  }

  Future<void> _pickLanguage(
    BuildContext ctx,
    WidgetRef ref,
    String current,
  ) async {
    final l10n = AppLocalizations.of(ctx);
    final chosen = await showPickerSheet<String>(
      context: ctx,
      title: l10n.settingsLanguage,
      current: current,
      options: [
        PickerOption(value: 'system', label: l10n.settingsLanguageSystem),
        PickerOption(value: 'zh', label: l10n.settingsLanguageZh),
        PickerOption(value: 'en', label: l10n.settingsLanguageEn),
      ],
    );
    if (chosen != null) ref.read(languageProvider.notifier).set(chosen);
  }

  Future<void> _pickBaseCurrency(
    BuildContext ctx,
    WidgetRef ref,
    String current,
  ) async {
    final l10n = AppLocalizations.of(ctx);
    final chosen = await pickCurrency(
      ctx,
      current: current,
      title: l10n.settingsBaseCurrency,
    );
    if (chosen != null) ref.read(baseCurrencyProvider.notifier).set(chosen);
  }
}

// _SubscriptionRow / _ProStatusHero 已随订阅体系一并移除（免费开源，无 Pro）。

/// 帮助与反馈 dialog —— 直接 mailto 在没配邮件 app 的设备上会弹 "no app to
/// handle this" 系统弹窗，体验很差。改成自定义 dialog：
///   · 顶部 honey 圆形邮件 icon
///   · 邮箱在 surface2 卡里 + 一键复制 chip
///   · 主操作 "打开邮件 app"（失败自动 fallback 复制）
///   · 次操作 "完成" 关闭
Future<void> _launchSupportEmail(
  BuildContext context,
  AppLocalizations l10n,
) async {
  const email = Env.supportEmail;
  final colors = context.beeColors;

  Future<void> copy(BuildContext c) async {
    await Clipboard.setData(const ClipboardData(text: email));
    if (c.mounted) {
      BeeToast.success(c, l10n.helpEmailCopiedToast(email));
    }
  }

  Future<void> openMail(BuildContext c) async {
    final mailto = Uri(
      scheme: 'mailto',
      path: email,
      queryParameters: {'subject': 'BeeAssets Feedback'},
    );
    bool ok;
    try {
      ok = await launchUrl(mailto, mode: LaunchMode.externalApplication);
    } catch (_) {
      ok = false;
    }
    if (!ok && c.mounted) await copy(c);
  }

  await showDialog<void>(
    context: context,
    builder: (ctx) => Dialog(
      backgroundColor: colors.surface,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(BeeRadius.r3),
      ),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          BeeSpacing.lg,
          BeeSpacing.xl,
          BeeSpacing.lg,
          BeeSpacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            // ── 顶部图标（蜂蜜色圆底 + mail icon）──
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: colors.honey.withValues(alpha: 0.16),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: Icon(
                Icons.mail_outline_rounded,
                size: 28,
                color: colors.honey,
              ),
            ),
            const SizedBox(height: BeeSpacing.md),
            Text(
              l10n.helpContactTitle,
              style: Theme.of(ctx).textTheme.titleLarge?.copyWith(
                    color: colors.ink,
                    fontWeight: FontWeight.w700,
                  ),
            ),
            const SizedBox(height: BeeSpacing.xs),
            Text(
              l10n.helpContactBody,
              textAlign: TextAlign.center,
              style: Theme.of(ctx).textTheme.bodySmall?.copyWith(
                    color: colors.ink2,
                    height: 1.5,
                  ),
            ),
            const SizedBox(height: BeeSpacing.lg),

            // ── 邮箱卡（点整块复制）──
            InkWell(
              borderRadius: BorderRadius.circular(BeeRadius.r2),
              onTap: () async {
                await copy(ctx);
              },
              child: Container(
                width: double.infinity,
                padding: const EdgeInsets.symmetric(
                  vertical: BeeSpacing.md,
                  horizontal: BeeSpacing.md,
                ),
                decoration: BoxDecoration(
                  color: colors.surface2,
                  borderRadius: BorderRadius.circular(BeeRadius.r2),
                  border: Border.all(color: colors.border),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.alternate_email,
                      size: BeeIconSize.sm,
                      color: colors.ink3,
                    ),
                    const SizedBox(width: BeeSpacing.sm),
                    // 邮箱优先占满一行；放不下「复制邮箱」时让它换到下一行（与邮箱左对齐）。
                    // 不能让邮箱自己去折行：常见宽度的手机上它会被从中间断开
                    // （sunxiaoyes@outlo / ok.com），而这个地址是整张卡里唯一要读的内容。
                    Expanded(
                      child: Wrap(
                        crossAxisAlignment: WrapCrossAlignment.center,
                        runSpacing: BeeSpacing.xs,
                        children: [
                          const SelectableText(
                            email,
                            style: TextStyle(
                              fontFamily: 'Menlo',
                              fontWeight: FontWeight.w600,
                              letterSpacing: 0.2,
                            ),
                          ),
                          const SizedBox(width: BeeSpacing.sm),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: BeeSpacing.sm,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: colors.honey.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(BeeRadius.r1),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.copy_rounded,
                                  size: 14,
                                  color: colors.honey,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  l10n.helpCopyEmail,
                                  style: Theme.of(ctx)
                                      .textTheme
                                      .labelSmall
                                      ?.copyWith(
                                        color: colors.honey,
                                        fontWeight: FontWeight.w600,
                                      ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: BeeSpacing.lg),

            // ── 操作按钮 ──
            // 放得下时左右并排（取消 : 主操作 = 1 : 2）；窄屏或系统大字号下放不下时
            // 上下堆叠、各占整行。按固定比例分宽度的话，主操作的图标和文字会溢出按钮
            // （英文界面在 360–393 宽的 Android 上尤其明显）。
            _HelpDialogActions(
              cancelLabel: l10n.commonCancel,
              primaryLabel: l10n.helpOpenMail,
              onCancel: () => Navigator.pop(ctx),
              onPrimary: () async {
                Navigator.pop(ctx);
                await openMail(context);
              },
            ),
          ],
        ),
      ),
    ),
  );
}

/// 底部 app 版本号 footer。运行时从 PackageInfo 读，和 pubspec.yaml + CI 升的
/// build 号自动一致，不会再出现 app 内显示 0.1.0 但 CI 实际打的是 0.1.0+5 的错位。
///
/// （原先长按版本号会弹 RevenueCat appUserID 诊断框；订阅体系移除后一并删除。）
class _AppVersionFooter extends StatelessWidget {
  const _AppVersionFooter();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    return FutureBuilder<PackageInfo>(
      future: PackageInfo.fromPlatform(),
      builder: (_, snapshot) {
        // 只显示用户友好的语义化版本号（如 0.1.0），不带 buildNumber
        // —— buildNumber 是给商店/CI 用的，用户看了反而困惑
        final version = snapshot.data?.version ?? '—';
        return Text(
          l10n.settingsAboutFooter(version),
          style: TextStyle(fontSize: 11, color: colors.ink4),
        );
      },
    );
  }
}

/// 设置页底部的 debug 菜单按钮。kDebugMode-only;不影响商店截图。
class _DebugMenuButton extends StatelessWidget {
  const _DebugMenuButton({required this.l10n, required this.ref});

  final AppLocalizations l10n;
  final WidgetRef ref;

  @override
  Widget build(BuildContext context) {
    final colors = context.beeColors;
    return PopupMenuButton<DebugAction>(
      tooltip: 'Debug',
      onSelected: (a) => runDebugAction(context, ref, a, l10n),
      itemBuilder: (_) => [
        PopupMenuItem(
          value: DebugAction.seed,
          child: Text(l10n.debugSeedDemo),
        ),
        PopupMenuItem(
          value: DebugAction.clear,
          child: Text(l10n.debugClearAll),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: DebugAction.testNotifDaily,
          child: Text('🔔 Test 每日汇总'),
        ),
        const PopupMenuItem(
          value: DebugAction.testNotifWeekly,
          child: Text('🔔 Test 周报'),
        ),
        const PopupMenuItem(
          value: DebugAction.testNotifMove,
          child: Text('🔔 Test 波动提醒'),
        ),
        const PopupMenuDivider(),
        const PopupMenuItem(
          value: DebugAction.cacheInspector,
          child: Text('Cache Inspector'),
        ),
      ],
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: BeeSpacing.md,
          vertical: BeeSpacing.xs,
        ),
        decoration: BoxDecoration(
          color: colors.surface2,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: colors.border),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.bug_report_outlined, size: 14, color: colors.ink4),
            const SizedBox(width: 6),
            Text(
              'Debug menu',
              style: TextStyle(fontSize: 11, color: colors.ink4),
            ),
          ],
        ),
      ),
    );
  }
}

/// 「帮助与反馈」对话框底部的两个按钮。
///
/// 放得下时左右并排，宽度按 取消 : 主操作 = 1 : 2 分；放不下（窄屏、长文案、
/// 系统大字号）时上下堆叠、各占整行，主操作在上。
/// 是否放得下按两个按钮各自需要的内容宽度判断，而不是按屏宽：各语言文案长短不同。
class _HelpDialogActions extends StatelessWidget {
  const _HelpDialogActions({
    required this.cancelLabel,
    required this.primaryLabel,
    required this.onCancel,
    required this.onPrimary,
  });

  final String cancelLabel;
  final String primaryLabel;
  final VoidCallback onCancel;
  final VoidCallback onPrimary;

  /// 一个 BeeButton 不溢出时需要的宽度：文字 + 左右内边距（+ 图标与间距、
  /// 次级变体的描边）。内边距和图标尺寸与 BeeButton 的实现保持一致。
  static double _neededWidth(
    BuildContext context,
    String label, {
    bool icon = false,
    bool outlined = false,
  }) {
    final painter = TextPainter(
      text: TextSpan(
        text: label,
        style: Theme.of(context).textTheme.titleMedium,
      ),
      maxLines: 1,
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final textWidth = painter.width;
    painter.dispose();
    return textWidth +
        BeeSpacing.xl * 2 +
        (icon ? BeeIconSize.md + BeeSpacing.sm : 0) +
        (outlined ? 2 : 0);
  }

  @override
  Widget build(BuildContext context) {
    final cancel = BeeButton(
      label: cancelLabel,
      variant: BeeButtonVariant.secondary,
      fullWidth: true,
      onPressed: onCancel,
    );
    final primary = BeeButton(
      label: primaryLabel,
      icon: Icons.send_rounded,
      fullWidth: true,
      onPressed: onPrimary,
    );

    return LayoutBuilder(
      builder: (context, constraints) {
        // 并排时宽度是按 1 : 2 硬分的，所以要看各自分到的那一份够不够，
        // 而不是两个加起来够不够
        final shareable = constraints.maxWidth - BeeSpacing.sm;
        final sideBySide = shareable / 3 >=
                _neededWidth(context, cancelLabel, outlined: true) &&
            shareable * 2 / 3 >=
                _neededWidth(context, primaryLabel, icon: true);
        if (sideBySide) {
          return Row(
            children: [
              Expanded(child: cancel),
              const SizedBox(width: BeeSpacing.sm),
              Expanded(flex: 2, child: primary),
            ],
          );
        }
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            primary,
            const SizedBox(height: BeeSpacing.sm),
            cancel,
          ],
        );
      },
    );
  }
}
