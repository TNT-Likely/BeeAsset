// 设置页用的 Row / Section —— 对齐设计稿 screens-more.jsx § ScreenSettings。
//
// 设计规格（与设计稿严格一致）：
//   Row:    icon 30x30 (tint+22 bg, rounded 8) + title 14 + detail 12 ink3 + toggle|chevron
//   Section: margin:'0 16', radius:16, bordered, rows 间以 1px border 分隔

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../l10n/app_localizations.dart';
import '../../../../theme/app_colors.dart';
import '../../../../theme/bee_color_tokens.dart';
import '../../../../widgets/widgets.dart';

/// 用系统浏览器打开外链。失败（没装浏览器等极端场景）时把链接复制到剪贴板并
/// 弹 toast 兜底。设置页下的各个子页面共用这一份。
Future<void> launchExternalLink(BuildContext context, String url) async {
  final l10n = AppLocalizations.of(context);
  bool ok;
  try {
    ok = await launchUrl(Uri.parse(url), mode: LaunchMode.externalApplication);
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

class SettingsSection extends StatelessWidget {
  final String title;
  final List<Widget> children;
  const SettingsSection({
    super.key,
    required this.title,
    required this.children,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.beeColors;
    return Padding(
      padding: const EdgeInsets.only(bottom: 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Text(
              title.toUpperCase(),
              style: TextStyle(
                fontSize: 11,
                color: colors.ink4,
                letterSpacing: 0.6,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16),
            decoration: BoxDecoration(
              color: colors.surface,
              borderRadius: BorderRadius.circular(16),
              border: Border.all(color: colors.border),
            ),
            clipBehavior: Clip.antiAlias,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                for (var i = 0; i < children.length; i++) ...[
                  children[i],
                  if (i < children.length - 1)
                    Divider(
                      height: 1,
                      thickness: 0.5,
                      color: colors.border,
                    ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class SettingsRow extends StatelessWidget {
  final IconData icon;
  final Color? iconTint;
  final String title;

  /// 同行右侧短文案（"CNY" / "跟随系统"）。短，单行。
  final String? detail;

  /// 标题下方的副标题（"打开时用 Face ID..."）。长描述用这个，不会挤 toggle。
  final String? subtitle;

  final bool? toggle;
  final ValueChanged<bool>? onToggle;
  final VoidCallback? onTap;
  final bool danger;
  final bool chevron;

  const SettingsRow({
    super.key,
    required this.icon,
    required this.title,
    this.iconTint,
    this.detail,
    this.subtitle,
    this.toggle,
    this.onToggle,
    this.onTap,
    this.danger = false,
    this.chevron = true,
  });

  @override
  Widget build(BuildContext context) {
    final colors = context.beeColors;
    final tint = iconTint ?? colors.honey;
    // toggle 模式下整行点击也触发切换（不是只能点 switch 本身），
    // 否则 App Lock 这种行用户点文字区无反应，体验差
    final effectiveOnTap = onTap ??
        (toggle != null && onToggle != null ? () => onToggle!(!toggle!) : null);
    return InkWell(
      onTap: effectiveOnTap,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 30,
              height: 30,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: tint.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, size: 16, color: tint),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: danger ? colors.red : colors.ink,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  if (subtitle != null) ...[
                    const SizedBox(height: 2),
                    Text(
                      subtitle!,
                      style: TextStyle(fontSize: 11.5, color: colors.ink3),
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ],
                ],
              ),
            ),
            if (detail != null) ...[
              const SizedBox(width: 8),
              ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 120),
                child: Text(
                  detail!,
                  style: TextStyle(fontSize: 12, color: colors.ink3),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                ),
              ),
            ],
            if (toggle != null) ...[
              const SizedBox(width: 8),
              _BeeSwitch(
                value: toggle!,
                onChanged: onToggle ?? (_) {},
              ),
            ] else if (chevron && onTap != null) ...[
              const SizedBox(width: 8),
              Icon(
                Icons.chevron_right,
                size: 18,
                color: colors.ink4,
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 自定义 Switch —— 设计稿规格：44x26 / knob 22 / on=honey off=surface3
class _BeeSwitch extends StatelessWidget {
  final bool value;
  final ValueChanged<bool> onChanged;
  const _BeeSwitch({required this.value, required this.onChanged});

  @override
  Widget build(BuildContext context) {
    final colors = context.beeColors;
    return GestureDetector(
      onTap: () => onChanged(!value),
      child: AnimatedContainer(
        duration: BeeMotion.fast,
        width: 44,
        height: 26,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: value ? colors.honey : colors.surface3,
          borderRadius: BorderRadius.circular(13),
        ),
        alignment: value ? Alignment.centerRight : Alignment.centerLeft,
        child: Container(
          width: 22,
          height: 22,
          decoration: const BoxDecoration(
            color: Colors.white,
            shape: BoxShape.circle,
          ),
        ),
      ),
    );
  }
}
