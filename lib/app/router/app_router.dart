// GoRouter 实例 + 根据 onboarding 状态做 redirect。
// W3-1：引入 StatefulShellRoute.indexedStack —— 5 个顶级 tab 各自持 navigator 栈。

import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/add_asset/presentation/pages/add_asset_page.dart';
import '../../features/analytics/presentation/pages/allocation_target_page.dart';
import '../../features/analytics/presentation/pages/analytics_page.dart';
import '../../features/asset_detail/presentation/pages/asset_detail_page.dart';
import '../../features/dashboard/presentation/pages/dashboard_page.dart';
import '../../features/debug/cache_inspector_page.dart';
import '../../features/holdings/presentation/pages/holdings_page.dart';
import '../../features/applock/presentation/pages/lock_screen.dart';
import '../../features/applock/presentation/pages/pin_setup_page.dart';
import '../../features/applock/presentation/pages/pin_verify_page.dart';
import '../../features/onboarding/presentation/pages/onboarding_page.dart';
import '../../features/onboarding/providers/onboarding_provider.dart';
import '../../services/applock/applock_providers.dart';
import '../../features/settings/presentation/pages/backup_export_page.dart';
import '../../features/settings/presentation/pages/backup_import_page.dart';
import '../../features/settings/presentation/pages/legal_page.dart';
import '../../features/settings/presentation/pages/notifications_settings_page.dart';
import '../../features/settings/presentation/pages/quote_gateway_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/transactions/presentation/pages/transactions_page.dart';
import 'app_shell.dart';
import 'routes.dart';

/// 把 Riverpod 的 `onboardingCompletedProvider` / `appLockedProvider` 变化转为
/// Listenable，让 GoRouter 在完成 onboarding 后或解锁后自动 refresh redirect。
class _RouterRefreshNotifier extends ChangeNotifier {
  _RouterRefreshNotifier(this._ref) {
    _onboardingSub = _ref.listen<bool>(onboardingCompletedProvider, (_, __) {
      notifyListeners();
    });
    _lockedSub = _ref.listen<bool>(appLockedProvider, (_, __) {
      notifyListeners();
    });
  }
  final Ref _ref;
  late final ProviderSubscription<bool> _onboardingSub;
  late final ProviderSubscription<bool> _lockedSub;

  @override
  void dispose() {
    _onboardingSub.close();
    _lockedSub.close();
    super.dispose();
  }
}

final _rootNavigatorKey = GlobalKey<NavigatorState>();
final _shellNavigatorKey = GlobalKey<NavigatorState>();

final appRouterProvider = Provider<GoRouter>((ref) {
  final refresh = _RouterRefreshNotifier(ref);
  ref.onDispose(refresh.dispose);

  return GoRouter(
    navigatorKey: _rootNavigatorKey,
    initialLocation: AppRoutes.dashboard,
    refreshListenable: refresh,
    debugLogDiagnostics: false,
    redirect: (context, state) {
      final onboarded = ref.read(onboardingCompletedProvider);
      final locked = ref.read(appLockedProvider);
      final loc = state.matchedLocation;
      // onboarding 优先级最高
      if (!onboarded && loc != AppRoutes.onboarding) {
        return AppRoutes.onboarding;
      }
      if (onboarded && loc == AppRoutes.onboarding) {
        return AppRoutes.dashboard;
      }
      // 锁定时强制去 lock 屏；解锁后从 lock 屏走默认 dashboard
      if (locked && loc != AppRoutes.lock) {
        return AppRoutes.lock;
      }
      if (!locked && loc == AppRoutes.lock) {
        return AppRoutes.dashboard;
      }
      return null;
    },
    routes: [
      // ── Full-screen routes（不在底部导航里）──
      GoRoute(
        path: AppRoutes.onboarding,
        name: AppRoutes.nOnboarding,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const OnboardingPage(),
      ),
      GoRoute(
        path: AppRoutes.lock,
        name: AppRoutes.nLock,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const LockScreen(),
      ),
      GoRoute(
        path: AppRoutes.addAsset,
        name: AppRoutes.nAddAsset,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const AddAssetPage(),
      ),
      GoRoute(
        path: AppRoutes.assetDetail,
        name: AppRoutes.nAssetDetail,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, state) =>
            AssetDetailPage(symbol: state.pathParameters['id'] ?? ''),
      ),
      GoRoute(
        path: AppRoutes.allocationTarget,
        name: AppRoutes.nAllocationTarget,
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __) => const AllocationTargetPage(),
      ),
      if (kDebugMode)
        GoRoute(
          path: AppRoutes.debugCacheInspector,
          name: AppRoutes.nDebugCacheInspector,
          parentNavigatorKey: _rootNavigatorKey,
          builder: (_, __) => const CacheInspectorPage(),
        ),
      // ── 底部导航 5 个 tab（含流水）──
      StatefulShellRoute.indexedStack(
        parentNavigatorKey: _rootNavigatorKey,
        builder: (_, __, shell) => AppShell(shell: shell),
        branches: [
          StatefulShellBranch(
            navigatorKey: _shellNavigatorKey,
            routes: [
              GoRoute(
                path: AppRoutes.dashboard,
                name: AppRoutes.nDashboard,
                builder: (_, __) => const DashboardPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.holdings,
                name: AppRoutes.nHoldings,
                builder: (_, __) => const HoldingsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.transactions,
                name: AppRoutes.nTransactions,
                builder: (_, __) => const TransactionsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.analytics,
                name: AppRoutes.nAnalytics,
                builder: (_, __) => const AnalyticsPage(),
              ),
            ],
          ),
          StatefulShellBranch(
            routes: [
              GoRoute(
                path: AppRoutes.settings,
                name: AppRoutes.nSettings,
                builder: (_, __) => const SettingsPage(),
                routes: [
                  GoRoute(
                    path: 'legal',
                    name: AppRoutes.nLegal,
                    builder: (_, __) => const LegalPage(),
                  ),
                  GoRoute(
                    path: 'backup/export',
                    name: AppRoutes.nBackupExport,
                    builder: (_, __) => const BackupExportPage(),
                  ),
                  GoRoute(
                    path: 'backup/import',
                    name: AppRoutes.nBackupImport,
                    builder: (_, __) => const BackupImportPage(),
                  ),
                  GoRoute(
                    path: 'gateway',
                    name: AppRoutes.nQuoteGateway,
                    builder: (_, __) => const QuoteGatewayPage(),
                  ),
                  GoRoute(
                    path: 'notifications',
                    name: AppRoutes.nNotifications,
                    builder: (_, __) => const NotificationsSettingsPage(),
                  ),
                  GoRoute(
                    path: 'applock/setup',
                    name: AppRoutes.nPinSetup,
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (_, __) => const PinSetupPage(),
                  ),
                  GoRoute(
                    path: 'applock/verify',
                    name: AppRoutes.nPinVerify,
                    parentNavigatorKey: _rootNavigatorKey,
                    builder: (_, __) => const PinVerifyPage(),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    ],
  );
});
