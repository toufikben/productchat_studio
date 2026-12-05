import '../../l10n/app_localizations.dart';

/// Words for a promo-code result token.
///
/// `PromoCodeService` returns tokens (`PROMO_OK:credits:10`) rather than
/// sentences because it has no BuildContext. This extension is the only place
/// that turns them into text.
///
/// An unrecognised token returns `null` so the caller can fall back to showing
/// the raw string, which is the honest failure: better to show a token than to
/// invent a message that misdescribes what happened to the user's purchase.
extension PromoResultL10n on AppLocalizations {
  String? promoMessage(String token) {
    if (token == 'PROMO_EMPTY') return promoEnterCode;
    if (token == 'PROMO_USED') return promoAlreadyUsed;
    if (token == 'PROMO_INVALID') return promoInvalid;
    if (token == 'PROMO_EXPIRED') return promoExpired;
    if (token == 'PROMO_OK') return promoApplied;

    if (token.startsWith('PROMO_OK:')) {
      final parts = token.split(':');
      if (parts.length == 3) {
        final type = parts[1];
        final amount = int.tryParse(parts[2]);
        if (amount != null) {
          switch (type) {
            case 'credits':
              return promoCreditsAdded(amount);
            case 'free_pro':
              return promoProActivated(amount);
            case 'discount':
              return promoDiscountApplied(amount);
          }
        }
      }
    }

    return null;
  }
}
