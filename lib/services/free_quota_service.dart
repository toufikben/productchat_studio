// free_quota_service.dart
//
// Fix H1: توحيد مصدر الحالة — يستخدم StorageService فقط.
//   الإصدار السابق كان يقرأ أحياناً من Hive مباشرة وأحياناً من StorageService،
//   مما أنشأ مصدرَي حالة يمكنهما التعارض دون إنتاج خطأ.
//   الآن: StorageService هو المصدر الوحيد. إذا لم يُمرَّر storage، يُنشأ
//   storageService الافتراضي العالمي.
//
// Fix H2: حُذفت _EpochDate تماماً.
//   كانت تُطبّق DateTime عبر noSuchMethod وتُعيد DateTime(1970) لأي دالة،
//   مما يجعل أي حساب زمني (difference, isAfter, isBefore) يُنتج نتائج خاطئة
//   بصمت. تم استبدالها بـ DateTime.utc(1970).
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../core/constants.dart';
import 'billing_service.dart';
import 'storage_service.dart';

class FreeQuotaService extends StateNotifier<QuotaState> {
  FreeQuotaService({StorageService? storage})
      : _storage = storage ?? storageService,
        super(QuotaState()) {
    _load();
  }

  static const _kUsed = 'free_quota_used';
  static const _kLastReset = 'free_quota_last_reset';

  // حُفظت هذه الـ keys كـ public لأن الاختبارات تعتمد عليها.
  static const monthKey = _kLastReset;
  static const usedKey = _kUsed;

  final StorageService _storage;

  void _load() {
    final raw = _storage.getString(_kLastReset);
    final now = DateTime.now();
    if (raw == null || _shouldReset(raw, now)) {
      _reset(now);
      return;
    }
    final used = (_storage.get(_kUsed) as int? ?? 0)
        .clamp(0, AppConstants.freeMonthlyQuota);
    state = QuotaState(used: used, lastReset: _parseMonth(raw));
  }

  DateTime _parseMonth(String value) {
    // دعم الصيغتين: 'YYYY-MM' و ISO-8601 كاملاً.
    final parts = value.split('-');
    if (parts.length == 2) {
      final y = int.tryParse(parts[0]);
      final m = int.tryParse(parts[1]);
      if (y != null && m != null) return DateTime(y, m);
    }
    return DateTime.tryParse(value) ?? DateTime.utc(1970);
  }

  bool _shouldReset(String value, DateTime now) {
    try {
      final dt = _parseMonth(value);
      // إذا كانت _parseMonth أعادت epoch (فشل التحليل) → أعد الضبط.
      if (dt.year == 1970 && dt.month == 1) return true;
      return dt.year != now.year || dt.month != now.month;
    } catch (_) {
      return true;
    }
  }

  void _reset(DateTime now) {
    // _reset متزامن لأنه يُستدعى من المُنشئ. نستخدم unawaited pattern.
    _storage.set(_kUsed, 0);
    _storage.set(_kLastReset, now.toIso8601String());
    state = QuotaState(used: 0, lastReset: now);
  }

  void checkReset() {
    final raw = _storage.getString(_kLastReset);
    if (raw == null || _shouldReset(raw, DateTime.now())) {
      _reset(DateTime.now());
    }
  }

  bool canUse({bool isPro = false}) {
    if (isPro) return true;
    checkReset();
    return remaining > 0;
  }

  Future<bool> consume({int images = 1}) async {
    if (images <= 0 || !canUse() || images > remaining) return false;
    final next = used + images;
    await _storage.set(_kUsed, next);
    state = state.copyWith(used: next);
    return true;
  }

  /// Gives back one operation whose result the user never received.
  ///
  /// A failed edit used to keep its slot: the charge happened before the work,
  /// so a native failure cost the user one of three monthly operations and
  /// produced nothing. Clamped at zero because the count must never go
  /// negative — a negative used value would silently grant extra operations.
  Future<void> refundOne() async {
    final next = (used - 1).clamp(0, AppConstants.freeMonthlyQuota);
    await _storage.set(_kUsed, next);
    state = state.copyWith(used: next);
  }

