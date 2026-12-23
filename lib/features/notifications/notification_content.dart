// 通知内容生成（吐真实净值/变化，不是固定文案）。
// 被 NotificationCoordinatorHost（定时调度）和 debug 测试触发共用。

import 'package:decimal/decimal.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/utils/currency_symbol.dart';
import '../../core/utils/number_format.dart';
import '../../data/providers.dart';
import '../../l10n/app_localizations.dart';
import '../../theme/theme_providers.dart';
import '../dashboard/providers/dashboard_providers.dart';

class NotifContent {
  const NotifContent(this.title, this.body);
  final String title;
  final String body;
}

/// 每日汇总：今日净值 + 较昨日涨跌。数据缺失回退 generic。
NotifContent buildDailyContent(WidgetRef ref, AppLocalizations l10n) {
  final total = ref.read(portfolioTotalValueProvider).valueOrNull;
  final title = l10n.notifDailyTitle;
  if (total == null) return NotifContent(title, l10n.notifDailyBodyGeneric);
  final totalStr = _money(ref, l10n, total);
  final today = ref.read(portfolioTodayChangeProvider).valueOrNull;
  return NotifContent(
    title,
    l10n.notifDailyBody(totalStr, _pct(today?.percent)),
  );
}

/// 周报：当前净值 + 较上周涨跌（取 ~7 天前最早快照做基线）。
Future<NotifContent> buildWeeklyContent(
  WidgetRef ref,
  AppLocalizations l10n,
) async {
  final total = ref.read(portfolioTotalValueProvider).valueOrNull;
  final title = l10n.notifWeeklyTitle;
  if (total == null) return NotifContent(title, l10n.notifWeeklyBodyGeneric);
  final totalStr = _money(ref, l10n, total);

  final snaps = await ref
      .read(portfolioSnapshotRepositoryProvider)
      .readSince(DateTime.now().subtract(const Duration(days: 7)));
  double? weekPct;
  if (snaps.isNotEmpty) {
    final baseline = Decimal.tryParse(snaps.first.totalValue);
    if (baseline != null && baseline > Decimal.zero) {
      final b = baseline.toDouble();
      weekPct = (total.toDouble() - b) / b * 100;
    }
  }
  // 无历史基线（新用户不足一周）→ 只吐总额，变化占位 "—"
  return NotifContent(
    title,
    l10n.notifWeeklyBody(totalStr, weekPct == null ? '—' : _pct(weekPct)),
  );
}

String _money(WidgetRef ref, AppLocalizations l10n, Decimal total) {
  final sym = currencySymbol(ref.read(baseCurrencyProvider));
  return '$sym${formatCompactAmount(total.toDouble(), l10n)}';
}

String _pct(double? p) {
  final v = p ?? 0;
  return '${v >= 0 ? '+' : ''}${v.toStringAsFixed(1)}%';
}
