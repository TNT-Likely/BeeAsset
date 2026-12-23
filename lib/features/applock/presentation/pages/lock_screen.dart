// LockScreen —— 视觉对齐 Asset (4)/screens-auth.jsx 的 Login 屏。
//
// 降级路线（按设备能力静态决定，不基于失败次数）：
//   · Face ID 设备 → _BiometricUnlockView 圆按钮（face icon）
//   · 指纹设备（iOS Touch ID / Android）→ _BiometricUnlockView 圆按钮（fingerprint icon）
//   · 没生物识别 → _PinUnlockView 4 圆点 + 数字键盘
//
// 生物识别失败/取消 → 留在本视图，用户点圆按钮重试（不会自动切到 PIN）；
// 用户可以主动点「使用 PIN 解锁」切换。
//
// 布局：上下两段（hero / 解锁区）排在一列里，而不是把解锁区浮在 hero 上面。
// 两者互相不知道对方多高时，约 380px 的 PIN 键盘在小屏上会盖住标语和摘要卡
// （375×667 上整张摘要卡被盖住；393×852 上「Enter PIN」压在摘要卡底部）。
// 现在按可用高度决定 hero 展示多少，放不下时 hero 内部可以滚动，永远不会重叠。

import 'dart:math' as math;
import 'dart:ui' as ui;

import 'package:decimal/decimal.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/utils/currency_symbol.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../services/applock/applock_providers.dart';
import '../../../../services/applock/applock_service.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/bee_color_tokens.dart';
import '../../../../theme/theme_providers.dart';
import '../../../../widgets/widgets.dart';
import '../../../dashboard/providers/dashboard_providers.dart';

/// 可用高度（扣掉安全区）低于这个值算小屏（iPhone SE / 6 / 7 / 8 一类，
/// 约 647px）：收起摘要卡、收紧上下留白，给解锁区让空间。
const double _kCompactHeight = 720;

/// 小屏 + PIN 键盘时，可用高度再低于这个值就连标语也收起。
const double _kHideTaglineHeight = 670;

/// 常规屏的上下留白。
const double _kTopPad = 60;
const double _kBottomInset = 60;

class LockScreen extends ConsumerStatefulWidget {
  const LockScreen({super.key});

  @override
  ConsumerState<LockScreen> createState() => _LockScreenState();
}

class _LockScreenState extends ConsumerState<LockScreen> {
  /// 用户在生物识别视图上主动点了「使用 PIN 解锁」。
  bool _usePin = false;

