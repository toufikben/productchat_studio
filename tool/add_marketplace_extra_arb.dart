import 'dart:convert';
import 'dart:io';

/// Remaining strings for the marketplace connection screen.
void main() {
  const keys = <String, Map<String, String>>{
    'marketplaceConnectedState': {
      'en': 'Connected',
      'ar': 'متصل',
      'de': 'Verbunden',
      'es': 'Conectado',
      'fa': 'متصل',
      'fr': 'Connecté',
      'hi': 'जुड़ा हुआ',
      'id': 'Terhubung',
      'it': 'Connesso',
      'ja': '接続済み',
      'ko': '연결됨',
      'pt': 'Conectado',
      'ru': 'Подключено',
      'tr': 'Bağlı',
      'ur': 'جڑا ہوا',
      'zh': '已连接',
    },
    'marketplaceNotConnected': {
      'en': 'Not connected',
      'ar': 'غير متصل',
      'de': 'Nicht verbunden',
      'es': 'Sin conectar',
      'fa': 'متصل نیست',
      'fr': 'Non connecté',
      'hi': 'जुड़ा नहीं',
      'id': 'Belum terhubung',
      'it': 'Non connesso',
      'ja': '未接続',
      'ko': '연결 안 됨',
      'pt': 'Não conectado',
      'ru': 'Не подключено',
      'tr': 'Bağlı değil',
      'ur': 'جڑا نہیں',
      'zh': '未连接',
    },
    'marketplaceNote': {
      'en': 'Note',
      'ar': 'ملاحظة',
      'de': 'Hinweis',
      'es': 'Nota',
      'fa': 'توجه',
      'fr': 'Remarque',
      'hi': 'ध्यान दें',
      'id': 'Catatan',
      'it': 'Nota',
      'ja': 'ご注意',
      'ko': '참고',
      'pt': 'Observação',
      'ru': 'Примечание',
      'tr': 'Not',
      'ur': 'نوٹ',
      'zh': '说明',
    },
    'marketplaceNoteBody': {
      'en': 'After connecting, you can upload images directly from the editor. '
          'All credentials are stored locally on your device only.',
      'ar': 'بعد الربط يمكنك رفع الصور مباشرة من المحرّر. تُخزَّن كل بيانات '
          'الاعتماد محلياً على جهازك فقط.',
      'de': 'Nach dem Verbinden kannst du Bilder direkt aus dem Editor '
          'hochladen. Alle Zugangsdaten werden nur lokal auf deinem Gerät '
          'gespeichert.',
      'es': 'Tras conectar, puedes subir imágenes directamente desde el editor. '
          'Todas las credenciales se guardan solo localmente en tu dispositivo.',
      'fa': 'پس از اتصال می‌توانید تصاویر را مستقیم از ویرایشگر بارگذاری کنید. '
          'همه اعتبارها فقط به‌صورت محلی روی دستگاه شما ذخیره می‌شوند.',
      'fr': 'Une fois connecté, vous pouvez importer des images directement '
          'depuis l’éditeur. Tous les identifiants sont stockés uniquement en '
          'local sur votre appareil.',
      'hi': 'जुड़ने के बाद आप सीधे संपादक से छवियाँ अपलोड कर सकते हैं। सभी '
          'क्रेडेंशियल केवल आपके डिवाइस पर स्थानीय रूप से संग्रहीत होते हैं।',
      'id': 'Setelah terhubung, Anda dapat mengunggah gambar langsung dari '
          'editor. Semua kredensial hanya disimpan secara lokal di perangkat Anda.',
      'it': 'Dopo la connessione puoi caricare immagini direttamente '
          'dall’editor. Tutte le credenziali sono salvate solo localmente sul '
          'dispositivo.',
      'ja': '接続後はエディタから直接画像をアップロードできます。認証情報はすべて'
          '端末内にのみ保存されます。',
      'ko': '연결 후에는 편집기에서 바로 이미지를 업로드할 수 있습니다. 모든 '
          '자격 증명은 기기에만 로컬로 저장됩니다.',
      'pt': 'Depois de conectar, você pode enviar imagens direto do editor. '
          'Todas as credenciais são guardadas apenas localmente no aparelho.',
      'ru': 'После подключения можно загружать изображения прямо из редактора. '
          'Все учётные данные хранятся только локально на вашем устройстве.',
      'tr': 'Bağlandıktan sonra görselleri doğrudan düzenleyiciden '
          'yükleyebilirsiniz. Tüm kimlik bilgileri yalnızca cihazınızda yerel '
          'olarak saklanır.',
      'ur': 'جوڑنے کے بعد آپ براہ راست ایڈیٹر سے تصاویر اپ لوڈ کر سکتے ہیں۔ تمام '
          'اسناد صرف آپ کے ڈیوائس پر مقامی طور پر محفوظ ہوتی ہیں۔',
      'zh': '连接后可直接从编辑器上传图片。所有凭据仅保存在你的设备本地。',
    },
    'marketplaceSave': {
      'en': 'Save',
      'ar': 'حفظ',
      'de': 'Speichern',
      'es': 'Guardar',
      'fa': 'ذخیره',
      'fr': 'Enregistrer',
      'hi': 'सहेजें',
      'id': 'Simpan',
      'it': 'Salva',
      'ja': '保存',
      'ko': '저장',
      'pt': 'Salvar',
      'ru': 'Сохранить',
      'tr': 'Kaydet',
      'ur': 'محفوظ کریں',
      'zh': '保存',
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
