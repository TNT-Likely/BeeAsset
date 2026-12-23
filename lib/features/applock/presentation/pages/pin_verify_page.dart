// PinVerifyPage —— 用户在 Settings 关闭 App Lock 时进入。
//
// 输入 4 位 PIN → 比对 → 成功 → clearPin + setEnabled(false) → pop(true)
//                       → 失败 → 抖动清空，再试

import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../services/applock/applock_providers.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/bee_color_tokens.dart';
import '../../../../widgets/widgets.dart';

class PinVerifyPage extends ConsumerStatefulWidget {
  const PinVerifyPage({super.key});

  @override
  ConsumerState<PinVerifyPage> createState() => _PinVerifyPageState();
}

class _PinVerifyPageState extends ConsumerState<PinVerifyPage>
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
      // 清 PIN + 关闭 App Lock
      await ref.read(appLockPinStorageProvider).clearPin();
      await ref.read(appLockSettingsControllerProvider).setEnabled(false);
      if (!mounted) return;
      context.pop(true);
    } else {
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
    return Scaffold(
      backgroundColor: colors.bg,
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.close, color: colors.ink),
          onPressed: () => context.pop(false),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            const SizedBox(height: BeeSpacing.xl),
            Icon(Icons.lock_outline, size: 56, color: colors.honey),
            const SizedBox(height: BeeSpacing.lg),
            Text(
              l10n.lockEnterPin,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: colors.ink,
              ),
            ),
            if (_isError) ...[
              const SizedBox(height: BeeSpacing.md),
              Text(
                l10n.lockPinIncorrect,
                style: TextStyle(
                  fontSize: 13,
                  color: colors.loss,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
            const SizedBox(height: BeeSpacing.xl),
            AnimatedBuilder(
              animation: _shakeCtl,
              builder: (_, child) {
                final dx = _shakeCtl.isAnimating
                    ? math.sin(_shakeCtl.value * math.pi * 4) * 8
                    : 0.0;
                return Transform.translate(
                  offset: Offset(dx, 0),
                  child: child,
                );
              },
              child: PinDotIndicator(
                filledCount: _pin.length,
                isError: _isError,
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.only(bottom: BeeSpacing.xl),
              child: NumberPad(onNumberTap: _onTap, onDelete: _onDelete),
            ),
          ],
        ),
      ),
    );
  }
}
