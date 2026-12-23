// Onboarding 第 4 屏：让用户选语言 / 主题 / 基准货币。
//
// 设计取舍：
//   · 不放在每屏底部 picker 而是单独一屏，避免前 3 屏视觉打架
//   · 选项点击立即生效（写 SettingsRepository），不等"开始使用"才提交
//     —— 这样用户能立即看到 app 跟着切到对应语言/主题
//   · 基准货币只放 6 种最常见的 chip（CNY/USD/HKD/EUR/JPY/GBP），其他
//     货币用户后续自己进 Settings 翻
//
// 不在这屏放：涨跌色（默认 follow_locale 已经够好）/ 主色调（默认 honey 是品牌色）
// /accent palette 等。MVP 阶段 onboarding 不要太长，3 个核心偏好就够。

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/bee_color_tokens.dart';
import '../../../../theme/theme_providers.dart';

class OnboardingPreferenceSlide extends ConsumerStatefulWidget {
  const OnboardingPreferenceSlide({super.key});

  static const _commonCurrencies = ['CNY', 'USD', 'HKD', 'EUR', 'JPY', 'GBP'];

  @override
  ConsumerState<OnboardingPreferenceSlide> createState() =>
      _OnboardingPreferenceSlideState();
}

class _OnboardingPreferenceSlideState
    extends ConsumerState<OnboardingPreferenceSlide> {
  @override
  void initState() {
    super.initState();
    // dev 老用户 schema 升级前 settings 持久化的 language='zh'，schema 已改
    // 默认 'en'。onboarding 阶段强制对齐到 'en'，让用户第一次看到的就是
    // 英文（设计稿默认）；用户可在本屏点击切换其他语言。
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted) return;
      final lang = ref.read(languageProvider);
      if (lang == 'zh' || lang == 'system') {
        // 仅 dev 期 / 升级期触发；新装用户走 schema default='en' 不进这分支
        ref.read(languageProvider.notifier).set('en');
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    final lang = ref.watch(languageProvider);
    final mode = ref.watch(themeModeProvider);
    final base = ref.watch(baseCurrencyProvider);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: BeeSpacing.lg),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Icon(Icons.tune, size: BeeIconSize.xxl, color: colors.honey),
          const SizedBox(height: BeeSpacing.lg),
          Text(
            l10n.onboardingPrefsTitle,
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: colors.ink,
                ),
          ),
          const SizedBox(height: BeeSpacing.xs),
          Text(
            l10n.onboardingPrefsSubtitle,
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 13, color: colors.ink3, height: 1.4),
          ),
          const SizedBox(height: BeeSpacing.xl),

          // ── Language ──
          _SectionLabel(text: l10n.onboardingPrefsLanguage),
          const SizedBox(height: BeeSpacing.xs),
          _ChipRow<String>(
            options: [
              ('en', 'English'),
              ('zh', '中文'),
              ('system', l10n.settingsLanguageSystem),
            ],
            selected: lang,
            onSelect: (v) => ref.read(languageProvider.notifier).set(v),
          ),
          const SizedBox(height: BeeSpacing.lg),

          // ── Theme ──
          _SectionLabel(text: l10n.onboardingPrefsTheme),
          const SizedBox(height: BeeSpacing.xs),
          _ChipRow<ThemeMode>(
            options: [
              (ThemeMode.system, l10n.settingsThemeSystem),
              (ThemeMode.light, l10n.settingsThemeLight),
              (ThemeMode.dark, l10n.settingsThemeDark),
            ],
            selected: mode,
            onSelect: (v) => ref.read(themeModeProvider.notifier).set(v),
          ),
          const SizedBox(height: BeeSpacing.lg),

          // ── Base currency ──
          _SectionLabel(text: l10n.onboardingPrefsBaseCurrency),
          const SizedBox(height: BeeSpacing.xs),
          _ChipRow<String>(
            options: [
              for (final c in OnboardingPreferenceSlide._commonCurrencies)
                (c, c),
            ],
            selected: OnboardingPreferenceSlide._commonCurrencies.contains(base)
                ? base
                : 'CNY',
            onSelect: (v) => ref.read(baseCurrencyProvider.notifier).set(v),
          ),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel({required this.text});
  final String text;

  @override
  Widget build(BuildContext context) {
    final colors = context.beeColors;
    return Text(
      text,
      style: TextStyle(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        color: colors.ink3,
        letterSpacing: 0.6,
      ),
    );
  }
}

class _ChipRow<T> extends StatelessWidget {
  const _ChipRow({
    required this.options,
    required this.selected,
    required this.onSelect,
  });

  final List<(T, String)> options;
  final T selected;
  final ValueChanged<T> onSelect;

  @override
  Widget build(BuildContext context) {
    final colors = context.beeColors;
    return Wrap(
      spacing: BeeSpacing.xs,
      runSpacing: BeeSpacing.xs,
      children: [
        for (final (val, label) in options)
          GestureDetector(
            onTap: () => onSelect(val),
            child: AnimatedContainer(
              duration: BeeMotion.fast,
              padding: const EdgeInsets.symmetric(
                horizontal: BeeSpacing.md,
                vertical: BeeSpacing.xs,
              ),
              decoration: BoxDecoration(
                color: selected == val
                    ? colors.honey.withValues(alpha: 0.18)
                    : colors.surface2,
                borderRadius: BorderRadius.circular(BeeRadius.r5),
                border: Border.all(
                  color: selected == val ? colors.honey : colors.border,
                ),
              ),
              child: Text(
                label,
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: selected == val ? colors.honeyDeep : colors.ink2,
                ),
              ),
            ),
          ),
      ],
    );
  }
}
