// Onboarding 4 屏主容器：3 屏介绍 + 1 屏偏好（语言 / 主题 / 基准货币）。
// PageView + 底部指示器 + 跳过 / 下一步按钮。

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/router/routes.dart';
import '../../../../core/constants/notification_kinds.dart';
import '../../../../data/providers.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../services/notifications/notification_providers.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/bee_color_tokens.dart';
import '../../../../widgets/widgets.dart';
import '../../providers/onboarding_provider.dart';
import '../widgets/onboarding_preference_slide.dart';
import '../widgets/onboarding_slide.dart';

class OnboardingPage extends ConsumerStatefulWidget {
  const OnboardingPage({super.key});

  @override
  ConsumerState<OnboardingPage> createState() => _OnboardingPageState();
}

class _OnboardingPageState extends ConsumerState<OnboardingPage> {
  final _controller = PageController();
  int _index = 0;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;

    // 偏好设置放第 1 屏：用户第一秒就能选语言，后续 3 屏介绍以母语展示。
    // 主题 / 基准货币也在第 1 屏选完，整个 onboarding 体验最友好。
    final slides = <Widget>[
      const OnboardingPreferenceSlide(),
      OnboardingSlide(
        tint: colors.honey,
        title: l10n.onboardingSlide1Title,
        subtitle: l10n.onboardingSlide1Subtitle,
        logo: const BeeLogoMark(size: BeeIconSize.xxl),
      ),
      OnboardingSlide(
        tint: colors.violet,
        title: l10n.onboardingSlide2Title,
        subtitle: l10n.onboardingSlide2Subtitle,
        icon: Icons.account_balance_outlined,
      ),
      OnboardingSlide(
        tint: colors.green,
        title: l10n.onboardingSlide3Title,
        subtitle: l10n.onboardingSlide3Subtitle,
        icon: Icons.lock_outline,
      ),
    ];

    final isLast = _index == slides.length - 1;

    return BeeScaffold(
      body: Column(
        children: [
          // 顶部"跳过"
          Align(
            alignment: Alignment.centerRight,
            child: Padding(
              padding: const EdgeInsets.only(
                right: BeeSpacing.md,
                top: BeeSpacing.md,
              ),
              child: TextButton(
                onPressed: _finish,
                child: Text(l10n.actionSkip),
              ),
            ),
          ),

          // 3 屏 PageView
          Expanded(
            child: PageView.builder(
              controller: _controller,
              itemCount: slides.length,
              onPageChanged: (i) => setState(() => _index = i),
              itemBuilder: (_, i) => slides[i],
            ),
          ),

          // 页面指示器
          Padding(
            padding: const EdgeInsets.symmetric(vertical: BeeSpacing.md),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(slides.length, (i) {
                final active = i == _index;
                return AnimatedContainer(
                  duration: BeeMotion.fast,
                  margin: const EdgeInsets.symmetric(
                    horizontal: BeeSpacing.xs,
                  ),
                  width: active ? BeeSpacing.xl : BeeSpacing.sm,
                  height: BeeSpacing.sm,
                  decoration: BoxDecoration(
                    color: active ? colors.honey : colors.border,
                    borderRadius: BorderRadius.circular(BeeRadius.r1 / 2),
                  ),
                );
              }),
            ),
          ),

          // 底部主按钮
          Padding(
            padding: const EdgeInsets.fromLTRB(
              BeeSpacing.xl,
              0,
              BeeSpacing.xl,
              BeeSpacing.xxl,
            ),
            child: BeeButton(
              label: isLast ? l10n.actionGetStarted : l10n.actionNext,
              fullWidth: true,
              onPressed: isLast
                  ? _finish
                  : () => _controller.nextPage(
                        duration: BeeMotion.normal,
                        curve: BeeMotion.ease,
                      ),
            ),
          ),
        ],
      ),
    );
  }

  Future<void> _finish() async {
    // 引导内请求通知权限（判决实验的回访钩子）；授予则默认开每日汇总，
    // 让新装用户立即有回访钩子（波动/周报仍需去设置里手动开）。
    // 必须在 complete() 之前 await —— complete() 会触发 redirect 跳走本页。
    try {
      final granted =
          await ref.read(notificationServiceProvider).requestPermission();
      if (granted) {
        await ref
            .read(notificationRepositoryProvider)
            .upsert(NotificationKind.dailySummary, enabled: true);
      }
    } catch (_) {
      // 权限失败不阻断引导完成
    }
    await ref.read(onboardingCompletedProvider.notifier).complete();
    // go_router 的 redirect 会侦测到 onboardingCompleted=true 把路由转到 Dashboard；
    // 这里显式 go('/') 让跳转立即发生而不等下次路由变化。
    if (mounted) context.goNamed(AppRoutes.nDashboard);
  }
}
