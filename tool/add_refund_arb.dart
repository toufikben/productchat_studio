import 'dart:convert';
import 'dart:io';

/// The refund policy, in every locale the app ships.
///
/// ## Why this is translated at all
///
/// A policy a user cannot read is not a policy - it is decoration. Leaving this
/// screen in English meant a non-English user had no way to learn what happens
/// to their money, on the one screen that exists to explain exactly that.
///
/// ## Why it carries a precedence clause
///
/// This text is translated but has *not* been reviewed by a lawyer in any of
/// these languages. Translating legal prose risks a term that reads correctly
/// but carries a different obligation - which is worse than no translation,
/// because it looks authoritative. So every locale carries a notice that the
/// English version governs in case of discrepancy, and the English text stays
/// the source of truth. `refundPolicyPrecedence` is that notice.
///
/// TODO(legal): have a human review each translation before a public release,
/// then remove or narrow the precedence notice.
void main() {
  const keys = <String, Map<String, String>>{
    'refundTitle': {
      'en': 'Refund Policy',
      'ar': 'سياسة الاسترداد',
      'de': 'Rückerstattungsrichtlinie',
      'es': 'Política de reembolso',
      'fa': 'سیاست بازپرداخت',
      'fr': 'Politique de remboursement',
      'hi': 'धनवापसी नीति',
      'id': 'Kebijakan Pengembalian Dana',
      'it': 'Politica di rimborso',
      'ja': '返金ポリシー',
      'ko': '환불 정책',
      'pt': 'Política de reembolso',
      'ru': 'Политика возврата средств',
      'tr': 'İade Politikası',
      'ur': 'رقم واپسی کی پالیسی',
      'zh': '退款政策',
    },
    'refundUpdated': {
      'en': 'Last updated: September 15, 2026',
      'ar': 'آخر تحديث: 15 سبتمبر 2026',
      'de': 'Zuletzt aktualisiert: 15. September 2026',
      'es': 'Última actualización: 15 de septiembre de 2026',
      'fa': 'آخرین به‌روزرسانی: ۱۵ سپتامبر ۲۰۲۶',
      'fr': 'Dernière mise à jour : 15 septembre 2026',
      'hi': 'अंतिम अद्यतन: 15 सितंबर 2026',
      'id': 'Terakhir diperbarui: 15 September 2026',
      'it': 'Ultimo aggiornamento: 15 settembre 2026',
      'ja': '最終更新日：2026年9月15日',
      'ko': '최종 업데이트: 2026년 9월 15일',
      'pt': 'Última atualização: 15 de setembro de 2026',
      'ru': 'Последнее обновление: 15 сентября 2026 г.',
      'tr': 'Son güncelleme: 15 Eylül 2026',
      'ur': 'آخری تازہ کاری: 15 ستمبر 2026',
      'zh': '最后更新：2026 年 9 月 15 日',
    },
    'refundPrecedence': {
      'en': 'This translation is provided for convenience. If it differs from the English version, the English version governs.',
      'ar': 'هذه الترجمة مقدَّمة للتيسير فقط. عند وجود اختلاف مع النسخة الإنجليزية، تكون النسخة الإنجليزية هي المرجع.',
      'de': 'Diese Übersetzung dient nur der Orientierung. Bei Abweichungen ist die englische Fassung maßgeblich.',
      'es': 'Esta traducción se ofrece por comodidad. Si difiere de la versión en inglés, prevalece la versión en inglés.',
      'fa': 'این ترجمه فقط برای سهولت ارائه شده است. در صورت اختلاف با نسخه انگلیسی، نسخه انگلیسی معتبر است.',
      'fr': 'Cette traduction est fournie à titre indicatif. En cas de divergence avec la version anglaise, celle-ci prévaut.',
      'hi': 'यह अनुवाद केवल सुविधा के लिए है। अंग्रेज़ी संस्करण से भिन्न होने पर अंग्रेज़ी संस्करण मान्य होगा।',
      'id': 'Terjemahan ini hanya untuk kemudahan. Jika berbeda dari versi bahasa Inggris, versi bahasa Inggris yang berlaku.',
      'it': 'Questa traduzione è fornita per comodità. In caso di difformità prevale la versione inglese.',
      'ja': 'この翻訳は便宜のために提供されています。英語版と相違する場合は英語版が優先します。',
      'ko': '이 번역은 편의를 위해 제공됩니다. 영어 버전과 차이가 있을 경우 영어 버전이 우선합니다.',
      'pt': 'Esta tradução é fornecida por conveniência. Se divergir da versão em inglês, prevalece a versão em inglês.',
      'ru': 'Этот перевод предоставлен для удобства. В случае расхождений приоритет имеет английская версия.',
      'tr': 'Bu çeviri kolaylık için sağlanmıştır. İngilizce sürümden farklıysa İngilizce sürüm geçerlidir.',
      'ur': 'یہ ترجمہ صرف سہولت کے لیے ہے۔ انگریزی نسخے سے اختلاف کی صورت میں انگریزی نسخہ معتبر ہوگا۔',
      'zh': '本译文仅为方便阅读而提供。如与英文版本有出入，以英文版本为准。',
    },
    'refundS1Title': {
      'en': '1. Overview',
      'ar': '1. نظرة عامة',
      'de': '1. Überblick',
      'es': '1. Resumen',
      'fa': '۱. مرور کلی',
      'fr': '1. Aperçu',
      'hi': '1. अवलोकन',
      'id': '1. Ringkasan',
      'it': '1. Panoramica',
      'ja': '1. 概要',
      'ko': '1. 개요',
      'pt': '1. Visão geral',
      'ru': '1. Обзор',
      'tr': '1. Genel Bakış',
      'ur': '1. جائزہ',
      'zh': '1. 概述',
    },
    'refundS1Body': {
      'en': 'We want you to be completely satisfied with ProductChat Studio. If you are not satisfied, this policy explains your options.',
      'ar': 'نريد أن تكون راضياً تماماً عن ProductChat Studio. إن لم تكن راضياً، توضّح هذه السياسة الخيارات المتاحة لك.',
      'de': 'Wir möchten, dass du mit ProductChat Studio vollständig zufrieden bist. Falls nicht, erklärt diese Richtlinie deine Möglichkeiten.',
      'es': 'Queremos que quedes completamente satisfecho con ProductChat Studio. Si no lo estás, esta política explica tus opciones.',
      'fa': 'می‌خواهیم از ProductChat Studio کاملاً راضی باشید. اگر راضی نیستید، این سیاست گزینه‌های شما را توضیح می‌دهد.',
      'fr': 'Nous souhaitons que vous soyez entièrement satisfait de ProductChat Studio. Sinon, cette politique explique vos options.',
      'hi': 'हम चाहते हैं कि आप ProductChat Studio से पूरी तरह संतुष्ट हों। यदि नहीं, तो यह नीति आपके विकल्प बताती है।',
      'id': 'Kami ingin Anda sepenuhnya puas dengan ProductChat Studio. Jika tidak, kebijakan ini menjelaskan pilihan Anda.',
      'it': 'Vogliamo che tu sia pienamente soddisfatto di ProductChat Studio. In caso contrario, questa politica spiega le tue opzioni.',
      'ja': 'ProductChat Studio にご満足いただけることを願っています。ご満足いただけない場合、このポリシーで選択肢をご案内します。',
      'ko': 'ProductChat Studio에 만족하시길 바랍니다. 만족하지 못하셨다면 이 정책에서 선택지를 안내합니다.',
      'pt': 'Queremos que você fique totalmente satisfeito com o ProductChat Studio. Se não estiver, esta política explica suas opções.',
      'ru': 'Мы хотим, чтобы вы были полностью довольны ProductChat Studio. Если это не так, в этой политике описаны ваши возможности.',
      'tr': 'ProductChat Studio’dan tamamen memnun kalmanızı istiyoruz. Memnun kalmazsanız bu politika seçeneklerinizi açıklar.',
      'ur': 'ہم چاہتے ہیں کہ آپ ProductChat Studio سے مکمل مطمئن ہوں۔ اگر نہیں، تو یہ پالیسی آپ کے اختیارات بتاتی ہے۔',
      'zh': '我们希望你对 ProductChat Studio 完全满意。如果不满意，本政策说明了你可以选择的处理方式。',
    },
    'refundS2Title': {
      'en': '2. Subscriptions',
      'ar': '2. الاشتراكات',
      'de': '2. Abos',
      'es': '2. Suscripciones',
      'fa': '۲. اشتراک‌ها',
      'fr': '2. Abonnements',
      'hi': '2. सदस्यताएँ',
      'id': '2. Langganan',
      'it': '2. Abbonamenti',
      'ja': '2. サブスクリプション',
      'ko': '2. 구독',
      'pt': '2. Assinaturas',
      'ru': '2. Подписки',
      'tr': '2. Abonelikler',
      'ur': '2. سبسکرپشنز',
      'zh': '2. 订阅',
    },
    'refundS2Body': {
      'en': 'Subscriptions are managed by Google Play or the App Store.\n\nRefunds for subscriptions:\n• Within 48 hours: contact the app store directly\n• After 48 hours: refunds are at the store\'s discretion\n• Cancellations: you keep Pro until the end of the billing period',
      'ar': 'تُدار الاشتراكات عبر Google Play أو App Store.\n\nاسترداد الاشتراكات:\n• خلال 48 ساعة: تواصل مع متجر التطبيقات مباشرة\n• بعد 48 ساعة: الاسترداد وفقاً لتقدير المتجر\n• الإلغاء: تحتفظ بمزايا برو حتى نهاية فترة الفوترة',
      'de': 'Abos werden über Google Play oder den App Store verwaltet.\n\nRückerstattung für Abos:\n• Innerhalb von 48 Stunden: wende dich direkt an den App-Store\n• Nach 48 Stunden: Rückerstattung liegt im Ermessen des Stores\n• Kündigung: Pro bleibt bis zum Ende des Abrechnungszeitraums aktiv',
      'es': 'Las suscripciones se gestionan a través de Google Play o el App Store.\n\nReembolsos de suscripciones:\n• Dentro de 48 horas: contacta directamente con la tienda\n• Después de 48 horas: el reembolso queda a criterio de la tienda\n• Cancelaciones: conservas Pro hasta el final del periodo de facturación',
      'fa': 'اشتراک‌ها توسط Google Play یا App Store مدیریت می‌شوند.\n\nبازپرداخت اشتراک‌ها:\n• تا ۴۸ ساعت: مستقیماً با فروشگاه برنامه تماس بگیرید\n• پس از ۴۸ ساعت: بازپرداخت به صلاحدید فروشگاه است\n• لغو: تا پایان دوره صورتحساب از پرو بهره‌مند می‌مانید',
      'fr': 'Les abonnements sont gérés par Google Play ou l’App Store.\n\nRemboursement des abonnements :\n• Sous 48 heures : contactez directement la boutique\n• Après 48 heures : le remboursement relève de la boutique\n• Résiliation : vous conservez Pro jusqu’à la fin de la période facturée',
      'hi': 'सदस्यताएँ Google Play या App Store द्वारा प्रबंधित होती हैं।\n\nसदस्यता के लिए धनवापसी:\n• 48 घंटे के भीतर: सीधे ऐप स्टोर से संपर्क करें\n• 48 घंटे के बाद: धनवापसी स्टोर के विवेक पर\n• रद्दीकरण: बिलिंग अवधि के अंत तक प्रो बना रहेगा',
      'id': 'Langganan dikelola oleh Google Play atau App Store.\n\nPengembalian dana langganan:\n• Dalam 48 jam: hubungi toko aplikasi langsung\n• Setelah 48 jam: pengembalian sesuai kebijakan toko\n• Pembatalan: Pro tetap aktif hingga akhir periode penagihan',
      'it': 'Gli abbonamenti sono gestiti da Google Play o dall’App Store.\n\nRimborsi per gli abbonamenti:\n• Entro 48 ore: contatta direttamente lo store\n• Dopo 48 ore: il rimborso è a discrezione dello store\n• Disdetta: mantieni Pro fino alla fine del periodo fatturato',
      'ja': 'サブスクリプションは Google Play または App Store が管理します。\n\n返金について:\n• 48時間以内: アプリストアに直接お問い合わせください\n• 48時間経過後: 返金はストアの判断によります\n• 解約: 請求期間の終了まで Pro をご利用いただけます',
      'ko': '구독은 Google Play 또는 App Store에서 관리합니다.\n\n구독 환불:\n• 48시간 이내: 앱 스토어에 직접 문의하세요\n• 48시간 이후: 환불은 스토어 재량입니다\n• 취소: 결제 기간이 끝날 때까지 Pro를 유지합니다',
      'pt': 'As assinaturas são gerenciadas pelo Google Play ou pela App Store.\n\nReembolso de assinaturas:\n• Em até 48 horas: contate a loja diretamente\n• Após 48 horas: o reembolso fica a critério da loja\n• Cancelamento: você mantém o Pro até o fim do período de cobrança',
      'ru': 'Подписки управляются через Google Play или App Store.\n\nВозврат за подписки:\n• В течение 48 часов: обратитесь напрямую в магазин\n• После 48 часов: возврат на усмотрение магазина\n• Отмена: Pro остаётся до конца оплаченного периода',
      'tr': 'Abonelikler Google Play veya App Store tarafından yönetilir.\n\nAbonelik iadeleri:\n• 48 saat içinde: doğrudan uygulama mağazasına başvurun\n• 48 saatten sonra: iade mağazanın takdirindedir\n• İptal: fatura döneminin sonuna kadar Pro erişiminiz sürer',
      'ur': 'سبسکرپشنز Google Play یا App Store کے ذریعے منظم ہوتے ہیں۔\n\nسبسکرپشن کی رقم واپسی:\n• 48 گھنٹوں کے اندر: براہِ راست ایپ اسٹور سے رابطہ کریں\n• 48 گھنٹوں کے بعد: رقم واپسی اسٹور کی صوابدید پر ہے\n• منسوخی: بلنگ مدت کے اختتام تک پرو جاری رہے گا',
      'zh': '订阅由 Google Play 或 App Store 管理。\n\n订阅退款：\n• 48 小时内：请直接联系应用商店\n• 48 小时后：是否退款由商店决定\n• 取消：在计费周期结束前仍可继续使用 Pro',
    },
    'refundS3Title': {
      'en': '3. Credits',
      'ar': '3. النقاط',
      'de': '3. Guthaben',
      'es': '3. Créditos',
      'fa': '۳. اعتبار',
      'fr': '3. Crédits',
      'hi': '3. क्रेडिट',
      'id': '3. Kredit',
      'it': '3. Crediti',
      'ja': '3. クレジット',
      'ko': '3. 크레딧',
      'pt': '3. Créditos',
      'ru': '3. Кредиты',
      'tr': '3. Krediler',
      'ur': '3. کریڈٹس',
      'zh': '3. 积分',
    },
    'refundS3Body': {
      'en': 'Credits are consumed on first use.\n\nRefundable:\n• Unused credits within 14 days of purchase\n• Full refund minus payment processing fees\n\nNot refundable:\n• Credits already used for operations\n• Credits beyond 14 days of purchase',
      'ar': 'تُستهلك النقاط عند أول استخدام.\n\nقابلة للاسترداد:\n• النقاط غير المستخدمة خلال 14 يوماً من الشراء\n• استرداد كامل ناقص رسوم معالجة الدفع\n\nغير قابلة للاسترداد:\n• النقاط المستخدمة في عمليات\n• النقاط بعد 14 يوماً من الشراء',
      'de': 'Guthaben wird bei der ersten Nutzung verbraucht.\n\nErstattungsfähig:\n• Ungenutztes Guthaben innerhalb von 14 Tagen nach dem Kauf\n• Vollständige Erstattung abzüglich Zahlungsbearbeitungsgebühren\n\nNicht erstattungsfähig:\n• Bereits für Vorgänge verbrauchtes Guthaben\n• Guthaben nach 14 Tagen nach dem Kauf',
      'es': 'Los créditos se consumen en el primer uso.\n\nReembolsables:\n• Créditos sin usar dentro de los 14 días posteriores a la compra\n• Reembolso completo menos las comisiones de procesamiento de pago\n\nNo reembolsables:\n• Créditos ya usados en operaciones\n• Créditos pasado 14 días desde la compra',
      'fa': 'اعتبار در اولین استفاده مصرف می‌شود.\n\nقابل بازپرداخت:\n• اعتبار استفاده‌نشده تا ۱۴ روز پس از خرید\n• بازپرداخت کامل منهای کارمزد پردازش پرداخت\n\nغیرقابل بازپرداخت:\n• اعتبار مصرف‌شده برای عملیات\n• اعتبار پس از ۱۴ روز از خرید',
      'fr': 'Les crédits sont consommés dès la première utilisation.\n\nRemboursables :\n• Crédits non utilisés dans les 14 jours suivant l’achat\n• Remboursement intégral moins les frais de traitement du paiement\n\nNon remboursables :\n• Crédits déjà utilisés pour des opérations\n• Crédits au-delà de 14 jours après l’achat',
      'hi': 'क्रेडिट पहले उपयोग पर खर्च होते हैं।\n\nवापसी योग्य:\n• खरीद के 14 दिनों के भीतर अप्रयुक्त क्रेडिट\n• भुगतान प्रसंस्करण शुल्क घटाकर पूरी वापसी\n\nवापसी अयोग्य:\n• संचालन में पहले ही उपयोग किए गए क्रेडिट\n• खरीद के 14 दिनों के बाद के क्रेडिट',
      'id': 'Kredit terpakai saat pertama digunakan.\n\nDapat dikembalikan:\n• Kredit yang belum terpakai dalam 14 hari setelah pembelian\n• Pengembalian penuh dikurangi biaya pemrosesan pembayaran\n\nTidak dapat dikembalikan:\n• Kredit yang sudah dipakai untuk operasi\n• Kredit setelah 14 hari sejak pembelian',
      'it': 'I crediti si consumano al primo utilizzo.\n\nRimborsabili:\n• Crediti non utilizzati entro 14 giorni dall’acquisto\n• Rimborso completo meno le commissioni di elaborazione del pagamento\n\nNon rimborsabili:\n• Crediti già utilizzati per operazioni\n• Crediti oltre 14 giorni dall’acquisto',
      'ja': 'クレジットは初回利用時に消費されます。\n\n返金可能:\n• 購入後14日以内の未使用クレジット\n• 決済手数料を差し引いた全額\n\n返金不可:\n• すでに操作に使用したクレジット\n• 購入から14日を経過したクレジット',
      'ko': '크레딧은 처음 사용할 때 차감됩니다.\n\n환불 가능:\n• 구매 후 14일 이내의 미사용 크레딧\n• 결제 처리 수수료를 제외한 전액\n\n환불 불가:\n• 이미 작업에 사용한 크레딧\n• 구매 후 14일이 지난 크레딧',
      'pt': 'Os créditos são consumidos no primeiro uso.\n\nReembolsáveis:\n• Créditos não usados em até 14 dias após a compra\n• Reembolso integral menos as taxas de processamento de pagamento\n\nNão reembolsáveis:\n• Créditos já usados em operações\n• Créditos após 14 dias da compra',
      'ru': 'Кредиты списываются при первом использовании.\n\nВозврату подлежат:\n• Неиспользованные кредиты в течение 14 дней после покупки\n• Полный возврат за вычетом комиссии за обработку платежа\n\nВозврату не подлежат:\n• Кредиты, уже потраченные на операции\n• Кредиты по истечении 14 дней после покупки',
      'tr': 'Krediler ilk kullanımda tüketilir.\n\nİade edilebilir:\n• Satın alımdan sonraki 14 gün içinde kullanılmamış krediler\n• Ödeme işlem ücretleri düşülerek tam iade\n\nİade edilemez:\n• İşlemlerde zaten kullanılmış krediler\n• Satın alımdan 14 gün sonraki krediler',
      'ur': 'کریڈٹس پہلی بار استعمال پر خرچ ہوتے ہیں۔\n\nواپسی کے قابل:\n• خریداری کے 14 دن کے اندر غیر استعمال شدہ کریڈٹس\n• ادائیگی کے پروسیسنگ فیس منہا کر کے مکمل رقم\n\nواپسی کے ناقابل:\n• آپریشنز میں پہلے استعمال ہو چکے کریڈٹس\n• خریداری کے 14 دن بعد کے کریڈٹس',
      'zh': '积分在首次使用时扣除。\n\n可退款：\n• 购买后 14 天内未使用的积分\n• 全额退款，扣除支付处理费\n\n不可退款：\n• 已用于操作的积分\n• 购买 14 天后的积分',
    },
    'refundS4Title': {
      'en': '4. Lifetime Purchase',
      'ar': '4. الشراء مدى الحياة',
      'de': '4. Kauf auf Lebenszeit',
      'es': '4. Compra de por vida',
      'fa': '۴. خرید مادام‌العمر',
      'fr': '4. Achat à vie',
      'hi': '4. लाइफ़टाइम खरीद',
      'id': '4. Pembelian Seumur Hidup',
      'it': '4. Acquisto a vita',
      'ja': '4. 永久購入',
      'ko': '4. 평생 구매',
      'pt': '4. Compra vitalícia',
      'ru': '4. Покупка навсегда',
      'tr': '4. Ömür Boyu Satın Alma',
      'ur': '4. لائف ٹائم خریداری',
      'zh': '4. 永久购买',
    },
    'refundS4Body': {
      'en': 'Lifetime purchases are refundable within 14 days if unused.\n\nAfter 14 days, refunds are provided only in cases of:\n• Technical failure preventing use\n• Accidental duplicate purchase\n• Verified unauthorized transaction',
      'ar': 'يمكن استرداد مشتريات مدى الحياة خلال 14 يوماً إن لم تُستخدم.\n\nبعد 14 يوماً، تُقدَّم المبالغ المستردة في الحالات التالية فقط:\n• عطل تقني يمنع الاستخدام\n• شراء مكرّر بالخطأ\n• معاملة غير مصرّح بها تم التحقق منها',
      'de': 'Käufe auf Lebenszeit sind innerhalb von 14 Tagen erstattungsfähig, sofern ungenutzt.\n\nNach 14 Tagen erfolgt eine Erstattung nur bei:\n• technischem Fehler, der die Nutzung verhindert\n• versehentlichem Doppelkauf\n• bestätigter unbefugter Transaktion',
      'es': 'Las compras de por vida son reembolsables dentro de los 14 días si no se han usado.\n\nDespués de 14 días, solo se reembolsa en caso de:\n• fallo técnico que impida el uso\n• compra duplicada accidental\n• transacción no autorizada verificada',
      'fa': 'خریدهای مادام‌العمر تا ۱۴ روز در صورت عدم استفاده قابل بازپرداخت هستند.\n\nپس از ۱۴ روز، بازپرداخت فقط در موارد زیر انجام می‌شود:\n• نقص فنی که مانع استفاده شود\n• خرید تکراری ناخواسته\n• تراکنش غیرمجاز تأییدشده',
      'fr': 'Les achats à vie sont remboursables dans les 14 jours s’ils n’ont pas été utilisés.\n\nAprès 14 jours, un remboursement n’est accordé qu’en cas de :\n• défaillance technique empêchant l’utilisation\n• achat en double accidentel\n• transaction non autorisée vérifiée',
      'hi': 'लाइफ़टाइम खरीदारी अप्रयुक्त होने पर 14 दिनों के भीतर वापसी योग्य है।\n\n14 दिनों के बाद धनवापसी केवल इन स्थितियों में:\n• उपयोग रोकने वाली तकनीकी विफलता\n• गलती से दोहरी खरीदारी\n• सत्यापित अनधिकृत लेनदेन',
      'id': 'Pembelian seumur hidup dapat dikembalikan dalam 14 hari jika belum dipakai.\n\nSetelah 14 hari, pengembalian hanya diberikan jika:\n• kegagalan teknis yang menghalangi penggunaan\n• pembelian ganda tanpa sengaja\n• transaksi tidak sah yang terverifikasi',
      'it': 'Gli acquisti a vita sono rimborsabili entro 14 giorni se non utilizzati.\n\nDopo 14 giorni il rimborso è previsto solo in caso di:\n• guasto tecnico che impedisce l’uso\n• acquisto duplicato accidentale\n• transazione non autorizzata verificata',
      'ja': '永久購入は未使用であれば14日以内に返金可能です。\n\n14日経過後の返金は次の場合に限られます:\n• 利用を妨げる技術的な不具合\n• 誤った二重購入\n• 確認された不正な取引',
      'ko': '평생 구매는 사용하지 않은 경우 14일 이내에 환불할 수 있습니다.\n\n14일 이후에는 다음 경우에만 환불됩니다:\n• 사용을 막는 기술적 장애\n• 실수로 인한 중복 구매\n• 확인된 무단 거래',
      'pt': 'As compras vitalícias são reembolsáveis em até 14 dias se não usadas.\n\nApós 14 dias, o reembolso ocorre apenas em caso de:\n• falha técnica que impeça o uso\n• compra duplicada acidental\n• transação não autorizada comprovada',
      'ru': 'Покупки навсегда подлежат возврату в течение 14 дней, если не использовались.\n\nПосле 14 дней возврат возможен только в случаях:\n• технической неисправности, мешающей использованию\n• случайной повторной покупки\n• подтверждённой несанкционированной операции',
      'tr': 'Ömür boyu satın alımlar, kullanılmamışsa 14 gün içinde iade edilebilir.\n\n14 gün sonra iade yalnızca şu durumlarda yapılır:\n• kullanımı engelleyen teknik arıza\n• kazara mükerrer satın alma\n• doğrulanmış yetkisiz işlem',
      'ur': 'لائف ٹائم خریداریاں استعمال نہ ہونے کی صورت میں 14 دن کے اندر واپس کی جا سکتی ہیں۔\n\n14 دن بعد رقم واپسی صرف ان صورتوں میں:\n• استعمال روکنے والی تکنیکی خرابی\n• غلطی سے دہری خریداری\n• تصدیق شدہ غیر مجاز لین دین',
      'zh': '未使用的永久购买可在 14 天内退款。\n\n超过 14 天后，仅在以下情况退款：\n• 导致无法使用的技术故障\n• 误重复购买\n• 经核实的未授权交易',
    },
    'refundS5Title': {
      'en': '5. Chargeback Policy',
      'ar': '5. سياسة ردّ المدفوعات',
      'de': '5. Rückbuchungen',
      'es': '5. Contracargos',
      'fa': '۵. سیاست بازگردانی پرداخت',
      'fr': '5. Contestations de paiement',
      'hi': '5. चार्जबैक नीति',
      'id': '5. Kebijakan Chargeback',
      'it': '5. Storni di pagamento',
      'ja': '5. チャージバック',
      'ko': '5. 지불 거절',
      'pt': '5. Estorno (chargeback)',
      'ru': '5. Возвратные платежи (chargeback)',
      'tr': '5. Ters İbraz Politikası',
      'ur': '5. چارج بیک پالیسی',
      'zh': '5. 拒付政策',
    },
    'refundS5Body': {
      'en': 'If you initiate a chargeback (dispute) with your bank:\n• Your Pro access will be suspended immediately\n• Your account will be flagged\n• Any remaining credits may be forfeited\n• Re-purchase will be required to restore access\n\nWe encourage contacting us first at support@productchat.app',
      'ar': 'إذا بدأت إجراء ردّ مبلغ (نزاع) مع بنكك:\n• سيُعلَّق وصولك إلى برو فوراً\n• ستُعلَّم حسابك\n• قد تُصادَر أي نقاط متبقية\n• ستُطلب إعادة الشراء لاستعادة الوصول\n\nنشجّعك على التواصل معنا أولاً عبر support@productchat.app',
      'de': 'Wenn du bei deiner Bank eine Rückbuchung (Streitfall) einleitest:\n• Dein Pro-Zugang wird sofort ausgesetzt\n• Dein Konto wird markiert\n• Verbleibendes Guthaben kann verfallen\n• Für die Wiederherstellung ist ein erneuter Kauf nötig\n\nWir empfehlen, uns zuerst unter support@productchat.app zu kontaktieren',
      'es': 'Si inicias un contracargo (disputa) con tu banco:\n• Tu acceso a Pro se suspenderá de inmediato\n• Tu cuenta quedará marcada\n• Los créditos restantes pueden perderse\n• Será necesario volver a comprar para restaurar el acceso\n\nTe recomendamos contactarnos primero en support@productchat.app',
      'fa': 'اگر نزد بانک خود بازگردانی پرداخت (اختلاف) را آغاز کنید:\n• دسترسی پرو شما فوراً تعلیق می‌شود\n• حساب شما علامت‌گذاری می‌شود\n• اعتبار باقی‌مانده ممکن است از بین برود\n• برای بازگرداندن دسترسی باید دوباره خرید کنید\n\nتوصیه می‌کنیم ابتدا با support@productchat.app تماس بگیرید',
      'fr': 'Si vous engagez une contestation (litige) auprès de votre banque :\n• votre accès Pro sera immédiatement suspendu\n• votre compte sera signalé\n• les crédits restants pourront être perdus\n• un nouvel achat sera nécessaire pour rétablir l’accès\n\nNous vous invitons à nous contacter d’abord à support@productchat.app',
      'hi': 'यदि आप अपने बैंक के साथ चार्जबैक (विवाद) शुरू करते हैं:\n• आपकी प्रो पहुँच तुरंत निलंबित हो जाएगी\n• आपका खाता चिह्नित किया जाएगा\n• शेष क्रेडिट ज़ब्त हो सकते हैं\n• पहुँच बहाल करने के लिए दोबारा खरीदना होगा\n\nहम सुझाव देते हैं कि पहले support@productchat.app पर संपर्क करें',
      'id': 'Jika Anda mengajukan chargeback (sengketa) ke bank:\n• Akses Pro Anda langsung ditangguhkan\n• Akun Anda akan ditandai\n• Sisa kredit dapat hangus\n• Pembelian ulang diperlukan untuk memulihkan akses\n\nKami sarankan menghubungi kami dulu di support@productchat.app',
      'it': 'Se avvii uno storno (contestazione) presso la tua banca:\n• il tuo accesso Pro sarà sospeso immediatamente\n• il tuo account sarà segnalato\n• i crediti residui potrebbero essere annullati\n• sarà necessario un nuovo acquisto per ripristinare l’accesso\n\nTi invitiamo a contattarci prima a support@productchat.app',
      'ja': '銀行にチャージバック（異議申立て）を行った場合:\n• Pro へのアクセスは直ちに停止されます\n• アカウントにフラグが付きます\n• 残りのクレジットは失効する場合があります\n• アクセスを復元するには再購入が必要です\n\nまず support@productchat.app までご連絡ください',
      'ko': '은행에 지불 거절(이의 제기)을 신청하면:\n• Pro 접근이 즉시 정지됩니다\n• 계정에 플래그가 지정됩니다\n• 남은 크레딧이 소멸될 수 있습니다\n• 접근을 복원하려면 다시 구매해야 합니다\n\n먼저 support@productchat.app으로 문의해 주시기 바랍니다',
      'pt': 'Se você abrir um estorno (contestação) no seu banco:\n• Seu acesso Pro será suspenso imediatamente\n• Sua conta será sinalizada\n• Os créditos restantes podem ser perdidos\n• Será necessário comprar novamente para restaurar o acesso\n\nRecomendamos falar conosco primeiro em support@productchat.app',
      'ru': 'Если вы инициируете возвратный платёж (спор) в своём банке:\n• Доступ к Pro будет немедленно приостановлен\n• Ваша учётная запись будет помечена\n• Оставшиеся кредиты могут быть аннулированы\n• Для восстановления доступа потребуется повторная покупка\n\nРекомендуем сначала связаться с нами: support@productchat.app',
      'tr': 'Bankanızda ters ibraz (itiraz) başlatırsanız:\n• Pro erişiminiz derhal askıya alınır\n• Hesabınız işaretlenir\n• Kalan krediler geçersiz sayılabilir\n• Erişimi geri kazanmak için yeniden satın alma gerekir\n\nÖnce support@productchat.app adresinden bize ulaşmanızı öneririz',
      'ur': 'اگر آپ اپنے بینک میں چارج بیک (تنازع) شروع کرتے ہیں:\n• آپ کی پرو رسائی فوراً معطل ہو جائے گی\n• آپ کے اکاؤنٹ پر نشان لگایا جائے گا\n• باقی کریڈٹس ضبط ہو سکتے ہیں\n• رسائی بحال کرنے کے لیے دوبارہ خریداری ضروری ہوگی\n\nہم مشورہ دیتے ہیں کہ پہلے support@productchat.app پر رابطہ کریں',
      'zh': '如果你向银行发起拒付（争议）：\n• 你的 Pro 访问权限将立即暂停\n• 你的账户将被标记\n• 剩余积分可能被作废\n• 需要重新购买才能恢复访问\n\n我们建议你先通过 support@productchat.app 联系我们',
    },
    'refundS6Title': {
      'en': '6. Free Trial',
      'ar': '6. التجربة المجانية',
      'de': '6. Kostenlose Testphase',
      'es': '6. Prueba gratuita',
      'fa': '۶. دوره آزمایشی رایگان',
      'fr': '6. Essai gratuit',
      'hi': '6. निःशुल्क परीक्षण',
      'id': '6. Uji Coba Gratis',
      'it': '6. Prova gratuita',
      'ja': '6. 無料トライアル',
      'ko': '6. 무료 체험',
      'pt': '6. Teste grátis',
      'ru': '6. Пробный период',
      'tr': '6. Ücretsiz Deneme',
      'ur': '6. مفت آزمائش',
      'zh': '6. 免费试用',
    },
    'refundS6Body': {
      'en': 'A 7-day free trial is available once per user.\n\nTrial:\n• Grants full Pro access\n• Converts to the free tier (no charge) if you do not subscribe\n• Cannot be repeated on the same account',
      'ar': 'تجربة مجانية لمدة 7 أيام متاحة مرة واحدة لكل مستخدم.\n\nالتجربة:\n• تمنح وصولاً كاملاً إلى برو\n• تتحوّل إلى الخطة المجانية (دون رسوم) إن لم تشترك\n• لا يمكن تكرارها على الحساب نفسه',
      'de': 'Eine 7-tägige kostenlose Testphase ist einmal pro Nutzer verfügbar.\n\nTestphase:\n• Gewährt vollen Pro-Zugang\n• Geht ohne Berechnung in die kostenlose Stufe über, wenn du nicht abonnierst\n• Kann nicht auf demselben Konto wiederholt werden',
      'es': 'La prueba gratuita de 7 días está disponible una vez por usuario.\n\nPrueba:\n• Otorga acceso completo a Pro\n• Pasa al plan gratuito (sin cargo) si no te suscribes\n• No puede repetirse en la misma cuenta',
      'fa': 'دوره آزمایشی رایگان ۷ روزه یک بار برای هر کاربر ارائه می‌شود.\n\nدوره آزمایشی:\n• دسترسی کامل به پرو می‌دهد\n• در صورت عدم اشتراک، بدون هزینه به طرح رایگان تبدیل می‌شود\n• در همان حساب قابل تکرار نیست',
      'fr': 'Un essai gratuit de 7 jours est disponible une fois par utilisateur.\n\nEssai :\n• Donne un accès Pro complet\n• Bascule vers la formule gratuite (sans frais) si vous ne vous abonnez pas\n• Ne peut pas être répété sur le même compte',
      'hi': '7 दिनों का निःशुल्क परीक्षण प्रति उपयोगकर्ता एक बार उपलब्ध है।\n\nपरीक्षण:\n• पूर्ण प्रो पहुँच देता है\n• सदस्यता न लेने पर बिना शुल्क निःशुल्क योजना में बदल जाता है\n• उसी खाते पर दोहराया नहीं जा सकता',
      'id': 'Uji coba gratis 7 hari tersedia sekali per pengguna.\n\nUji coba:\n• Memberi akses Pro penuh\n• Berubah ke paket gratis (tanpa biaya) jika tidak berlangganan\n• Tidak dapat diulang pada akun yang sama',
      'it': 'La prova gratuita di 7 giorni è disponibile una volta per utente.\n\nProva:\n• Concede pieno accesso Pro\n• Passa al piano gratuito (senza addebiti) se non ti abboni\n• Non può essere ripetuta sullo stesso account',
      'ja': '7日間の無料トライアルはお一人様1回限りです。\n\nトライアル:\n• Pro への完全なアクセスを付与します\n• 購読しない場合は無料プランに移行します（課金なし）\n• 同じアカウントでは繰り返せません',
      'ko': '7일 무료 체험은 사용자당 한 번 제공됩니다.\n\n체험:\n• Pro 전체 접근 권한을 부여합니다\n• 구독하지 않으면 무료 요금제로 전환됩니다(요금 없음)\n• 같은 계정에서 반복할 수 없습니다',
      'pt': 'O teste grátis de 7 dias está disponível uma vez por usuário.\n\nTeste:\n• Concede acesso Pro completo\n• Passa para o plano grátis (sem cobrança) se você não assinar\n• Não pode ser repetido na mesma conta',
      'ru': '7-дневный пробный период доступен один раз на пользователя.\n\nПробный период:\n• Даёт полный доступ к Pro\n• Без списаний переходит на бесплатный план, если вы не оформите подписку\n• Не может быть повторён на том же аккаунте',
      'tr': '7 günlük ücretsiz deneme, kullanıcı başına bir kez sunulur.\n\nDeneme:\n• Tam Pro erişimi sağlar\n• Abone olmazsanız ücretsiz plana geçer (ücret alınmaz)\n• Aynı hesapta tekrarlanamaz',
      'ur': '7 دن کی مفت آزمائش فی صارف ایک بار دستیاب ہے۔\n\nآزمائش:\n• مکمل پرو رسائی دیتی ہے\n• سبسکرائب نہ کرنے پر بغیر چارج مفت پلان میں بدل جاتی ہے\n• اسی اکاؤنٹ پر دہرائی نہیں جا سکتی',
      'zh': '7 天免费试用每位用户仅限一次。\n\n试用：\n• 提供完整的 Pro 访问权限\n• 如果你不订阅，将转为免费版（不收费）\n• 无法在同一账户上重复使用',
    },
    'refundS7Title': {
      'en': '7. Contact',
      'ar': '7. التواصل',
      'de': '7. Kontakt',
      'es': '7. Contacto',
      'fa': '۷. تماس',
      'fr': '7. Contact',
      'hi': '7. संपर्क',
      'id': '7. Kontak',
      'it': '7. Contatti',
      'ja': '7. お問い合わせ',
      'ko': '7. 문의',
      'pt': '7. Contato',
      'ru': '7. Контакты',
      'tr': '7. İletişim',
      'ur': '7. رابطہ',
      'zh': '7. 联系方式',
    },
    'refundS7Body': {
      'en': 'For refund requests:\nEmail: refunds@productchat.app\nResponse time: within 48 hours\n\nPlease include:\n• Your order ID\n• Reason for the refund\n• Screenshots if applicable',
      'ar': 'لطلبات الاسترداد:\nالبريد: refunds@productchat.app\nمدة الرد: خلال 48 ساعة\n\nيرجى إرفاق:\n• رقم طلبك\n• سبب الاسترداد\n• لقطات شاشة إن وُجدت',
      'de': 'Für Erstattungsanfragen:\nE-Mail: refunds@productchat.app\nAntwortzeit: innerhalb von 48 Stunden\n\nBitte angeben:\n• Deine Bestellnummer\n• Grund der Erstattung\n• Screenshots, falls zutreffend',
      'es': 'Para solicitudes de reembolso:\nCorreo: refunds@productchat.app\nTiempo de respuesta: dentro de 48 horas\n\nIncluye:\n• Tu ID de pedido\n• Motivo del reembolso\n• Capturas de pantalla si aplica',
      'fa': 'برای درخواست بازپرداخت:\nایمیل: refunds@productchat.app\nزمان پاسخ: حداکثر ۴۸ ساعت\n\nلطفاً موارد زیر را بنویسید:\n• شناسه سفارش\n• دلیل بازپرداخت\n• تصاویر در صورت وجود',
      'fr': 'Pour les demandes de remboursement :\nE-mail : refunds@productchat.app\nDélai de réponse : sous 48 heures\n\nMerci d’indiquer :\n• votre numéro de commande\n• le motif du remboursement\n• des captures d’écran le cas échéant',
      'hi': 'धनवापसी अनुरोध के लिए:\nईमेल: refunds@productchat.app\nउत्तर समय: 48 घंटों के भीतर\n\nकृपया शामिल करें:\n• आपकी ऑर्डर आईडी\n• धनवापसी का कारण\n• यदि लागू हो तो स्क्रीनशॉट',
      'id': 'Untuk permintaan pengembalian dana:\nEmail: refunds@productchat.app\nWaktu tanggapan: dalam 48 jam\n\nSertakan:\n• ID pesanan Anda\n• Alasan pengembalian\n• Tangkapan layar jika ada',
      'it': 'Per richieste di rimborso:\nEmail: refunds@productchat.app\nTempo di risposta: entro 48 ore\n\nIncludi:\n• il tuo ID ordine\n• il motivo del rimborso\n• screenshot se applicabile',
      'ja': '返金のご依頼:\nメール: refunds@productchat.app\n返信時間: 48時間以内\n\n以下をご記載ください:\n• 注文 ID\n• 返金の理由\n• 該当する場合はスクリーンショット',
      'ko': '환불 요청:\n이메일: refunds@productchat.app\n응답 시간: 48시간 이내\n\n다음을 포함해 주세요:\n• 주문 ID\n• 환불 사유\n• 해당되는 경우 스크린샷',
      'pt': 'Para pedidos de reembolso:\nE-mail: refunds@productchat.app\nPrazo de resposta: em até 48 horas\n\nInclua:\n• Seu ID de pedido\n• Motivo do reembolso\n• Capturas de tela, se aplicável',
      'ru': 'Запросы на возврат:\nЭл. почта: refunds@productchat.app\nВремя ответа: в течение 48 часов\n\nУкажите:\n• Номер заказа\n• Причину возврата\n• Скриншоты, если есть',
      'tr': 'İade talepleri için:\nE-posta: refunds@productchat.app\nYanıt süresi: 48 saat içinde\n\nLütfen ekleyin:\n• Sipariş kimliğiniz\n• İade nedeni\n• Varsa ekran görüntüleri',
      'ur': 'رقم واپسی کی درخواستوں کے لیے:\nای میل: refunds@productchat.app\nجواب کا وقت: 48 گھنٹوں کے اندر\n\nبراہِ کرم شامل کریں:\n• آپ کی آرڈر آئی ڈی\n• رقم واپسی کی وجہ\n• اگر لاگو ہو تو اسکرین شاٹس',
      'zh': '退款申请：\n邮箱：refunds@productchat.app\n回复时间：48 小时内\n\n请附上：\n• 你的订单号\n• 退款原因\n• 如适用，请附截图',
    },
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
