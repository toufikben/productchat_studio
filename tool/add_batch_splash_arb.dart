import 'dart:convert';
import 'dart:io';

/// Adds the splash tagline and the batch screen's strings.
///
/// Batch is the one Pro feature that works on many photos at once, so its
/// labels are read by exactly the users who paid. Leaving them in English is
/// the worst place for a miss.
void main() {
  const keys = <String, Map<String, String>>{
    'splashTagline': {
      'en': 'On-device AI for product photos',
      'ar': 'ذكاء اصطناعي على جهازك لصور المنتجات',
      'de': 'KI direkt auf dem Gerät für Produktfotos',
      'es': 'IA en el dispositivo para fotos de producto',
      'fa': 'هوش مصنوعی روی دستگاه برای عکس محصول',
      'fr': 'IA sur l\'appareil pour les photos produit',
      'hi': 'उत्पाद तस्वीरों के लिए डिवाइस पर AI',
      'id': 'AI di perangkat untuk foto produk',
      'it': 'IA sul dispositivo per le foto prodotto',
      'ja': '端末内AIで商品写真を編集',
      'ko': '기기 내 AI로 제품 사진 편집',
      'pt': 'IA no aparelho para fotos de produto',
      'ru': 'ИИ на устройстве для фото товаров',
      'tr': 'Ürün fotoğrafları için cihaz içi yapay zekâ',
      'ur': 'مصنوعات کی تصاویر کے لیے ڈیوائس پر AI',
      'zh': '设备端 AI，专为商品图',
    },
    'batchTitle': {
      'en': 'Batch processing',
      'ar': 'المعالجة بالدفعات',
      'de': 'Stapelverarbeitung',
      'es': 'Procesamiento por lotes',
      'fa': 'پردازش دسته‌ای',
      'fr': 'Traitement par lots',
      'hi': 'बैच प्रोसेसिंग',
      'id': 'Pemrosesan batch',
      'it': 'Elaborazione in batch',
      'ja': 'バッチ処理',
      'ko': '일괄 처리',
      'pt': 'Processamento em lote',
      'ru': 'Пакетная обработка',
      'tr': 'Toplu işleme',
      'ur': 'بیچ پروسیسنگ',
      'zh': '批量处理',
    },
    'batchUnderDevelopment': {
      'en': 'Batch processing is not available yet',
      'ar': 'المعالجة بالدفعات غير متاحة بعد',
      'de': 'Stapelverarbeitung ist noch nicht verfügbar',
      'es': 'El procesamiento por lotes aún no está disponible',
      'fa': 'پردازش دسته‌ای هنوز در دسترس نیست',
      'fr': 'Le traitement par lots n\'est pas encore disponible',
      'hi': 'बैच प्रोसेसिंग अभी उपलब्ध नहीं है',
      'id': 'Pemrosesan batch belum tersedia',
      'it': 'L\'elaborazione in batch non è ancora disponibile',
      'ja': 'バッチ処理はまだ利用できません',
      'ko': '일괄 처리는 아직 사용할 수 없습니다',
      'pt': 'O processamento em lote ainda não está disponível',
      'ru': 'Пакетная обработка пока недоступна',
      'tr': 'Toplu işleme henüz kullanılamıyor',
      'ur': 'بیچ پروسیسنگ ابھی دستیاب نہیں',
      'zh': '批量处理暂不可用',
    },
    'batchEnabled': {
      'en': 'Batch enabled',
      'ar': 'الدفعات مُفعّلة',
      'de': 'Stapelverarbeitung aktiv',
      'es': 'Lotes activados',
      'fa': 'پردازش دسته‌ای فعال',
      'fr': 'Traitement par lots activé',
      'hi': 'बैच सक्षम',
      'id': 'Batch aktif',
      'it': 'Batch attivo',
      'ja': 'バッチ有効',
      'ko': '일괄 처리 활성',
      'pt': 'Lote ativado',
      'ru': 'Пакетная обработка включена',
      'tr': 'Toplu işleme etkin',
      'ur': 'بیچ فعال',
      'zh': '批量已启用',
    },
    'batchRequiresPro': {
      'en': 'Batch requires Pro or Lifetime',
      'ar': 'الدفعات تتطلب النسخة الاحترافية أو مدى الحياة',
      'de': 'Stapelverarbeitung erfordert Pro oder Lifetime',
      'es': 'Los lotes requieren Pro o Lifetime',
      'fa': 'پردازش دسته‌ای نیازمند نسخه حرفه‌ای یا مادام‌العمر است',
      'fr': 'Le traitement par lots requiert Pro ou À vie',
      'hi': 'बैच के लिए प्रो या लाइफटाइम चाहिए',
      'id': 'Batch memerlukan Pro atau Lifetime',
      'it': 'Il batch richiede Pro o Lifetime',
      'ja': 'バッチには Pro または Lifetime が必要です',
      'ko': '일괄 처리에는 Pro 또는 평생 이용권이 필요합니다',
      'pt': 'O lote exige Pro ou Vitalício',
      'ru': 'Пакетная обработка требует Pro или Lifetime',
      'tr': 'Toplu işleme Pro veya Ömürlük gerektirir',
      'ur': 'بیچ کے لیے پرو یا لائف ٹائم درکار ہے',
      'zh': '批量处理需要专业版或终身版',
    },
    'batchUpTo100': {
      'en': 'Up to 100 images per operation.',
      'ar': 'حتى 100 صورة في العملية الواحدة.',
      'de': 'Bis zu 100 Bilder pro Vorgang.',
      'es': 'Hasta 100 imágenes por operación.',
      'fa': 'تا ۱۰۰ عکس در هر عملیات.',
      'fr': 'Jusqu\'à 100 images par opération.',
      'hi': 'प्रति ऑपरेशन 100 तस्वीरों तक।',
      'id': 'Hingga 100 gambar per operasi.',
      'it': 'Fino a 100 immagini per operazione.',
      'ja': '1回の処理で最大100枚。',
      'ko': '한 번에 최대 100장까지.',
      'pt': 'Até 100 imagens por operação.',
      'ru': 'До 100 изображений за операцию.',
      'tr': 'İşlem başına 100 görsele kadar.',
      'ur': 'فی کارروائی 100 تصاویر تک۔',
      'zh': '每次最多处理 100 张。',
    },
    'batchChooseOperation': {
      'en': 'Choose an operation',
      'ar': 'اختر العملية',
      'de': 'Vorgang wählen',
      'es': 'Elige una operación',
      'fa': 'یک عملیات انتخاب کنید',
      'fr': 'Choisir une opération',
      'hi': 'ऑपरेशन चुनें',
      'id': 'Pilih operasi',
      'it': 'Scegli un\'operazione',
      'ja': '処理を選択',
      'ko': '작업 선택',
      'pt': 'Escolher operação',
      'ru': 'Выберите операцию',
      'tr': 'İşlem seç',
      'ur': 'کارروائی منتخب کریں',
      'zh': '选择处理方式',
    },
    'batchSameOperation': {
      'en': 'The same local operation is applied to every chosen image.',
      'ar': 'تُطبَّق العملية نفسها على كل صورة مختارة.',
      'de': 'Derselbe lokale Vorgang wird auf alle Bilder angewandt.',
      'es': 'Se aplica la misma operación local a todas las imágenes.',
      'fa': 'همان عملیات محلی روی همه عکس‌های انتخاب‌شده اعمال می‌شود.',
      'fr': 'La même opération locale est appliquée à toutes les images.',
      'hi': 'हर चुनी गई तस्वीर पर वही स्थानीय ऑपरेशन लागू होता है।',
      'id': 'Operasi lokal yang sama diterapkan ke setiap gambar.',
      'it': 'La stessa operazione locale viene applicata a ogni immagine.',
      'ja': '選んだすべての画像に同じローカル処理を適用します。',
      'ko': '선택한 모든 이미지에 같은 기기 내 작업을 적용합니다.',
      'pt': 'A mesma operação local é aplicada a todas as imagens.',
      'ru': 'Ко всем выбранным фото применяется одна и та же операция.',
      'tr': 'Seçilen her görsele aynı yerel işlem uygulanır.',
      'ur': 'ہر منتخب تصویر پر وہی مقامی کارروائی لاگو ہوتی ہے۔',
      'zh': '所有选中的图片都会执行同一种本地处理。',
    },
    'batchSelectImages': {
      'en': 'Select images',
      'ar': 'اختر الصور',
      'de': 'Bilder wählen',
      'es': 'Elegir imágenes',
      'fa': 'انتخاب تصاویر',
      'fr': 'Choisir des images',
      'hi': 'तस्वीरें चुनें',
      'id': 'Pilih gambar',
      'it': 'Scegli immagini',
      'ja': '画像を選択',
      'ko': '이미지 선택',
      'pt': 'Escolher imagens',
      'ru': 'Выбрать фото',
      'tr': 'Görsel seç',
      'ur': 'تصاویر منتخب کریں',
      'zh': '选择图片',
    },
    'batchProgress': {
      'en': '{done} of {total} completed',
      'ar': 'اكتملت {done} من {total}',
      'de': '{done} von {total} fertig',
      'es': '{done} de {total} completadas',
      'fa': '{done} از {total} انجام شد',
      'fr': '{done} sur {total} terminées',
      'hi': '{total} में से {done} पूरी',
      'id': '{done} dari {total} selesai',
      'it': '{done} di {total} completate',
      'ja': '{total}件中{done}件完了',
      'ko': '{total}개 중 {done}개 완료',
      'pt': '{done} de {total} concluídas',
      'ru': 'Готово {done} из {total}',
      'tr': '{total} görselden {done} tamamlandı',
      'ur': '{total} میں سے {done} مکمل',
      'zh': '已完成 {done} / {total}',
    },
    'batchRetryFailed': {
      'en': 'Retry failed ({count})',
      'ar': 'أعد المحاولة للفاشلة ({count})',
      'de': 'Fehlgeschlagene wiederholen ({count})',
      'es': 'Reintentar las fallidas ({count})',
      'fa': 'تلاش دوباره برای ناموفق‌ها ({count})',
      'fr': 'Réessayer les échecs ({count})',
      'hi': 'विफल को दोबारा आज़माएँ ({count})',
      'id': 'Coba lagi yang gagal ({count})',
      'it': 'Riprova i falliti ({count})',
      'ja': '失敗分を再試行（{count}）',
      'ko': '실패 항목 다시 시도 ({count})',
      'pt': 'Repetir as falhadas ({count})',
      'ru': 'Повторить неудачные ({count})',
      'tr': 'Başarısızları yeniden dene ({count})',
      'ur': 'ناکام دوبارہ آزمائیں ({count})',
      'zh': '重试失败项（{count}）',
    },
    'batchRetryItem': {
      'en': 'Retry this image',
      'ar': 'أعد محاولة هذه الصورة',
      'de': 'Dieses Bild wiederholen',
      'es': 'Reintentar esta imagen',
      'fa': 'این عکس را دوباره امتحان کنید',
      'fr': 'Réessayer cette image',
      'hi': 'यह तस्वीर दोबारा आज़माएँ',
      'id': 'Coba lagi gambar ini',
      'it': 'Riprova questa immagine',
      'ja': 'この画像を再試行',
      'ko': '이 이미지 다시 시도',
      'pt': 'Repetir esta imagem',
      'ru': 'Повторить это фото',
      'tr': 'Bu görseli yeniden dene',
      'ur': 'اس تصویر کو دوبارہ آزمائیں',
      'zh': '重试这张图片',
    },
  };

  const placeholders = <String, Map<String, dynamic>>{
    'batchProgress': {
      'done': {'type': 'int'},
      'total': {'type': 'int'},
    },
    'batchRetryFailed': {
      'count': {'type': 'int'},
    },
  };

  const descriptions = <String, String>{
    'batchProgress': 'How many of the queued images are finished.',
    'batchRetryFailed':
        'Button label on the failed-items retry action, with the count.',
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
