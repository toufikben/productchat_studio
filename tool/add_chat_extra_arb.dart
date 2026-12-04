import 'dart:convert';
import 'dart:io';

/// Adds the remaining chat-screen strings: two accessibility hints and three
/// failure fallbacks.
///
/// These are the last hard-coded strings on the screen a user sees first. The
/// hints matter more than they look: a `Semantics(label:)` is read aloud by
/// TalkBack and VoiceOver, so leaving it in English means an Arabic user hears
/// a different language than the one they see.
///
/// Unlike the earlier add-scripts this one writes no metadata blocks, which is
/// what produced the `{,` corruption: `tool/fix_arb_commas.dart` treated
/// `"@key": {` as a value line and appended a comma after the brace.
void main() {
  const keys = <String, Map<String, String>>{
    'chatRemoveBgHint': {
      'en': 'Remove the background from this photo',
      'ar': 'أزل خلفية هذه الصورة',
      'de': 'Hintergrund dieses Fotos entfernen',
      'es': 'Quitar el fondo de esta foto',
      'fa': 'پس‌زمینه این عکس را حذف کنید',
      'fr': 'Supprimer le fond de cette photo',
      'hi': 'इस तस्वीर की पृष्ठभूमि हटाएँ',
      'id': 'Hapus latar foto ini',
      'it': 'Rimuovi lo sfondo da questa foto',
      'ja': 'この写真の背景を削除',
      'ko': '이 사진의 배경 제거',
      'pt': 'Remover o fundo desta foto',
      'ru': 'Убрать фон с этого фото',
      'tr': 'Bu fotoğrafın arka planını kaldır',
      'ur': 'اس تصویر کا پس منظر ہٹائیں',
      'zh': '移除这张照片的背景',
    },
    'chatSmartPhotoHint': {
      'en': 'Create a smart product photo on this device',
      'ar': 'أنشئ صورة منتج ذكية على هذا الجهاز',
      'de': 'Intelligentes Produktfoto auf diesem Gerät erstellen',
      'es': 'Crear una foto de producto inteligente en este dispositivo',
      'fa': 'ساخت عکس هوشمند محصول روی این دستگاه',
      'fr': 'Créer une photo produit intelligente sur cet appareil',
      'hi': 'इस डिवाइस पर स्मार्ट उत्पाद फ़ोटो बनाएँ',
      'id': 'Buat foto produk pintar di perangkat ini',
      'it': 'Crea una foto prodotto intelligente su questo dispositivo',
      'ja': 'この端末でスマート商品写真を作成',
      'ko': '이 기기에서 스마트 제품 사진 만들기',
      'pt': 'Criar uma foto de produto inteligente neste aparelho',
      'ru': 'Создать умное фото товара на этом устройстве',
      'tr': 'Bu cihazda akıllı ürün fotoğrafı oluştur',
      'ur': 'اسی ڈیوائس پر ہوشیار مصنوعات کی تصویر بنائیں',
      'zh': '在此设备上生成智能商品图',
    },
    'chatBgFailed': {
      'en': 'Background removal failed.',
      'ar': 'تعذّرت إزالة الخلفية.',
      'de': 'Hintergrund konnte nicht entfernt werden.',
      'es': 'No se pudo quitar el fondo.',
      'fa': 'حذف پس‌زمینه انجام نشد.',
      'fr': "La suppression du fond a échoué.",
      'hi': 'पृष्ठभूमि हटाना विफल रहा।',
      'id': 'Gagal menghapus latar.',
      'it': 'Rimozione dello sfondo non riuscita.',
      'ja': '背景を削除できませんでした。',
      'ko': '배경 제거에 실패했습니다.',
      'pt': 'Não foi possível remover o fundo.',
      'ru': 'Не удалось убрать фон.',
      'tr': 'Arka plan kaldırılamadı.',
      'ur': 'پس منظر ہٹانا ناکام رہا۔',
      'zh': '移除背景失败。',
    },
    'chatSmartFailed': {
      'en': 'Smart Product Photo failed.',
      'ar': 'تعذّر إنشاء صورة المنتج الذكية.',
      'de': 'Intelligentes Produktfoto fehlgeschlagen.',
      'es': 'Falló la foto de producto inteligente.',
      'fa': 'ساخت عکس هوشمند محصول انجام نشد.',
      'fr': 'La photo produit intelligente a échoué.',
      'hi': 'स्मार्ट उत्पाद फ़ोटो विफल रही।',
      'id': 'Foto produk pintar gagal.',
      'it': 'Foto prodotto intelligente non riuscita.',
      'ja': 'スマート商品写真を作成できませんでした。',
      'ko': '스마트 제품 사진 생성에 실패했습니다.',
      'pt': 'Falha na foto de produto inteligente.',
      'ru': 'Не удалось создать умное фото товара.',
      'tr': 'Akıllı ürün fotoğrafı başarısız oldu.',
      'ur': 'ہوشیار مصنوعات کی تصویر ناکام رہی۔',
      'zh': '智能商品图生成失败。',
    },
    'chatPickFailed': {
      'en': 'Unable to open that image.',
      'ar': 'تعذّر فتح هذه الصورة.',
      'de': 'Dieses Bild konnte nicht geöffnet werden.',
      'es': 'No se pudo abrir esa imagen.',
      'fa': 'این تصویر باز نشد.',
      'fr': "Impossible d'ouvrir cette image.",
      'hi': 'वह तस्वीर खोलना विफल रहा।',
      'id': 'Gagal membuka gambar itu.',
      'it': 'Impossibile aprire questa immagine.',
      'ja': 'この画像を開けませんでした。',
      'ko': '이 이미지를 열 수 없습니다.',
      'pt': 'Não foi possível abrir essa imagem.',
      'ru': 'Не удалось открыть это изображение.',
      'tr': 'Bu görsel açılamadı.',
      'ur': 'یہ تصویر کھولنا ناکام رہا۔',
      'zh': '无法打开这张图片。',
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

      // The line above the closing brace must already end in a comma, or the
      // new key will not separate from it.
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

    // The key inserted last carries a comma before `}`, which JSON rejects.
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
