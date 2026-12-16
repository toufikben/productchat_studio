import 'dart:convert';
import 'dart:io';

/// Adds the strings for the widgets that sit on the main paths.
///
/// Chat history is reachable from Chat, the smart-analysis panel is on the
/// editor, the rating prompt and beta badge appear over the app, and the error
/// boundary is what a user sees when something has gone badly wrong. Between
/// them they are seen by most users on most sessions.
///
/// Chat history also carried a stale label: it still had a row for `colorize`,
/// which was retired when white balance replaced it. That map is now driven by
/// the operation names the editor actually pushes.
void main() {
  const keys = <String, Map<String, String>>{
    'chatHistoryTitle': {
      'en': 'Chat History',
      'ar': 'سجل المحادثات',
      'de': 'Chat-Verlauf',
      'es': 'Historial de chat',
      'fa': 'تاریخچه گفتگو',
      'fr': 'Historique du chat',
      'hi': 'चैट इतिहास',
      'id': 'Riwayat Chat',
      'it': 'Cronologia chat',
      'ja': 'チャット履歴',
      'ko': '채팅 기록',
      'pt': 'Histórico do chat',
      'ru': 'История чата',
      'tr': 'Sohbet Geçmişi',
      'ur': 'چیٹ ہسٹری',
      'zh': '聊天记录',
    },
    'chatHistoryClearTitle': {
      'en': 'Clear history?',
      'ar': 'مسح السجل؟',
      'de': 'Verlauf löschen?',
      'es': '¿Borrar el historial?',
      'fa': 'تاریخچه پاک شود؟',
      'fr': 'Effacer l\'historique ?',
      'hi': 'इतिहास साफ़ करें?',
      'id': 'Hapus riwayat?',
      'it': 'Cancellare la cronologia?',
      'ja': '履歴を消去しますか？',
      'ko': '기록을 지울까요?',
      'pt': 'Limpar o histórico?',
      'ru': 'Очистить историю?',
      'tr': 'Geçmiş temizlensin mi?',
      'ur': 'ہسٹری صاف کریں؟',
      'zh': '清除记录？',
    },
    'chatHistoryClearBody': {
      'en': 'Cannot be undone',
      'ar': 'لا يمكن التراجع عن هذا',
      'de': 'Das lässt sich nicht rückgängig machen',
      'es': 'No se puede deshacer',
      'fa': 'قابل بازگشت نیست',
      'fr': 'Action irréversible',
      'hi': 'इसे वापस नहीं लाया जा सकता',
      'id': 'Tidak dapat dibatalkan',
      'it': 'Non può essere annullato',
      'ja': '元に戻せません',
      'ko': '되돌릴 수 없습니다',
      'pt': 'Não pode ser desfeito',
      'ru': 'Отменить это нельзя',
      'tr': 'Geri alınamaz',
      'ur': 'اسے واپس نہیں لایا جا سکتا',
      'zh': '此操作无法撤销',
    },
    'chatHistoryEmptyTitle': {
      'en': 'No history yet',
      'ar': 'لا يوجد سجل بعد',
      'de': 'Noch kein Verlauf',
      'es': 'Aún no hay historial',
      'fa': 'هنوز تاریخچه‌ای نیست',
      'fr': 'Pas encore d\'historique',
      'hi': 'अभी कोई इतिहास नहीं',
      'id': 'Belum ada riwayat',
      'it': 'Ancora nessuna cronologia',
      'ja': '履歴はまだありません',
      'ko': '아직 기록이 없습니다',
      'pt': 'Ainda sem histórico',
      'ru': 'Истории пока нет',
      'tr': 'Henüz geçmiş yok',
      'ur': 'ابھی کوئی ہسٹری نہیں',
      'zh': '还没有记录',
    },
    'chatHistoryEmptySub': {
      'en': 'Your edits will appear here',
      'ar': 'ستظهر تعديلاتك هنا',
      'de': 'Deine Bearbeitungen erscheinen hier',
      'es': 'Tus ediciones aparecerán aquí',
      'fa': 'ویرایش‌های شما اینجا نمایش داده می‌شوند',
      'fr': 'Vos retouches apparaîtront ici',
      'hi': 'आपके संपादन यहाँ दिखेंगे',
      'id': 'Hasil edit Anda akan muncul di sini',
      'it': 'Le tue modifiche appariranno qui',
      'ja': '編集内容がここに表示されます',
      'ko': '편집 내용이 여기에 표시됩니다',
      'pt': 'Suas edições aparecerão aqui',
      'ru': 'Здесь появятся ваши правки',
      'tr': 'Düzenlemeleriniz burada görünecek',
      'ur': 'آپ کی ترامیم یہاں ظاہر ہوں گی',
      'zh': '你的编辑会显示在这里',
    },
    'historyOpRemoveBg': {
      'en': 'Background removed',
      'ar': 'أُزيلت الخلفية',
      'de': 'Hintergrund entfernt',
      'es': 'Fondo quitado',
      'fa': 'پس‌زمینه حذف شد',
      'fr': 'Fond supprimé',
      'hi': 'पृष्ठभूमि हटाई गई',
      'id': 'Latar dihapus',
      'it': 'Sfondo rimosso',
      'ja': '背景を削除',
      'ko': '배경 제거됨',
      'pt': 'Fundo removido',
      'ru': 'Фон удалён',
      'tr': 'Arka plan kaldırıldı',
      'ur': 'پس منظر ہٹایا گیا',
      'zh': '已去除背景',
    },
    'historyOpEnhance': {
      'en': 'Enhanced',
      'ar': 'حُسّنت',
      'de': 'Verbessert',
      'es': 'Mejorada',
      'fa': 'بهبود یافت',
      'fr': 'Améliorée',
      'hi': 'सुधारा गया',
      'id': 'Ditingkatkan',
      'it': 'Migliorata',
      'ja': '画質を改善',
      'ko': '개선됨',
      'pt': 'Melhorada',
      'ru': 'Улучшено',
      'tr': 'İyileştirildi',
      'ur': 'بہتر بنایا گیا',
      'zh': '已优化',
    },
    'historyOpShadow': {
      'en': 'Shadow added',
      'ar': 'أُضيف ظل',
      'de': 'Schatten hinzugefügt',
      'es': 'Sombra añadida',
      'fa': 'سایه اضافه شد',
      'fr': 'Ombre ajoutée',
      'hi': 'छाया जोड़ी गई',
      'id': 'Bayangan ditambahkan',
      'it': 'Ombra aggiunta',
      'ja': '影を追加',
      'ko': '그림자 추가됨',
      'pt': 'Sombra adicionada',
      'ru': 'Тень добавлена',
      'tr': 'Gölge eklendi',
      'ur': 'سایہ شامل کیا گیا',
      'zh': '已添加阴影',
    },
    'historyOpRelight': {
      'en': 'Lighting changed',
      'ar': 'غُيّرت الإضاءة',
      'de': 'Beleuchtung geändert',
      'es': 'Iluminación cambiada',
      'fa': 'نور تغییر کرد',
      'fr': 'Éclairage modifié',
      'hi': 'रोशनी बदली गई',
      'id': 'Pencahayaan diubah',
      'it': 'Illuminazione cambiata',
      'ja': '照明を変更',
      'ko': '조명 변경됨',
      'pt': 'Iluminação alterada',
      'ru': 'Освещение изменено',
      'tr': 'Işık değiştirildi',
      'ur': 'روشنی تبدیل کی گئی',
      'zh': '已更改光线',
    },
    'historyOpWhiteBalance': {
      'en': 'Colour balanced',
      'ar': 'وُوزن اللون',
      'de': 'Farben ausgeglichen',
      'es': 'Color equilibrado',
      'fa': 'رنگ متوازن شد',
      'fr': 'Couleurs équilibrées',
      'hi': 'रंग संतुलित',
      'id': 'Warna diseimbangkan',
      'it': 'Colori bilanciati',
      'ja': '色味を補正',
      'ko': '색상 균형 조정됨',
      'pt': 'Cor equilibrada',
      'ru': 'Цвет сбалансирован',
      'tr': 'Renk dengelendi',
      'ur': 'رنگ متوازن کیا گیا',
      'zh': '已校正白平衡',
    },
    'historyOpInpaint': {
      'en': 'Object removed',
      'ar': 'أُزيل العنصر',
      'de': 'Objekt entfernt',
      'es': 'Objeto quitado',
      'fa': 'شیء حذف شد',
      'fr': 'Objet supprimé',
      'hi': 'वस्तु हटाई गई',
      'id': 'Objek dihapus',
      'it': 'Oggetto rimosso',
      'ja': 'オブジェクトを消去',
      'ko': '객체 제거됨',
      'pt': 'Objeto removido',
      'ru': 'Объект удалён',
      'tr': 'Nesne kaldırıldı',
      'ur': 'آبجیکٹ ہٹایا گیا',
      'zh': '已擦除物体',
    },
    'historyOpDeblur': {
      'en': 'Sharpened',
      'ar': 'حُدّدت',
      'de': 'Geschärft',
      'es': 'Enfocada',
      'fa': 'واضح شد',
      'fr': 'Netteté',
      'hi': 'तेज़ किया गया',
      'id': 'Dipertajam',
      'it': 'Nitidezza',
      'ja': 'くっきり補正',
      'ko': '선명하게 함',
      'pt': 'Nítida',
      'ru': 'Повышена резкость',
      'tr': 'Keskinleştirildi',
      'ur': 'واضح بنایا گیا',
      'zh': '已锐化',
    },
    'historyOpLowLight': {
      'en': 'Brightened',
      'ar': 'فُتّحت',
      'de': 'Aufgehellt',
      'es': 'Aclarada',
      'fa': 'روشن شد',
      'fr': 'Éclaircie',
      'hi': 'उजला किया गया',
      'id': 'Dicerahkan',
      'it': 'Schiarita',
      'ja': '明るく補正',
      'ko': '밝게 함',
      'pt': 'Clareada',
      'ru': 'Осветлено',
      'tr': 'Aydınlatıldı',
      'ur': 'روشن بنایا گیا',
      'zh': '已提亮',
    },
    'historyOpUpscale': {
      'en': 'Enlarged',
      'ar': 'كُبّرت',
      'de': 'Vergrößert',
      'es': 'Ampliada',
      'fa': 'بزرگ شد',
      'fr': 'Agrandie',
      'hi': 'बड़ा किया गया',
      'id': 'Diperbesar',
      'it': 'Ingrandita',
      'ja': '拡大',
      'ko': '확대됨',
      'pt': 'Ampliada',
      'ru': 'Увеличено',
      'tr': 'Büyütüldü',
      'ur': 'بڑا کیا گیا',
      'zh': '已放大',
    },
    'historyOpPortraitBlur': {
      'en': 'Background blurred',
      'ar': 'ضُبّبت الخلفية',
      'de': 'Hintergrund unscharf',
      'es': 'Fondo desenfocado',
      'fa': 'پس‌زمینه محو شد',
      'fr': 'Fond flouté',
      'hi': 'पृष्ठभूमि धुंधली',
      'id': 'Latar diburamkan',
      'it': 'Sfondo sfocato',
      'ja': '背景をぼかす',
      'ko': '배경 흐림',
      'pt': 'Fundo desfocado',
      'ru': 'Фон размыт',
      'tr': 'Arka plan bulanıklaştırıldı',
      'ur': 'پس منظر دھندلا کیا گیا',
      'zh': '已虚化背景',
    },
    'historyOpFaceBrighten': {
      'en': 'Face brightened',
      'ar': 'فُتّح الوجه',
      'de': 'Gesicht aufgehellt',
      'es': 'Cara aclarada',
      'fa': 'چهره روشن شد',
      'fr': 'Visage éclairci',
      'hi': 'चेहरा उजला किया गया',
      'id': 'Wajah dicerahkan',
      'it': 'Volto schiarito',
      'ja': '顔を明るく',
      'ko': '얼굴 밝게 함',
      'pt': 'Rosto clareado',
      'ru': 'Лицо осветлено',
      'tr': 'Yüz aydınlatıldı',
      'ur': 'چہرہ روشن کیا گیا',
      'zh': '已提亮面部',
    },
    'historyOpStraighten': {
      'en': 'Straightened',
      'ar': 'عُدّلت',
      'de': 'Ausgerichtet',
      'es': 'Enderezada',
      'fa': 'تراز شد',
      'fr': 'Redressée',
      'hi': 'सीधा किया गया',
      'id': 'Diluruskan',
      'it': 'Raddrizzata',
      'ja': '傾きを補正',
      'ko': '수평 조정됨',
      'pt': 'Endireitada',
      'ru': 'Выровнено',
      'tr': 'Düzleştirildi',
      'ur': 'سیدھا کیا گیا',
      'zh': '已校正角度',
    },
    'historyOpPerspectiveFix': {
      'en': 'Perspective fixed',
      'ar': 'صُحّح المنظور',
      'de': 'Perspektive korrigiert',
      'es': 'Perspectiva corregida',
      'fa': 'پرسپکتیو اصلاح شد',
      'fr': 'Perspective corrigée',
      'hi': 'परिप्रेक्ष्य सुधारा',
      'id': 'Perspektif diperbaiki',
      'it': 'Prospettiva corretta',
      'ja': '遠近を補正',
      'ko': '원근 보정됨',
      'pt': 'Perspectiva corrigida',
      'ru': 'Перспектива исправлена',
      'tr': 'Perspektif düzeltildi',
      'ur': 'پرسپیکٹو درست کیا گیا',
      'zh': '已校正透视',
    },
    'historyOpAiEdit': {
      'en': 'AI edit',
      'ar': 'تعديل بالذكاء الاصطناعي',
      'de': 'KI-Bearbeitung',
      'es': 'Edición con IA',
      'fa': 'ویرایش با هوش مصنوعی',
      'fr': 'Retouche IA',
      'hi': 'AI संपादन',
      'id': 'Edit AI',
      'it': 'Modifica IA',
      'ja': 'AI 編集',
      'ko': 'AI 편집',
      'pt': 'Edição com IA',
      'ru': 'ИИ-правка',
      'tr': 'AI düzenleme',
      'ur': 'AI ترمیم',
      'zh': 'AI 编辑',
    },
    'timeJustNow': {
      'en': 'Just now',
      'ar': 'الآن',
      'de': 'Gerade eben',
      'es': 'Ahora mismo',
      'fa': 'همین حالا',
      'fr': 'À l\'instant',
      'hi': 'अभी',
      'id': 'Baru saja',
      'it': 'Proprio ora',
      'ja': 'たった今',
      'ko': '방금',
      'pt': 'Agora mesmo',
      'ru': 'Только что',
      'tr': 'Az önce',
      'ur': 'ابھی',
      'zh': '刚刚',
    },
    'timeMinutesAgo': {
      'en': '{count}m ago',
      'ar': 'قبل {count} دقيقة',
      'de': 'vor {count} Min.',
      'es': 'hace {count} min',
      'fa': '{count} دقیقه پیش',
      'fr': 'il y a {count} min',
      'hi': '{count} मिनट पहले',
      'id': '{count} mnt lalu',
      'it': '{count} min fa',
      'ja': '{count}分前',
      'ko': '{count}분 전',
      'pt': 'há {count} min',
      'ru': '{count} мин назад',
      'tr': '{count} dk önce',
      'ur': '{count} منٹ پہلے',
      'zh': '{count} 分钟前',
    },
    'timeHoursAgo': {
      'en': '{count}h ago',
      'ar': 'قبل {count} ساعة',
      'de': 'vor {count} Std.',
      'es': 'hace {count} h',
      'fa': '{count} ساعت پیش',
      'fr': 'il y a {count} h',
      'hi': '{count} घंटे पहले',
      'id': '{count} jam lalu',
      'it': '{count} h fa',
      'ja': '{count}時間前',
      'ko': '{count}시간 전',
      'pt': 'há {count} h',
      'ru': '{count} ч назад',
      'tr': '{count} sa önce',
      'ur': '{count} گھنٹے پہلے',
      'zh': '{count} 小时前',
    },
    'timeDaysAgo': {
      'en': '{count}d ago',
      'ar': 'قبل {count} يوم',
      'de': 'vor {count} T.',
      'es': 'hace {count} d',
      'fa': '{count} روز پیش',
      'fr': 'il y a {count} j',
      'hi': '{count} दिन पहले',
      'id': '{count} hr lalu',
      'it': '{count} g fa',
      'ja': '{count}日前',
      'ko': '{count}일 전',
      'pt': 'há {count} d',
      'ru': '{count} дн назад',
      'tr': '{count} gün önce',
      'ur': '{count} دن پہلے',
      'zh': '{count} 天前',
    },
    'smartAnalysisTitle': {
      'en': 'Smart Analysis',
      'ar': 'التحليل الذكي',
      'de': 'Intelligente Analyse',
      'es': 'Análisis inteligente',
      'fa': 'تحلیل هوشمند',
      'fr': 'Analyse intelligente',
      'hi': 'स्मार्ट विश्लेषण',
      'id': 'Analisis Cerdas',
      'it': 'Analisi intelligente',
      'ja': 'スマート分析',
      'ko': '스마트 분석',
      'pt': 'Análise inteligente',
      'ru': 'Умный анализ',
      'tr': 'Akıllı Analiz',
      'ur': 'اسمارٹ تجزیہ',
      'zh': '智能分析',
    },
    'ratingTitle': {
      'en': 'Enjoying ProductChat?',
      'ar': 'هل تستمتع بـ ProductChat؟',
      'de': 'Gefällt dir ProductChat?',
      'es': '¿Te gusta ProductChat?',
      'fa': 'از ProductChat لذت می‌برید؟',
      'fr': 'ProductChat vous plaît ?',
      'hi': 'ProductChat पसंद आ रहा है?',
      'id': 'Menikmati ProductChat?',
      'it': 'Ti piace ProductChat?',
      'ja': 'ProductChat はお役に立っていますか？',
      'ko': 'ProductChat이 마음에 드시나요?',
      'pt': 'Gostando do ProductChat?',
      'ru': 'Нравится ProductChat?',
      'tr': 'ProductChat hoşuna gidiyor mu?',
      'ur': 'ProductChat پسند آ رہا ہے؟',
      'zh': '喜欢 ProductChat 吗？',
    },
    'ratingRateNow': {
      'en': 'Rate Now',
      'ar': 'قيّم الآن',
      'de': 'Jetzt bewerten',
      'es': 'Valorar ahora',
      'fa': 'اکنون امتیاز دهید',
      'fr': 'Noter maintenant',
      'hi': 'अभी रेट करें',
      'id': 'Beri nilai sekarang',
      'it': 'Valuta ora',
      'ja': '今すぐ評価',
      'ko': '지금 평가하기',
      'pt': 'Avaliar agora',
      'ru': 'Оценить сейчас',
      'tr': 'Şimdi puanla',
      'ur': 'ابھی درجہ دیں',
      'zh': '立即评分',
    },
    'errorBoundaryTitle': {
      'en': 'Something went wrong',
      'ar': 'حدث خطأ ما',
      'de': 'Etwas ist schiefgelaufen',
      'es': 'Algo salió mal',
      'fa': 'مشکلی پیش آمد',
      'fr': 'Une erreur est survenue',
      'hi': 'कुछ गड़बड़ हो गई',
      'id': 'Terjadi kesalahan',
      'it': 'Qualcosa è andato storto',
      'ja': '問題が発生しました',
      'ko': '문제가 발생했습니다',
      'pt': 'Algo deu errado',
      'ru': 'Что-то пошло не так',
      'tr': 'Bir şeyler ters gitti',
      'ur': 'کچھ غلط ہو گیا',
      'zh': '出了点问题',
    },
    'errorBoundaryBody': {
      'en': 'We recorded the error. You can try again or restart the app.',
      'ar': 'سجّلنا الخطأ. يمكنك المحاولة مجدداً أو إعادة تشغيل التطبيق.',
      'de': 'Wir haben den Fehler erfasst. Versuche es erneut oder starte die App neu.',
      'es': 'Registramos el error. Puedes intentarlo de nuevo o reiniciar la app.',
      'fa': 'خطا ثبت شد. می‌توانید دوباره تلاش کنید یا برنامه را دوباره اجرا کنید.',
      'fr': 'L\'erreur a été enregistrée. Réessayez ou redémarrez l\'application.',
      'hi': 'हमने त्रुटि दर्ज कर ली है। फिर कोशिश करें या ऐप को फिर से खोलें।',
      'id': 'Kesalahan telah dicatat. Coba lagi atau mulai ulang aplikasi.',
      'it': 'Abbiamo registrato l\'errore. Riprova o riavvia l\'app.',
      'ja': 'エラーを記録しました。もう一度試すか、アプリを再起動してください。',
      'ko': '오류를 기록했습니다. 다시 시도하거나 앱을 재시작하세요.',
      'pt': 'Registramos o erro. Tente de novo ou reinicie o app.',
      'ru': 'Ошибка записана. Попробуйте ещё раз или перезапустите приложение.',
      'tr': 'Hatayı kaydettik. Tekrar deneyin veya uygulamayı yeniden başlatın.',
      'ur': 'ہم نے خرابی درج کر لی ہے۔ دوبارہ کوشش کریں یا ایپ دوبارہ کھولیں۔',
      'zh': '我们已记录该错误。你可以重试或重启应用。',
    },
    'betaGotIt': {
      'en': 'Got it',
      'ar': 'فهمت',
      'de': 'Verstanden',
      'es': 'Entendido',
      'fa': 'متوجه شدم',
      'fr': 'Compris',
      'hi': 'समझ गया',
      'id': 'Mengerti',
      'it': 'Ho capito',
      'ja': '了解しました',
      'ko': '확인',
      'pt': 'Entendi',
      'ru': 'Понятно',
      'tr': 'Anladım',
      'ur': 'سمجھ گیا',
      'zh': '知道了',
    },
  };

  const placeholders = <String, Map<String, dynamic>>{
    'timeMinutesAgo': {
      'count': {'type': 'int'},
    },
    'timeHoursAgo': {
      'count': {'type': 'int'},
    },
    'timeDaysAgo': {
      'count': {'type': 'int'},
    },
  };

  const descriptions = <String, String>{
    'timeMinutesAgo': 'How long ago an edit was made, in minutes.',
    'timeHoursAgo': 'How long ago an edit was made, in hours.',
    'timeDaysAgo': 'How long ago an edit was made, in days.',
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
