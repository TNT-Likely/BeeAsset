// 行情网关设置页：查看 / 切换 / 测试自建行情网关。
//
// 默认走官方公共网关（`Env.quoteGatewayBaseUrl`）。用户可以用仓库自带的
// Cloudflare Worker 部署一份自己的（教程见 workers/README.md），把地址填在这里。
// 保存后前后台的行情请求立即改走新网关，不需要重启 App。
//
// 可做的三件事：
//   · 测试连接 —— 打 `<地址>/health`，显示耗时或失败原因
//   · 保存并启用 —— 归一化后写入设置；输入框留空则等于恢复官方网关
//   · 恢复官方网关 —— 清掉自建地址

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/constants/env.dart';
import '../../../../core/utils/gateway_url.dart';
import '../../../../l10n/app_localizations.dart';
import '../../../../services/price/gateway_health_check.dart';
import '../../../../services/price/price_providers.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/bee_color_tokens.dart';
import '../../../../theme/theme_providers.dart';
import '../../../../widgets/widgets.dart';
import '../widgets/settings_tile.dart';

class QuoteGatewayPage extends ConsumerStatefulWidget {
  const QuoteGatewayPage({super.key});

  @override
  ConsumerState<QuoteGatewayPage> createState() => _QuoteGatewayPageState();
}

enum _FormError { invalid, unchanged }

class _QuoteGatewayPageState extends ConsumerState<QuoteGatewayPage> {
  final _url = TextEditingController();

