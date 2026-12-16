import 'dart:convert';
import 'dart:io';

/// Adds the model-centre strings.
///
/// This screen is the only place a user decides what to download, so its copy
/// carries the app's central promise: the enhancements run on the phone and
/// nothing is uploaded. That sentence has to be understood, not just displayed.
///
/// The four pack subtitles were on a `ModelPack` extension with no BuildContext,
/// which is why they could not be translated where they sat; the extension now
/// takes the localisation object instead.
void main() {
  const keys = <String, Map<String, String>>{
    'modelsTitle': {
      'en': 'Enhancements',
      'ar': 'التحسينات',
      'de': 'Erweiterungen',
      'es': 'Mejoras',
      'fa': 'بهبودها',
      'fr': 'Améliorations',
      'hi': 'सुधार',
      'id': 'Peningkatan',
      'it': 'Miglioramenti',
      'ja': '機能パック',
      'ko': '기능 팩',
      'pt': 'Melhorias',
      'ru': 'Улучшения',
      'tr': 'İyileştirmeler',
      'ur': 'بہتریں',
      'zh': '增强功能',
    },
    'modelsPrivacy': {
      'en': 'Enhancements run on this phone. Nothing you edit is uploaded.',
      'ar': 'التحسينات تعمل على هذا الهاتف. لا يُرفع أي شيء تعدّله.',
      'de': 'Die Erweiterungen laufen auf diesem Telefon. Nichts wird hochgeladen.',
      'es': 'Las mejoras se ejecutan en este teléfono. Nada se sube.',
      'fa': 'بهبودها روی همین گوشی اجرا می‌شوند. چیزی آپلود نمی‌شود.',
      'fr': 'Les améliorations tournent sur ce téléphone. Rien n\'est envoyé.',
      'hi': 'सुधार इसी फ़ोन पर चलते हैं। कुछ भी अपलोड नहीं होता।',
      'id': 'Peningkatan berjalan di ponsel ini. Tidak ada yang diunggah.',
      'it': 'I miglioramenti girano su questo telefono. Nulla viene caricato.',
      'ja': '処理はこの端末内で行われ、何もアップロードされません。',
      'ko': '모든 처리는 이 기기에서 실행되며 아무것도 업로드되지 않습니다.',
      'pt': 'As melhorias rodam neste aparelho. Nada é enviado.',
      'ru': 'Улучшения выполняются на этом телефоне. Ничего не загружается.',
      'tr': 'İyileştirmeler bu telefonda çalışır. Hiçbir şey yüklenmez.',
      'ur': 'بہتریں اسی فون پر چلتی ہیں۔ کچھ بھی اپ لوڈ نہیں ہوتا۔',
      'zh': '所有处理都在本机运行，不会上传任何内容。',
    },
    'modelsReadyCount': {
      'en': '{ready} of {total} engines ready',
      'ar': '{ready} من {total} محرّك جاهز',
      'de': '{ready} von {total} Engines bereit',
      'es': '{ready} de {total} motores listos',
      'fa': '{ready} از {total} موتور آماده است',
      'fr': '{ready} moteurs prêts sur {total}',
      'hi': '{total} में से {ready} इंजन तैयार',
      'id': '{ready} dari {total} mesin siap',
      'it': '{ready} motori pronti su {total}',
      'ja': '{total}個中{ready}個のエンジンが準備完了',
      'ko': '{total}개 중 {ready}개 엔진 준비됨',
      'pt': '{ready} de {total} motores prontos',
      'ru': 'Готово {ready} из {total} движков',
      'tr': '{total} motordan {ready} motor hazır',
      'ur': '{total} میں سے {ready} انجن تیار',
      'zh': '{total} 个引擎中已有 {ready} 个就绪',
    },
    'modelsAllOffline': {
      'en': 'Every feature is available offline',
      'ar': 'كل الميزات متاحة دون اتصال',
      'de': 'Alle Funktionen sind offline verfügbar',
      'es': 'Todas las funciones están disponibles sin conexión',
      'fa': 'همه ویژگی‌ها بدون اینترنت در دسترس‌اند',
      'fr': 'Toutes les fonctions sont disponibles hors ligne',
      'hi': 'सभी सुविधाएँ ऑफ़लाइन उपलब्ध हैं',
      'id': 'Semua fitur tersedia offline',
      'it': 'Tutte le funzioni sono disponibili offline',
      'ja': 'すべての機能がオフラインで使えます',
      'ko': '모든 기능을 오프라인으로 사용할 수 있습니다',
      'pt': 'Todas as funções estão disponíveis offline',
      'ru': 'Все функции доступны без интернета',
      'tr': 'Tüm özellikler çevrimdışı kullanılabilir',
      'ur': 'تمام خصوصیات آف لائن دستیاب ہیں',
      'zh': '全部功能均可离线使用',
    },
    'modelsMbLeft': {
      'en': '{mb} MB left to install · download once, then offline',
      'ar': 'بقي {mb} ميغابايت للتنزيل · نزّل مرة واحدة ثم اعمل دون اتصال',
      'de': 'Noch {mb} MB zu installieren · einmal laden, dann offline',
      'es': 'Faltan {mb} MB por instalar · descarga una vez y usa sin conexión',
      'fa': '{mb} مگابایت باقی مانده · یک بار دانلود، سپس آفلاین',
      'fr': '{mb} Mo restants · télécharger une fois, puis hors ligne',
      'hi': '{mb} MB बाकी · एक बार डाउनलोड करें, फिर ऑफ़लाइन',
      'id': '{mb} MB tersisa · unduh sekali, lalu offline',
      'it': '{mb} MB da installare · scarica una volta, poi offline',
      'ja': '残り{mb}MB · 一度ダウンロードすればオフラインで使えます',
      'ko': '{mb}MB 남음 · 한 번 받으면 오프라인 사용',
      'pt': 'Faltam {mb} MB · baixe uma vez e use offline',
      'ru': 'Осталось {mb} МБ · скачать раз и работать офлайн',
      'tr': 'Kurulacak {mb} MB kaldı · bir kez indir, sonra çevrimdışı',
      'ur': '{mb} MB باقی · ایک بار ڈاؤن لوڈ کریں، پھر آف لائن',
      'zh': '还需下载 {mb} MB · 下载一次后即可离线使用',
    },
    'modelsReady': {
      'en': 'Ready',
      'ar': 'جاهز',
      'de': 'Bereit',
      'es': 'Listo',
      'fa': 'آماده',
      'fr': 'Prêt',
      'hi': 'तैयार',
      'id': 'Siap',
      'it': 'Pronto',
      'ja': '準備完了',
      'ko': '준비됨',
      'pt': 'Pronto',
      'ru': 'Готово',
      'tr': 'Hazır',
      'ur': 'تیار',
      'zh': '就绪',
    },
    'modelsFeaturesMb': {
      'en': '{count} features · {mb} MB',
      'ar': '{count} ميزة · {mb} ميغابايت',
      'de': '{count} Funktionen · {mb} MB',
      'es': '{count} funciones · {mb} MB',
      'fa': '{count} ویژگی · {mb} مگابایت',
      'fr': '{count} fonctions · {mb} Mo',
      'hi': '{count} सुविधाएँ · {mb} MB',
      'id': '{count} fitur · {mb} MB',
      'it': '{count} funzioni · {mb} MB',
      'ja': '{count}機能 · {mb}MB',
      'ko': '기능 {count}개 · {mb}MB',
      'pt': '{count} funções · {mb} MB',
      'ru': '{count} функций · {mb} МБ',
      'tr': '{count} özellik · {mb} MB',
      'ur': '{count} خصوصیات · {mb} MB',
      'zh': '{count} 项功能 · {mb} MB',
    },
    'modelsInstalled': {
      'en': 'Installed',
      'ar': 'مثبّت',
      'de': 'Installiert',
      'es': 'Instalado',
      'fa': 'نصب شد',
      'fr': 'Installé',
      'hi': 'इंस्टॉल है',
      'id': 'Terpasang',
      'it': 'Installato',
      'ja': 'インストール済み',
      'ko': '설치됨',
      'pt': 'Instalado',
      'ru': 'Установлено',
      'tr': 'Kurulu',
      'ur': 'انسٹال شدہ',
      'zh': '已安装',
    },
    'modelsInstalling': {
      'en': 'Installing…',
      'ar': 'جارٍ التثبيت…',
      'de': 'Wird installiert…',
      'es': 'Instalando…',
      'fa': 'در حال نصب…',
      'fr': 'Installation…',
      'hi': 'इंस्टॉल हो रहा है…',
      'id': 'Memasang…',
      'it': 'Installazione…',
      'ja': 'インストール中…',
      'ko': '설치 중…',
      'pt': 'Instalando…',
      'ru': 'Установка…',
      'tr': 'Kuruluyor…',
      'ur': 'انسٹال ہو رہا ہے…',
      'zh': '正在安装…',
    },
    'modelsInstallMb': {
      'en': 'Install {mb} MB',
      'ar': 'ثبّت {mb} ميغابايت',
      'de': '{mb} MB installieren',
      'es': 'Instalar {mb} MB',
      'fa': 'نصب {mb} مگابایت',
      'fr': 'Installer {mb} Mo',
      'hi': '{mb} MB इंस्टॉल करें',
      'id': 'Pasang {mb} MB',
      'it': 'Installa {mb} MB',
      'ja': '{mb}MB をインストール',
      'ko': '{mb}MB 설치',
      'pt': 'Instalar {mb} MB',
      'ru': 'Установить {mb} МБ',
      'tr': '{mb} MB kur',
      'ur': '{mb} MB انسٹال کریں',
      'zh': '安装 {mb} MB',
    },
    'modelsRetry': {
      'en': 'Retry',
      'ar': 'أعد المحاولة',
      'de': 'Erneut versuchen',
      'es': 'Reintentar',
      'fa': 'تلاش دوباره',
      'fr': 'Réessayer',
      'hi': 'फिर कोशिश करें',
      'id': 'Coba lagi',
      'it': 'Riprova',
      'ja': '再試行',
      'ko': '다시 시도',
      'pt': 'Tentar de novo',
      'ru': 'Повторить',
      'tr': 'Yeniden dene',
      'ur': 'دوبارہ کوشش',
      'zh': '重试',
    },
    'modelsInstall': {
      'en': 'Install',
      'ar': 'ثبّت',
      'de': 'Installieren',
      'es': 'Instalar',
      'fa': 'نصب',
      'fr': 'Installer',
      'hi': 'इंस्टॉल',
      'id': 'Pasang',
      'it': 'Installa',
      'ja': 'インストール',
      'ko': '설치',
      'pt': 'Instalar',
      'ru': 'Установить',
      'tr': 'Kur',
      'ur': 'انسٹال',
      'zh': '安装',
    },
    'modelsRemoveHint': {
      'en': 'Remove {name}',
      'ar': 'أزل {name}',
      'de': '{name} entfernen',
      'es': 'Quitar {name}',
      'fa': 'حذف {name}',
      'fr': 'Supprimer {name}',
      'hi': '{name} हटाएँ',
      'id': 'Hapus {name}',
      'it': 'Rimuovi {name}',
      'ja': '{name} を削除',
      'ko': '{name} 제거',
      'pt': 'Remover {name}',
      'ru': 'Удалить {name}',
      'tr': '{name} kaldır',
      'ur': '{name} ہٹائیں',
      'zh': '移除 {name}',
    },
    'modelsDownloadFailed': {
      'en': 'Download failed',
      'ar': 'فشل التنزيل',
      'de': 'Download fehlgeschlagen',
      'es': 'Falló la descarga',
      'fa': 'دانلود ناموفق بود',
      'fr': 'Échec du téléchargement',
      'hi': 'डाउनलोड विफल',
      'id': 'Unduhan gagal',
      'it': 'Download non riuscito',
      'ja': 'ダウンロードに失敗しました',
      'ko': '다운로드 실패',
      'pt': 'Falha no download',
      'ru': 'Не удалось скачать',
      'tr': 'İndirme başarısız',
      'ur': 'ڈاؤن لوڈ ناکام',
      'zh': '下载失败',
    },
    'modelsCorrupt': {
      'en': 'The download was corrupted. Tap install to try again.',
      'ar': 'الملف تالف. اضغط تثبيت للمحاولة مجدداً.',
      'de': 'Der Download war beschädigt. Tippe auf Installieren.',
      'es': 'La descarga se corrompió. Pulsa instalar de nuevo.',
      'fa': 'فایل خراب شد. برای تلاش دوباره نصب را بزنید.',
      'fr': 'Le téléchargement est corrompu. Touchez installer.',
      'hi': 'डाउनलोड ख़राब हुआ। दोबारा इंस्टॉल दबाएँ।',
      'id': 'Unduhan rusak. Ketuk pasang lagi.',
      'it': 'Il download è corrotto. Tocca installa.',
      'ja': 'ダウンロードが壊れています。インストールを押してください。',
      'ko': '다운로드가 손상되었습니다. 설치를 다시 누르세요.',
      'pt': 'O download corrompeu. Toque em instalar.',
      'ru': 'Файл повреждён. Нажмите «Установить» ещё раз.',
      'tr': 'İndirme bozuk. Kur\'a dokunun.',
      'ur': 'ڈاؤن لوڈ خراب ہو گیا۔ دوبارہ انسٹال دبائیں۔',
      'zh': '下载文件已损坏，请点安装重试。',
    },
    'modelsDownloadFailedHint': {
      'en': 'Download failed. Check your connection and try again.',
      'ar': 'فشل التنزيل. تحقق من اتصالك وأعد المحاولة.',
      'de': 'Download fehlgeschlagen. Verbindung prüfen und erneut versuchen.',
      'es': 'Falló la descarga. Revisa tu conexión e inténtalo de nuevo.',
      'fa': 'دانلود ناموفق بود. اتصال را بررسی و دوباره تلاش کنید.',
      'fr': 'Échec du téléchargement. Vérifiez votre connexion.',
      'hi': 'डाउनलोड विफल। कनेक्शन जाँचें और फिर कोशिश करें।',
      'id': 'Unduhan gagal. Periksa koneksi lalu coba lagi.',
      'it': 'Download non riuscito. Controlla la connessione e riprova.',
      'ja': 'ダウンロードに失敗しました。接続を確認して再試行してください。',
      'ko': '다운로드 실패. 연결을 확인하고 다시 시도하세요.',
      'pt': 'Falha no download. Verifique a conexão e tente de novo.',
      'ru': 'Не удалось скачать. Проверьте соединение и повторите.',
      'tr': 'İndirme başarısız. Bağlantıyı kontrol edip tekrar deneyin.',
      'ur': 'ڈاؤن لوڈ ناکام۔ کنکشن چیک کریں اور دوبارہ کوشش کریں۔',
      'zh': '下载失败，请检查网络后重试。',
    },
    'modelsPackCutClean': {
      'en': 'Remove backgrounds, erase objects, and select any product by touch',
      'ar': 'أزل الخلفيات وامحُ العناصر وحدّد أي منتج باللمس',
      'de': 'Hintergründe entfernen, Objekte löschen, Produkte antippen',
      'es': 'Quita fondos, borra objetos y selecciona productos tocando',
      'fa': 'حذف پس‌زمینه، پاک کردن اشیاء و انتخاب محصول با لمس',
      'fr': 'Supprimer des fonds, effacer des objets, sélectionner au doigt',
      'hi': 'पृष्ठभूमि हटाएँ, वस्तुएँ मिटाएँ, टैप से चुनें',
      'id': 'Hapus latar, hapus objek, pilih produk dengan sentuhan',
      'it': 'Rimuovi sfondi, cancella oggetti, seleziona toccando',
      'ja': '背景除去・オブジェクト消去・タップで範囲選択',
      'ko': '배경 제거, 객체 지우기, 터치로 선택',
      'pt': 'Remova fundos, apague objetos, selecione tocando',
      'ru': 'Убрать фон, стереть объекты, выбрать касанием',
      'tr': 'Arka planı kaldır, nesne sil, dokunarak seç',
      'ur': 'پس منظر ہٹائیں، اشیاء مٹائیں، چھو کر منتخب کریں',
      'zh': '去除背景、擦除物体、点按选中商品',
    },
    'modelsPackLightDepth': {
      'en': 'Real depth, grounding shadows, studio lighting, quality scoring',
      'ar': 'عمق حقيقي وظلال أرضية وإضاءة استوديو وتقييم جودة',
      'de': 'Echte Tiefe, Standschatten, Studiolicht, Qualitätsbewertung',
      'es': 'Profundidad real, sombras, luz de estudio, nota de calidad',
      'fa': 'عمق واقعی، سایه زمینی، نور استودیو، امتیاز کیفیت',
      'fr': 'Profondeur réelle, ombres, éclairage studio, note de qualité',
      'hi': 'वास्तविक गहराई, छाया, स्टूडियो लाइट, गुणवत्ता स्कोर',
      'id': 'Kedalaman nyata, bayangan, cahaya studio, skor kualitas',
      'it': 'Profondità reale, ombre, luce da studio, punteggio qualità',
      'ja': '奥行き・接地影・スタジオ照明・品質スコア',
      'ko': '실제 깊이, 접지 그림자, 스튜디오 조명, 품질 점수',
      'pt': 'Profundidade real, sombras, luz de estúdio, nota de qualidade',
      'ru': 'Реальная глубина, тени, студийный свет, оценка качества',
      'tr': 'Gerçek derinlik, gölge, stüdyo ışığı, kalite puanı',
      'ur': 'حقیقی گہرائی، سائے، اسٹوڈیو لائٹ، معیار کا اسکور',
      'zh': '真实景深、落地阴影、棚拍布光、质量评分',
    },
    'modelsPackDetail': {
      'en': 'Faithful upscaling, detail repair, and denoising',
      'ar': 'تكبير أمين وإصلاح التفاصيل وإزالة الضوضاء',
      'de': 'Treues Vergrößern, Detailreparatur, Entrauschen',
      'es': 'Ampliación fiel, reparación de detalle, reducción de ruido',
      'fa': 'بزرگ‌نمایی وفادار، ترمیم جزئیات، کاهش نویز',
      'fr': 'Agrandissement fidèle, réparation du détail, débruitage',
      'hi': 'वफ़ादार अपस्केल, विवरण सुधार, शोर हटाना',
      'id': 'Perbesar setia, perbaiki detail, kurangi noise',
      'it': 'Ingrandimento fedele, riparazione dettaglio, denoise',
      'ja': '忠実な拡大・ディテール修復・ノイズ除去',
      'ko': '충실한 확대, 디테일 복원, 노이즈 제거',
      'pt': 'Ampliação fiel, reparo de detalhe, remoção de ruído',
      'ru': 'Точное увеличение, восстановление деталей, шумоподавление',
      'tr': 'Sadık büyütme, detay onarımı, gürültü azaltma',
      'ur': 'وفادار بڑا کرنا، تفصیل کی مرمت، شور کم کرنا',
      'zh': '忠实放大、细节修复、降噪',
    },
    'modelsPackText': {
      'en': 'Read the label, erase printed text, separate people from products',
      'ar': 'اقرأ الملصق وامحُ النص المطبوع وافصل الأشخاص عن المنتجات',
      'de': 'Etikett lesen, Text entfernen, Personen von Produkten trennen',
      'es': 'Leer la etiqueta, borrar texto, separar personas de productos',
      'fa': 'خواندن برچسب، پاک کردن متن، جدا کردن افراد از محصول',
      'fr': 'Lire l\'étiquette, effacer le texte, séparer personnes et produits',
      'hi': 'लेबल पढ़ें, छपा टेक्स्ट मिटाएँ, व्यक्ति और उत्पाद अलग करें',
      'id': 'Baca label, hapus teks tercetak, pisahkan orang dari produk',
      'it': 'Leggi l\'etichetta, cancella il testo, separa persone e prodotti',
      'ja': 'ラベル読み取り・印刷文字の消去・人物と商品の分離',
      'ko': '라벨 읽기, 인쇄된 글자 지우기, 사람과 제품 분리',
      'pt': 'Ler o rótulo, apagar texto impresso, separar pessoas de produtos',
      'ru': 'Прочитать этикетку, стереть текст, отделить людей от товара',
      'tr': 'Etiketi oku, basılı metni sil, kişiyi üründen ayır',
      'ur': 'لیبل پڑھیں، چھپا متن مٹائیں، افراد کو مصنوعات سے الگ کریں',
      'zh': '读取标签、擦除印刷文字、分离人物与商品',
    },
  };

  const placeholders = <String, Map<String, dynamic>>{
    'modelsReadyCount': {
      'ready': {'type': 'int'},
      'total': {'type': 'int'},
    },
    'modelsMbLeft': {
      'mb': {'type': 'int'},
    },
    'modelsFeaturesMb': {
      'count': {'type': 'int'},
      'mb': {'type': 'String'},
    },
    'modelsInstallMb': {
      'mb': {'type': 'int'},
    },
    'modelsRemoveHint': {
      'name': {'type': 'String'},
    },
  };

  const descriptions = <String, String>{
    'modelsReadyCount': 'How many engines are installed, out of the total.',
    'modelsMbLeft': 'Download size still outstanding, in whole megabytes.',
    'modelsFeaturesMb':
        'Feature count for a pack, then its size. The size is a String '
            'because it carries one decimal place.',
    'modelsInstallMb': 'Install button label, with the pack size.',
    'modelsRemoveHint': 'Accessibility hint for the delete button.',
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
