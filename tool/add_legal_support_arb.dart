import 'dart:convert';
import 'dart:io';

/// Strings for the remaining settings screens: support, FAQ, legal, feedback,
/// update, referral and marketplace.
///
/// Two of these are policy copy rather than UI chrome, and they say something
/// the app can be held to:
///
/// - The FAQ "What does Free include?" answer reads the monthly allowance from
///   `AppConstants.freeMonthlyQuota` at render time. The string here carries
///   `{count}` as a placeholder instead of a number, because a translation that
///   hard-coded "3" would silently describe a policy the app no longer has.
/// - The legal screen states where processing happens. It is translated, but
///   the wording is kept literal and unembellished: it is a claim about data
///   handling, and a loose translation of a privacy claim is worse than none.
void main() {
  const keys = <String, Map<String, String>>{
    // ── Support ──
    'supportTitle': {
      'en': 'Support',
      'ar': 'الدعم',
      'de': 'Support',
      'es': 'Soporte',
      'fa': 'پشتیبانی',
      'fr': 'Assistance',
      'hi': 'सहायता',
      'id': 'Dukungan',
      'it': 'Assistenza',
      'ja': 'サポート',
      'ko': '지원',
      'pt': 'Suporte',
      'ru': 'Поддержка',
      'tr': 'Destek',
      'ur': 'معاونت',
      'zh': '支持',
    },
    'supportBeforeTitle': {
      'en': 'Before contacting support',
      'ar': 'قبل التواصل مع الدعم',
      'de': 'Vor dem Kontakt mit dem Support',
      'es': 'Antes de contactar con soporte',
      'fa': 'پیش از تماس با پشتیبانی',
      'fr': 'Avant de contacter l’assistance',
      'hi': 'सहायता से संपर्क करने से पहले',
      'id': 'Sebelum menghubungi dukungan',
      'it': 'Prima di contattare l’assistenza',
      'ja': 'サポートに連絡する前に',
      'ko': '지원에 문의하기 전에',
      'pt': 'Antes de contatar o suporte',
      'ru': 'Перед обращением в поддержку',
      'tr': 'Destekle iletişime geçmeden önce',
      'ur': 'معاونت سے رابطہ کرنے سے پہلے',
      'zh': '联系支持之前',
    },
    'supportBeforeBody': {
      'en': 'Note the app version, Android version, device model, the operation '
          'you ran, and whether the issue still happens with a smaller image.',
      'ar': 'دوّن إصدار التطبيق وإصدار أندرويد وطراز الجهاز والعملية التي نفّذتها، '
          'وهل تتكرر المشكلة مع صورة أصغر.',
      'de': 'Notiere App-Version, Android-Version, Gerätemodell, den ausgeführten '
          'Vorgang und ob das Problem mit einem kleineren Bild weiterhin auftritt.',
      'es': 'Anota la versión de la app, la de Android, el modelo del dispositivo, '
          'la operación realizada y si el problema sigue con una imagen más pequeña.',
      'fa': 'نسخه برنامه، نسخه اندروید، مدل دستگاه، عملیات انجام‌شده و اینکه آیا '
          'مشکل با تصویری کوچک‌تر تکرار می‌شود را یادداشت کنید.',
      'fr': 'Notez la version de l’app, la version d’Android, le modèle de '
          'l’appareil, l’opération effectuée et si le problème persiste avec une '
          'image plus petite.',
      'hi': 'ऐप संस्करण, Android संस्करण, डिवाइस मॉडल, किया गया संचालन और यह कि '
          'छोटी छवि के साथ समस्या दोबारा होती है या नहीं, नोट करें।',
      'id': 'Catat versi aplikasi, versi Android, model perangkat, operasi yang '
          'dijalankan, dan apakah masalah muncul lagi dengan gambar lebih kecil.',
      'it': 'Annota la versione dell’app, quella di Android, il modello del '
          'dispositivo, l’operazione eseguita e se il problema persiste con '
          'un’immagine più piccola.',
      'ja': 'アプリのバージョン、Android のバージョン、端末モデル、実行した操作、'
          '小さい画像でも問題が再現するかを控えてください。',
      'ko': '앱 버전, Android 버전, 기기 모델, 실행한 작업, 더 작은 이미지에서도 '
          '문제가 재현되는지 기록하세요.',
      'pt': 'Anote a versão do app, a do Android, o modelo do aparelho, a operação '
          'executada e se o problema persiste com uma imagem menor.',
      'ru': 'Запишите версию приложения, версию Android, модель устройства, '
          'выполненную операцию и повторяется ли проблема на меньшем изображении.',
      'tr': 'Uygulama sürümünü, Android sürümünü, cihaz modelini, yaptığınız '
          'işlemi ve sorunun daha küçük bir görselde sürüp sürmediğini not edin.',
      'ur': 'ایپ کا ورژن، اینڈرائیڈ کا ورژن، ڈیوائس ماڈل، کی گئی کارروائی اور یہ '
          'کہ کیا چھوٹی تصویر کے ساتھ مسئلہ دوبارہ ہوتا ہے، نوٹ کریں۔',
      'zh': '记录应用版本、Android 版本、设备型号、执行的操作，以及用更小的图片'
          '是否仍会重现问题。',
    },
    'supportPrivacyTitle': {
      'en': 'Privacy note',
      'ar': 'ملاحظة الخصوصية',
      'de': 'Datenschutzhinweis',
      'es': 'Nota de privacidad',
      'fa': 'نکته حریم خصوصی',
      'fr': 'Note de confidentialité',
      'hi': 'गोपनीयता नोट',
      'id': 'Catatan privasi',
      'it': 'Nota sulla privacy',
      'ja': 'プライバシーに関する注意',
      'ko': '개인정보 안내',
      'pt': 'Nota de privacidade',
      'ru': 'О конфиденциальности',
      'tr': 'Gizlilik notu',
      'ur': 'رازداری کا نوٹ',
      'zh': '隐私说明',
    },
    'supportPrivacyBody': {
      'en': 'Do not send product images or purchase tokens in a support request '
          'unless you have reviewed the privacy implications.',
      'ar': 'لا ترسل صور المنتجات أو رموز الشراء في طلب دعم إلا بعد مراجعة '
          'تبعات الخصوصية.',
      'de': 'Sende keine Produktbilder oder Kauftoken in einer Support-Anfrage, '
          'bevor du die Datenschutzfolgen geprüft hast.',
      'es': 'No envíes imágenes de producto ni tokens de compra en una solicitud '
          'de soporte sin haber revisado las implicaciones de privacidad.',
      'fa': 'تا زمانی که پیامدهای حریم خصوصی را بررسی نکرده‌اید، تصاویر محصول یا '
          'کدهای خرید را در درخواست پشتیبانی نفرستید.',
      'fr': 'N’envoyez pas d’images produit ni de jetons d’achat dans une demande '
          'd’assistance sans avoir mesuré les conséquences pour la vie privée.',
      'hi': 'गोपनीयता के निहितार्थ जाँचे बिना सहायता अनुरोध में उत्पाद छवियाँ या '
          'खरीद टोकन न भेजें।',
      'id': 'Jangan kirim gambar produk atau token pembelian dalam permintaan '
          'dukungan sebelum Anda meninjau dampak privasinya.',
      'it': 'Non inviare immagini di prodotto o token di acquisto in una '
          'richiesta di assistenza senza aver valutato le implicazioni sulla privacy.',
      'ja': 'プライバシーへの影響を確認するまで、サポート依頼に商品画像や購入トークンを'
          '含めないでください。',
      'ko': '개인정보 영향를 검토하기 전에는 지원 요청에 제품 이미지나 구매 토큰을 '
          '보내지 마세요.',
      'pt': 'Não envie imagens de produto nem tokens de compra em um pedido de '
          'suporte sem ter avaliado as implicações de privacidade.',
      'ru': 'Не отправляйте изображения товаров или токены покупок в запросе в '
          'поддержку, не оценив последствия для конфиденциальности.',
      'tr': 'Gizlilik sonuçlarını değerlendirmeden destek talebine ürün görseli '
          'veya satın alma jetonu eklemeyin.',
      'ur': 'رازداری کے اثرات کا جائزہ لیے بغیر معاونت کی درخواست میں پروڈکٹ '
          'تصاویر یا خریداری ٹوکن نہ بھیجیں۔',
      'zh': '在评估隐私影响之前，请勿在支持请求中发送商品图片或购买令牌。',
    },
    // ── FAQ ──
    'faqTitle': {
      'en': 'FAQ',
      'ar': 'الأسئلة الشائعة',
      'de': 'Häufige Fragen',
      'es': 'Preguntas frecuentes',
      'fa': 'پرسش‌های متداول',
      'fr': 'Questions fréquentes',
      'hi': 'सामान्य प्रश्न',
      'id': 'Tanya Jawab',
      'it': 'Domande frequenti',
      'ja': 'よくある質問',
      'ko': '자주 묻는 질문',
      'pt': 'Perguntas frequentes',
      'ru': 'Частые вопросы',
      'tr': 'Sık Sorulan Sorular',
      'ur': 'عام سوالات',
      'zh': '常见问题',
    },
    'faqWhereTitle': {
      'en': 'Where are images processed?',
      'ar': 'أين تُعالَج الصور؟',
      'de': 'Wo werden Bilder verarbeitet?',
      'es': '¿Dónde se procesan las imágenes?',
      'fa': 'تصاویر کجا پردازش می‌شوند؟',
      'fr': 'Où les images sont-elles traitées ?',
      'hi': 'छवियाँ कहाँ प्रोसेस होती हैं?',
      'id': 'Di mana gambar diproses?',
      'it': 'Dove vengono elaborate le immagini?',
      'ja': '画像はどこで処理されますか？',
      'ko': '이미지는 어디에서 처리되나요?',
      'pt': 'Onde as imagens são processadas?',
      'ru': 'Где обрабатываются изображения?',
      'tr': 'Görseller nerede işlenir?',
      'ur': 'تصاویر کہاں پر کارروائی ہوتی ہیں؟',
      'zh': '图片在哪里处理？',
    },
    'faqWhereBody': {
      'en': 'Local editing operations run on the device. Images are not uploaded '
          'by the local pipeline.',
      'ar': 'عمليات التحرير المحلية تعمل على الجهاز. لا يرفع المسار المحلي أي صورة.',
      'de': 'Lokale Bearbeitungen laufen auf dem Gerät. Die lokale Verarbeitung '
          'lädt keine Bilder hoch.',
      'es': 'Las operaciones de edición local se ejecutan en el dispositivo. El '
          'flujo local no sube imágenes.',
      'fa': 'عملیات ویرایش محلی روی دستگاه اجرا می‌شود. مسیر محلی تصویری بارگذاری نمی‌کند.',
      'fr': 'Les opérations d’édition locale s’exécutent sur l’appareil. Le '
          'traitement local n’envoie aucune image.',
      'hi': 'स्थानीय संपादन संचालन डिवाइस पर चलते हैं। स्थानीय पाइपलाइन छवियाँ '
          'अपलोड नहीं करती।',
      'id': 'Operasi penyuntingan lokal berjalan di perangkat. Alur lokal tidak '
          'mengunggah gambar.',
      'it': 'Le operazioni di modifica locale girano sul dispositivo. La pipeline '
          'locale non carica immagini.',
      'ja': 'ローカル編集は端末上で実行されます。ローカル処理が画像を'
          'アップロードすることはありません。',
      'ko': '로컬 편집 작업은 기기에서 실행됩니다. 로컬 파이프라인은 이미지를 '
          '업로드하지 않습니다.',
      'pt': 'As operações de edição local rodam no aparelho. O fluxo local não '
          'envia imagens.',
      'ru': 'Локальные операции выполняются на устройстве. Локальный конвейер не '
          'загружает изображения.',
      'tr': 'Yerel düzenleme işlemleri cihazda çalışır. Yerel akış görsel yüklemez.',
      'ur': 'مقامی ترمیم کی کارروائیاں ڈیوائس پر چلتی ہیں۔ مقامی پائپ لائن تصاویر '
          'اپ لوڈ نہیں کرتی۔',
      'zh': '本地编辑操作在设备上运行。本地处理流程不会上传图片。',
    },
    'faqFreeTitle': {
      'en': 'What does Free include?',
      'ar': 'ماذا تشمل الخطة المجانية؟',
      'de': 'Was ist im Gratis-Tarif enthalten?',
      'es': '¿Qué incluye la versión gratuita?',
      'fa': 'نسخه رایگان چه چیزهایی دارد؟',
      'fr': 'Que comprend l’offre gratuite ?',
      'hi': 'मुफ़्त योजना में क्या शामिल है?',
      'id': 'Apa saja yang termasuk gratis?',
      'it': 'Cosa include il piano gratuito?',
      'ja': '無料プランには何が含まれますか？',
      'ko': '무료 요금제에는 무엇이 포함되나요?',
      'pt': 'O que o plano gratuito inclui?',
      'ru': 'Что входит в бесплатный план?',
      'tr': 'Ücretsiz planda neler var?',
      'ur': 'مفت پلان میں کیا شامل ہے؟',
      'zh': '免费版包含什么？',
    },
    'faqFreeBody': {
      'en': 'Free includes any tool except the two Pro-only ones, for {count} '
          'images per UTC month, with a Free watermark.',
      'ar': 'تشمل المجانية أي أداة عدا أداتَي Pro، لـ {count} صورة شهرياً '
          '(بتوقيت UTC)، مع علامة مائية.',
      'de': 'Gratis umfasst jedes Werkzeug außer den zwei Pro-Werkzeugen, für '
          '{count} Bilder pro UTC-Monat, mit Gratis-Wasserzeichen.',
      'es': 'Gratis incluye cualquier herramienta salvo las dos exclusivas de '
          'Pro, para {count} imágenes por mes UTC, con marca de agua.',
      'fa': 'نسخه رایگان همه ابزارها به‌جز دو ابزار ویژه Pro را شامل می‌شود، '
          'برای {count} تصویر در هر ماه UTC، با واترمارک.',
      'fr': 'Gratuit inclut tous les outils sauf les deux réservés à Pro, pour '
          '{count} images par mois UTC, avec filigrane.',
      'hi': 'मुफ़्त में दो Pro-केवल उपकरणों को छोड़कर हर टूल शामिल है, प्रति UTC '
          'माह {count} छवियों तक, वॉटरमार्क के साथ।',
      'id': 'Gratis mencakup semua alat kecuali dua khusus Pro, untuk {count} '
          'gambar per bulan UTC, dengan tanda air.',
      'it': 'Il piano gratuito include ogni strumento tranne i due riservati a '
          'Pro, per {count} immagini al mese UTC, con filigrana.',
      'ja': '無料では Pro 専用の2つを除くすべてのツールを、UTC の1か月あたり '
          '{count} 枚まで、透かし付きで使えます。',
      'ko': '무료에서는 Pro 전용 두 가지를 제외한 모든 도구를 UTC 기준 월 '
          '{count}장까지 워터마크와 함께 사용할 수 있습니다.',
      'pt': 'O gratuito inclui todas as ferramentas exceto as duas exclusivas '
          'do Pro, para {count} imagens por mês UTC, com marca d’água.',
      'ru': 'Бесплатный план включает все инструменты, кроме двух Pro, для '
          '{count} изображений в месяц по UTC, с водяным знаком.',
      'tr': 'Ücretsiz, iki Pro özel aracı hariç tüm araçları UTC ayında {count} '
          'görsele kadar filigranla sunar.',
      'ur': 'مفت میں دو پرو مخصوص ٹولز کے سوا ہر ٹول شامل ہے، فی UTC ماہ {count} '
          'تصاویر تک، واٹر مارک کے ساتھ۔',
      'zh': '免费版包含除两个 Pro 专属工具外的所有工具，每 UTC 月 {count} 张，'
          '带水印。',
    },
    'faqRestoreTitle': {
      'en': 'What does Restore purchases do?',
      'ar': 'ماذا يفعل «استعادة المشتريات»؟',
      'de': 'Was bewirkt „Käufe wiederherstellen“?',
      'es': '¿Qué hace «Restaurar compras»?',
      'fa': '«بازیابی خریدها» چه کاری می‌کند؟',
      'fr': 'À quoi sert « Restaurer les achats » ?',
      'hi': '"खरीदारी पुनर्स्थापित करें" क्या करता है?',
      'id': 'Apa fungsi "Pulihkan pembelian"?',
      'it': 'Cosa fa «Ripristina acquisti»?',
      'ja': '「購入を復元」は何をしますか？',
      'ko': '"구매 복원"은 무엇을 하나요?',
      'pt': 'O que faz «Restaurar compras»?',
      'ru': 'Что делает «Восстановить покупки»?',
      'tr': '"Satın alımları geri yükle" ne yapar?',
      'ur': '"خریداریاں بحال کریں" کیا کرتا ہے؟',
      'zh': '"恢复购买"有什么作用？',
    },
    'faqRestoreBody': {
      'en': 'Restore asks Google Play to resend eligible subscription or Lifetime '
          'purchase events. Consumable Credits are not restored.',
      'ar': 'تطلب الاستعادة من Google Play إعادة إرسال أحداث الاشتراك أو الشراء '
          'الدائم المؤهلة. لا تُستعاد الأرصدة القابلة للاستهلاك.',
      'de': 'Wiederherstellen bittet Google Play, berechtigte Abo- oder '
          'Lebenslang-Käufe erneut zu senden. Verbrauchbare Credits werden nicht '
          'wiederhergestellt.',
      'es': 'Restaurar pide a Google Play que reenvíe las compras de suscripción '
          'o de por vida elegibles. Los créditos consumibles no se restauran.',
      'fa': 'بازیابی از Google Play می‌خواهد رویدادهای واجد شرایط اشتراک یا خرید '
          'مادام‌العمر را دوباره بفرستد. اعتبارهای مصرفی بازیابی نمی‌شوند.',
      'fr': 'Restaurer demande à Google Play de renvoyer les achats d’abonnement '
          'ou à vie éligibles. Les crédits consommables ne sont pas restaurés.',
      'hi': 'पुनर्स्थापित करें Google Play से पात्र सदस्यता या आजीवन खरीदारी '
          'ईवेंट दोबारा भेजने के लिए कहता है। उपभोज्य क्रेडिट बहाल नहीं होते।',
      'id': 'Pulihkan meminta Google Play mengirim ulang peristiwa langganan atau '
          'pembelian Seumur Hidup yang memenuhi syarat. Kredit habis pakai tidak '
          'dipulihkan.',
      'it': 'Ripristina chiede a Google Play di reinviare gli acquisti di '
          'abbonamento o a vita idonei. I crediti consumabili non vengono '
          'ripristinati.',
      'ja': '復元は Google Play に対象となるサブスクリプションまたは永久購入の'
          'イベントを再送するよう要求します。消費型クレジットは復元されません。',
      'ko': '복원은 Google Play에 대상 구독 또는 평생 구매 이벤트를 다시 보내도록 '
          '요청합니다. 소모성 크레딧은 복원되지 않습니다.',
      'pt': 'Restaurar pede ao Google Play para reenviar compras de assinatura '
          'ou vitalícias elegíveis. Créditos consumíveis não são restaurados.',
      'ru': '«Восстановить» просит Google Play повторно отправить подходящие '
          'события подписки или пожизненной покупки. Расходуемые кредиты не '
          'восстанавливаются.',
      'tr': 'Geri yükle, Google Play’den uygun abonelik veya ömür boyu satın alma '
          'olaylarını yeniden göndermesini ister. Tüketilebilir krediler geri '
          'yüklenmez.',
      'ur': 'بحال کریں Google Play سے کہتا ہے کہ اہل سبسکرپشن یا تاحیات خریداری '
          'کے واقعات دوبارہ بھیجے۔ قابلِ استعمال کریڈٹس بحال نہیں ہوتے۔',
      'zh': '"恢复购买"会请求 Google Play 重新发送符合条件的订阅或永久购买事件。'
          '消耗型积分不会恢复。',
    },
    // ── Legal ──
    'legalTitle': {
      'en': 'Privacy and Terms',
      'ar': 'الخصوصية والشروط',
      'de': 'Datenschutz und Bedingungen',
      'es': 'Privacidad y condiciones',
      'fa': 'حریم خصوصی و شرایط',
      'fr': 'Confidentialité et conditions',
      'hi': 'गोपनीयता और शर्तें',
      'id': 'Privasi dan Ketentuan',
      'it': 'Privacy e condizioni',
      'ja': 'プライバシーと規約',
      'ko': '개인정보 및 약관',
      'pt': 'Privacidade e termos',
      'ru': 'Конфиденциальность и условия',
      'tr': 'Gizlilik ve Koşullar',
      'ur': 'رازداری اور شرائط',
      'zh': '隐私与条款',
    },
    'legalPrivacyPolicy': {
      'en': 'Privacy Policy',
      'ar': 'سياسة الخصوصية',
      'de': 'Datenschutzerklärung',
      'es': 'Política de privacidad',
      'fa': 'سیاست حریم خصوصی',
      'fr': 'Politique de confidentialité',
      'hi': 'गोपनीयता नीति',
      'id': 'Kebijakan Privasi',
      'it': 'Informativa sulla privacy',
      'ja': 'プライバシーポリシー',
      'ko': '개인정보 처리방침',
      'pt': 'Política de privacidade',
      'ru': 'Политика конфиденциальности',
      'tr': 'Gizlilik Politikası',
      'ur': 'رازداری کی پالیسی',
      'zh': '隐私政策',
    },
    'legalPrivacyBody': {
      'en': 'ProductChat Studio processes the product images you select on the '
          'device itself when you use local AI features. The local editing '
          'pipeline does not upload images. Model downloads use the configured '
          'model repository.',
      'ar': 'يعالج ProductChat Studio صور المنتجات التي تختارها على الجهاز نفسه '
          'عند استخدام ميزات الذكاء الاصطناعي المحلية. لا يرفع مسار التحرير '
          'المحلي أي صور. تنزيلات النماذج تستخدم مستودع النماذج المُهيَّأ.',
      'de': 'ProductChat Studio verarbeitet die von dir gewählten Produktbilder '
          'bei lokalen KI-Funktionen auf dem Gerät selbst. Die lokale '
          'Bearbeitung lädt keine Bilder hoch. Modell-Downloads nutzen das '
          'konfigurierte Modell-Repository.',
      'es': 'ProductChat Studio procesa en el propio dispositivo las imágenes de '
          'producto que seleccionas cuando usas funciones de IA local. El flujo '
          'de edición local no sube imágenes. Las descargas de modelos usan el '
          'repositorio de modelos configurado.',
      'fa': 'ProductChat Studio هنگام استفاده از ویژگی‌های هوش مصنوعی محلی، '
          'تصاویر محصولی را که انتخاب می‌کنید روی خود دستگاه پردازش می‌کند. مسیر '
          'ویرایش محلی تصویری بارگذاری نمی‌کند. دانلود مدل‌ها از مخزن مدل '
          'پیکربندی‌شده انجام می‌شود.',
      'fr': 'ProductChat Studio traite sur l’appareil lui-même les images '
          'produit que vous sélectionnez lorsque vous utilisez les fonctions '
          'd’IA locale. Le traitement d’édition local n’envoie aucune image. Les '
          'téléchargements de modèles passent par le dépôt de modèles configuré.',
      'hi': 'ProductChat Studio स्थानीय AI सुविधाओं का उपयोग करते समय आपकी चुनी '
          'उत्पाद छवियों को डिवाइस पर ही प्रोसेस करता है। स्थानीय संपादन '
          'पाइपलाइन छवियाँ अपलोड नहीं करती। मॉडल डाउनलोड कॉन्फ़िगर किए गए '
          'मॉडल रिपॉज़िटरी का उपयोग करते हैं।',
      'id': 'ProductChat Studio memproses gambar produk yang Anda pilih di '
          'perangkat itu sendiri saat Anda memakai fitur AI lokal. Alur '
          'penyuntingan lokal tidak mengunggah gambar. Unduhan model memakai '
          'repositori model yang dikonfigurasi.',
      'it': 'ProductChat Studio elabora sul dispositivo stesso le immagini di '
          'prodotto che selezioni quando usi le funzioni IA locale. La pipeline '
          'di modifica locale non carica immagini. I download dei modelli usano '
          'il repository di modelli configurato.',
      'ja': 'ProductChat Studio は、ローカル AI 機能を使う際に選択した商品画像を'
          '端末上で処理します。ローカル編集パイプラインは画像をアップロード'
          'しません。モデルのダウンロードには設定済みのモデルリポジトリを'
          '使用します。',
      'ko': 'ProductChat Studio는 로컬 AI 기능을 사용할 때 선택한 제품 이미지를 '
          '기기 자체에서 처리합니다. 로컬 편집 파이프라인은 이미지를 업로드하지 '
          '않습니다. 모델 다운로드는 설정된 모델 저장소를 사용합니다.',
      'pt': 'O ProductChat Studio processa no próprio aparelho as imagens de '
          'produto que você seleciona ao usar recursos de IA local. O fluxo de '
          'edição local não envia imagens. Os downloads de modelos usam o '
          'repositório de modelos configurado.',
      'ru': 'ProductChat Studio обрабатывает выбранные вами изображения товаров '
          'на самом устройстве при использовании локальных функций ИИ. Локальный '
          'конвейер редактирования не загружает изображения. Загрузка моделей '
          'идёт через настроенный репозиторий моделей.',
      'tr': 'ProductChat Studio, yerel yapay zekâ özelliklerini kullandığınızda '
          'seçtiğiniz ürün görsellerini cihazın kendisinde işler. Yerel düzenleme '
          'akışı görsel yüklemez. Model indirmeleri yapılandırılmış model '
          'deposunu kullanır.',
      'ur': 'ProductChat Studio مقامی اے آئی خصوصیات استعمال کرتے وقت آپ کی منتخب '
          'کردہ پروڈکٹ تصاویر کو خود ڈیوائس پر پر کارروائی کرتا ہے۔ مقامی ترمیم '
          'کی پائپ لائن تصاویر اپ لوڈ نہیں کرتی۔ ماڈل ڈاؤن لوڈز ترتیب شدہ ماڈل '
          'ریپوزٹری استعمال کرتے ہیں۔',
      'zh': '使用本地 AI 功能时，ProductChat Studio 会在设备本身上处理你选择的'
          '商品图片。本地编辑流程不会上传图片。模型下载使用已配置的模型仓库。',
    },
    'legalPublicPolicy': {
      'en': 'Public policy: {url}',
      'ar': 'السياسة العامة: {url}',
      'de': 'Öffentliche Fassung: {url}',
      'es': 'Política pública: {url}',
      'fa': 'سیاست عمومی: {url}',
      'fr': 'Politique publique : {url}',
      'hi': 'सार्वजनिक नीति: {url}',
      'id': 'Kebijakan publik: {url}',
      'it': 'Informativa pubblica: {url}',
      'ja': '公開ポリシー: {url}',
      'ko': '공개 방침: {url}',
      'pt': 'Política pública: {url}',
      'ru': 'Публичная версия: {url}',
      'tr': 'Genel politika: {url}',
      'ur': 'عوامی پالیسی: {url}',
      'zh': '公开政策：{url}',
    },
    'legalTerms': {
      'en': 'Terms of Use',
      'ar': 'شروط الاستخدام',
      'de': 'Nutzungsbedingungen',
      'es': 'Condiciones de uso',
      'fa': 'شرایط استفاده',
      'fr': 'Conditions d’utilisation',
      'hi': 'उपयोग की शर्तें',
      'id': 'Ketentuan Penggunaan',
      'it': 'Condizioni d’uso',
      'ja': '利用規約',
      'ko': '이용 약관',
      'pt': 'Termos de uso',
      'ru': 'Условия использования',
      'tr': 'Kullanım Koşulları',
      'ur': 'استعمال کی شرائط',
      'zh': '使用条款',
    },
    'legalTermsBody': {
      'en': 'You are responsible for the images you edit and export. AI results '
          'are provided as editing assistance and should be reviewed before '
          'commercial use. Billing and store terms apply when purchases are '
          'enabled.',
      'ar': 'أنت مسؤول عن الصور التي تحررها وتصدّرها. نتائج الذكاء الاصطناعي '
          'مساعدة تحرير ويجب مراجعتها قبل الاستخدام التجاري. تُطبَّق شروط الفوترة '
          'والمتجر عند تفعيل المشتريات.',
      'de': 'Du bist für die Bilder verantwortlich, die du bearbeitest und '
          'exportierst. KI-Ergebnisse sind Bearbeitungshilfe und vor '
          'kommerzieller Nutzung zu prüfen. Es gelten die Abrechnungs- und '
          'Store-Bedingungen, sobald Käufe aktiviert sind.',
      'es': 'Eres responsable de las imágenes que editas y exportas. Los '
          'resultados de IA son una ayuda de edición y deben revisarse antes del '
          'uso comercial. Se aplican las condiciones de facturación y de la '
          'tienda cuando las compras estén habilitadas.',
      'fa': 'شما مسئول تصاویری هستید که ویرایش و خروجی می‌گیرید. نتایج هوش مصنوعی '
          'کمک ویرایشی است و پیش از استفاده تجاری باید بازبینی شود. با فعال شدن '
          'خریدها، شرایط پرداخت و فروشگاه اعمال می‌شود.',
      'fr': 'Vous êtes responsable des images que vous modifiez et exportez. Les '
          'résultats d’IA sont une aide à l’édition et doivent être vérifiés '
          'avant tout usage commercial. Les conditions de facturation et de la '
          'boutique s’appliquent lorsque les achats sont activés.',
      'hi': 'आप जिन छवियों को संपादित और निर्यात करते हैं, उनके लिए आप ज़िम्मेदार '
          'हैं। AI परिणाम संपादन सहायता हैं और व्यावसायिक उपयोग से पहले जाँचे '
          'जाने चाहिए। खरीदारी सक्षम होने पर बिलिंग और स्टोर की शर्तें लागू होंगी।',
      'id': 'Anda bertanggung jawab atas gambar yang Anda sunting dan ekspor. '
          'Hasil AI adalah bantuan penyuntingan dan harus ditinjau sebelum '
          'penggunaan komersial. Ketentuan penagihan dan toko berlaku saat '
          'pembelian diaktifkan.',
      'it': 'Sei responsabile delle immagini che modifichi ed esporti. I '
          'risultati IA sono un aiuto alla modifica e vanno verificati prima '
          'dell’uso commerciale. Si applicano i termini di fatturazione e dello '
          'store quando gli acquisti sono attivi.',
      'ja': '編集・書き出しする画像についてはお客様が責任を負います。AI の結果は'
          '編集支援であり、商用利用の前に確認してください。購入が有効な場合は'
          '請求およびストアの規約が適用されます。',
      'ko': '편집하고 내보내는 이미지에 대한 책임은 사용자에게 있습니다. AI 결과는 '
          '편집 보조 수단이며 상업적 사용 전에 검토해야 합니다. 구매가 활성화되면 '
          '결제 및 스토어 약관이 적용됩니다.',
      'pt': 'Você é responsável pelas imagens que edita e exporta. Os resultados '
          'de IA são auxílio de edição e devem ser revisados antes do uso '
          'comercial. Aplicam-se os termos de cobrança e da loja quando as '
          'compras estão ativas.',
      'ru': 'Вы отвечаете за изображения, которые редактируете и экспортируете. '
          'Результаты ИИ — это помощь в редактировании, их следует проверять '
          'перед коммерческим использованием. При включённых покупках действуют '
          'условия оплаты и магазина.',
      'tr': 'Düzenlediğiniz ve dışa aktardığınız görsellerden siz sorumlusunuz. '
          'Yapay zekâ sonuçları düzenleme yardımıdır ve ticari kullanımdan önce '
          'incelenmelidir. Satın alımlar etkinleştirildiğinde faturalama ve '
          'mağaza koşulları geçerlidir.',
      'ur': 'آپ جن تصاویر میں ترمیم اور ایکسپورٹ کرتے ہیں اُن کے ذمہ دار آپ ہیں۔ '
          'اے آئی نتائج ترمیم میں مدد ہیں اور تجارتی استعمال سے پہلے اُن کا '
          'جائزہ لیا جانا چاہیے۔ خریداری فعال ہونے پر بلنگ اور اسٹور کی شرائط '
          'لاگو ہوں گی۔',
      'zh': '你对自己编辑和导出的图片负责。AI 结果只是编辑辅助，商业使用前应自行'
          '检查。启用购买后将适用结算与商店条款。',
    },
    'legalRetentionTitle': {
      'en': 'Data retention',
      'ar': 'الاحتفاظ بالبيانات',
      'de': 'Datenaufbewahrung',
      'es': 'Conservación de datos',
      'fa': 'نگهداری داده‌ها',
      'fr': 'Conservation des données',
      'hi': 'डेटा प्रतिधारण',
      'id': 'Penyimpanan data',
      'it': 'Conservazione dei dati',
      'ja': 'データの保持',
      'ko': '데이터 보존',
      'pt': 'Retenção de dados',
      'ru': 'Хранение данных',
      'tr': 'Veri saklama',
      'ur': 'ڈیٹا کی حفاظت',
      'zh': '数据保留',
    },
    'legalRetentionBody': {
      'en': 'Selected images and local AI outputs stay on the device unless you '
          'explicitly share or export them. Durable settings and a bounded '
          'local History are stored on-device with versioned metadata. Deleting '
          'a History item deletes its recorded output when the file is still '
          'available; clearing History removes recorded outputs. The operating '
          'system may also remove cache files.',
      'ar': 'تبقى الصور المختارة ومخرجات الذكاء الاصطناعي المحلية على الجهاز إلا '
          'إذا شاركتها أو صدّرتها صراحةً. تُخزَّن الإعدادات الدائمة وسجل محلي محدود '
          'على الجهاز ببيانات وصفية مُصدَّرة. حذف عنصر من السجل يحذف مخرجه المسجَّل '
          'إن كان الملف متاحاً؛ ومسح السجل يزيل المخرجات المسجَّلة. قد يحذف نظام '
          'التشغيل ملفات الذاكرة المؤقتة أيضاً.',
      'de': 'Ausgewählte Bilder und lokale KI-Ergebnisse bleiben auf dem Gerät, '
          'sofern du sie nicht ausdrücklich teilst oder exportierst. Dauerhafte '
          'Einstellungen und ein begrenzter lokaler Verlauf werden mit '
          'versionierten Metadaten auf dem Gerät gespeichert. Das Löschen eines '
          'Verlaufseintrags löscht dessen erfasstes Ergebnis, wenn die Datei noch '
          'vorhanden ist; das Leeren des Verlaufs entfernt erfasste Ergebnisse. '
          'Das Betriebssystem kann auch Cache-Dateien entfernen.',
      'es': 'Las imágenes seleccionadas y los resultados de IA local permanecen '
          'en el dispositivo salvo que los compartas o exportes explícitamente. '
          'Los ajustes duraderos y un historial local acotado se guardan en el '
          'dispositivo con metadatos versionados. Eliminar un elemento del '
          'historial borra su resultado registrado si el archivo sigue '
          'disponible; vaciar el historial elimina los resultados registrados. '
          'El sistema operativo también puede borrar archivos de caché.',
      'fa': 'تصاویر انتخاب‌شده و خروجی‌های هوش مصنوعی محلی تا زمانی که خودتان آن‌ها '
          'را به اشتراک نگذارید یا خروجی نگیرید روی دستگاه می‌مانند. تنظیمات پایدار '
          'و تاریخچه محلی محدود با فراداده نسخه‌دار روی دستگاه ذخیره می‌شوند. حذف '
          'یک مورد از تاریخچه، خروجی ثبت‌شده آن را حذف می‌کند اگر فایل هنوز موجود '
          'باشد؛ پاک‌کردن تاریخچه خروجی‌های ثبت‌شده را برمی‌دارد. سیستم‌عامل هم '
          'ممکن است فایل‌های کش را حذف کند.',
      'fr': 'Les images sélectionnées et les résultats d’IA locale restent sur '
          'l’appareil, sauf si vous les partagez ou les exportez explicitement. '
          'Les réglages durables et un historique local borné sont stockés sur '
          'l’appareil avec des métadonnées versionnées. Supprimer un élément de '
          'l’historique supprime son résultat enregistré si le fichier est encore '
          'disponible ; vider l’historique retire les résultats enregistrés. Le '
          'système d’exploitation peut aussi supprimer des fichiers de cache.',
      'hi': 'चयनित छवियाँ और स्थानीय AI आउटपुट तब तक डिवाइस पर रहते हैं जब तक आप '
          'उन्हें स्पष्ट रूप से साझा या निर्यात नहीं करते। टिकाऊ सेटिंग्स और सीमित '
          'स्थानीय इतिहास संस्करणित मेटाडेटा के साथ डिवाइस पर संग्रहीत होते हैं। '
          'इतिहास का कोई आइटम हटाने से उसका दर्ज आउटपुट हट जाता है यदि फ़ाइल अभी '
          'उपलब्ध हो; इतिहास साफ़ करने से दर्ज आउटपुट हट जाते हैं। ऑपरेटिंग सिस्टम '
          'कैश फ़ाइलें भी हटा सकता है।',
      'id': 'Gambar yang dipilih dan hasil AI lokal tetap di perangkat kecuali '
          'Anda membagikan atau mengekspornya secara eksplisit. Pengaturan tetap '
          'dan Riwayat lokal yang terbatas disimpan di perangkat dengan metadata '
          'berversi. Menghapus item Riwayat menghapus hasil yang tercatat jika '
          'berkasnya masih ada; menghapus seluruh Riwayat menghapus hasil yang '
          'tercatat. Sistem operasi juga dapat menghapus berkas cache.',
      'it': 'Le immagini selezionate e i risultati IA locali restano sul '
          'dispositivo a meno che tu non li condivida o esporti esplicitamente. '
          'Impostazioni durevoli e una Cronologia locale limitata sono salvate '
          'sul dispositivo con metadati con versione. Eliminare un elemento della '
          'Cronologia elimina il risultato registrato se il file è ancora '
          'disponibile; svuotare la Cronologia rimuove i risultati registrati. '
          'Il sistema operativo può anche rimuovere file di cache.',
      'ja': '選択した画像とローカル AI の出力は、明示的に共有または書き出さない限り'
          '端末上に残ります。永続設定と上限付きのローカル履歴は、バージョン管理'
          'されたメタデータとともに端末に保存されます。履歴項目を削除すると、'
          'ファイルが残っている場合は記録された出力も削除されます。履歴を'
          '消去すると記録された出力が削除されます。オペレーティングシステムが'
          'キャッシュファイルを削除する場合もあります。',
      'ko': '선택한 이미지와 로컬 AI 출력은 직접 공유하거나 내보내지 않는 한 '
          '기기에 남습니다. 영구 설정과 제한된 로컬 기록은 버전이 지정된 '
          '메타데이터와 함께 기기에 저장됩니다. 기록 항목을 삭제하면 파일이 아직 '
          '있을 경우 기록된 출력도 삭제됩니다. 기록을 지우면 기록된 출력이 '
          '제거됩니다. 운영체제가 캐시 파일을 삭제할 수도 있습니다.',
      'pt': 'As imagens selecionadas e os resultados de IA local ficam no aparelho '
          'a menos que você os compartilhe ou exporte explicitamente. '
          'Configurações duradouras e um Histórico local limitado são guardados no '
          'aparelho com metadados versionados. Excluir um item do Histórico apaga '
          'seu resultado registrado se o arquivo ainda existir; limpar o '
          'Histórico remove os resultados registrados. O sistema operacional '
          'também pode apagar arquivos de cache.',
      'ru': 'Выбранные изображения и локальные результаты ИИ остаются на '
          'устройстве, если вы явно не поделитесь ими или не экспортируете их. '
          'Постоянные настройки и ограниченная локальная история хранятся на '
          'устройстве с версионированными метаданными. Удаление записи истории '
          'удаляет её сохранённый результат, если файл ещё доступен; очистка '
          'истории удаляет сохранённые результаты. Операционная система также '
          'может удалять файлы кэша.',
      'tr': 'Seçilen görseller ve yerel yapay zekâ çıktıları, açıkça paylaşmadığınız '
          'veya dışa aktarmadığınız sürece cihazda kalır. Kalıcı ayarlar ve sınırlı '
          'yerel Geçmiş, sürümlenmiş üst verilerle cihazda saklanır. Bir Geçmiş '
          'öğesini silmek, dosya hâlâ mevcutsa kayıtlı çıktısını da siler; Geçmişi '
          'temizlemek kayıtlı çıktıları kaldırır. İşletim sistemi önbellek '
          'dosyalarını da silebilir.',
      'ur': 'منتخب تصاویر اور مقامی اے آئی نتائج ڈیوائس پر رہتے ہیں جب تک آپ اُنہیں '
          'واضح طور پر شیئر یا ایکسپورٹ نہ کریں۔ پائیدار ترتیبات اور محدود مقامی '
          'تاریخ ورژن شدہ میٹا ڈیٹا کے ساتھ ڈیوائس پر محفوظ ہوتی ہیں۔ تاریخ کا کوئی '
          'آئٹم حذف کرنے سے اس کا ریکارڈ شدہ نتیجہ حذف ہو جاتا ہے اگر فائل اب بھی '
          'دستیاب ہو؛ تاریخ صاف کرنے سے ریکارڈ شدہ نتائج ہٹ جاتے ہیں۔ آپریٹنگ '
          'سسٹم کیش فائلیں بھی حذف کر سکتا ہے۔',
      'zh': '除非你明确分享或导出，所选图片和本地 AI 输出都留在设备上。持久设置和'
          '有上限的本地历史记录以带版本的元数据存储在设备上。删除某条历史记录时，'
          '若文件仍在，其记录的输出也会被删除；清空历史记录会移除记录的输出。'
          '操作系统也可能删除缓存文件。',
    },
    'legalOpenPolicy': {
      'en': 'Open public privacy policy',
      'ar': 'افتح سياسة الخصوصية العامة',
      'de': 'Öffentliche Datenschutzerklärung öffnen',
      'es': 'Abrir la política de privacidad pública',
      'fa': 'بازکردن سیاست حریم خصوصی عمومی',
      'fr': 'Ouvrir la politique de confidentialité publique',
      'hi': 'सार्वजनिक गोपनीयता नीति खोलें',
      'id': 'Buka kebijakan privasi publik',
      'it': 'Apri l’informativa sulla privacy pubblica',
      'ja': '公開プライバシーポリシーを開く',
      'ko': '공개 개인정보 처리방침 열기',
      'pt': 'Abrir a política de privacidade pública',
      'ru': 'Открыть публичную политику конфиденциальности',
      'tr': 'Genel gizlilik politikasını aç',
      'ur': 'عوامی رازداری کی پالیسی کھولیں',
      'zh': '打开公开隐私政策',
    },
  };

  const placeholders = <String, Map<String, dynamic>>{
    'faqFreeBody': {
      'count': {'type': 'int'},
    },
    'legalPublicPolicy': {
      'url': {'type': 'String'},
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

    final block = StringBuffer('  "$metaKey": {\n');
    block.write('    "placeholders": ${jsonEncode(entry.value)}\n');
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
