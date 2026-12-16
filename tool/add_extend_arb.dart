import 'dart:convert';
import 'dart:io';

/// Keys for canvas extension (the `/extend` screen).
void main() {
  const keys = <String, Map<String, String>>{
    'actionExtend': {
      'en': 'Extend canvas',
      'ar': 'توسيع الإطار',
      'de': 'Leinwand erweitern',
      'es': 'Ampliar lienzo',
      'fa': 'گسترش بوم',
      'fr': 'Étendre le cadre',
      'hi': 'कैनवास बढ़ाएँ',
      'id': 'Perluas kanvas',
      'it': 'Espandi tela',
      'ja': 'キャンバスを拡張',
      'ko': '캔버스 확장',
      'pt': 'Expandir tela',
      'ru': 'Расширить холст',
      'tr': 'Tuvali genişlet',
      'ur': 'کینوس بڑھائیں',
      'zh': '扩展画布',
    },
    'extendSquare': {
      'en': 'Square',
      'ar': 'مربّع',
      'de': 'Quadrat',
      'es': 'Cuadrado',
      'fa': 'مربع',
      'fr': 'Carré',
      'hi': 'वर्ग',
      'id': 'Persegi',
      'it': 'Quadrato',
      'ja': '正方形',
      'ko': '정사각형',
      'pt': 'Quadrado',
      'ru': 'Квадрат',
      'tr': 'Kare',
      'ur': 'مربع',
      'zh': '正方形',
    },
    'extendPortrait45': {
      'en': 'Portrait 4:5',
      'ar': 'طولي ٤:٥',
      'de': 'Hochformat 4:5',
      'es': 'Vertical 4:5',
      'fa': 'عمودی ۴:۵',
      'fr': 'Portrait 4:5',
      'hi': 'पोर्ट्रेट 4:5',
      'id': 'Potret 4:5',
      'it': 'Verticale 4:5',
      'ja': '縦長 4:5',
      'ko': '세로 4:5',
      'pt': 'Retrato 4:5',
      'ru': 'Портрет 4:5',
      'tr': 'Dikey 4:5',
      'ur': 'عمودی 4:5',
      'zh': '竖版 4:5',
    },
    'extendStory': {
      'en': 'Story 9:16',
      'ar': 'ستوري ٩:١٦',
      'de': 'Story 9:16',
      'es': 'Historia 9:16',
      'fa': 'استوری ۹:۱۶',
      'fr': 'Story 9:16',
      'hi': 'स्टोरी 9:16',
      'id': 'Story 9:16',
      'it': 'Storia 9:16',
      'ja': 'ストーリー 9:16',
      'ko': '스토리 9:16',
      'pt': 'Story 9:16',
      'ru': 'История 9:16',
      'tr': 'Hikâye 9:16',
      'ur': 'اسٹوری 9:16',
      'zh': '故事 9:16',
    },
    'extendWide': {
      'en': 'Wide 16:9',
      'ar': 'عريض ١٦:٩',
      'de': 'Breit 16:9',
      'es': 'Ancho 16:9',
      'fa': 'عریض ۱۶:۹',
      'fr': 'Large 16:9',
      'hi': 'चौड़ा 16:9',
      'id': 'Lebar 16:9',
      'it': 'Largo 16:9',
      'ja': '横長 16:9',
      'ko': '가로 16:9',
      'pt': 'Largo 16:9',
      'ru': 'Широкий 16:9',
      'tr': 'Geniş 16:9',
      'ur': 'چوڑا 16:9',
      'zh': '宽版 16:9',
    },
    'extendChooseShape': {
      'en': 'Choose the shape you need',
      'ar': 'اختر الشكل الذي تحتاجه',
      'de': 'Wähle das benötigte Format',
      'es': 'Elige la forma que necesitas',
      'fa': 'شکل مورد نیاز را انتخاب کنید',
      'fr': 'Choisissez la forme voulue',
      'hi': 'आपको जो आकार चाहिए उसे चुनें',
      'id': 'Pilih bentuk yang kamu butuhkan',
      'it': 'Scegli la forma che ti serve',
      'ja': '必要な形を選んでください',
      'ko': '필요한 비율을 선택하세요',
      'pt': 'Escolha o formato que precisa',
      'ru': 'Выберите нужную форму',
      'tr': 'İhtiyacın olan şekli seç',
      'ur': 'اپنی مطلوبہ شکل منتخب کریں',
      'zh': '选择你需要的比例',
    },
    'extendGenerated': {
      'en': '{percent}% of the result is generated',
      'ar': '{percent}% من النتيجة مُولّد بالذكاء الاصطناعي',
      'de': '{percent}% des Ergebnisses ist generiert',
      'es': 'El {percent}% del resultado es generado',
      'fa': '{percent}% از نتیجه تولیدشده است',
      'fr': '{percent}% du résultat est généré',
      'hi': 'परिणाम का {percent}% जनरेट किया गया है',
      'id': '{percent}% hasil dibuat oleh AI',
      'it': 'Il {percent}% del risultato è generato',
      'ja': '結果の {percent}% は生成された部分です',
      'ko': '결과의 {percent}%가 생성된 부분입니다',
      'pt': '{percent}% do resultado é gerado',
      'ru': '{percent}% результата сгенерировано',
      'tr': 'Sonucun %{percent} kadarı üretildi',
      'ur': 'نتیجے کا {percent}% تخلیق شدہ ہے',
      'zh': '结果中 {percent}% 为生成内容',
    },
    'extendAlreadyThisShape': {
      'en': 'This photo already has this shape',
      'ar': 'هذه الصورة بهذا الشكل بالفعل',
      'de': 'Dieses Foto hat dieses Format bereits',
      'es': 'Esta foto ya tiene esta forma',
      'fa': 'این تصویر از قبل همین شکل را دارد',
      'fr': 'Cette photo a déjà cette forme',
      'hi': 'इस छवि का आकार पहले से यही है',
      'id': 'Foto ini sudah berbentuk seperti ini',
      'it': 'Questa foto ha già questa forma',
      'ja': 'この写真はすでにこの形です',
      'ko': '이 사진은 이미 이 비율입니다',
      'pt': 'Esta foto já tem este formato',
      'ru': 'У этого фото уже такая форма',
      'tr': 'Bu fotoğraf zaten bu şekilde',
      'ur': 'یہ تصویر پہلے ہی اس شکل میں ہے',
      'zh': '这张照片已经是这个比例',
    },
    'extendSize': {
      'en': 'Result: {width} × {height}',
      'ar': 'النتيجة: {width} × {height}',
      'de': 'Ergebnis: {width} × {height}',
      'es': 'Resultado: {width} × {height}',
      'fa': 'نتیجه: {width} × {height}',
      'fr': 'Résultat : {width} × {height}',
      'hi': 'परिणाम: {width} × {height}',
      'id': 'Hasil: {width} × {height}',
      'it': 'Risultato: {width} × {height}',
      'ja': '結果: {width} × {height}',
      'ko': '결과: {width} × {height}',
      'pt': 'Resultado: {width} × {height}',
      'ru': 'Результат: {width} × {height}',
      'tr': 'Sonuç: {width} × {height}',
      'ur': 'نتیجہ: {width} × {height}',
      'zh': '结果：{width} × {height}',
    },
  };

  const placeholders = <String, Map<String, String>>{
    'extendGenerated': {'percent': 'int'},
    'extendSize': {'width': 'int', 'height': 'int'},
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

    for (final entry in keys.entries) {
      if (json.containsKey(entry.key)) continue;
      final value = entry.value[locale] ?? entry.value['en']!;

      var close = lines.lastIndexWhere((l) => l.trim() == '}');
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

    var close = lines.lastIndexWhere((l) => l.trim() == '}');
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
