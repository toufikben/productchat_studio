import 'dart:convert';
import 'dart:io';

/// Strings for the update check, the feedback form, referrals and the
/// marketplace connection screen.
void main() {
  const keys = <String, Map<String, String>>{
    // ── Update ──
    'updateTitle': {
      'en': 'Check for Updates',
      'ar': 'التحقق من التحديثات',
      'de': 'Nach Updates suchen',
      'es': 'Buscar actualizaciones',
      'fa': 'بررسی به‌روزرسانی‌ها',
      'fr': 'Rechercher des mises à jour',
      'hi': 'अपडेट जाँचें',
      'id': 'Periksa Pembaruan',
      'it': 'Controlla aggiornamenti',
      'ja': 'アップデートを確認',
      'ko': '업데이트 확인',
      'pt': 'Verificar atualizações',
      'ru': 'Проверить обновления',
      'tr': 'Güncellemeleri Denetle',
      'ur': 'اپ ڈیٹس جانچیں',
      'zh': '检查更新',
    },
    'updateChecking': {
      'en': 'Checking for updates...',
      'ar': 'جارٍ التحقق من التحديثات...',
      'de': 'Suche nach Updates...',
      'es': 'Buscando actualizaciones...',
      'fa': 'در حال بررسی به‌روزرسانی‌ها...',
      'fr': 'Recherche de mises à jour...',
      'hi': 'अपडेट जाँच रहे हैं...',
      'id': 'Memeriksa pembaruan...',
      'it': 'Controllo aggiornamenti...',
      'ja': 'アップデートを確認中...',
      'ko': '업데이트 확인 중...',
      'pt': 'Verificando atualizações...',
      'ru': 'Проверка обновлений...',
      'tr': 'Güncellemeler denetleniyor...',
      'ur': 'اپ ڈیٹس جانچی جا رہی ہیں...',
      'zh': '正在检查更新...',
    },
    'updateAvailable': {
      'en': 'Update Available!',
      'ar': 'يتوفر تحديث!',
      'de': 'Update verfügbar!',
      'es': '¡Actualización disponible!',
      'fa': 'به‌روزرسانی موجود است!',
      'fr': 'Mise à jour disponible !',
      'hi': 'अपडेट उपलब्ध है!',
      'id': 'Pembaruan Tersedia!',
      'it': 'Aggiornamento disponibile!',
      'ja': 'アップデートがあります！',
      'ko': '업데이트가 있습니다!',
      'pt': 'Atualização disponível!',
      'ru': 'Доступно обновление!',
      'tr': 'Güncelleme var!',
      'ur': 'اپ ڈیٹ دستیاب ہے!',
      'zh': '有可用更新！',
    },
    'updateUpToDate': {
      'en': 'You are up to date',
      'ar': 'أنت على أحدث إصدار',
      'de': 'Du bist auf dem neuesten Stand',
      'es': 'Estás al día',
      'fa': 'شما به‌روز هستید',
      'fr': 'Vous êtes à jour',
      'hi': 'आप अद्यतित हैं',
      'id': 'Anda sudah terbaru',
      'it': 'Sei aggiornato',
      'ja': '最新の状態です',
      'ko': '최신 상태입니다',
      'pt': 'Você está atualizado',
      'ru': 'У вас последняя версия',
      'tr': 'Güncelsiniz',
      'ur': 'آپ تازہ ترین پر ہیں',
      'zh': '已是最新版本',
    },
    'updateAvailableBody': {
      'en': 'Version {latest} is available. Current: {current}',
      'ar': 'الإصدار {latest} متاح. الحالي: {current}',
      'de': 'Version {latest} ist verfügbar. Aktuell: {current}',
      'es': 'La versión {latest} está disponible. Actual: {current}',
      'fa': 'نسخه {latest} موجود است. فعلی: {current}',
      'fr': 'La version {latest} est disponible. Actuelle : {current}',
      'hi': 'संस्करण {latest} उपलब्ध है। वर्तमान: {current}',
      'id': 'Versi {latest} tersedia. Saat ini: {current}',
      'it': 'La versione {latest} è disponibile. Attuale: {current}',
      'ja': 'バージョン {latest} が利用可能です。現在: {current}',
      'ko': '버전 {latest}을 사용할 수 있습니다. 현재: {current}',
      'pt': 'A versão {latest} está disponível. Atual: {current}',
      'ru': 'Доступна версия {latest}. Текущая: {current}',
      'tr': '{latest} sürümü mevcut. Geçerli: {current}',
      'ur': 'ورژن {latest} دستیاب ہے۔ موجودہ: {current}',
      'zh': '版本 {latest} 可用。当前：{current}',
    },
    'updateCurrentVersion': {
      'en': 'Current version: {current}',
      'ar': 'الإصدار الحالي: {current}',
      'de': 'Aktuelle Version: {current}',
      'es': 'Versión actual: {current}',
      'fa': 'نسخه فعلی: {current}',
      'fr': 'Version actuelle : {current}',
      'hi': 'वर्तमान संस्करण: {current}',
      'id': 'Versi saat ini: {current}',
      'it': 'Versione attuale: {current}',
      'ja': '現在のバージョン: {current}',
      'ko': '현재 버전: {current}',
      'pt': 'Versão atual: {current}',
      'ru': 'Текущая версия: {current}',
      'tr': 'Geçerli sürüm: {current}',
      'ur': 'موجودہ ورژن: {current}',
      'zh': '当前版本：{current}',
    },
    'updateNow': {
      'en': 'Update Now',
      'ar': 'حدّث الآن',
      'de': 'Jetzt aktualisieren',
      'es': 'Actualizar ahora',
      'fa': 'اکنون به‌روزرسانی کنید',
      'fr': 'Mettre à jour',
      'hi': 'अभी अपडेट करें',
      'id': 'Perbarui Sekarang',
      'it': 'Aggiorna ora',
      'ja': '今すぐ更新',
      'ko': '지금 업데이트',
      'pt': 'Atualizar agora',
      'ru': 'Обновить сейчас',
      'tr': 'Şimdi Güncelle',
      'ur': 'ابھی اپ ڈیٹ کریں',
      'zh': '立即更新',
    },
    'updateCheckAgain': {
      'en': 'Check Again',
      'ar': 'تحقّق مجدداً',
      'de': 'Erneut prüfen',
      'es': 'Comprobar de nuevo',
      'fa': 'دوباره بررسی کنید',
      'fr': 'Vérifier à nouveau',
      'hi': 'फिर जाँचें',
      'id': 'Periksa Lagi',
      'it': 'Controlla di nuovo',
      'ja': '再確認',
      'ko': '다시 확인',
      'pt': 'Verificar de novo',
      'ru': 'Проверить снова',
      'tr': 'Yeniden Denetle',
      'ur': 'دوبارہ جانچیں',
      'zh': '重新检查',
    },
    // ── Feedback ──
    'feedbackTitle': {
      'en': 'Send Feedback',
      'ar': 'أرسل ملاحظاتك',
      'de': 'Feedback senden',
      'es': 'Enviar comentarios',
      'fa': 'ارسال بازخورد',
      'fr': 'Envoyer un avis',
      'hi': 'प्रतिक्रिया भेजें',
      'id': 'Kirim Masukan',
      'it': 'Invia un feedback',
      'ja': 'フィードバックを送る',
      'ko': '피드백 보내기',
      'pt': 'Enviar comentários',
      'ru': 'Отправить отзыв',
      'tr': 'Geri Bildirim Gönder',
      'ur': 'رائے بھیجیں',
      'zh': '发送反馈',
    },
    'feedbackIntro': {
      'en': 'Your feedback helps us improve',
      'ar': 'ملاحظاتك تساعدنا على التحسّن',
      'de': 'Dein Feedback hilft uns, besser zu werden',
      'es': 'Tus comentarios nos ayudan a mejorar',
      'fa': 'بازخورد شما به بهتر شدن ما کمک می‌کند',
      'fr': 'Vos avis nous aident à progresser',
      'hi': 'आपकी प्रतिक्रिया हमें बेहतर बनाती है',
      'id': 'Masukan Anda membantu kami berkembang',
      'it': 'Il tuo feedback ci aiuta a migliorare',
      'ja': 'ご意見は改善に役立ちます',
      'ko': '여러분의 의견이 개선에 도움이 됩니다',
      'pt': 'Seus comentários nos ajudam a melhorar',
      'ru': 'Ваш отзыв помогает нам стать лучше',
      'tr': 'Geri bildiriminiz gelişmemize yardımcı olur',
      'ur': 'آپ کی رائے ہمیں بہتر بنانے میں مدد دیتی ہے',
      'zh': '你的反馈能帮助我们改进',
    },
    'feedbackCategory': {
      'en': 'Category',
      'ar': 'الفئة',
      'de': 'Kategorie',
      'es': 'Categoría',
      'fa': 'دسته',
      'fr': 'Catégorie',
      'hi': 'श्रेणी',
      'id': 'Kategori',
      'it': 'Categoria',
      'ja': 'カテゴリ',
      'ko': '분류',
      'pt': 'Categoria',
      'ru': 'Категория',
      'tr': 'Kategori',
      'ur': 'زمرہ',
      'zh': '类别',
    },
    'feedbackBug': {
      'en': 'Bug Report',
      'ar': 'تقرير خطأ',
      'de': 'Fehlerbericht',
      'es': 'Informe de error',
      'fa': 'گزارش خطا',
      'fr': 'Signaler un bug',
      'hi': 'बग रिपोर्ट',
      'id': 'Laporan Bug',
      'it': 'Segnala un bug',
      'ja': 'バグ報告',
      'ko': '버그 신고',
      'pt': 'Relatar bug',
      'ru': 'Сообщить об ошибке',
      'tr': 'Hata Bildirimi',
      'ur': 'خرابی کی رپورٹ',
      'zh': '错误报告',
    },
    'feedbackSuggestion': {
      'en': 'Feature Suggestion',
      'ar': 'اقتراح ميزة',
      'de': 'Funktionsvorschlag',
      'es': 'Sugerencia de función',
      'fa': 'پیشنهاد ویژگی',
      'fr': 'Suggestion de fonction',
      'hi': 'सुविधा सुझाव',
      'id': 'Saran Fitur',
      'it': 'Suggerisci una funzione',
      'ja': '機能の提案',
      'ko': '기능 제안',
      'pt': 'Sugerir recurso',
      'ru': 'Предложить функцию',
      'tr': 'Özellik Önerisi',
      'ur': 'خصوصیت کی تجویز',
      'zh': '功能建议',
    },
    'feedbackUi': {
      'en': 'UI/UX Feedback',
      'ar': 'ملاحظات الواجهة',
      'de': 'UI/UX-Feedback',
      'es': 'Comentarios de IU/UX',
      'fa': 'بازخورد رابط کاربری',
      'fr': 'Avis sur l’interface',
      'hi': 'UI/UX प्रतिक्रिया',
      'id': 'Masukan UI/UX',
      'it': 'Feedback su UI/UX',
      'ja': 'UI/UX への意見',
      'ko': 'UI/UX 피드백',
      'pt': 'Comentários de UI/UX',
      'ru': 'Отзыв об интерфейсе',
      'tr': 'Arayüz Geri Bildirimi',
      'ur': 'انٹرفیس پر رائے',
      'zh': '界面体验反馈',
    },
    'feedbackPerformance': {
      'en': 'Performance Issue',
      'ar': 'مشكلة أداء',
      'de': 'Leistungsproblem',
      'es': 'Problema de rendimiento',
      'fa': 'مشکل کارایی',
      'fr': 'Problème de performance',
      'hi': 'प्रदर्शन समस्या',
      'id': 'Masalah Kinerja',
      'it': 'Problema di prestazioni',
      'ja': 'パフォーマンスの問題',
      'ko': '성능 문제',
      'pt': 'Problema de desempenho',
      'ru': 'Проблема с производительностью',
      'tr': 'Performans Sorunu',
      'ur': 'کارکردگی کا مسئلہ',
      'zh': '性能问题',
    },
    'feedbackOther': {
      'en': 'Other',
      'ar': 'أخرى',
      'de': 'Sonstiges',
      'es': 'Otro',
      'fa': 'دیگر',
      'fr': 'Autre',
      'hi': 'अन्य',
      'id': 'Lainnya',
      'it': 'Altro',
      'ja': 'その他',
      'ko': '기타',
      'pt': 'Outro',
      'ru': 'Другое',
      'tr': 'Diğer',
      'ur': 'دیگر',
      'zh': '其他',
    },
    'feedbackRate': {
      'en': 'Rate your experience',
      'ar': 'قيّم تجربتك',
      'de': 'Bewerte deine Erfahrung',
      'es': 'Valora tu experiencia',
      'fa': 'تجربه خود را امتیاز دهید',
      'fr': 'Évaluez votre expérience',
      'hi': 'अपने अनुभव को रेट करें',
      'id': 'Nilai pengalaman Anda',
      'it': 'Valuta la tua esperienza',
      'ja': '体験を評価してください',
      'ko': '경험을 평가하세요',
      'pt': 'Avalie sua experiência',
      'ru': 'Оцените свой опыт',
      'tr': 'Deneyiminizi puanlayın',
      'ur': 'اپنے تجربے کو درجہ دیں',
      'zh': '为你的体验评分',
    },
    'feedbackMessage': {
      'en': 'Your message',
      'ar': 'رسالتك',
      'de': 'Deine Nachricht',
      'es': 'Tu mensaje',
      'fa': 'پیام شما',
      'fr': 'Votre message',
      'hi': 'आपका संदेश',
      'id': 'Pesan Anda',
      'it': 'Il tuo messaggio',
      'ja': 'メッセージ',
      'ko': '메시지',
      'pt': 'Sua mensagem',
      'ru': 'Ваше сообщение',
      'tr': 'Mesajınız',
      'ur': 'آپ کا پیغام',
      'zh': '你的留言',
    },
    'feedbackMessageHint': {
      'en': 'Describe your feedback in detail...',
      'ar': 'صف ملاحظاتك بالتفصيل...',
      'de': 'Beschreibe dein Feedback im Detail...',
      'es': 'Describe tus comentarios en detalle...',
      'fa': 'بازخورد خود را با جزئیات بنویسید...',
      'fr': 'Décrivez votre avis en détail...',
      'hi': 'अपनी प्रतिक्रिया विस्तार से लिखें...',
      'id': 'Jelaskan masukan Anda secara rinci...',
      'it': 'Descrivi il tuo feedback in dettaglio...',
      'ja': 'ご意見を詳しくお書きください...',
      'ko': '의견을 자세히 적어 주세요...',
      'pt': 'Descreva seus comentários em detalhe...',
      'ru': 'Опишите ваш отзыв подробно...',
      'tr': 'Geri bildiriminizi ayrıntılı yazın...',
      'ur': 'اپنی رائے تفصیل سے لکھیں...',
      'zh': '详细描述你的反馈...',
    },
    'feedbackEmail': {
      'en': 'Email (optional)',
      'ar': 'البريد الإلكتروني (اختياري)',
      'de': 'E-Mail (optional)',
      'es': 'Correo (opcional)',
      'fa': 'ایمیل (اختیاری)',
      'fr': 'E-mail (facultatif)',
      'hi': 'ईमेल (वैकल्पिक)',
      'id': 'Email (opsional)',
      'it': 'Email (facoltativa)',
      'ja': 'メール（任意）',
      'ko': '이메일(선택)',
      'pt': 'E-mail (opcional)',
      'ru': 'Эл. почта (необязательно)',
      'tr': 'E-posta (isteğe bağlı)',
      'ur': 'ای میل (اختیاری)',
      'zh': '邮箱（可选）',
    },
    'feedbackEmailHint': {
      'en': 'you@example.com',
      'ar': 'you@example.com',
      'de': 'du@beispiel.de',
      'es': 'tu@ejemplo.com',
      'fa': 'you@example.com',
      'fr': 'vous@exemple.fr',
      'hi': 'you@example.com',
      'id': 'anda@contoh.com',
      'it': 'tu@esempio.it',
      'ja': 'you@example.com',
      'ko': 'you@example.com',
      'pt': 'voce@exemplo.com',
      'ru': 'you@example.com',
      'tr': 'siz@ornek.com',
      'ur': 'you@example.com',
      'zh': 'you@example.com',
    },
    'feedbackSubmit': {
      'en': 'Submit',
      'ar': 'إرسال',
      'de': 'Absenden',
      'es': 'Enviar',
      'fa': 'ارسال',
      'fr': 'Envoyer',
      'hi': 'भेजें',
      'id': 'Kirim',
      'it': 'Invia',
      'ja': '送信',
      'ko': '보내기',
      'pt': 'Enviar',
      'ru': 'Отправить',
      'tr': 'Gönder',
      'ur': 'جمع کرائیں',
      'zh': '提交',
    },
    'feedbackEmptyMessage': {
      'en': 'Please enter your feedback',
      'ar': 'يرجى كتابة ملاحظاتك',
      'de': 'Bitte gib dein Feedback ein',
      'es': 'Escribe tus comentarios',
      'fa': 'لطفاً بازخورد خود را بنویسید',
      'fr': 'Veuillez saisir votre avis',
      'hi': 'कृपया अपनी प्रतिक्रिया लिखें',
      'id': 'Silakan tulis masukan Anda',
      'it': 'Inserisci il tuo feedback',
      'ja': 'ご意見を入力してください',
      'ko': '의견을 입력해 주세요',
      'pt': 'Digite seus comentários',
      'ru': 'Введите ваш отзыв',
      'tr': 'Lütfen geri bildiriminizi yazın',
      'ur': 'براہ کرم اپنی رائے لکھیں',
      'zh': '请填写你的反馈',
    },
    'feedbackThanks': {
      'en': 'Thank you for your feedback!',
      'ar': 'شكراً على ملاحظاتك!',
      'de': 'Danke für dein Feedback!',
      'es': '¡Gracias por tus comentarios!',
      'fa': 'از بازخورد شما سپاسگزاریم!',
      'fr': 'Merci pour votre avis !',
      'hi': 'आपकी प्रतिक्रिया के लिए धन्यवाद!',
      'id': 'Terima kasih atas masukan Anda!',
      'it': 'Grazie per il tuo feedback!',
      'ja': 'ご意見ありがとうございます！',
      'ko': '의견을 보내 주셔서 감사합니다!',
      'pt': 'Obrigado pelos seus comentários!',
      'ru': 'Спасибо за ваш отзыв!',
      'tr': 'Geri bildiriminiz için teşekkürler!',
      'ur': 'آپ کی رائے کا شکریہ!',
      'zh': '感谢你的反馈！',
    },
    // ── Referral ──
    'referralTitle': {
      'en': 'Invite Friends',
      'ar': 'ادعُ أصدقاءك',
      'de': 'Freunde einladen',
      'es': 'Invita a tus amigos',
      'fa': 'دوستان را دعوت کنید',
      'fr': 'Invitez vos amis',
      'hi': 'दोस्तों को आमंत्रित करें',
      'id': 'Undang Teman',
      'it': 'Invita amici',
      'ja': '友達を招待',
      'ko': '친구 초대',
      'pt': 'Convide amigos',
      'ru': 'Пригласите друзей',
      'tr': 'Arkadaşlarınızı Davet Edin',
      'ur': 'دوستوں کو مدعو کریں',
      'zh': '邀请好友',
    },
    'referralYourCode': {
      'en': 'Your personal code',
      'ar': 'رمزك الشخصي',
      'de': 'Dein persönlicher Code',
      'es': 'Tu código personal',
      'fa': 'کد شخصی شما',
      'fr': 'Votre code personnel',
      'hi': 'आपका व्यक्तिगत कोड',
      'id': 'Kode pribadi Anda',
      'it': 'Il tuo codice personale',
      'ja': 'あなたのコード',
      'ko': '내 개인 코드',
      'pt': 'Seu código pessoal',
      'ru': 'Ваш личный код',
      'tr': 'Kişisel kodunuz',
      'ur': 'آپ کا ذاتی کوڈ',
      'zh': '你的专属邀请码',
    },
    'referralShare': {
      'en': 'Share',
      'ar': 'شارك',
      'de': 'Teilen',
      'es': 'Compartir',
      'fa': 'اشتراک‌گذاری',
      'fr': 'Partager',
      'hi': 'साझा करें',
      'id': 'Bagikan',
      'it': 'Condividi',
      'ja': '共有',
      'ko': '공유',
      'pt': 'Compartilhar',
      'ru': 'Поделиться',
      'tr': 'Paylaş',
      'ur': 'شیئر کریں',
      'zh': '分享',
    },
    'referralSuccesses': {
      'en': 'Successful invites: {count}',
      'ar': 'الدعوات الناجحة: {count}',
      'de': 'Erfolgreiche Einladungen: {count}',
      'es': 'Invitaciones exitosas: {count}',
      'fa': 'دعوت‌های موفق: {count}',
      'fr': 'Invitations réussies : {count}',
      'hi': 'सफल आमंत्रण: {count}',
      'id': 'Undangan berhasil: {count}',
      'it': 'Inviti riusciti: {count}',
      'ja': '招待成功: {count}',
      'ko': '성공한 초대: {count}',
      'pt': 'Convites bem-sucedidos: {count}',
      'ru': 'Успешных приглашений: {count}',
      'tr': 'Başarılı davetler: {count}',
      'ur': 'کامیاب دعوتیں: {count}',
      'zh': '成功邀请：{count}',
    },
    'referralApply': {
      'en': 'Apply',
      'ar': 'تطبيق',
      'de': 'Anwenden',
      'es': 'Aplicar',
      'fa': 'اعمال',
      'fr': 'Appliquer',
      'hi': 'लागू करें',
      'id': 'Terapkan',
      'it': 'Applica',
      'ja': '適用',
      'ko': '적용',
      'pt': 'Aplicar',
      'ru': 'Применить',
      'tr': 'Uygula',
      'ur': 'لاگو کریں',
      'zh': '应用',
    },
    'referralShareMessage': {
      'en': 'Try ProductChat Studio! {link}',
      'ar': 'جرّب ProductChat Studio! {link}',
      'de': 'Probier ProductChat Studio aus! {link}',
      'es': '¡Prueba ProductChat Studio! {link}',
      'fa': 'ProductChat Studio را امتحان کنید! {link}',
      'fr': 'Essayez ProductChat Studio ! {link}',
      'hi': 'ProductChat Studio आज़माएँ! {link}',
      'id': 'Coba ProductChat Studio! {link}',
      'it': 'Prova ProductChat Studio! {link}',
      'ja': 'ProductChat Studio を試してみてください！{link}',
      'ko': 'ProductChat Studio를 사용해 보세요! {link}',
      'pt': 'Experimente o ProductChat Studio! {link}',
      'ru': 'Попробуйте ProductChat Studio! {link}',
      'tr': 'ProductChat Studio’yu deneyin! {link}',
      'ur': 'ProductChat Studio آزمائیں! {link}',
      'zh': '试试 ProductChat Studio！{link}',
    },
    // ── Marketplace ──
    'marketplaceTitle': {
      'en': 'Marketplace Integration',
      'ar': 'ربط المتاجر',
      'de': 'Marktplatz-Anbindung',
      'es': 'Integración con marketplaces',
      'fa': 'اتصال به بازارها',
      'fr': 'Intégration marketplace',
      'hi': 'मार्केटप्लेस एकीकरण',
      'id': 'Integrasi Marketplace',
      'it': 'Integrazione marketplace',
      'ja': 'マーケットプレイス連携',
      'ko': '마켓플레이스 연동',
      'pt': 'Integração com marketplaces',
      'ru': 'Интеграция с маркетплейсами',
      'tr': 'Pazar Yeri Entegrasyonu',
      'ur': 'مارکیٹ پلیس انضمام',
      'zh': '电商平台集成',
    },
    'marketplaceStoreUrl': {
      'en': 'Store URL',
      'ar': 'رابط المتجر',
      'de': 'Shop-URL',
      'es': 'URL de la tienda',
      'fa': 'نشانی فروشگاه',
      'fr': 'URL de la boutique',
      'hi': 'स्टोर URL',
      'id': 'URL Toko',
      'it': 'URL del negozio',
      'ja': 'ストア URL',
      'ko': '스토어 URL',
      'pt': 'URL da loja',
      'ru': 'URL магазина',
      'tr': 'Mağaza URL’si',
      'ur': 'اسٹور کا یو آر ایل',
      'zh': '店铺网址',
    },
    'marketplaceAccessToken': {
      'en': 'Access Token',
      'ar': 'رمز الوصول',
      'de': 'Zugriffstoken',
      'es': 'Token de acceso',
      'fa': 'توکن دسترسی',
      'fr': 'Jeton d’accès',
      'hi': 'एक्सेस टोकन',
      'id': 'Token Akses',
      'it': 'Token di accesso',
      'ja': 'アクセストークン',
      'ko': '액세스 토큰',
      'pt': 'Token de acesso',
      'ru': 'Токен доступа',
      'tr': 'Erişim Jetonu',
      'ur': 'رسائی ٹوکن',
      'zh': '访问令牌',
    },
    'marketplaceConsumerKey': {
      'en': 'Consumer Key',
      'ar': 'مفتاح المستهلك',
      'de': 'Consumer Key',
      'es': 'Clave de consumidor',
      'fa': 'کلید مصرف‌کننده',
      'fr': 'Clé client',
      'hi': 'उपभोक्ता कुंजी',
      'id': 'Kunci Konsumen',
      'it': 'Chiave consumer',
      'ja': 'コンシューマーキー',
      'ko': '소비자 키',
      'pt': 'Chave do consumidor',
      'ru': 'Ключ потребителя',
      'tr': 'Tüketici Anahtarı',
      'ur': 'صارف کی کلید',
      'zh': '消费者密钥',
    },
    'marketplaceConsumerSecret': {
      'en': 'Consumer Secret',
      'ar': 'سر المستهلك',
      'de': 'Consumer Secret',
      'es': 'Secreto de consumidor',
      'fa': 'رمز مصرف‌کننده',
      'fr': 'Secret client',
      'hi': 'उपभोक्ता गोपनीय',
      'id': 'Rahasia Konsumen',
      'it': 'Segreto consumer',
      'ja': 'コンシューマーシークレット',
      'ko': '소비자 시크릿',
      'pt': 'Segredo do consumidor',
      'ru': 'Секрет потребителя',
      'tr': 'Tüketici Gizli Anahtarı',
      'ur': 'صارف کا خفیہ',
      'zh': '消费者密钥密文',
    },
    'marketplaceConnect': {
      'en': 'Connect',
      'ar': 'ربط',
      'de': 'Verbinden',
      'es': 'Conectar',
      'fa': 'اتصال',
      'fr': 'Connecter',
      'hi': 'जोड़ें',
      'id': 'Hubungkan',
      'it': 'Connetti',
      'ja': '接続',
      'ko': '연결',
      'pt': 'Conectar',
      'ru': 'Подключить',
      'tr': 'Bağlan',
      'ur': 'جوڑیں',
      'zh': '连接',
    },
    'marketplaceDisconnect': {
      'en': 'Disconnect',
      'ar': 'فصل',
      'de': 'Trennen',
      'es': 'Desconectar',
      'fa': 'قطع اتصال',
      'fr': 'Déconnecter',
      'hi': 'डिस्कनेक्ट करें',
      'id': 'Putuskan',
      'it': 'Disconnetti',
      'ja': '切断',
      'ko': '연결 해제',
      'pt': 'Desconectar',
      'ru': 'Отключить',
      'tr': 'Bağlantıyı Kes',
      'ur': 'منقطع کریں',
      'zh': '断开',
    },
    'marketplaceConnected': {
      'en': '{name} connected',
      'ar': 'تم ربط {name}',
      'de': '{name} verbunden',
      'es': '{name} conectado',
      'fa': '{name} متصل شد',
      'fr': '{name} connecté',
      'hi': '{name} जुड़ गया',
      'id': '{name} terhubung',
      'it': '{name} connesso',
      'ja': '{name} を接続しました',
      'ko': '{name} 연결됨',
      'pt': '{name} conectado',
      'ru': '{name} подключён',
      'tr': '{name} bağlandı',
      'ur': '{name} جڑ گیا',
      'zh': '{name} 已连接',
    },
  };

  const placeholders = <String, Map<String, dynamic>>{
    'updateAvailableBody': {
      'latest': {'type': 'String'},
      'current': {'type': 'String'},
    },
    'updateCurrentVersion': {
      'current': {'type': 'String'},
    },
    'referralSuccesses': {
      'count': {'type': 'int'},
    },
    'referralShareMessage': {
      'link': {'type': 'String'},
    },
    'marketplaceConnected': {
      'name': {'type': 'String'},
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
