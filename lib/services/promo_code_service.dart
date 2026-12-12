import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';

import 'billing_service.dart';

class PromoCode {
  final String code;
  final String type; // 'credits', 'discount', 'free_pro'
  final int value;
  final DateTime? expiresAt;
  final int? maxUses;
  final int? currentUses;

  const PromoCode({
    required this.code,
    required this.type,
    required this.value,
    this.expiresAt,
    this.maxUses,
    this.currentUses,
  });
}

class PromoResult {
  final bool ok;

  /// A stable token, not a sentence: `PROMO_OK`, `PROMO_EMPTY`,
  /// `PROMO_USED`, `PROMO_INVALID`, `PROMO_EXPIRED`, or `PROMO_OK:<type>:<n>`.
  ///
  /// The service has no BuildContext, so it cannot translate. Returning a token
  /// lets the screen supply the words in the user's language.
  final String message;
  final PromoCode? code;
  const PromoResult({required this.ok, required this.message, this.code});
}

/// PromoCodeService — يدير أكواد الخصم والعروض.
///
/// ⚠️ ملاحظة أمنية: التحقق الحقيقي يحتاج خادماً.
/// هذا التحقق محلي للنسخة الأولية فقط.
class PromoCodeService {
  static const _box = 'promos';
  static const _usedKey = 'used_promos';

  /// أكواد افتراضية (يمكن تحديثها محلياً أو من الخادم لاحقاً).
  static const _builtInCodes = <String, PromoCode>{
    'WELCOME10': PromoCode(
      code: 'WELCOME10',
      type: 'credits',
      value: 10,
    ),
    'LAUNCH50': PromoCode(
      code: 'LAUNCH50',
      type: 'credits',
      value: 50,
    ),
    'PRO7DAY': PromoCode(
      code: 'PRO7DAY',
      type: 'free_pro',
      value: 7, // 7 days
    ),
    'SAVE20': PromoCode(
      code: 'SAVE20',
      type: 'discount',
      value: 20, // 20%
    ),
  };

  Future<PromoResult> redeem(String code) async {
    final normalized = code.trim().toUpperCase();

    if (normalized.isEmpty) {
      return const PromoResult(ok: false, message: 'PROMO_EMPTY');
    }

    final used = List<String>.from(
        Hive.box<dynamic>('settings').get(_usedKey, defaultValue: []) as List);
    if (used.contains(normalized)) {
      return const PromoResult(ok: false, message: 'PROMO_USED');
    }

    final promo = _builtInCodes[normalized];
    if (promo == null) {
      return const PromoResult(ok: false, message: 'PROMO_INVALID');
    }

    // ─── فحص الصلاحية ───
    if (promo.expiresAt != null && DateTime.now().isAfter(promo.expiresAt!)) {
      return const PromoResult(ok: false, message: 'PROMO_EXPIRED');
    }

    // ─── تطبيق المكافأة ───
    switch (promo.type) {
      case 'credits':
        await billingService.grantCredits(promo.value);
        break;
      case 'free_pro':
        // Grant through ProService — writing the Hive `settings` key left
        // the entitlement invisible to every ProService consumer.
        await billingService.proService.activateLocalTrial(
          duration: Duration(days: promo.value),
          sourceId: 'promo_$normalized',
        );
        break;
      case 'discount':
        // حفظ الخصم لتطبيقه في الدفع
        await Hive.box<dynamic>('settings').put('active_discount', promo.value);
        break;
    }

    // ─── تسجيل الاستخدام ───
    used.add(normalized);
    await Hive.box<dynamic>('settings').put(_usedKey, used);

    return PromoResult(
      ok: true,
      message: _successToken(promo),
      code: promo,
    );
  }

  String _successToken(PromoCode promo) {
    // The reward's size is data the sentence needs, so it travels in the token.
    switch (promo.type) {
      case 'credits':
        return 'PROMO_OK:credits:${promo.value}';
      case 'free_pro':
        return 'PROMO_OK:free_pro:${promo.value}';
      case 'discount':
        return 'PROMO_OK:discount:${promo.value}';
      default:
        return 'PROMO_OK';
    }
  }

  int getUsedCount() =>
      (Hive.box<dynamic>('settings').get(_usedKey, defaultValue: []) as List)
          .length;

  Future<void> clearHistory() async {
    await Hive.box<dynamic>('settings').put(_usedKey, <String>[]);
  }

  /// توليد كود جديد (للمطورين).
  String generateCode({int length = 8}) {
    const chars = 'ABCDEFGHJKLMNPQRSTUVWXYZ23456789';
    final uuid = const Uuid().v4().replaceAll('-', '');
    return uuid.substring(0, length).toUpperCase();
  }
}
