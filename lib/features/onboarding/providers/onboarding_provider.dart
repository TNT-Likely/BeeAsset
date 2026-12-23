// Onboarding 完成态 —— W4-5a 起从 Drift AppSettings 表持久化。
// 初始值走 bootstrapSettingsProvider；运行时变化由 settingsStreamProvider 推动。

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../app/bootstrap.dart';
import '../../../data/database.dart';
import '../../../data/providers.dart';
import '../../../data/settings_stream_provider.dart';

class OnboardingCompletedNotifier extends Notifier<bool> {
  @override
  bool build() {
    final bootstrap = ref.watch(bootstrapSettingsProvider);
    ref.listen<AsyncValue<AppSettingsTableData>>(
      settingsStreamProvider,
      (_, next) {
        next.whenData((s) {
          state = s.onboardingCompleted;
        });
      },
    );
    return bootstrap.onboardingCompleted;
  }

  Future<void> complete() async {
    await ref.read(settingsRepositoryProvider).setOnboardingCompleted(true);
    state = true;
  }
}

final onboardingCompletedProvider =
    NotifierProvider<OnboardingCompletedNotifier, bool>(
  OnboardingCompletedNotifier.new,
);
