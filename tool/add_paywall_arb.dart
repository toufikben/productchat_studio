import 'dart:convert';
import 'dart:io';

/// Adds the paywall's strings.
///
/// Every Free user reaches this screen, and it is the one screen where the copy
/// has to be understood exactly - it is where money changes hands. An English
/// paywall in an Arabic app is not just untidy, it is a reason to abandon the
/// purchase.
void main() {
  const keys = <String, Map<String, String>>{
    'paywallTitle': {
      'en': 'Unlock ProductChat Studio',
      'ar': 'افتح ProductChat Studio',
      'de': 'ProductChat Studio freischalten',
      'es': 'Desbloquea ProductChat Studio',
      'fa': 'ProductChat Studio را باز کنید',
      'fr': 'Débloquer ProductChat Studio',
      'hi': 'ProductChat Studio अनलॉक करें',
      'id': 'Buka ProductChat Studio',
      'it': 'Sblocca ProductChat Studio',
      'ja': 'ProductChat Studio を解放',
      'ko': 'ProductChat Studio 잠금 해제',
      'pt': 'Desbloquear o ProductChat Studio',
      'ru': 'Открыть ProductChat Studio',
      'tr': 'ProductChat Studio\'nun kilidini aç',
      'ur': 'ProductChat Studio کھولیں',
      'zh': '解锁 ProductChat Studio',
    },
    'paywallAvailableCredits': {
      'en': 'Available credits',
      'ar': 'الأرصدة المتاحة',
      'de': 'Verfügbare Credits',
      'es': 'Créditos disponibles',
      'fa': 'اعتبار موجود',
      'fr': 'Crédits disponibles',
      'hi': 'उपलब्ध क्रेडिट',
      'id': 'Kredit tersedia',
      'it': 'Crediti disponibili',
      'ja': '利用可能なクレジット',
      'ko': '사용 가능한 크레딧',
      'pt': 'Créditos disponíveis',
      'ru': 'Доступные кредиты',
      'tr': 'Kullanılabilir kredi',
      'ur': 'دستیاب کریڈٹس',
      'zh': '可用额度',
    },
    'paywallFreeMonthly': {
      'en': 'Free monthly images',
      'ar': 'صور مجانية شهرياً',
      'de': 'Kostenlose Bilder pro Monat',
      'es': 'Imágenes gratis al mes',
      'fa': 'عکس‌های رایگان ماهانه',
      'fr': 'Images gratuites par mois',
      'hi': 'मुफ़्त मासिक तस्वीरें',
      'id': 'Gambar gratis per bulan',
      'it': 'Immagini gratuite al mese',
      'ja': '毎月の無料枚数',
      'ko': '월 무료 이미지',
      'pt': 'Imagens grátis por mês',
      'ru': 'Бесплатные фото в месяц',
      'tr': 'Aylık ücretsiz görsel',
      'ur': 'ماہانہ مفت تصاویر',
      'zh': '每月免费张数',
    },
    'paywallFreeAnyTool': {
      'en': 'Any tool, with a Free watermark',
      'ar': 'كل الأدوات، مع علامة مائية',
      'de': 'Alle Werkzeuge, mit Wasserzeichen',
      'es': 'Todas las herramientas, con marca de agua',
      'fa': 'همه ابزارها، با واترمارک',
      'fr': 'Tous les outils, avec filigrane',
      'hi': 'सभी टूल, वॉटरमार्क के साथ',
      'id': 'Semua alat, dengan tanda air',
      'it': 'Tutti gli strumenti, con filigrana',
      'ja': '全ツール、透かし入り',
      'ko': '모든 도구, 워터마크 포함',
      'pt': 'Todas as ferramentas, com marca d\'água',
      'ru': 'Все инструменты, с водяным знаком',
      'tr': 'Tüm araçlar, filigranlı',
      'ur': 'تمام اوزار، واٹر مارک کے ساتھ',
      'zh': '全部工具，含水印',
    },
    'paywallTrialTitle': {
      'en': 'Try Pro free for 7 days',
      'ar': 'جرّب النسخة الاحترافية مجاناً 7 أيام',
      'de': 'Pro 7 Tage kostenlos testen',
      'es': 'Prueba Pro gratis 7 días',
      'fa': 'نسخه حرفه‌ای را ۷ روز رایگان امتحان کنید',
      'fr': 'Essayez Pro gratuitement 7 jours',
      'hi': 'Pro को 7 दिन मुफ़्त आज़माएँ',
      'id': 'Coba Pro gratis 7 hari',
      'it': 'Prova Pro gratis per 7 giorni',
      'ja': 'Pro を7日間無料で試す',
      'ko': 'Pro 7일 무료 체험',
      'pt': 'Experimente o Pro grátis por 7 dias',
      'ru': 'Попробуйте Pro 7 дней бесплатно',
      'tr': 'Pro\'yu 7 gün ücretsiz dene',
      'ur': 'Pro 7 دن مفت آزمائیں',
      'zh': '免费试用专业版 7 天',
    },
    'paywallTrialSub': {
      'en': 'No credit card required',
      'ar': 'لا حاجة لبطاقة ائتمان',
      'de': 'Keine Kreditkarte nötig',
      'es': 'No hace falta tarjeta',
      'fa': 'به کارت بانکی نیازی نیست',
      'fr': 'Aucune carte bancaire requise',
      'hi': 'क्रेडिट कार्ड की ज़रूरत नहीं',
      'id': 'Tanpa kartu kredit',
      'it': 'Nessuna carta di credito richiesta',
      'ja': 'クレジットカード不要',
      'ko': '신용카드 필요 없음',
      'pt': 'Sem cartão de crédito',
      'ru': 'Без банковской карты',
      'tr': 'Kredi kartı gerekmez',
      'ur': 'کریڈٹ کارڈ کی ضرورت نہیں',
      'zh': '无需信用卡',
    },
    'paywallStart': {
      'en': 'Start',
      'ar': 'ابدأ',
      'de': 'Starten',
      'es': 'Empezar',
      'fa': 'شروع',
      'fr': 'Commencer',
      'hi': 'शुरू करें',
      'id': 'Mulai',
      'it': 'Inizia',
      'ja': '開始',
      'ko': '시작',
      'pt': 'Começar',
      'ru': 'Начать',
      'tr': 'Başla',
      'ur': 'شروع کریں',
      'zh': '开始',
    },
    'paywallHavePromo': {
      'en': 'Have a promo code?',
      'ar': 'لديك رمز خصم؟',
      'de': 'Gutscheincode vorhanden?',
      'es': '¿Tienes un código promocional?',
      'fa': 'کد تخفیف دارید؟',
      'fr': 'Vous avez un code promo ?',
      'hi': 'प्रोमो कोड है?',
      'id': 'Punya kode promo?',
      'it': 'Hai un codice promozionale?',
      'ja': 'プロモコードをお持ちですか？',
      'ko': '프로모션 코드가 있으신가요?',
      'pt': 'Tem um código promocional?',
      'ru': 'Есть промокод?',
      'tr': 'Promosyon kodunuz var mı?',
      'ur': 'پرومو کوڈ ہے؟',
      'zh': '有优惠码吗？',
    },
    'paywallSectionLifetime': {
      'en': 'Lifetime',
      'ar': 'مدى الحياة',
      'de': 'Lebenslang',
      'es': 'De por vida',
      'fa': 'مادام‌العمر',
      'fr': 'À vie',
      'hi': 'लाइफ़टाइम',
      'id': 'Seumur hidup',
      'it': 'A vita',
      'ja': '買い切り',
      'ko': '평생 이용',
      'pt': 'Vitalício',
      'ru': 'Навсегда',
      'tr': 'Ömürlük',
      'ur': 'لائف ٹائم',
      'zh': '终身版',
    },
    'paywallSectionSubscriptions': {
      'en': 'Subscriptions',
      'ar': 'الاشتراكات',
      'de': 'Abonnements',
      'es': 'Suscripciones',
      'fa': 'اشتراک‌ها',
      'fr': 'Abonnements',
      'hi': 'सदस्यताएँ',
      'id': 'Langganan',
      'it': 'Abbonamenti',
      'ja': 'サブスクリプション',
      'ko': '구독',
      'pt': 'Assinaturas',
      'ru': 'Подписки',
      'tr': 'Abonelikler',
      'ur': 'سبسکرپشنز',
      'zh': '订阅',
    },
    'paywallSectionCredits': {
      'en': 'Credits',
      'ar': 'الأرصدة',
      'de': 'Credits',
      'es': 'Créditos',
      'fa': 'اعتبار',
      'fr': 'Crédits',
      'hi': 'क्रेडिट',
      'id': 'Kredit',
      'it': 'Crediti',
      'ja': 'クレジット',
      'ko': '크레딧',
      'pt': 'Créditos',
      'ru': 'Кредиты',
      'tr': 'Kredi',
      'ur': 'کریڈٹس',
      'zh': '额度',
    },
    'paywallNotConfigured': {
      'en': 'Products are not available in Google Play yet.',
      'ar': 'المنتجات غير متاحة في Google Play بعد.',
      'de': 'Produkte sind noch nicht in Google Play verfügbar.',
      'es': 'Los productos aún no están disponibles en Google Play.',
      'fa': 'محصولات هنوز در Google Play موجود نیستند.',
      'fr': 'Les produits ne sont pas encore disponibles sur Google Play.',
      'hi': 'उत्पाद अभी Google Play में उपलब्ध नहीं हैं।',
      'id': 'Produk belum tersedia di Google Play.',
      'it': 'I prodotti non sono ancora disponibili su Google Play.',
      'ja': '商品はまだ Google Play で利用できません。',
      'ko': '상품이 아직 Google Play에 없습니다.',
      'pt': 'Os produtos ainda não estão disponíveis no Google Play.',
      'ru': 'Товары пока недоступны в Google Play.',
      'tr': 'Ürünler henüz Google Play\'de mevcut değil.',
      'ur': 'مصنوعات ابھی Google Play میں دستیاب نہیں۔',
      'zh': '商品暂未在 Google Play 上架。',
    },
    'paywallRetryPlay': {
      'en': 'Retry Google Play connection',
      'ar': 'أعد محاولة الاتصال بـ Google Play',
      'de': 'Google Play-Verbindung wiederholen',
      'es': 'Reintentar la conexión con Google Play',
      'fa': 'اتصال به Google Play را دوباره امتحان کنید',
      'fr': 'Réessayer la connexion à Google Play',
      'hi': 'Google Play कनेक्शन दोबारा आज़माएँ',
      'id': 'Coba lagi koneksi Google Play',
      'it': 'Riprova la connessione a Google Play',
      'ja': 'Google Play 接続を再試行',
      'ko': 'Google Play 연결 다시 시도',
      'pt': 'Repetir a conexão com o Google Play',
      'ru': 'Повторить подключение к Google Play',
      'tr': 'Google Play bağlantısını yeniden dene',
      'ur': 'Google Play کنکشن دوبارہ آزمائیں',
      'zh': '重试 Google Play 连接',
    },
    'paywallFinePrint': {
      'en': 'Google Play prices are shown when available. Credits are not '
          'added for pending, failed or restored consumable purchases. Pro '
          'access requires a verified entitlement.',
      'ar': 'تُعرض أسعار Google Play عند توفرها. لا تُضاف الأرصدة للمشتريات '
          'المعلّقة أو الفاشلة أو المستعادة. الوصول إلى الاحترافية يتطلب '
          'تحققاً من الاستحقاق.',
      'de': 'Google Play-Preise werden angezeigt, sobald verfügbar. Credits '
          'werden für ausstehende, fehlgeschlagene oder wiederhergestellte '
          'Verbrauchskäufe nicht gutgeschrieben. Pro-Zugang erfordert eine '
          'bestätigte Berechtigung.',
      'es': 'Los precios de Google Play se muestran cuando están disponibles. '
          'No se añaden créditos por compras pendientes, fallidas o '
          'restauradas. El acceso Pro requiere una compra verificada.',
      'fa': 'قیمت‌های Google Play در صورت وجود نمایش داده می‌شوند. برای خریدهای '
          'در انتظار، ناموفق یا بازیابی‌شده اعتبار اضافه نمی‌شود. دسترسی حرفه‌ای '
          'نیازمند تأیید مالکیت است.',
      'fr': 'Les prix Google Play s\'affichent lorsqu\'ils sont disponibles. '
          'Aucun crédit n\'est ajouté pour les achats en attente, échoués ou '
          'restaurés. L\'accès Pro nécessite une autorisation vérifiée.',
      'hi': 'Google Play की कीमतें उपलब्ध होने पर दिखती हैं। लंबित, विफल या '
          'बहाल खरीद पर क्रेडिट नहीं जुड़ते। प्रो एक्सेस के लिए सत्यापित '
          'पात्रता ज़रूरी है।',
      'id': 'Harga Google Play ditampilkan bila tersedia. Kredit tidak '
          'ditambahkan untuk pembelian tertunda, gagal, atau dipulihkan. '
          'Akses Pro memerlukan hak yang terverifikasi.',
      'it': 'I prezzi di Google Play vengono mostrati quando disponibili. I '
          'crediti non vengono aggiunti per acquisti in sospeso, non riusciti '
          'o ripristinati. L\'accesso Pro richiede un diritto verificato.',
      'ja': 'Google Play の価格は取得でき次第表示されます。保留中・失敗・復元された'
          '消費型購入にはクレジットは追加されません。Pro の利用には検証済みの'
          '購入権が必要です。',
      'ko': 'Google Play 가격은 확인되는 대로 표시됩니다. 대기 중이거나 실패했거나 '
          '복원된 소모성 구매에는 크레딧이 추가되지 않습니다. Pro 이용에는 확인된 '
          '구매 권한이 필요합니다.',
      'pt': 'Os preços do Google Play aparecem quando disponíveis. Créditos '
          'não são adicionados para compras pendentes, falhadas ou '
          'restauradas. O acesso Pro exige uma compra verificada.',
      'ru': 'Цены Google Play показываются, когда доступны. Кредиты не '
          'начисляются за ожидающие, неудачные или восстановленные покупки. '
          'Для доступа к Pro нужен подтверждённый статус.',
      'tr': 'Google Play fiyatları mevcut olduğunda gösterilir. Bekleyen, '
          'başarısız veya geri yüklenen tüketilebilir alımlar için kredi '
          'eklenmez. Pro erişimi doğrulanmış bir hak gerektirir.',
      'ur': 'Google Play کی قیمتیں دستیاب ہونے پر دکھائی جاتی ہیں۔ زیرِ التوا، '
          'ناکام یا بحال شدہ خریداری پر کریڈٹس شامل نہیں ہوتے۔ پرو رسائی کے لیے '
          'تصدیق شدہ حق درکار ہے۔',
      'zh': 'Google Play 价格在可获取时显示。待处理、失败或已恢复的消耗型购买不会'
          '增加额度。专业版访问需要经过验证的购买凭证。',
    },
    'paywallLifetimeTitle': {
      'en': 'Lifetime Pro',
      'ar': 'الاحترافية مدى الحياة',
      'de': 'Pro lebenslang',
      'es': 'Pro de por vida',
      'fa': 'حرفه‌ای مادام‌العمر',
      'fr': 'Pro à vie',
      'hi': 'लाइफ़टाइम प्रो',
      'id': 'Pro seumur hidup',
      'it': 'Pro a vita',
      'ja': '買い切り Pro',
      'ko': '평생 Pro',
      'pt': 'Pro vitalício',
      'ru': 'Pro навсегда',
      'tr': 'Ömürlük Pro',
      'ur': 'لائف ٹائم پرو',
      'zh': '终身专业版',
    },
    'paywallLifetimeSub': {
      'en': 'Every Pro feature, forever',
      'ar': 'كل ميزات الاحترافية، للأبد',
      'de': 'Alle Pro-Funktionen, für immer',
      'es': 'Todas las funciones Pro, para siempre',
      'fa': 'همه ویژگی‌های حرفه‌ای، برای همیشه',
      'fr': 'Toutes les fonctions Pro, pour toujours',
      'hi': 'सभी प्रो सुविधाएँ, हमेशा के लिए',
      'id': 'Semua fitur Pro, selamanya',
      'it': 'Tutte le funzioni Pro, per sempre',
      'ja': 'すべての Pro 機能を永久に',
      'ko': '모든 Pro 기능을 영구히',
      'pt': 'Todas as funções Pro, para sempre',
      'ru': 'Все функции Pro навсегда',
      'tr': 'Tüm Pro özellikleri, sonsuza dek',
      'ur': 'تمام پرو خصوصیات، ہمیشہ کے لیے',
      'zh': '永久使用全部专业版功能',
    },
    'paywallSubTitle': {
      'en': '{name} — Pro subscription',
      'ar': '{name} — اشتراك احترافي',
      'de': '{name} — Pro-Abo',
      'es': '{name} — suscripción Pro',
      'fa': '{name} — اشتراک حرفه‌ای',
      'fr': '{name} — abonnement Pro',
      'hi': '{name} — प्रो सदस्यता',
      'id': '{name} — langganan Pro',
      'it': '{name} — abbonamento Pro',
      'ja': '{name} — Pro サブスクリプション',
      'ko': '{name} — Pro 구독',
      'pt': '{name} — assinatura Pro',
      'ru': '{name} — подписка Pro',
      'tr': '{name} — Pro aboneliği',
      'ur': '{name} — پرو سبسکرپشن',
      'zh': '{name} — 专业版订阅',
    },
    'paywallSubSub': {
      'en': 'Pro access; verified separately',
      'ar': 'وصول احترافي؛ يُتحقق منه بشكل منفصل',
      'de': 'Pro-Zugang; separat bestätigt',
      'es': 'Acceso Pro; verificado aparte',
      'fa': 'دسترسی حرفه‌ای؛ جداگانه تأیید می‌شود',
      'fr': 'Accès Pro ; vérifié séparément',
      'hi': 'प्रो एक्सेस; अलग से सत्यापित',
      'id': 'Akses Pro; diverifikasi terpisah',
      'it': 'Accesso Pro; verificato separatamente',
      'ja': 'Pro アクセス。別途検証されます',
      'ko': 'Pro 이용; 별도로 확인됩니다',
      'pt': 'Acesso Pro; verificado separadamente',
      'ru': 'Доступ Pro; подтверждается отдельно',
      'tr': 'Pro erişimi; ayrıca doğrulanır',
      'ur': 'پرو رسائی؛ الگ سے تصدیق ہوتی ہے',
      'zh': '专业版权限；单独验证',
    },
    'paywallCreditsCount': {
      'en': '{count} credits',
      'ar': '{count} رصيد',
      'de': '{count} Credits',
      'es': '{count} créditos',
      'fa': '{count} اعتبار',
      'fr': '{count} crédits',
      'hi': '{count} क्रेडिट',
      'id': '{count} kredit',
      'it': '{count} crediti',
      'ja': '{count} クレジット',
      'ko': '크레딧 {count}개',
      'pt': '{count} créditos',
      'ru': '{count} кредитов',
      'tr': '{count} kredi',
      'ur': '{count} کریڈٹس',
      'zh': '{count} 额度',
    },
  };

  const placeholders = <String, Map<String, dynamic>>{
    'paywallSubTitle': {
      'name': {'type': 'String'},
    },
    'paywallCreditsCount': {
      'count': {'type': 'int'},
    },
  };

  const descriptions = <String, String>{
    'paywallSubTitle': 'Subscription product name, then the plan kind.',
    'paywallCreditsCount': 'How many credits a top-up pack contains.',
  };

  var added = 0;

  for (final locale in const [
    'en', 'ar', 'de', 'es', 'fa', 'fr', 'hi', 'id',
    'it', 'ja', 'ko', 'pt', 'ru', 'tr', 'ur', 'zh',
  ]) {
    final file = File('lib/l10n/app_$locale.arb');
    if (!file.existsSync()) {
      stderr.writeln('missing ${file.path}');
      continue;
    }

    final lines = file.readAsStringSync().split('\n');
    var close = lines.lastIndexWhere((l) => l.trim() == '}');
    if (close < 0) {
      stderr.writeln('no closing brace in ${file.path}');
      continue;
    }

    for (final entry in keys.entries) {
      if (lines.any((l) => l.trim().startsWith('"${entry.key}":'))) continue;
      final value = entry.value[locale];
      if (value == null) {
        stderr.writeln('no $locale translation for ${entry.key}');
        continue;
      }

      var last = close - 1;
      while (last >= 0 && lines[last].trim().isEmpty) {
        last--;
      }
      if (last >= 0) {
        final trimmed = lines[last].trimRight();
        if (!trimmed.endsWith(',')) lines[last] = '$trimmed,';
      }

      close = lines.lastIndexWhere((l) => l.trim() == '}');
      lines.insert(close, '  "${entry.key}": ${jsonEncode(value)},');
      added++;
    }

    close = lines.lastIndexWhere((l) => l.trim() == '}');
    var last = close - 1;
    while (last >= 0 && lines[last].trim().isEmpty) {
      last--;
    }
    if (last >= 0) {
      final trimmed = lines[last].trimRight();
      if (trimmed.endsWith(',')) {
        lines[last] = trimmed.substring(0, trimmed.length - 1);
      }
    }

    file.writeAsStringSync(lines.join('\n'));
  }

  stdout.writeln('keys written: $added');

  final enFile = File('lib/l10n/app_en.arb');
  final enLines = enFile.readAsStringSync().split('\n');
  for (final entry in placeholders.entries) {
    final metaKey = '@${entry.key}';
    if (enLines.any((l) => l.trim().startsWith('"$metaKey":'))) continue;

    var close = enLines.lastIndexWhere((l) => l.trim() == '}');
    var last = close - 1;
    while (last >= 0 && enLines[last].trim().isEmpty) {
      last--;
    }
    if (last >= 0) {
      final trimmed = enLines[last].trimRight();
      if (!trimmed.endsWith(',')) enLines[last] = '$trimmed,';
    }

    final block = StringBuffer('  "$metaKey": {');
    final desc = descriptions[entry.key];
    if (desc != null) block.write('\n    "description": ${jsonEncode(desc)},');
    block.write('\n    "placeholders": ${jsonEncode(entry.value)}\n');
    block.write('  },');

    close = enLines.lastIndexWhere((l) => l.trim() == '}');
    enLines.insert(close, block.toString());
  }

  var enClose = enLines.lastIndexWhere((l) => l.trim() == '}');
  var enLast = enClose - 1;
  while (enLast >= 0 && enLines[enLast].trim().isEmpty) {
    enLast--;
  }
  if (enLast >= 0) {
    final trimmed = enLines[enLast].trimRight();
    if (trimmed.endsWith(',')) {
      enLines[enLast] = trimmed.substring(0, trimmed.length - 1);
    }
  }
  enFile.writeAsStringSync(enLines.join('\n'));

  var bad = 0;
  for (final file in Directory('lib/l10n')
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.arb'))) {
    try {
      final json = jsonDecode(file.readAsStringSync()) as Map<String, dynamic>;
      stdout.writeln('${file.uri.pathSegments.last}: ${json.length}');
    } catch (e) {
      stdout.writeln('${file.uri.pathSegments.last}: INVALID - $e');
      bad++;
    }
  }
  stdout.writeln(bad == 0 ? 'all ARBs parse' : '$bad broken');
  exit(bad == 0 ? 0 : 1);
}