  Future<void> forceReset() async {
    final now = DateTime.now();
    await _storage.set(_kUsed, 0);
    await _storage.set(_kLastReset, now.toIso8601String());
    state = QuotaState(used: 0, lastReset: now);
  }

  int get used => state.used;
  int get remaining => (AppConstants.freeMonthlyQuota - used).clamp(0, 999);
  String get month => '${state.lastReset.year.toString().padLeft(4, '0')}-'
      '${state.lastReset.month.toString().padLeft(2, '0')}';
  DateTime get nextReset {
    final now = DateTime.now();
    return DateTime(now.year, now.month + 1, 1);
  }
}

class QuotaState {
  final int used;
  // Fix H2: lastReset لم يعد nullable بـ _EpochDate — قيمته الافتراضية
  // هي DateTime.utc(1970) بشكل صريح وآمن.
  final DateTime lastReset;

  QuotaState({this.used = 0, DateTime? lastReset})
      : lastReset = lastReset ?? _kEpoch;

  // ثابت آمن بدل _EpochDate التي كانت تُعيد noSuchMethod.
  static final DateTime _kEpoch = DateTime.utc(1970);

  int get remaining => (AppConstants.freeMonthlyQuota - used).clamp(0, 999);
  DateTime get nextReset {
    final now = DateTime.now();
    return DateTime(now.year, now.month + 1, 1);
  }

  QuotaState copyWith({int? used, DateTime? lastReset}) => QuotaState(
        used: used ?? this.used,
        lastReset: lastReset ?? this.lastReset,
      );
}

/// A disposable mirror of the billing service's [FreeQuotaService].
///
/// Riverpod owns the lifetime of a `StateNotifierProvider`'s notifier and
/// disposes it with the scope, which is wrong for a notifier that outlives the
/// UI. This view forwards reads and writes to the real service and mirrors its
/// state, so the container can dispose the view freely without touching the
/// app-wide quota.
class QuotaView extends StateNotifier<QuotaState> {
  QuotaView(this._source) : super(_source.state) {
    // `StateNotifier.addListener` takes the value and returns the remover,
    // unlike `ChangeNotifier`: it is defined in `state_notifier`, not Flutter.
    _stopMirroring = _source.addListener(_mirror);
  }

  final FreeQuotaService _source;

  /// Returned by `addListener`; null once the mirror has been stopped.
  void Function()? _stopMirroring;

  void _mirror(QuotaState next) {
    // After the scope is gone the view itself is disposed; copying into a
    // disposed notifier would throw from inside the source's listener.
    if (!mounted) return;
    state = next;
  }

  void stopMirroring() {
    _stopMirroring?.call();
    _stopMirroring = null;
  }

  @override
  void dispose() {
    stopMirroring();
    super.dispose();
  }

  int get used => _source.used;
  int get remaining => _source.remaining;
  String get month => _source.month;
  DateTime get nextReset => _source.nextReset;

  bool canUse({bool isPro = false}) => _source.canUse(isPro: isPro);
  Future<bool> consume({int images = 1}) => _source.consume(images: images);
  Future<void> refundOne() => _source.refundOne();
  Future<void> forceReset() => _source.forceReset();
  void checkReset() => _source.checkReset();
}

final freeQuotaServiceProvider = Provider<FreeQuotaService>(
  (ref) => ref.watch(billingProvider).freeQuota,
);

/// The monthly allowance as the UI sees it.
///
/// It must not hand out `BillingService.freeQuota` itself: a
/// `StateNotifierProvider` disposes the notifier it returns when the scope is
/// torn down, and that notifier is owned by the app-wide billing service. The
/// first scope to die therefore disposed the global quota and every later read
/// threw `Bad state: Tried to use FreeQuotaService after dispose` - reproduced
/// by `test/home_layout_test.dart` in Dec 2026, and in the app on a hot restart
/// or when a second `ProviderScope` mounted. Returning a [QuotaView] keeps the
/// container's disposal to itself.
final freeQuotaProvider = StateNotifierProvider<QuotaView, QuotaState>((ref) {
  final service = ref.watch(freeQuotaServiceProvider);
  return QuotaView(service);
});
