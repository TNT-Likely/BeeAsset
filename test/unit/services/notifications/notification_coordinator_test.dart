// NotificationCoordinator 核心逻辑：波动检测的阈值 / 每日条数上限 / 单资产冷却，
// 以及定时类的排定 / 取消。用假 service 记录调用 + 内存 repo。

import 'package:beeassets/core/constants/notification_kinds.dart';
import 'package:beeassets/core/enums/asset_category.dart';
import 'package:beeassets/data/database.dart';
import 'package:beeassets/data/repositories/notification_repository.dart';
import 'package:beeassets/services/notifications/notification_coordinator.dart';
import 'package:beeassets/services/notifications/notification_service.dart';
import 'package:beeassets/services/notifications/notification_settings_model.dart';
import 'package:drift/drift.dart' show Value;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeService implements NotificationService {
  final List<String> shown = []; // ref (symbol)
  final List<String> scheduled = []; // kind
  final List<int> cancelled = [];

  @override
  Future<void> showNow({
    required int id,
    required String kind,
    required String title,
    required String body,
    String? ref,
  }) async =>
      shown.add(ref ?? kind);

  @override
  Future<void> scheduleDaily({
    required int id,
    required String kind,
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async =>
      scheduled.add(kind);

  @override
  Future<void> scheduleWeekly({
    required int id,
    required String kind,
    required int weekday,
    required int hour,
    required int minute,
    required String title,
    required String body,
  }) async =>
      scheduled.add(kind);

  @override
  Future<void> cancel(int id) async => cancelled.add(id);

  @override
  Future<void> init() async {}
  @override
  Future<bool> requestPermission() async => true;
  @override
  Future<NotificationPermission> permissionStatus() async =>
      NotificationPermission.granted;
  @override
  Future<void> cancelAll() async {}
}

NotificationSettings _settings({
  bool moveEnabled = true,
  int cap = 3,
  int cooldown = 6,
  bool daily = false,
  bool weekly = false,
}) =>
    NotificationSettings(
      dailyEnabled: daily,
      dailyTime: '21:00',
      weeklyEnabled: weekly,
      weeklyTime: '20:00',
      moveEnabled: moveEnabled,
      moveThresholds: const {
        AssetCategory.stock: 5,
        AssetCategory.crypto: 8,
      },
      moveDailyCap: cap,
      moveCooldownHours: cooldown,
    );

MoveCandidate _c(String sym, AssetCategory cat, double pct) =>
    MoveCandidate(symbol: sym, name: sym, category: cat, changePercent: pct);

({String title, String body}) _content(MoveCandidate c) =>
    (title: 'T', body: c.symbol);

void main() {
  late AppDatabase db;
  late NotificationRepository repo;
  late _FakeService svc;
  late NotificationCoordinator coord;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    repo = NotificationRepository(db);
    svc = _FakeService();
    coord = NotificationCoordinator(svc, repo);
  });

  tearDown(() => db.close());

  group('detectMoves', () {
    test('只对超过分类别阈值的资产发提醒', () async {
      final sent = await coord.detectMoves(
        settings: _settings(),
        candidates: [
          _c('AAPL', AssetCategory.stock, 6), // 6% > 5% ✓
          _c('MSFT', AssetCategory.stock, 3), // 3% < 5% ✗
          _c('BTC', AssetCategory.crypto, 7), // 7% < 8% ✗
        ],
        content: _content,
      );
      expect(sent, 1);
      expect(svc.shown, ['AAPL']);
    });

    test('负向波动按绝对值判定', () async {
      final sent = await coord.detectMoves(
        settings: _settings(),
        candidates: [_c('AAPL', AssetCategory.stock, -6)],
        content: _content,
      );
      expect(sent, 1);
    });

    test('每日条数上限封顶', () async {
      final sent = await coord.detectMoves(
        settings: _settings(cap: 2),
        candidates: [
          _c('A', AssetCategory.stock, 9),
          _c('B', AssetCategory.stock, 8),
          _c('C', AssetCategory.stock, 7),
        ],
        content: _content,
      );
      expect(sent, 2); // 只发波动最大的 2 个
      expect(svc.shown, ['A', 'B']);
    });

    test('单资产冷却内不重复发', () async {
      // 预置一条 2 小时前的 AAPL 记录，冷却 6h → 应被抑制
      await db.into(db.notificationLogTable).insert(
            NotificationLogTableCompanion.insert(
              kind: NotificationKind.moveAlert,
              firedAt: DateTime.now().subtract(const Duration(hours: 2)),
              ref: const Value('AAPL'),
            ),
          );
      final sent = await coord.detectMoves(
        settings: _settings(cooldown: 6),
        candidates: [_c('AAPL', AssetCategory.stock, 9)],
        content: _content,
      );
      expect(sent, 0);
      expect(svc.shown, isEmpty);
    });

    test('moveEnabled=false 时不发', () async {
      final sent = await coord.detectMoves(
        settings: _settings(moveEnabled: false),
        candidates: [_c('AAPL', AssetCategory.stock, 20)],
        content: _content,
      );
      expect(sent, 0);
    });
  });

  group('syncSchedules', () {
    test('开启 → 排定；关闭 → 取消', () async {
      await coord.syncSchedules(
        settings: _settings(daily: true, weekly: false),
        dailyTitle: 'd',
        dailyBody: 'd',
        weeklyTitle: 'w',
        weeklyBody: 'w',
      );
      expect(svc.scheduled, contains(NotificationKind.dailySummary));
      expect(svc.scheduled, isNot(contains(NotificationKind.weeklyReport)));
      // weekly 关 → 取消其 id
      expect(svc.cancelled, contains(NotificationId.weeklyReport));
    });
  });
}
