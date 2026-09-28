import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'billing_service.dart';

class TrialState {
  final bool isActive;
  final bool hasUsedTrial;
  final DateTime? startedAt;
  final int daysRemaining;

  const TrialState({
    this.isActive = false,
    this.hasUsedTrial = false,
    this.startedAt,
    this.daysRemaining = 0,
  });

  TrialState copyWith({
    bool? isActive,
    bool? hasUsedTrial,
    DateTime? startedAt,
    int? daysRemaining,
  }) =>
      TrialState(
        isActive: isActive ?? this.isActive,
        hasUsedTrial: hasUsedTrial ?? this.hasUsedTrial,
        startedAt: startedAt ?? this.startedAt,
        daysRemaining: daysRemaining ?? this.daysRemaining,
      );
}

/// TrialService — 7 أيام Pro مجانية للمستخدم الجديد.
class TrialService extends StateNotifier<TrialState> {
  TrialService() : super(const TrialState()) {
    _load();
  }

  static const _kStarted = 'trial_started';
  static const _kUsed = 'trial_used';
  static const _trialDays = 7;

  void _load() {
    final box = Hive.box<dynamic>('settings');
    final hasUsed = box.get(_kUsed, defaultValue: false) as bool;
    final startedStr = box.get(_kStarted) as String?;

    if (!hasUsed || startedStr == null) {
      state = TrialState(hasUsedTrial: hasUsed);
      return;
    }

    final started = DateTime.tryParse(startedStr);
    if (started == null) {
      state = TrialState(hasUsedTrial: hasUsed);
      return;
    }
    final now = DateTime.now();
    final elapsed = now.difference(started).inDays;
    final remaining = (_trialDays - elapsed).clamp(0, _trialDays);

    state = TrialState(
      isActive: remaining > 0,
      hasUsedTrial: true,
      startedAt: started,
      daysRemaining: remaining,
    );
  }

  /// بدء التجربة (يُستدعى من Splash لأول مرة).
  Future<void> startTrial() async {
    if (state.hasUsedTrial) return;

    final box = Hive.box<dynamic>('settings');
    final now = DateTime.now();
    await box.put(_kStarted, now.toIso8601String());
    await box.put(_kUsed, true);
    // Grant Pro through ProService (the single reader of the entitlement);
    // the old direct `settings.isPro` write was never seen by ProService.
    await billingService.proService.activateLocalTrial(
      duration: const Duration(days: _trialDays),
      sourceId: 'trial',
    );

    state = TrialState(
      isActive: true,
      hasUsedTrial: true,
      startedAt: now,
      daysRemaining: _trialDays,
    );
  }

  Future<void> endTrial() async {
    final box = Hive.box<dynamic>('settings');
    // Only revoke Pro when the active entitlement really is the trial —
    // never kill a paid subscription or lifetime purchase.
    if (billingService.proService.productId == 'trial') {
      await billingService.proService.deactivate();
    }
    await box.put('trialEndedAt', DateTime.now().toIso8601String());
    state = state.copyWith(isActive: false, daysRemaining: 0);
  }

  int get trialDays => _trialDays;
}

/// Single shared instance — the paywall and the subscription status screen
/// must observe the same trial state; separate instances went stale.
final trialService = TrialService();

final trialProvider = StateNotifierProvider<TrialService, TrialState>(
  (_) => trialService,
);
