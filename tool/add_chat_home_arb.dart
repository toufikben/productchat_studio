import 'dart:convert';
import 'dart:io';

/// Adds the chat and home screen strings to every ARB.
///
/// These two screens are the first things a user sees and the path they walk
/// through on every edit, so an untranslated label here is far more visible than
/// one buried in a settings sub-page.
void main() {
  const keys = <String, Map<String, String>>{
    'chatSelectImage': {
      'en': 'Select product image',
      'ar': 'اختر صورة المنتج',
      'de': 'Produktbild wählen',
      'es': 'Elegir imagen del producto',
      'fa': 'تصویر محصول را انتخاب کنید',
      'fr': 'Choisir une image produit',
      'hi': 'उत्पाद की तस्वीर चुनें',
      'id': 'Pilih gambar produk',
      'it': 'Scegli immagine prodotto',
      'ja': '商品画像を選択',
      'ko': '제품 이미지 선택',
      'pt': 'Escolher imagem do produto',
      'ru': 'Выбрать фото товара',
      'tr': 'Ürün görseli seç',
      'ur': 'مصنوعات کی تصویر منتخب کریں',
      'zh': '选择商品图片',
    },
    'chatChangeImage': {
      'en': 'Change image',
      'ar': 'تغيير الصورة',
      'de': 'Bild ändern',
      'es': 'Cambiar imagen',
      'fa': 'تغییر تصویر',
      'fr': "Changer d'image",
      'hi': 'तस्वीर बदलें',
      'id': 'Ganti gambar',
      'it': 'Cambia immagine',
      'ja': '画像を変更',
      'ko': '이미지 변경',
      'pt': 'Trocar imagem',
      'ru': 'Изменить фото',
      'tr': 'Görseli değiştir',
      'ur': 'تصویر تبدیل کریں',
      'zh': '更换图片',
    },
    'chatSmartSuggestions': {
      'en': 'Smart suggestions',
      'ar': 'اقتراحات ذكية',
      'de': 'Intelligente Vorschläge',
      'es': 'Sugerencias inteligentes',
      'fa': 'پیشنهادهای هوشمند',
      'fr': 'Suggestions intelligentes',
      'hi': 'स्मार्ट सुझाव',
      'id': 'Saran pintar',
      'it': 'Suggerimenti intelligenti',
      'ja': 'スマート提案',
      'ko': '스마트 제안',
      'pt': 'Sugestões inteligentes',
      'ru': 'Умные подсказки',
      'tr': 'Akıllı öneriler',
      'ur': 'ہوشیار تجاویز',
      'zh': '智能建议',
    },
    'chatProEnabled': {
      'en': 'Pro enabled',
      'ar': 'النسخة الاحترافية مُفعّلة',
      'de': 'Pro aktiv',
      'es': 'Pro activo',
      'fa': 'نسخه حرفه‌ای فعال',
      'fr': 'Pro actif',
      'hi': 'प्रो सक्रिय',
      'id': 'Pro aktif',
      'it': 'Pro attivo',
      'ja': 'Pro 有効',
      'ko': '프로 활성',
      'pt': 'Pro ativo',
      'ru': 'Pro включена',
      'tr': 'Pro etkin',
      'ur': 'پرو فعال',
      'zh': '专业版已启用',
    },
    'chatProEnabledSub': {
      'en': 'All available local operations are enabled.',
      'ar': 'كل العمليات المحلية المتاحة مُفعّلة.',
      'de': 'Alle verfügbaren lokalen Funktionen sind aktiv.',
      'es': 'Todas las operaciones locales están activas.',
      'fa': 'همه عملیات محلی موجود فعال هستند.',
      'fr': 'Toutes les opérations locales sont actives.',
      'hi': 'सभी उपलब्ध स्थानीय क्रियाएँ सक्रिय हैं।',
      'id': 'Semua operasi lokal tersedia aktif.',
      'it': 'Tutte le operazioni locali sono attive.',
      'ja': '利用可能なローカル処理はすべて有効です。',
      'ko': '사용 가능한 모든 기기 내 작업이 활성화되어 있습니다.',
      'pt': 'Todas as operações locais estão ativas.',
      'ru': 'Все доступные локальные операции включены.',
      'tr': 'Kullanılabilir tüm yerel işlemler etkin.',
      'ur': 'تمام دستیاب مقامی کارروائیاں فعال ہیں۔',
      'zh': '所有可用的本地操作均已启用。',
    },
    'chatFreeSub': {
      'en': 'Any tool, {count} photos a month • watermark',
      'ar': 'كل الأدوات، {count} صور شهرياً • علامة مائية',
      'de': 'Alle Werkzeuge, {count} Bilder im Monat • Wasserzeichen',
      'es': 'Todas las herramientas, {count} fotos al mes • marca de agua',
      'fa': 'همه ابزارها، {count} عکس در ماه • واترمارک',
      'fr': 'Tous les outils, {count} photos par mois • filigrane',
      'hi': 'सभी टूल, महीने में {count} तस्वीरें • वॉटरमार्क',
      'id': 'Semua alat, {count} foto per bulan • tanda air',
      'it': 'Tutti gli strumenti, {count} foto al mese • filigrana',
      'ja': '全ツール、月{count}枚 • 透かし入り',
      'ko': '모든 도구, 월 {count}장 • 워터마크',
      'pt': 'Todas as ferramentas, {count} fotos por mês • marca d\u2019água',
      'ru': 'Все инструменты, {count} фото в месяц • водяной знак',
      'tr': 'Tüm araçlar, ayda {count} fotoğraf • filigran',
      'ur': 'تمام اوزار، ماہانہ {count} تصاویر • واٹر مارک',
      'zh': '全部工具，每月 {count} 张 • 水印',
    },
    'chatRemoveBg': {
      'en': 'Remove background',
      'ar': 'إزالة الخلفية',
      'de': 'Hintergrund entfernen',
      'es': 'Quitar fondo',
      'fa': 'حذف پس‌زمینه',
      'fr': 'Supprimer le fond',
      'hi': 'पृष्ठभूमि हटाएँ',
      'id': 'Hapus latar',
      'it': 'Rimuovi sfondo',
      'ja': '背景を削除',
      'ko': '배경 제거',
      'pt': 'Remover fundo',
      'ru': 'Убрать фон',
      'tr': 'Arka planı kaldır',
      'ur': 'پس منظر ہٹائیں',
      'zh': '移除背景',
    },
    'chatSmartProductPhoto': {
      'en': 'Smart Product Photo',
      'ar': 'صورة منتج ذكية',
      'de': 'Intelligentes Produktfoto',
      'es': 'Foto de producto inteligente',
      'fa': 'عکس هوشمند محصول',
      'fr': 'Photo produit intelligente',
      'hi': 'स्मार्ट उत्पाद फ़ोटो',
      'id': 'Foto produk pintar',
      'it': 'Foto prodotto intelligente',
      'ja': 'スマート商品写真',
      'ko': '스마트 제품 사진',
      'pt': 'Foto de produto inteligente',
      'ru': 'Умное фото товара',
      'tr': 'Akıllı ürün fotoğrafı',
      'ur': 'ہوشیار مصنوعات کی تصویر',
      'zh': '智能商品图',
    },
    'chatOpenEditor': {
      'en': 'Open editor',
      'ar': 'افتح المحرر',
      'de': 'Editor öffnen',
      'es': 'Abrir editor',
      'fa': 'باز کردن ویرایشگر',
      'fr': "Ouvrir l'éditeur",
      'hi': 'संपादक खोलें',
      'id': 'Buka editor',
      'it': "Apri l'editor",
      'ja': 'エディターを開く',
      'ko': '편집기 열기',
      'pt': 'Abrir editor',
      'ru': 'Открыть редактор',
      'tr': 'Düzenleyiciyi aç',
      'ur': 'ایڈیٹر کھولیں',
      'zh': '打开编辑器',
    },
    'chatSelectToBegin': {
      'en': 'Select a product image to begin',
      'ar': 'اختر صورة منتج للبدء',
      'de': 'Wähle ein Produktbild zum Starten',
      'es': 'Elige una imagen de producto para empezar',
      'fa': 'برای شروع یک تصویر محصول انتخاب کنید',
      'fr': 'Choisissez une image produit pour commencer',
      'hi': 'शुरू करने के लिए उत्पाद की तस्वीर चुनें',
      'id': 'Pilih gambar produk untuk mulai',
      'it': 'Scegli un\u2019immagine prodotto per iniziare',
      'ja': '開始するには商品画像を選択してください',
      'ko': '시작하려면 제품 이미지를 선택하세요',
      'pt': 'Escolha uma imagem de produto para começar',
      'ru': 'Выберите фото товара, чтобы начать',
      'tr': 'Başlamak için bir ürün görseli seçin',
      'ur': 'شروع کرنے کے لیے مصنوعات کی تصویر منتخب کریں',
      'zh': '选择商品图片开始',
    },
    'homeNoProjects': {
      'en': 'No projects yet',
      'ar': 'لا توجد مشاريع بعد',
      'de': 'Noch keine Projekte',
      'es': 'Aún no hay proyectos',
      'fa': 'هنوز پروژه‌ای نیست',
      'fr': 'Aucun projet pour le moment',
      'hi': 'अभी कोई प्रोजेक्ट नहीं',
      'id': 'Belum ada proyek',
      'it': 'Nessun progetto',
      'ja': 'プロジェクトはまだありません',
      'ko': '아직 프로젝트가 없습니다',
      'pt': 'Ainda sem projetos',
      'ru': 'Пока нет проектов',
      'tr': 'Henüz proje yok',
      'ur': 'ابھی کوئی پروجیکٹ نہیں',
      'zh': '还没有项目',
    },
    'homeCreateFirst': {
      'en': 'Create your first product photo',
      'ar': 'أنشئ أول صورة منتج لك',
      'de': 'Erstes Produktfoto erstellen',
      'es': 'Crea tu primera foto de producto',
      'fa': 'اولین عکس محصول خود را بسازید',
      'fr': 'Créez votre première photo produit',
      'hi': 'अपनी पहली उत्पाद तस्वीर बनाएँ',
      'id': 'Buat foto produk pertama Anda',
      'it': 'Crea la tua prima foto prodotto',
      'ja': '最初の商品写真を作成',
      'ko': '첫 제품 사진 만들기',
      'pt': 'Crie sua primeira foto de produto',
      'ru': 'Создайте первое фото товара',
      'tr': 'İlk ürün fotoğrafını oluştur',
      'ur': 'اپنی پہلی مصنوعات کی تصویر بنائیں',
      'zh': '创建你的第一张商品图',
    },
    'homeWelcomeBack': {
      'en': 'Welcome',
      'ar': 'مرحباً',
      'de': 'Willkommen',
      'es': 'Bienvenido',
      'fa': 'خوش آمدید',
      'fr': 'Bienvenue',
      'hi': 'स्वागत है',
      'id': 'Selamat datang',
      'it': 'Benvenuto',
      'ja': 'ようこそ',
      'ko': '환영합니다',
      'pt': 'Bem-vindo',
      'ru': 'Добро пожаловать',
      'tr': 'Hoş geldiniz',
      'ur': 'خوش آمدید',
      'zh': '欢迎',
    },
  };

  // Only the Free-tier subtitle takes a placeholder. The others are plain
  // strings, which keeps the generated getters simple.
  const placeholders = <String, Map<String, dynamic>>{
    'chatFreeSub': {
      'count': {'type': 'int'},
    },
  };
  const descriptions = <String, String>{
    'chatFreeSub': 'Free-tier subtitle: the tool policy and the monthly '
        'allowance, which comes from AppConstants.freeMonthlyQuota.',
  };

  var added = 0;

  for (final locale in const [
    'en',
    'ar',
    'de',
    'es',
    'fa',
    'fr',
    'hi',
    'id',
    'it',
    'ja',
    'ko',
    'pt',
    'ru',
    'tr',
    'ur',
    'zh',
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
      if (lines.any((l) => l.contains('"${entry.key}"'))) continue;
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
        if (trimmed.startsWith('"') && !trimmed.endsWith(',')) {
          lines[last] = '$trimmed,';
        }
      }

      close = lines.lastIndexWhere((l) => l.trim() == '}');
      lines.insert(close, '  "${entry.key}": ${jsonEncode(value)},');
      added++;

      // Metadata goes immediately after its value so gen-l10n sees them as a
      // pair. English only: the template is what defines the contract, and a
      // duplicate description in sixteen files is sixteen things to keep in
      // sync for no benefit.
      if (locale == 'en') {
        final desc = descriptions[entry.key];
        final ph = placeholders[entry.key];
        if (desc != null || ph != null) {
          close = lines.lastIndexWhere((l) => l.trim() == '}');
          final buffer = StringBuffer('  "@${entry.key}": {');
          if (desc != null) {
            buffer.write('\n    "description": ${jsonEncode(desc)}');
            if (ph != null) buffer.write(',');
            buffer.write('\n');
          }
          if (ph != null) {
            buffer.write('    "placeholders": ${jsonEncode(ph)}\n');
          }
          buffer.write('  },');
          lines.insert(close, buffer.toString());
        }
      }
    }

    // Strip the trailing comma the append left on the final key.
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