  /// 最近一次「测试连接」的结果。输入一改就作废（见 [_onInputChanged]），
  /// 避免用户测的是 A、保存的却是 B。
  GatewayHealthResult? _result;
  _FormError? _error;
  bool _testing = false;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _url.text = ref.read(quoteGatewayUrlProvider) ?? '';
    _url.addListener(_onInputChanged);
  }

  @override
  void dispose() {
    _url.removeListener(_onInputChanged);
    _url.dispose();
    super.dispose();
  }

  /// 输入框里的地址归一化之后的值；null = 不合法。debug 构建放行本机 /
  /// 模拟器上的 http，方便连本地 `wrangler dev`。
  String? get _normalized =>
      normalizeGatewayUrl(_url.text, allowInsecure: kDebugMode);

  void _onInputChanged() {
    if (_result == null && _error == null) return;
    setState(() {
      _result = null;
      _error = null;
    });
  }

  Future<void> _test() async {
    final url = _normalized;
    if (url == null) {
      setState(() => _error = _FormError.invalid);
      return;
    }
    setState(() {
      _testing = true;
      _result = null;
      _error = null;
    });
    try {
      final result = await ref.read(gatewayHealthCheckProvider).check(url);
      if (!mounted) return;
      setState(() => _result = result);
    } finally {
      if (mounted) setState(() => _testing = false);
    }
  }

  Future<void> _save() async {
    final l10n = AppLocalizations.of(context);
    // 输入框留空 = 恢复官方网关
    if (_url.text.trim().isEmpty) return _reset();

    final url = _normalized;
    if (url == null) {
      setState(() => _error = _FormError.invalid);
      return;
    }
    if (url == ref.read(effectiveQuoteGatewayUrlProvider)) {
      setState(() => _error = _FormError.unchanged);
      return;
    }
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await ref.read(quoteGatewayUrlProvider.notifier).set(url);
      if (!mounted) return;
      BeeToast.success(context, l10n.settingsQuoteGatewaySaved);
      context.pop();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  Future<void> _reset() async {
    final l10n = AppLocalizations.of(context);
    setState(() {
      _busy = true;
      _result = null;
      _error = null;
    });
    try {
      await ref.read(quoteGatewayUrlProvider.notifier).set(null);
      if (!mounted) return;
      BeeToast.success(context, l10n.settingsQuoteGatewayResetDone);
      context.pop();
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  String _failReason(AppLocalizations l10n, GatewayHealthError e) {
    return switch (e) {
      GatewayHealthError.timeout => l10n.settingsQuoteGatewayErrTimeout,
      GatewayHealthError.connection => l10n.settingsQuoteGatewayErrConnection,
      GatewayHealthError.certificate => l10n.settingsQuoteGatewayErrCertificate,
      GatewayHealthError.httpStatus => l10n.settingsQuoteGatewayErrStatus,
      GatewayHealthError.badResponse => l10n.settingsQuoteGatewayErrBody,
    };
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final colors = context.beeColors;
    final custom = ref.watch(quoteGatewayUrlProvider);
    final effective = ref.watch(effectiveQuoteGatewayUrlProvider);
    final result = _result;
    final bodySmall = Theme.of(context).textTheme.bodySmall;

    return BeeScaffold(
      appBar: AppBar(
        title: Text(
          l10n.settingsQuoteGateway,
          style: Theme.of(context).textTheme.titleLarge,
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(
          BeeSpacing.lg,
          BeeSpacing.md,
          BeeSpacing.lg,
          BeeSpacing.xl,
        ),
        children: [
          Text(
            l10n.settingsQuoteGatewayHint,
            style: bodySmall?.copyWith(color: colors.ink3, height: 1.5),
          ),
          const SizedBox(height: BeeSpacing.xl),

          // ─── 当前生效 ───
          BeeCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  l10n.settingsQuoteGatewayCurrent,
                  style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: colors.ink3,
                        letterSpacing: 0.6,
                      ),
                ),
                const SizedBox(height: BeeSpacing.sm),
                Row(
                  children: [
                    Icon(
                      custom == null ? Icons.public : Icons.dns_outlined,
                      size: BeeIconSize.md,
                      color: custom == null ? colors.ink2 : colors.honey,
                    ),
                    const SizedBox(width: BeeSpacing.sm),
                    Expanded(
                      child: Text(
                        custom == null
                            ? l10n.settingsQuoteGatewayOfficial
                            : l10n.settingsQuoteGatewayCustom(
                                gatewayDisplayHost(effective),
                              ),
                        style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                              color: colors.ink,
                              fontWeight: FontWeight.w600,
                            ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          const SizedBox(height: BeeSpacing.xl),

          // ─── 地址输入 ───
          TextField(
            controller: _url,
            keyboardType: TextInputType.url,
            autocorrect: false,
            enableSuggestions: false,
            smartDashesType: SmartDashesType.disabled,
            smartQuotesType: SmartQuotesType.disabled,
            maxLines: 1,
            decoration: InputDecoration(
              labelText: l10n.settingsQuoteGatewayUrlLabel,
              hintText: l10n.settingsQuoteGatewayUrlHint,
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: BeeSpacing.md),
            _StatusLine(
              icon: Icons.error_outline,
              color: colors.red,
              text: _error == _FormError.invalid
                  ? l10n.settingsQuoteGatewayInvalid
                  : l10n.settingsQuoteGatewayUnchanged,
            ),
          ],
          if (result != null) ...[
            const SizedBox(height: BeeSpacing.md),
            if (result.ok)
              _StatusLine(
                icon: Icons.check_circle_outline,
                color: colors.green,
                text: l10n.settingsQuoteGatewayTestOk('${result.latencyMs}'),
              )
            else
              _StatusLine(
                icon: Icons.highlight_off,
                color: colors.red,
                text: l10n.settingsQuoteGatewayTestFail(
                  _failReason(l10n, result.error!),
                ),
              ),
          ],
          const SizedBox(height: BeeSpacing.xl),

          // ─── 操作 ───
          //
          // 上下排布而不是左右并排：「测试连接」在加载态会多出一个旋转图标，
          // 英文文案也更长，并排时在窄屏上会横向溢出。
          BeeButton(
            label: l10n.settingsQuoteGatewaySave,
            fullWidth: true,
            loading: _busy,
            onPressed: _busy || _testing ? null : _save,
          ),
          const SizedBox(height: BeeSpacing.sm),
          BeeButton(
            label: l10n.settingsQuoteGatewayTest,
            variant: BeeButtonVariant.secondary,
            fullWidth: true,
            loading: _testing,
            onPressed: _busy || _testing ? null : _test,
          ),
          if (custom != null) ...[
            const SizedBox(height: BeeSpacing.sm),
            BeeButton(
              label: l10n.settingsQuoteGatewayReset,
              variant: BeeButtonVariant.text,
              fullWidth: true,
              onPressed: _busy || _testing ? null : _reset,
            ),
          ],
          const SizedBox(height: BeeSpacing.xl),

          // ─── 教程 ───
          SettingsSection(
            title: l10n.settingsSectionHelp,
            children: [
              SettingsRow(
                icon: Icons.menu_book_outlined,
                iconTint: colors.blue,
                title: l10n.settingsQuoteGatewayHowTo,
                subtitle: Env.stripScheme(Env.workerGuideUrl),
                onTap: () => launchExternalLink(context, Env.workerGuideUrl),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// 输入框下方的一行状态：图标 + 文案（错误 / 测试结果共用）。
class _StatusLine extends StatelessWidget {
  final IconData icon;
  final Color color;
  final String text;

  const _StatusLine({
    required this.icon,
    required this.color,
    required this.text,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(top: BeeSpacing.xxs),
          child: Icon(icon, size: BeeIconSize.sm, color: color),
        ),
        const SizedBox(width: BeeSpacing.sm),
        Expanded(
          child: Text(
            text,
            style: Theme.of(context)
                .textTheme
                .bodySmall
                ?.copyWith(color: color, height: 1.4),
          ),
        ),
      ],
    );
  }
}
