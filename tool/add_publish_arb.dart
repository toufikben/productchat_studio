import 'dart:convert';
import 'dart:io';

/// Keys for marketplace preparation (the `/publish` screen).
///
/// The rule sentences take numbers, so each carries a placeholder and a type
/// declaration; the ARB metadata block is what makes `gen-l10n` emit them as
/// parameters rather than literal braces.
void main() {
  const keys = <String, Map<String, String>>{
    'actionPublish': {
      'en': 'Prepare for sale',
      'ar': 'تجهيز للبيع',
      'de': 'Zum Verkauf vorbereiten',
      'es': 'Preparar para vender',
      'fa': 'آماده‌سازی برای فروش',
      'fr': 'Préparer pour la vente',
      'hi': 'बिक्री के लिए तैयार करें',
      'id': 'Siapkan untuk dijual',
      'it': 'Prepara per la vendita',
      'ja': '出品用に整える',
      'ko': '판매용으로 준비',
      'pt': 'Preparar para venda',
      'ru': 'Подготовить к продаже',
      'tr': 'Satışa hazırla',
      'ur': 'فروخت کے لیے تیار کریں',
      'zh': '准备发布',
    },
    'publishChoosePlatform': {
      'en': 'Which marketplace are you listing on?',
      'ar': 'على أي متجر ستعرض المنتج؟',
      'de': 'Bei welchem Marktplatz stellst du ein?',
      'es': '¿En qué mercado vas a publicar?',
      'fa': 'در کدام بازارچه عرضه می‌کنید؟',
      'fr': 'Sur quelle place de marché publiez-vous ?',
      'hi': 'आप किस मार्केटप्लेस पर लिस्ट कर रहे हैं?',
      'id': 'Di marketplace mana kamu akan menjual?',
      'it': 'Su quale marketplace pubblichi?',
      'ja': 'どのマーケットプレイスに出品しますか？',
      'ko': '어느 마켓에 올리시나요?',
      'pt': 'Em qual marketplace você vai publicar?',
      'ru': 'На какой площадке вы публикуете?',
      'tr': 'Hangi pazaryerinde listeliyorsunuz?',
      'ur': 'آپ کس مارکیٹ پلیس پر لسٹ کر رہے ہیں؟',
      'zh': '你要发布到哪个平台？',
    },
    'publishPrepare': {
      'en': 'Prepare the image',
      'ar': 'تجهيز الصورة',
      'de': 'Bild vorbereiten',
      'es': 'Preparar la imagen',
      'fa': 'آماده‌سازی تصویر',
      'fr': 'Préparer l’image',
      'hi': 'छवि तैयार करें',
      'id': 'Siapkan gambar',
      'it': 'Prepara l’immagine',
      'ja': '画像を整える',
      'ko': '이미지 준비',
      'pt': 'Preparar a imagem',
      'ru': 'Подготовить изображение',
      'tr': 'Görseli hazırla',
      'ur': 'تصویر تیار کریں',
      'zh': '处理图片',
    },
    'publishWorking': {
      'en': 'Preparing…',
      'ar': 'جارٍ التجهيز…',
      'de': 'Wird vorbereitet…',
      'es': 'Preparando…',
      'fa': 'در حال آماده‌سازی…',
      'fr': 'Préparation…',
      'hi': 'तैयार हो रहा है…',
      'id': 'Menyiapkan…',
      'it': 'Preparazione…',
      'ja': '整えています…',
      'ko': '준비 중…',
      'pt': 'Preparando…',
      'ru': 'Подготовка…',
      'tr': 'Hazırlanıyor…',
      'ur': 'تیار ہو رہا ہے…',
      'zh': '正在处理…',
    },
    'publishRuleSize': {
      'en': 'At least {size}px on the long edge',
      'ar': 'الحد الأدنى {size} بكسل على الضلع الأطول',
      'de': 'Mindestens {size}px an der langen Kante',
      'es': 'Al menos {size}px en el lado más largo',
      'fa': 'حداقل {size} پیکسل در ضلع بلندتر',
      'fr': 'Au moins {size} px sur le grand côté',
      'hi': 'लंबी भुजा पर कम से कम {size}px',
      'id': 'Minimal {size}px di sisi terpanjang',
      'it': 'Almeno {size}px sul lato lungo',
      'ja': '長辺 {size}px 以上',
      'ko': '긴 변 {size}px 이상',
      'pt': 'Pelo menos {size}px no lado maior',
      'ru': 'Не менее {size}px по длинной стороне',
      'tr': 'Uzun kenarda en az {size}px',
      'ur': 'لمبی سمت میں کم از کم {size}px',
      'zh': '长边至少 {size}px',
    },
    'publishRuleSquare': {
      'en': 'Square (1:1) preferred',
      'ar': 'يفضّل مربّع (1:1)',
      'de': 'Quadrat (1:1) bevorzugt',
      'es': 'Se prefiere cuadrado (1:1)',
      'fa': 'مربع (۱:۱) ترجیح داده می‌شود',
      'fr': 'Carré (1:1) préféré',
      'hi': 'वर्ग (1:1) पसंदीदा',
      'id': 'Lebih baik persegi (1:1)',
      'it': 'Preferibile quadrato (1:1)',
      'ja': '正方形（1:1）推奨',
      'ko': '정사각형(1:1) 권장',
      'pt': 'Quadrado (1:1) preferido',
      'ru': 'Предпочтительно квадрат (1:1)',
      'tr': 'Kare (1:1) tercih edilir',
      'ur': 'مربع (1:1) بہتر ہے',
      'zh': '建议正方形（1:1）',
    },
    'publishRuleAnyShape': {
      'en': 'Any shape accepted',
      'ar': 'أي شكل مقبول',
      'de': 'Jede Form erlaubt',
      'es': 'Cualquier forma es válida',
      'fa': 'هر شکلی پذیرفته می‌شود',
      'fr': 'Toute forme acceptée',
      'hi': 'कोई भी आकार स्वीकार्य',
      'id': 'Bentuk apa pun diterima',
      'it': 'Qualsiasi forma è accettata',
      'ja': 'どの形でも可',
      'ko': '어떤 비율도 허용',
      'pt': 'Qualquer formato é aceito',
      'ru': 'Любая форма подходит',
      'tr': 'Her şekil kabul edilir',
      'ur': 'کوئی بھی شکل قابل قبول',
      'zh': '不限形状',
    },
    'publishRuleBackground': {
      'en': 'Background {hex}',
      'ar': 'الخلفية {hex}',
      'de': 'Hintergrund {hex}',
      'es': 'Fondo {hex}',
      'fa': 'پس‌زمینه {hex}',
      'fr': 'Fond {hex}',
      'hi': 'पृष्ठभूमि {hex}',
      'id': 'Latar {hex}',
      'it': 'Sfondo {hex}',
      'ja': '背景 {hex}',
      'ko': '배경 {hex}',
      'pt': 'Fundo {hex}',
      'ru': 'Фон {hex}',
      'tr': 'Arka plan {hex}',
      'ur': 'پس منظر {hex}',
      'zh': '背景 {hex}',
    },
    'publishRuleFileSize': {
      'en': 'Under {limit} MB',
      'ar': 'أقل من {limit} ميجابايت',
      'de': 'Unter {limit} MB',
      'es': 'Menos de {limit} MB',
      'fa': 'کمتر از {limit} مگابایت',
      'fr': 'Moins de {limit} Mo',
      'hi': '{limit} MB से कम',
      'id': 'Di bawah {limit} MB',
      'it': 'Sotto {limit} MB',
      'ja': '{limit} MB 未満',
      'ko': '{limit}MB 이하',
      'pt': 'Menos de {limit} MB',
      'ru': 'Менее {limit} МБ',
      'tr': '{limit} MB altında',
      'ur': '{limit} MB سے کم',
      'zh': '小于 {limit} MB',
    },
    'publishOpenInEditor': {
      'en': 'Open in editor',
      'ar': 'فتح في المحرر',
      'de': 'Im Editor öffnen',
      'es': 'Abrir en el editor',
      'fa': 'باز کردن در ویرایشگر',
      'fr': 'Ouvrir dans l’éditeur',
      'hi': 'एडिटर में खोलें',
      'id': 'Buka di editor',
      'it': 'Apri nell’editor',
      'ja': 'エディタで開く',
      'ko': '편집기에서 열기',
      'pt': 'Abrir no editor',
      'ru': 'Открыть в редакторе',
      'tr': 'Düzenleyicide aç',
      'ur': 'ایڈیٹر میں کھولیں',
      'zh': '在编辑器中打开',
    },
  };

  /// Placeholder types, by key. `gen-l10n` needs these declared or the
  /// generated method takes no arguments and the braces stay literal.
  const placeholders = <String, Map<String, String>>{
    'publishRuleSize': {'size': 'int'},
    'publishRuleBackground': {'hex': 'String'},
    'publishRuleFileSize': {'limit': 'int'},
  };

  for (final file in Directory('lib/l10n')
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.arb'))) {
    final locale = file.uri.pathSegments.last
        .replaceAll('app_', '')
        .replaceAll('.arb', '');
    final raw = file.readAsStringSync();
    final json = jsonDecode(raw) as Map<String, dynamic>;

    final lines = const LineSplitter().convert(raw);
    var added = 0;
    var close = lines.lastIndexWhere((l) => l.trim() == '}');

    for (final entry in keys.entries) {
      if (json.containsKey(entry.key)) continue;
      final value = entry.value[locale] ?? entry.value['en']!;

      // The metadata block must be inserted too, but it is itself an object and
      // must not be given a trailing comma.
      close = lines.lastIndexWhere((l) => l.trim() == '}');

      // Ensure the previous entry ends with a comma before appending.
      var last = close - 1;
      while (last >= 0 && lines[last].trim().isEmpty) {
        last--;
      }
      if (last >= 0) {
        final trimmed = lines[last].trimRight();
        if (!trimmed.endsWith(',')) lines[last] = '$trimmed,';
      }

      lines.insert(close, '  "${entry.key}": ${jsonEncode(value)},');

      final ph = placeholders[entry.key];
      if (ph != null) {
        final meta = <String, dynamic>{
          'placeholders': {
            for (final p in ph.entries) p.key: {'type': p.value},
          },
        };
        close = lines.lastIndexWhere((l) => l.trim() == '}');
        lines.insert(close, '  "@${entry.key}": ${jsonEncode(meta)},');
      }

      json[entry.key] = value;
      added++;
    }

    // The final real entry must not carry a trailing comma.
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
    stdout.writeln('$locale: +$added');
  }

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
