import 'dart:convert';
import 'dart:io';

/// Keys for the tap-to-select screen.
///
/// The hint is the whole feature's usability: without it the screen is a photo
/// with no instruction, and the ring only appears after the first tap. Naming
/// the gesture is cheaper than an onboarding step.
void main() {
  const keys = <String, Map<String, String>>{
    'actionTapToSelect': {
      'en': 'Tap to select',
      'ar': 'اختر بالنقر',
      'de': 'Antippen zum Auswählen',
      'es': 'Toca para seleccionar',
      'fa': 'برای انتخاب ضربه بزنید',
      'fr': 'Touchez pour sélectionner',
      'hi': 'चुनने के लिए टैप करें',
      'id': 'Ketuk untuk memilih',
      'it': 'Tocca per selezionare',
      'ja': 'タップして選択',
      'ko': '탭하여 선택',
      'pt': 'Toque para selecionar',
      'ru': 'Нажмите, чтобы выбрать',
      'tr': 'Seçmek için dokun',
      'ur': 'منتخب کرنے کے لیے تھپتھپائیں',
      'zh': '点按选择',
    },
    'tapToSelectHint': {
      'en': 'Tap the object you want to keep. Only what you touch is cut out.',
      'ar': 'انقر على الشيء الذي تريد الإبقاء عليه. يُقص ما تلمسه فقط.',
      'de':
          'Tippe das Objekt an, das du behalten willst. Nur das Angetippte wird freigestellt.',
      'es':
          'Toca el objeto que quieres conservar. Solo se recorta lo que tocas.',
      'fa': 'روی شیئی که می‌خواهید نگه دارید ضربه بزنید. فقط همان برش می‌خورد.',
      'fr':
          'Touchez l’objet à conserver. Seul ce que vous touchez est détouré.',
      'hi': 'जिस वस्तु को रखना है उसे टैप करें। केवल वही काटा जाएगा।',
      'id':
          'Ketuk objek yang ingin dipertahankan. Hanya yang Anda sentuh yang dipotong.',
      'it': 'Tocca l’oggetto da tenere. Viene ritagliato solo ciò che tocchi.',
      'ja': '残したいものをタップしてください。触れた部分だけが切り抜かれます。',
      'ko': '남기고 싶은 물체를 탭하세요. 탭한 부분만 잘립니다.',
      'pt':
          'Toque no objeto que deseja manter. Só o que você toca é recortado.',
      'ru': 'Нажмите на объект, который нужно оставить. Вырезается только он.',
      'tr':
          'Korumak istediğiniz nesneye dokunun. Yalnızca dokunduğunuz kısım kesilir.',
      'ur': 'جس چیز کو رکھنا ہے اس پر تھپتھپائیں۔ صرف وہی کاٹا جائے گا۔',
      'zh': '点按要保留的对象。只有您触碰的部分会被抠出。',
    },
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