  @override
  Widget build(BuildContext context) {
    final colors = context.beeColors;
    final kindAsync = ref.watch(biometricKindProvider);
    final kind = kindAsync.valueOrNull;

    // 当前（或切换后）显示的是不是 PIN 键盘 —— 它比生物识别按钮高得多，
    // hero 得把摘要卡让出来。
    var pinShowing = kindAsync.hasError || kind == BiometricKind.none;
    Widget unlock;
    if (kindAsync.isLoading) {
      unlock = const SizedBox(
        height: 200,
        child: Center(child: CircularProgressIndicator()),
      );
    } else if (pinShowing || _usePin) {
      pinShowing = true;
      unlock = const _PinUnlockView();
    } else {
      unlock = _BiometricUnlockView(
        kind: kind!,
        onUsePin: () => setState(() => _usePin = true),
      );
    }
    final showPin = pinShowing;

    return Scaffold(
      backgroundColor: colors.bg,
      body: SafeArea(
        child: LayoutBuilder(
          builder: (context, constraints) {
            final height = constraints.maxHeight;
            final compact = height < _kCompactHeight;
            final showTeaser = !showPin && !compact;
            final showTagline = !showPin
                ? !(compact && height < 600)
                : height >= _kHideTaglineHeight;

            return Stack(
              children: [
                // 顶部右上大蜂巢装饰
                Positioned(
                  top: -30,
                  right: -60,
                  child: Opacity(
                    opacity: 0.55,
                    child: SizedBox(
                      width: 5 * 64.0,
                      height: 4 * 56.0,
                      child: CustomPaint(
                        painter: _HoneycombPainter(
                          rows: 4,
                          cols: 5,
                          hexSize: 28,
                          color: colors.honey,
                        ),
                      ),
                    ),
                  ),
                ),
                // 左上小蜂巢（旋转 18°）
                Positioned(
                  top: 60,
                  left: -90,
                  child: Opacity(
                    opacity: 0.25,
                    child: Transform.rotate(
                      angle: 18 * math.pi / 180,
                      child: SizedBox(
                        width: 4 * 56.0,
                        height: 4 * 50.0,
                        child: CustomPaint(
                          painter: _HoneycombPainter(
                            rows: 4,
                            cols: 4,
                            hexSize: 25,
                            color: colors.honey,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),

                // ─── 主体：hero 在上（占满解锁区之外的全部高度），解锁区贴底 ───
                //
                // Expanded + SingleChildScrollView 是兜底：hero 比可用高度还高
                // 时（极矮的屏）在它自己内部滚动，绝不会压到解锁区。
                Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Expanded(
                      child: SingleChildScrollView(
                        child: _LockHero(
                          showTeaser: showTeaser,
                          showTagline: showTagline,
                          topPad: compact ? BeeSpacing.xl : _kTopPad,
                        ),
                      ),
                    ),
                    Padding(
                      padding: EdgeInsets.only(
                        bottom: compact ? BeeSpacing.xxl : _kBottomInset,
                      ),
                      child: Center(child: unlock),
                    ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}

// ─── 上半 hero ───
// 蜜蜂 logo + 大斜体标题 + 标语 + Portfolio 摘要卡。
// 摘要卡和标语都可以按可用高度收起 —— 解锁区比它们重要。
class _LockHero extends ConsumerWidget {
  const _LockHero({
    required this.showTeaser,
    required this.showTagline,
    required this.topPad,
  });

  final bool showTeaser;
  final bool showTagline;
  final double topPad;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    final base = ref.watch(baseCurrencyProvider);
    final baseSym = currencySymbol(base);
    final total =
        ref.watch(portfolioTotalValueProvider).valueOrNull ?? Decimal.zero;
    final profit =
        ref.watch(portfolioTotalProfitProvider).valueOrNull ?? Decimal.zero;
    final trend =
        ref.watch(portfolioTrendSeriesProvider).valueOrNull ?? const <double>[];
    final totalCost = total.toDouble() - profit.toDouble();
    final pctChange =
        totalCost <= 0 ? 0.0 : profit.toDouble() / totalCost * 100;

    return Padding(
      padding: EdgeInsets.fromLTRB(32, topPad, 32, 0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const BeeLogoMark(size: 68),
          const SizedBox(height: 22),
          RichText(
            text: TextSpan(
              style: TextStyle(
                fontSize: 56,
                height: 1,
                fontWeight: FontWeight.w400,
                fontStyle: FontStyle.italic,
                color: colors.ink,
                letterSpacing: -1.5,
                fontFamily: 'Georgia',
              ),
              children: [
                const TextSpan(text: 'Bee'),
                TextSpan(
                  text: 'Assets',
                  style: TextStyle(color: colors.honey),
                ),
              ],
            ),
          ),
          if (showTagline) ...[
            const SizedBox(height: 14),
            ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 260),
              child: Text(
                l10n.lockTagline,
                style: TextStyle(
                  fontSize: 15,
                  color: colors.ink3,
                  height: 1.5,
                ),
              ),
            ),
          ],
          // 摘要卡：显示 / 隐藏切换时淡入淡出。
          // layoutBuilder 用顶左对齐的 Stack（AnimatedSwitcher 默认居中，会把
          // 退出中的卡片挪到中间）。
          AnimatedSwitcher(
            duration: BeeMotion.normal,
            switchInCurve: BeeMotion.ease,
            switchOutCurve: BeeMotion.ease,
            transitionBuilder: (child, animation) =>
                FadeTransition(opacity: animation, child: child),
            layoutBuilder: (child, previousChildren) => Stack(
              children: [
                ...previousChildren,
                if (child != null) child,
              ],
            ),
            child: showTeaser
                ? Padding(
                    key: const ValueKey('lock-teaser'),
                    padding: const EdgeInsets.only(top: BeeSpacing.xxl),
                    child: _PortfolioTeaser(
                      totalValue: total,
                      pctChange: pctChange,
                      trend: trend,
                      baseSym: baseSym,
                      colors: colors,
                      label: l10n.lockLastSeen,
                    ),
                  )
                : const SizedBox.shrink(key: ValueKey('lock-teaser-off')),
          ),
        ],
      ),
    );
  }
}

// ─── Biometric 解锁视图（Face ID / 指纹）───
class _BiometricUnlockView extends ConsumerStatefulWidget {
  final BiometricKind kind;

  /// 用户点「使用 PIN 解锁」时通知外层。由 LockScreen 记住这个状态并换成 PIN
  /// 视图 —— 外层要同时收起摘要卡，所以不能只放在本组件里。
  final VoidCallback onUsePin;
  const _BiometricUnlockView({required this.kind, required this.onUsePin});

  @override
  ConsumerState<_BiometricUnlockView> createState() =>
      _BiometricUnlockViewState();
}

class _BiometricUnlockViewState extends ConsumerState<_BiometricUnlockView>
    with SingleTickerProviderStateMixin {
  bool _scanning = false;
  late final AnimationController _pulseCtl;

  @override
  void initState() {
    super.initState();
    _pulseCtl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1200),
    )..repeat(reverse: true);
    // 进屏自动弹一次
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _attempt();
    });
  }

  @override
  void dispose() {
    _pulseCtl.dispose();
    super.dispose();
  }

  Future<void> _attempt() async {
    if (_scanning) return;
    final l10n = AppLocalizations.of(context);
    setState(() => _scanning = true);
    final svc = ref.read(appLockServiceProvider);
    final reason = widget.kind == BiometricKind.faceId
        ? l10n.lockReasonFace
        : l10n.lockReasonFinger;
    final ok = await svc.authenticate(reason: reason);
    if (!mounted) return;
    if (ok) {
      ref.read(appLockedProvider.notifier).unlock();
    } else {
      // 失败/取消 → 停留视图等用户主动点圆按钮重试（不切 PIN）
      setState(() => _scanning = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    final isFace = widget.kind == BiometricKind.faceId;
    final icon = isFace ? Icons.face_outlined : Icons.fingerprint;
    final prompt = _scanning
        ? l10n.lockScanning
        : (isFace ? l10n.lockTapPromptFace : l10n.lockTapPromptFinger);

    return Column(
      children: [
        _UnlockButton(
          icon: icon,
          scanning: _scanning,
          pulseCtl: _pulseCtl,
          colors: colors,
          onTap: _attempt,
        ),
        const SizedBox(height: 18),
        Text(
          prompt,
          style: TextStyle(
            fontSize: 13,
            color: _scanning ? colors.honey : colors.ink3,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 14),
        // 兜底：用户主动选择走 PIN（生物识别故障 / 没注册 / 临时识别失败时用）
        _UsePinLink(onTap: widget.onUsePin),
      ],
    );
  }
}

class _UsePinLink extends StatelessWidget {
  const _UsePinLink({required this.onTap});
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    return GestureDetector(
      onTap: onTap,
      behavior: HitTestBehavior.opaque,
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: BeeSpacing.lg,
          vertical: BeeSpacing.xs,
        ),
        child: Text(
          l10n.lockUsePin,
          style: TextStyle(
            fontSize: 12,
            color: colors.ink2,
            decoration: TextDecoration.underline,
          ),
        ),
      ),
    );
  }
}

// ─── PIN 解锁视图 ───
class _PinUnlockView extends ConsumerStatefulWidget {
  const _PinUnlockView();

  @override
  ConsumerState<_PinUnlockView> createState() => _PinUnlockViewState();
}

class _PinUnlockViewState extends ConsumerState<_PinUnlockView>
    with SingleTickerProviderStateMixin {
  String _pin = '';
  bool _isError = false;
  late final AnimationController _shakeCtl;

  @override
  void initState() {
    super.initState();
    _shakeCtl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 400),
    );
  }

  @override
  void dispose() {
    _shakeCtl.dispose();
    super.dispose();
  }

  void _onTap(String n) {
    if (_pin.length >= 4) return;
    setState(() {
      _isError = false;
      _pin += n;
    });
    if (_pin.length == 4) _verify();
  }

  void _onDelete() {
    if (_pin.isEmpty) return;
    setState(() {
      _isError = false;
      _pin = _pin.substring(0, _pin.length - 1);
    });
  }

  Future<void> _verify() async {
    final ok = await ref.read(appLockPinStorageProvider).verifyPin(_pin);
    if (!mounted) return;
    if (ok) {
      ref.read(appLockedProvider.notifier).unlock();
    } else {
      // 抖动 + 红色态 + 清空
      HapticFeedback.heavyImpact();
      setState(() => _isError = true);
      _shakeCtl.forward(from: 0);
      await Future.delayed(const Duration(milliseconds: 500));
      if (mounted) {
        setState(() {
          _pin = '';
          _isError = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    return Column(
      children: [
        Text(
          _isError ? l10n.lockPinIncorrect : l10n.lockEnterPin,
          style: TextStyle(
            fontSize: 13,
            color: _isError ? colors.loss : colors.ink3,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 14),
        AnimatedBuilder(
          animation: _shakeCtl,
          builder: (_, child) {
            // 简单左右抖动（4 周期 sin）
            final dx = _shakeCtl.isAnimating
                ? math.sin(_shakeCtl.value * math.pi * 4) * 8
                : 0.0;
            return Transform.translate(offset: Offset(dx, 0), child: child);
          },
          child: PinDotIndicator(filledCount: _pin.length, isError: _isError),
        ),
        const SizedBox(height: 16),
        NumberPad(onNumberTap: _onTap, onDelete: _onDelete),
      ],
    );
  }
}

// ─── 上半 Portfolio teaser ───
class _PortfolioTeaser extends StatelessWidget {
  const _PortfolioTeaser({
    required this.totalValue,
    required this.pctChange,
    required this.trend,
    required this.baseSym,
    required this.colors,
    required this.label,
  });

  final Decimal totalValue;
  final double pctChange;
  final List<double> trend;
  final String baseSym;
  final BeeColors colors;
  final String label;

  @override
  Widget build(BuildContext context) {
    final amount = '$baseSym${totalValue.toStringAsFixed(2)}';
    final isUp = pctChange >= 0;
    final pctText =
        '${isUp ? '↑' : '↓'} ${pctChange.abs().toStringAsFixed(2)}%';
    final chipColor = isUp ? colors.gain : colors.loss;
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border.all(color: colors.border),
        borderRadius: BorderRadius.circular(BeeRadius.r4),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: TextStyle(
                        fontSize: 11,
                        color: colors.ink3,
                        letterSpacing: 0.4,
                      ),
                    ),
                    const SizedBox(height: 4),
                    ClipRect(
                      child: ImageFiltered(
                        imageFilter: ui.ImageFilter.blur(sigmaX: 6, sigmaY: 6),
                        child: Text(
                          amount,
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w700,
                            color: colors.ink,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: chipColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  pctText,
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.w600,
                    color: chipColor,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          if (trend.length >= 2)
            BeeSparkline(
              data: trend,
              color: colors.honey,
              width: double.infinity,
              height: 34,
            ),
        ],
      ),
    );
  }
}

// ─── 圆形解锁按钮（face / fingerprint 共用，icon 由参数注入）───
class _UnlockButton extends StatelessWidget {
  const _UnlockButton({
    required this.icon,
    required this.scanning,
    required this.pulseCtl,
    required this.colors,
    required this.onTap,
  });

  final IconData icon;
  final bool scanning;
  final AnimationController pulseCtl;
  final BeeColors colors;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: scanning ? null : onTap,
      child: Stack(
        alignment: Alignment.center,
        children: [
          if (scanning)
            AnimatedBuilder(
              animation: pulseCtl,
              builder: (_, __) {
                final scale = 1 + pulseCtl.value * 0.18;
                return Container(
                  width: 88 * scale,
                  height: 88 * scale,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: colors.honey.withValues(alpha: 0.5),
                      width: 2,
                    ),
                  ),
                );
              },
            ),
          AnimatedContainer(
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeOut,
            width: 72,
            height: 72,
            decoration: BoxDecoration(
              color: scanning ? colors.honey : colors.surface2,
              shape: BoxShape.circle,
              border: Border.all(
                color: scanning ? colors.honey : colors.borderHi,
                width: 2,
              ),
              boxShadow: scanning
                  ? [
                      BoxShadow(
                        color: colors.honey.withValues(alpha: 0.4),
                        blurRadius: 40,
                      ),
                    ]
                  : null,
            ),
            child: Icon(
              icon,
              size: 32,
              color: scanning ? colors.honeyInk : colors.ink,
            ),
          ),
        ],
      ),
    );
  }
}

// ─── 顶部蜂巢装饰 ───
class _HoneycombPainter extends CustomPainter {
  _HoneycombPainter({
    required this.rows,
    required this.cols,
    required this.hexSize,
    required this.color,
  });

  final int rows;
  final int cols;
  final double hexSize;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final r = hexSize;
    final paint = Paint()..style = PaintingStyle.fill;
    for (int y = 0; y < rows; y++) {
      for (int x = 0; x < cols; x++) {
        final dx = x * (r * 1.7) + (y.isOdd ? r * 0.85 : 0);
        final dy = y * (r * 1.5);
        final seed = ((x * 31 + y * 17) % 7) / 7.0;
        paint.color = color.withValues(alpha: 0.15 + seed * 0.4);
        _drawHex(canvas, Offset(dx + r, dy + r), r * 0.95, paint);
      }
    }
  }

  void _drawHex(Canvas canvas, Offset center, double r, Paint paint) {
    final path = Path();
    for (int i = 0; i < 6; i++) {
      final angle = (i * 60 - 30) * math.pi / 180;
      final x = center.dx + r * math.cos(angle);
      final y = center.dy + r * math.sin(angle);
      if (i == 0) {
        path.moveTo(x, y);
      } else {
        path.lineTo(x, y);
      }
    }
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _HoneycombPainter old) =>
      old.rows != rows ||
      old.cols != cols ||
      old.hexSize != hexSize ||
      old.color != color;
}
