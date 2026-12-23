// PinSetupPage —— 用户在 Settings 开启 App Lock 时进入。
//
// 两步流程：
//   Step 1: 输入 4 位 PIN
//   Step 2: 再输一次确认 → 一致 → setPin + setEnabled(true) → pop(true)
//                       → 不一致 → 抖动 + 回 Step 1
//
// 用户系统返回（取消）→ pop(null)，Settings toggle 不开。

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

class PinSetupPage extends ConsumerStatefulWidget {
  const PinSetupPage({super.key});

  @override
  ConsumerState<PinSetupPage> createState() => _PinSetupPageState();
}

enum _Step { input, confirm }

class _PinSetupPageState extends ConsumerState<PinSetupPage>
    with SingleTickerProviderStateMixin {
  _Step _step = _Step.input;
  String _firstPin = '';
  String _currentPin = '';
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
    if (_currentPin.length >= 4) return;
    setState(() {
      _isError = false;
      _currentPin += n;
    });
    if (_currentPin.length == 4) _onPinComplete();
  }

  void _onDelete() {
    if (_currentPin.isEmpty) return;
    setState(() {
      _isError = false;
      _currentPin = _currentPin.substring(0, _currentPin.length - 1);
    });
  }

  Future<void> _onPinComplete() async {
    if (_step == _Step.input) {
      // 第一次输入完 → 进确认步骤
      setState(() {
        _firstPin = _currentPin;
        _currentPin = '';
        _step = _Step.confirm;
      });
    } else {
      // 第二次输入完 → 比对
      if (_currentPin == _firstPin) {
        await ref.read(appLockPinStorageProvider).setPin(_currentPin);
        await ref.read(appLockSettingsControllerProvider).setEnabled(true);
        if (!mounted) return;
        context.pop(true);
      } else {
        // 不一致 → 抖动 + 回 Step 1
        HapticFeedback.heavyImpact();
        setState(() => _isError = true);
        _shakeCtl.forward(from: 0);
        await Future.delayed(const Duration(milliseconds: 600));
        if (mounted) {
          setState(() {
            _firstPin = '';
            _currentPin = '';
            _isError = false;
            _step = _Step.input;
          });
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    final title = _step == _Step.input
        ? l10n.lockSetupPinTitle
        : l10n.lockConfirmPinTitle;
    final subtitle = _step == _Step.input ? l10n.lockSetupPinSubtitle : '';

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
              title,
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.w700,
                color: colors.ink,
              ),
            ),
            if (subtitle.isNotEmpty) ...[
              const SizedBox(height: 6),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: BeeSpacing.lg),
                child: Text(
                  subtitle,
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 13,
                    color: colors.ink3,
                    height: 1.5,
                  ),
                ),
              ),
            ],
            if (_isError) ...[
              const SizedBox(height: BeeSpacing.md),
              Text(
                l10n.lockPinMismatch,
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
                filledCount: _currentPin.length,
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
