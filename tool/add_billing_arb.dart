import 'dart:convert';
import 'dart:io';

/// Strings for the subscription status screen and the promo-code screen.
///
/// The subscription screen is the one place a paying user goes to check what
/// they bought, so every line on it - the tier banner, the quota rows, the
/// payment history, the manage section - was English. It also assembled two
/// sentences by concatenation (`'Renews in ${n} days'`), which cannot be
/// translated correctly because the number's position and the plural form
/// differ by language, so those became placeholders.
///
/// The promo screen's *service* returned finished English sentences as
/// `PromoResult.message`; the screen now gets a token and words it here.
void main() {
  const keys = <String, Map<String, String>>{
    'subTitle': {
      'en': 'Subscription',
      'ar': 'الاشتراك',
      'de': 'Abo',
      'es': 'Suscripción',
      'fa': 'اشتراک',
      'fr': 'Abonnement',
      'hi': 'सदस्यता',
      'id': 'Langganan',
      'it': 'Abbonamento',
      'ja': 'サブスクリプション',
      'ko': '구독',
      'pt': 'Assinatura',
      'ru': 'Подписка',
      'tr': 'Abonelik',
      'ur': 'سبسکرپشن',
      'zh': '订阅',
    },
    'subLifetimePro': {
      'en': 'Lifetime Pro',
      'ar': 'برو مدى الحياة',
      'de': 'Pro auf Lebenszeit',
      'es': 'Pro de por vida',
      'fa': 'پرو مادام‌العمر',
      'fr': 'Pro à vie',
      'hi': 'लाइफ़टाइम प्रो',
      'id': 'Pro Seumur Hidup',
      'it': 'Pro a vita',
      'ja': '永久 Pro',
      'ko': '평생 프로',
      'pt': 'Pro vitalício',
      'ru': 'Pro навсегда',
      'tr': 'Ömür Boyu Pro',
      'ur': 'لائف ٹائم پرو',
      'zh': '永久 Pro',
    },
    'subProActive': {
      'en': 'Pro Active',
      'ar': 'برو مُفعّل',
      'de': 'Pro aktiv',
      'es': 'Pro activo',
      'fa': 'پرو فعال',
      'fr': 'Pro actif',
      'hi': 'प्रो सक्रिय',
      'id': 'Pro Aktif',
      'it': 'Pro attivo',
      'ja': 'Pro 有効',
      'ko': '프로 활성',
      'pt': 'Pro ativo',
      'ru': 'Pro активен',
      'tr': 'Pro Etkin',
      'ur': 'پرو فعال',
      'zh': 'Pro 已启用',
    },
    'subFreeTrial': {
      'en': 'Free Trial',
      'ar': 'تجربة مجانية',
      'de': 'Kostenlos testen',
      'es': 'Prueba gratis',
      'fa': 'دوره آزمایشی رایگان',
      'fr': 'Essai gratuit',
      'hi': 'निःशुल्क परीक्षण',
      'id': 'Uji Coba Gratis',
      'it': 'Prova gratuita',
      'ja': '無料トライアル',
      'ko': '무료 체험',
      'pt': 'Teste grátis',
      'ru': 'Пробный период',
      'tr': 'Ücretsiz Deneme',
      'ur': 'مفت آزمائش',
      'zh': '免费试用',
    },
    'subFreeTier': {
      'en': 'Free Tier',
      'ar': 'الخطة المجانية',
      'de': 'Kostenlos',
      'es': 'Plan gratis',
      'fa': 'طرح رایگان',
      'fr': 'Formule gratuite',
      'hi': 'निःशुल्क योजना',
      'id': 'Paket Gratis',
      'it': 'Piano gratuito',
      'ja': '無料プラン',
      'ko': '무료 요금제',
      'pt': 'Plano grátis',
      'ru': 'Бесплатный план',
      'tr': 'Ücretsiz Plan',
      'ur': 'مفت پلان',
      'zh': '免费版',
    },
    'subForeverYours': {
      'en': 'Forever yours',
      'ar': 'ملكك للأبد',
      'de': 'Für immer deins',
      'es': 'Tuyo para siempre',
      'fa': 'همیشه از آنِ شما',
      'fr': 'À vous pour toujours',
      'hi': 'हमेशा आपका',
      'id': 'Milik Anda selamanya',
      'it': 'Tuo per sempre',
      'ja': 'ずっとあなたのもの',
      'ko': '영원히 당신의 것',
      'pt': 'Seu para sempre',
      'ru': 'Навсегда ваше',
      'tr': 'Sonsuza dek senin',
      'ur': 'ہمیشہ آپ کا',
      'zh': '永久属于你',
    },
    'subRenewsIn': {
      'en': 'Renews in {count} days',
      'ar': 'يتجدّد خلال {count} يوم',
      'de': 'Verlängert sich in {count} Tagen',
      'es': 'Se renueva en {count} días',
      'fa': '{count} روز دیگر تمدید می‌شود',
      'fr': 'Se renouvelle dans {count} jours',
      'hi': '{count} दिनों में नवीनीकरण होगा',
      'id': 'Diperpanjang dalam {count} hari',
      'it': 'Si rinnova tra {count} giorni',
      'ja': '{count}日後に更新されます',
      'ko': '{count}일 후 갱신됩니다',
      'pt': 'Renova em {count} dias',
      'ru': 'Продлится через {count} дн.',
      'tr': '{count} gün içinde yenilenecek',
      'ur': '{count} دنوں میں تجدید ہوگی',
      'zh': '{count} 天后续订',
    },
    'subDaysRemaining': {
      'en': '{count} days remaining',
      'ar': 'بقي {count} يوم',
      'de': 'Noch {count} Tage',
      'es': 'Quedan {count} días',
      'fa': '{count} روز باقی مانده',
      'fr': 'Il reste {count} jours',
      'hi': '{count} दिन बाकी',
      'id': 'Sisa {count} hari',
      'it': 'Restano {count} giorni',
      'ja': '残り{count}日',
      'ko': '{count}일 남음',
      'pt': 'Restam {count} dias',
      'ru': 'Осталось {count} дн.',
      'tr': '{count} gün kaldı',
      'ur': '{count} دن باقی',
      'zh': '剩余 {count} 天',
    },
    'subFreeImagesLeft': {
      'en': '{remaining} of {total} free images this month',
      'ar': '{remaining} من {total} صورة مجانية هذا الشهر',
      'de': '{remaining} von {total} kostenlosen Bildern diesen Monat',
      'es': '{remaining} de {total} imágenes gratis este mes',
      'fa': '{remaining} از {total} تصویر رایگان این ماه',
      'fr': '{remaining} images gratuites sur {total} ce mois-ci',
      'hi': 'इस महीने {total} में से {remaining} निःशुल्क छवियाँ',
      'id': '{remaining} dari {total} gambar gratis bulan ini',
      'it': '{remaining} di {total} immagini gratuite questo mese',
      'ja': '今月の無料画像 {total}枚中{remaining}枚',
      'ko': '이번 달 무료 이미지 {total}장 중 {remaining}장',
      'pt': '{remaining} de {total} imagens grátis neste mês',
      'ru': '{remaining} из {total} бесплатных изображений в этом месяце',
      'tr': 'Bu ay {total} ücretsiz görselden {remaining} tanesi',
      'ur': 'اس ماہ {total} میں سے {remaining} مفت تصاویر',
      'zh': '本月 {total} 张免费图片中剩余 {remaining} 张',
    },
    'subFreeQuota': {
      'en': 'Free Quota',
      'ar': 'الحصة المجانية',
      'de': 'Kostenloses Kontingent',
      'es': 'Cuota gratis',
      'fa': 'سهمیه رایگان',
      'fr': 'Quota gratuite',
      'hi': 'निःशुल्क कोटा',
      'id': 'Kuota Gratis',
      'it': 'Quota gratuita',
      'ja': '無料枠',
      'ko': '무료 할당량',
      'pt': 'Cota grátis',
      'ru': 'Бесплатная квота',
      'tr': 'Ücretsiz Kota',
      'ur': 'مفت کوٹہ',
      'zh': '免费额度',
    },
    'subUsed': {
      'en': 'Used',
      'ar': 'المستخدم',
      'de': 'Verbraucht',
      'es': 'Usadas',
      'fa': 'استفاده‌شده',
      'fr': 'Utilisées',
      'hi': 'उपयोग किया',
      'id': 'Terpakai',
      'it': 'Usate',
      'ja': '使用済み',
      'ko': '사용',
      'pt': 'Usadas',
      'ru': 'Использовано',
      'tr': 'Kullanılan',
      'ur': 'استعمال شدہ',
      'zh': '已用',
    },
    'subRemaining': {
      'en': 'Remaining',
      'ar': 'المتبقي',
      'de': 'Übrig',
      'es': 'Restantes',
      'fa': 'باقی‌مانده',
      'fr': 'Restantes',
      'hi': 'शेष',
      'id': 'Tersisa',
      'it': 'Rimanenti',
      'ja': '残り',
      'ko': '남음',
      'pt': 'Restantes',
      'ru': 'Осталось',
      'tr': 'Kalan',
      'ur': 'باقی',
      'zh': '剩余',
    },
    'subNextReset': {
      'en': 'Next reset',
      'ar': 'التصفير القادم',
      'de': 'Nächste Zurücksetzung',
      'es': 'Próximo reinicio',
      'fa': 'بازنشانی بعدی',
      'fr': 'Prochaine réinitialisation',
      'hi': 'अगला रीसेट',
      'id': 'Reset berikutnya',
      'it': 'Prossimo azzeramento',
      'ja': '次回リセット',
      'ko': '다음 초기화',
      'pt': 'Próxima renovação',
      'ru': 'Следующий сброс',
      'tr': 'Sonraki sıfırlama',
      'ur': 'اگلی ری سیٹ',
      'zh': '下次重置',
    },
    'subCreditsBalance': {
      'en': 'Credits Balance',
      'ar': 'رصيد النقاط',
      'de': 'Guthaben',
      'es': 'Saldo de créditos',
      'fa': 'موجودی اعتبار',
      'fr': 'Solde de crédits',
      'hi': 'क्रेडिट शेष',
      'id': 'Saldo Kredit',
      'it': 'Saldo crediti',
      'ja': 'クレジット残高',
      'ko': '크레딧 잔액',
      'pt': 'Saldo de créditos',
      'ru': 'Баланс кредитов',
      'tr': 'Kredi Bakiyesi',
      'ur': 'کریڈٹ بیلنس',
      'zh': '积分余额',
    },
    'subCreditsCount': {
      'en': '{count} credits',
      'ar': '{count} نقطة',
      'de': '{count} Guthaben',
      'es': '{count} créditos',
      'fa': '{count} اعتبار',
      'fr': '{count} crédits',
      'hi': '{count} क्रेडिट',
      'id': '{count} kredit',
      'it': '{count} crediti',
      'ja': '{count}クレジット',
      'ko': '크레딧 {count}개',
      'pt': '{count} créditos',
      'ru': '{count} кредитов',
      'tr': '{count} kredi',
      'ur': '{count} کریڈٹ',
      'zh': '{count} 积分',
    },
    'subBuyMore': {
      'en': 'Buy More',
      'ar': 'اشترِ المزيد',
      'de': 'Mehr kaufen',
      'es': 'Comprar más',
      'fa': 'خرید بیشتر',
      'fr': 'En acheter',
      'hi': 'और खरीदें',
      'id': 'Beli Lagi',
      'it': 'Acquista altri',
      'ja': '追加購入',
      'ko': '더 구매',
      'pt': 'Comprar mais',
      'ru': 'Купить ещё',
      'tr': 'Daha Fazla Al',
      'ur': 'مزید خریدیں',
      'zh': '购买更多',
    },
    'subUpgradeToPro': {
      'en': 'Upgrade to Pro',
      'ar': 'الترقية إلى برو',
      'de': 'Auf Pro upgraden',
      'es': 'Pasar a Pro',
      'fa': 'ارتقا به پرو',
      'fr': 'Passer à Pro',
      'hi': 'प्रो में अपग्रेड करें',
      'id': 'Tingkatkan ke Pro',
      'it': 'Passa a Pro',
      'ja': 'Pro にアップグレード',
      'ko': '프로로 업그레이드',
      'pt': 'Mudar para Pro',
      'ru': 'Перейти на Pro',
      'tr': "Pro'ya Yükselt",
      'ur': 'پرو میں اپ گریڈ کریں',
      'zh': '升级到 Pro',
    },
    'subPaymentHistory': {
      'en': 'Payment History',
      'ar': 'سجل المدفوعات',
      'de': 'Zahlungsverlauf',
      'es': 'Historial de pagos',
      'fa': 'تاریخچه پرداخت',
      'fr': 'Historique des paiements',
      'hi': 'भुगतान इतिहास',
      'id': 'Riwayat Pembayaran',
      'it': 'Cronologia pagamenti',
      'ja': '支払い履歴',
      'ko': '결제 내역',
      'pt': 'Histórico de pagamentos',
      'ru': 'История платежей',
      'tr': 'Ödeme Geçmişi',
      'ur': 'ادائیگی کی تاریخ',
      'zh': '付款记录',
    },
    'subNoPayments': {
      'en': 'No payments yet',
      'ar': 'لا توجد مدفوعات بعد',
      'de': 'Noch keine Zahlungen',
      'es': 'Aún no hay pagos',
      'fa': 'هنوز پرداختی نیست',
      'fr': 'Aucun paiement pour le moment',
      'hi': 'अभी कोई भुगतान नहीं',
      'id': 'Belum ada pembayaran',
      'it': 'Ancora nessun pagamento',
      'ja': '支払いはまだありません',
      'ko': '아직 결제 내역이 없습니다',
      'pt': 'Ainda sem pagamentos',
      'ru': 'Платежей пока нет',
      'tr': 'Henüz ödeme yok',
      'ur': 'ابھی کوئی ادائیگی نہیں',
      'zh': '还没有付款',
    },
    'subManage': {
      'en': 'Manage',
      'ar': 'الإدارة',
      'de': 'Verwalten',
      'es': 'Gestionar',
      'fa': 'مدیریت',
      'fr': 'Gérer',
      'hi': 'प्रबंधित करें',
      'id': 'Kelola',
      'it': 'Gestisci',
      'ja': '管理',
      'ko': '관리',
      'pt': 'Gerenciar',
      'ru': 'Управление',
      'tr': 'Yönet',
      'ur': 'انتظام',
      'zh': '管理',
    },
    'subRestorePurchases': {
      'en': 'Restore Purchases',
      'ar': 'استعادة المشتريات',
      'de': 'Käufe wiederherstellen',
      'es': 'Restaurar compras',
      'fa': 'بازیابی خریدها',
      'fr': 'Restaurer les achats',
      'hi': 'खरीदारी पुनर्स्थापित करें',
      'id': 'Pulihkan Pembelian',
      'it': 'Ripristina acquisti',
      'ja': '購入を復元',
      'ko': '구매 복원',
      'pt': 'Restaurar compras',
      'ru': 'Восстановить покупки',
      'tr': 'Satın Alımları Geri Yükle',
      'ur': 'خریداریاں بحال کریں',
      'zh': '恢复购买',
    },
    'subPurchasesRestored': {
      'en': 'Purchases restored',
      'ar': 'تمت استعادة المشتريات',
      'de': 'Käufe wiederhergestellt',
      'es': 'Compras restauradas',
      'fa': 'خریدها بازیابی شد',
      'fr': 'Achats restaurés',
      'hi': 'खरीदारी बहाल हो गई',
      'id': 'Pembelian dipulihkan',
      'it': 'Acquisti ripristinati',
      'ja': '購入を復元しました',
      'ko': '구매를 복원했습니다',
      'pt': 'Compras restauradas',
      'ru': 'Покупки восстановлены',
      'tr': 'Satın alımlar geri yüklendi',
      'ur': 'خریداریاں بحال ہو گئیں',
      'zh': '已恢复购买',
    },
    'subRefundPolicy': {
      'en': 'Refund Policy',
      'ar': 'سياسة الاسترداد',
      'de': 'Rückerstattung',
      'es': 'Política de reembolso',
      'fa': 'سیاست بازپرداخت',
      'fr': 'Politique de remboursement',
      'hi': 'धनवापसी नीति',
      'id': 'Kebijakan Pengembalian',
      'it': 'Politica di rimborso',
      'ja': '返金ポリシー',
      'ko': '환불 정책',
      'pt': 'Política de reembolso',
      'ru': 'Политика возврата',
      'tr': 'İade Politikası',
      'ur': 'رقم واپسی کی پالیسی',
      'zh': '退款政策',
    },
    'subCancelSubscription': {
      'en': 'Cancel Subscription',
      'ar': 'إلغاء الاشتراك',
      'de': 'Abo kündigen',
      'es': 'Cancelar suscripción',
      'fa': 'لغو اشتراک',
      'fr': "Annuler l'abonnement",
      'hi': 'सदस्यता रद्द करें',
      'id': 'Batalkan Langganan',
      'it': 'Annulla abbonamento',
      'ja': 'サブスクリプションを解約',
      'ko': '구독 취소',
      'pt': 'Cancelar assinatura',
      'ru': 'Отменить подписку',
      'tr': 'Aboneliği İptal Et',
      'ur': 'سبسکرپشن منسوخ کریں',
      'zh': '取消订阅',
    },
    'subCancelTitle': {
      'en': 'Cancel Subscription?',
      'ar': 'إلغاء الاشتراك؟',
      'de': 'Abo kündigen?',
      'es': '¿Cancelar la suscripción?',
      'fa': 'اشتراک لغو شود؟',
      'fr': "Annuler l'abonnement ?",
      'hi': 'सदस्यता रद्द करें?',
      'id': 'Batalkan langganan?',
      'it': 'Annullare l’abbonamento?',
      'ja': 'サブスクリプションを解約しますか？',
      'ko': '구독을 취소할까요?',
      'pt': 'Cancelar a assinatura?',
      'ru': 'Отменить подписку?',
      'tr': 'Abonelik iptal edilsin mi?',
      'ur': 'سبسکرپشن منسوخ کریں؟',
      'zh': '要取消订阅吗？',
    },
    'subCancelBody': {
      'en': 'To cancel, go through your app store settings:\n\n• Google Play: Subscriptions\n• App Store: Subscriptions',
      'ar': 'للإلغاء، انتقل إلى إعدادات متجر التطبيقات:\n\n• Google Play: الاشتراكات\n• App Store: الاشتراكات',
      'de': 'Zum Kündigen gehe in die Einstellungen deines App-Stores:\n\n• Google Play: Abos\n• App Store: Abos',
      'es': 'Para cancelar, entra en los ajustes de tu tienda de apps:\n\n• Google Play: Suscripciones\n• App Store: Suscripciones',
      'fa': 'برای لغو، به تنظیمات فروشگاه برنامه بروید:\n\n• Google Play: اشتراک‌ها\n• App Store: اشتراک‌ها',
      'fr': "Pour annuler, passez par les réglages de votre boutique d'apps :\n\n• Google Play : Abonnements\n• App Store : Abonnements",
      'hi': 'रद्द करने के लिए अपने ऐप स्टोर की सेटिंग में जाएँ:\n\n• Google Play: सदस्यताएँ\n• App Store: सदस्यताएँ',
      'id': 'Untuk membatalkan, buka pengaturan toko aplikasi Anda:\n\n• Google Play: Langganan\n• App Store: Langganan',
      'it': "Per annullare, vai nelle impostazioni del tuo store:\n\n• Google Play: Abbonamenti\n• App Store: Abbonamenti",
      'ja': '解約するには、アプリストアの設定を開いてください:\n\n• Google Play: サブスクリプション\n• App Store: サブスクリプション',
      'ko': '취소하려면 앱 스토어 설정으로 이동하세요:\n\n• Google Play: 구독\n• App Store: 구독',
      'pt': 'Para cancelar, acesse as configurações da sua loja de apps:\n\n• Google Play: Assinaturas\n• App Store: Assinaturas',
      'ru': 'Чтобы отменить, зайдите в настройки магазина приложений:\n\n• Google Play: Подписки\n• App Store: Подписки',
      'tr': 'İptal etmek için uygulama mağazası ayarlarına gidin:\n\n• Google Play: Abonelikler\n• App Store: Abonelikler',
      'ur': 'منسوخ کرنے کے لیے اپنے ایپ اسٹور کی ترتیبات میں جائیں:\n\n• Google Play: سبسکرپشنز\n• App Store: سبسکرپشنز',
      'zh': '要取消订阅，请前往应用商店的设置：\n\n• Google Play：订阅\n• App Store：订阅',
    },
    'promoTitle': {
      'en': 'Promo Code',
      'ar': 'كود الخصم',
      'de': 'Aktionscode',
      'es': 'Código promocional',
      'fa': 'کد تخفیف',
      'fr': 'Code promo',
      'hi': 'प्रोमो कोड',
      'id': 'Kode Promo',
      'it': 'Codice promo',
      'ja': 'プロモコード',
      'ko': '프로모 코드',
      'pt': 'Código promocional',
      'ru': 'Промокод',
      'tr': 'Promosyon Kodu',
      'ur': 'پرومو کوڈ',
      'zh': '优惠码',
    },
    'promoHeading': {
      'en': 'Have a promo code?',
      'ar': 'هل لديك كود خصم؟',
      'de': 'Hast du einen Aktionscode?',
      'es': '¿Tienes un código promocional?',
      'fa': 'کد تخفیف دارید؟',
      'fr': 'Vous avez un code promo ?',
      'hi': 'प्रोमो कोड है?',
      'id': 'Punya kode promo?',
      'it': 'Hai un codice promo?',
      'ja': 'プロモコードをお持ちですか？',
      'ko': '프로모 코드가 있으신가요?',
      'pt': 'Tem um código promocional?',
      'ru': 'Есть промокод?',
      'tr': 'Promosyon kodun var mı?',
      'ur': 'کیا آپ کے پاس پرومو کوڈ ہے؟',
      'zh': '有优惠码吗？',
    },
    'promoSubheading': {
      'en': 'Enter it below to unlock rewards',
      'ar': 'أدخله أدناه لفتح المكافآت',
      'de': 'Gib ihn unten ein, um Prämien freizuschalten',
      'es': 'Ingrésalo abajo para desbloquear recompensas',
      'fa': 'برای دریافت جایزه آن را در پایین وارد کنید',
      'fr': 'Saisissez-le ci-dessous pour débloquer des récompenses',
      'hi': 'इनाम पाने के लिए इसे नीचे दर्ज करें',
      'id': 'Masukkan di bawah untuk membuka hadiah',
      'it': 'Inseriscilo sotto per sbloccare i premi',
      'ja': '以下に入力して特典を受け取りましょう',
      'ko': '아래에 입력하고 보상을 받으세요',
      'pt': 'Digite abaixo para desbloquear recompensas',
      'ru': 'Введите его ниже, чтобы получить награды',
      'tr': 'Ödülleri açmak için aşağıya girin',
      'ur': 'انعامات حاصل کرنے کے لیے اسے نیچے درج کریں',
      'zh': '在下方输入即可解锁奖励',
    },
    'promoRedeem': {
      'en': 'Redeem',
      'ar': 'استخدام',
      'de': 'Einlösen',
      'es': 'Canjear',
      'fa': 'استفاده',
      'fr': 'Utiliser',
      'hi': 'रिडीम करें',
      'id': 'Tukarkan',
      'it': 'Riscatta',
      'ja': '引き換える',
      'ko': '사용하기',
      'pt': 'Resgatar',
      'ru': 'Активировать',
      'tr': 'Kullan',
      'ur': 'استعمال کریں',
      'zh': '兑换',
    },
    'promoDebugExamples': {
      'en': 'Example codes (debug builds only):',
      'ar': 'أكواد تجريبية (نسخ التصحيح فقط):',
      'de': 'Beispielcodes (nur Debug-Builds):',
      'es': 'Códigos de ejemplo (solo compilaciones de depuración):',
      'fa': 'کدهای نمونه (فقط نسخه‌های اشکال‌زدایی):',
      'fr': 'Codes d’exemple (versions de débogage uniquement) :',
      'hi': 'उदाहरण कोड (केवल डीबग बिल्ड):',
      'id': 'Contoh kode (hanya build debug):',
      'it': 'Codici di esempio (solo build di debug):',
      'ja': 'サンプルコード（デバッグビルドのみ）:',
      'ko': '예시 코드(디버그 빌드 전용):',
      'pt': 'Códigos de exemplo (apenas builds de depuração):',
      'ru': 'Примеры кодов (только отладочные сборки):',
      'tr': 'Örnek kodlar (yalnızca hata ayıklama derlemeleri):',
      'ur': 'مثالی کوڈز (صرف ڈیبگ بلڈز):',
      'zh': '示例代码（仅限调试版本）：',
    },
    'promoCreditsAdded': {
      'en': '+{count} credits added',
      'ar': 'أُضيفت {count} نقطة',
      'de': '{count} Guthaben hinzugefügt',
      'es': 'Se añadieron {count} créditos',
      'fa': '{count} اعتبار اضافه شد',
      'fr': '{count} crédits ajoutés',
      'hi': '{count} क्रेडिट जोड़े गए',
      'id': '{count} kredit ditambahkan',
      'it': 'Aggiunti {count} crediti',
      'ja': '{count}クレジットを追加しました',
      'ko': '크레딧 {count}개를 추가했습니다',
      'pt': '{count} créditos adicionados',
      'ru': 'Добавлено {count} кредитов',
      'tr': '{count} kredi eklendi',
      'ur': '{count} کریڈٹ شامل کیے گئے',
      'zh': '已添加 {count} 积分',
    },
    'promoProActivated': {
      'en': 'Pro activated for {count} days',
      'ar': 'فُعّل برو لمدة {count} يوم',
      'de': 'Pro für {count} Tage aktiviert',
      'es': 'Pro activado por {count} días',
      'fa': 'پرو برای {count} روز فعال شد',
      'fr': 'Pro activé pour {count} jours',
      'hi': '{count} दिनों के लिए प्रो सक्रिय',
      'id': 'Pro aktif selama {count} hari',
      'it': 'Pro attivato per {count} giorni',
      'ja': '{count}日間 Pro を有効にしました',
      'ko': '{count}일 동안 프로가 활성화되었습니다',
      'pt': 'Pro ativado por {count} dias',
      'ru': 'Pro активирован на {count} дн.',
      'tr': '{count} gün için Pro etkinleştirildi',
      'ur': '{count} دن کے لیے پرو فعال ہو گیا',
      'zh': 'Pro 已激活 {count} 天',
    },
    'promoDiscountApplied': {
      'en': '{count}% discount applied',
      'ar': 'طُبّق خصم {count}%',
      'de': '{count}% Rabatt angewendet',
      'es': 'Se aplicó un {count}% de descuento',
      'fa': '{count}٪ تخفیف اعمال شد',
      'fr': '{count} % de remise appliqués',
      'hi': '{count}% छूट लागू हुई',
      'id': 'Diskon {count}% diterapkan',
      'it': 'Sconto del {count}% applicato',
      'ja': '{count}% の割引を適用しました',
      'ko': '{count}% 할인이 적용되었습니다',
      'pt': '{count}% de desconto aplicado',
      'ru': 'Применена скидка {count}%',
      'tr': '%{count} indirim uygulandı',
      'ur': '{count}% رعایت لاگو ہوئی',
      'zh': '已应用 {count}% 折扣',
    },
    'promoApplied': {
      'en': 'Code applied',
      'ar': 'طُبّق الكود',
      'de': 'Code eingelöst',
      'es': 'Código aplicado',
      'fa': 'کد اعمال شد',
      'fr': 'Code appliqué',
      'hi': 'कोड लागू हुआ',
      'id': 'Kode diterapkan',
      'it': 'Codice applicato',
      'ja': 'コードを適用しました',
      'ko': '코드가 적용되었습니다',
      'pt': 'Código aplicado',
      'ru': 'Код применён',
      'tr': 'Kod uygulandı',
      'ur': 'کوڈ لاگو ہو گیا',
      'zh': '已应用代码',
    },
    'promoEnterCode': {
      'en': 'Enter a code',
      'ar': 'أدخل كوداً',
      'de': 'Gib einen Code ein',
      'es': 'Ingresa un código',
      'fa': 'کدی وارد کنید',
      'fr': 'Saisissez un code',
      'hi': 'कोड दर्ज करें',
      'id': 'Masukkan kode',
      'it': 'Inserisci un codice',
      'ja': 'コードを入力してください',
      'ko': '코드를 입력하세요',
      'pt': 'Digite um código',
      'ru': 'Введите код',
      'tr': 'Bir kod girin',
      'ur': 'کوڈ درج کریں',
      'zh': '请输入代码',
    },
    'promoAlreadyUsed': {
      'en': 'Code already used',
      'ar': 'الكود مستخدم بالفعل',
      'de': 'Code wurde bereits verwendet',
      'es': 'El código ya se usó',
      'fa': 'این کد قبلاً استفاده شده است',
      'fr': 'Code déjà utilisé',
      'hi': 'कोड पहले ही उपयोग हो चुका है',
      'id': 'Kode sudah dipakai',
      'it': 'Codice già utilizzato',
      'ja': 'このコードは使用済みです',
      'ko': '이미 사용한 코드입니다',
      'pt': 'Código já utilizado',
      'ru': 'Код уже использован',
      'tr': 'Kod zaten kullanılmış',
      'ur': 'کوڈ پہلے ہی استعمال ہو چکا ہے',
      'zh': '该代码已被使用',
    },
    'promoInvalid': {
      'en': 'Invalid code',
      'ar': 'كود غير صالح',
      'de': 'Ungültiger Code',
      'es': 'Código no válido',
      'fa': 'کد نامعتبر',
      'fr': 'Code invalide',
      'hi': 'अमान्य कोड',
      'id': 'Kode tidak valid',
      'it': 'Codice non valido',
      'ja': 'コードが無効です',
      'ko': '유효하지 않은 코드입니다',
      'pt': 'Código inválido',
      'ru': 'Неверный код',
      'tr': 'Geçersiz kod',
      'ur': 'غلط کوڈ',
      'zh': '代码无效',
    },
    'promoExpired': {
      'en': 'Code expired',
      'ar': 'انتهت صلاحية الكود',
      'de': 'Code abgelaufen',
      'es': 'El código caducó',
      'fa': 'کد منقضی شده است',
      'fr': 'Code expiré',
      'hi': 'कोड की अवधि समाप्त',
      'id': 'Kode kedaluwarsa',
      'it': 'Codice scaduto',
      'ja': 'コードの有効期限が切れています',
      'ko': '코드가 만료되었습니다',
      'pt': 'Código expirado',
      'ru': 'Срок действия кода истёк',
      'tr': 'Kodun süresi dolmuş',
      'ur': 'کوڈ کی مدت ختم ہو گئی',
      'zh': '代码已过期',
    },
  };

  const placeholders = <String, Map<String, dynamic>>{
    'subRenewsIn': {
      'count': {'type': 'int'},
    },
    'subDaysRemaining': {
      'count': {'type': 'int'},
    },
    'subFreeImagesLeft': {
      'remaining': {'type': 'int'},
      'total': {'type': 'int'},
    },
    'subCreditsCount': {
      'count': {'type': 'int'},
    },
    'promoCreditsAdded': {
      'count': {'type': 'int'},
    },
    'promoProActivated': {
      'count': {'type': 'int'},
    },
    'promoDiscountApplied': {
      'count': {'type': 'int'},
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
