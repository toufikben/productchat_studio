import 'dart:convert';
import 'dart:io';

/// Strings for onboarding and the About screen.
///
/// Onboarding is the first screen a new user reads, and it was entirely
/// English - the one moment the app has to explain what it does and that the
/// work happens on the phone rather than on a server.
///
/// About carried the same overpromise the splash tagline had before it was
/// fixed: "Conversational AI for Product Photos", while v1 ships no
/// conversational model. It reuses `splashTagline` instead, so the two screens
/// cannot drift apart again.
void main() {
  const keys = <String, Map<String, String>>{
    'onboardTitle': {
      'en': 'Getting started',
      'ar': 'البداية',
      'de': 'Erste Schritte',
      'es': 'Primeros pasos',
      'fa': 'شروع کار',
      'fr': 'Premiers pas',
      'hi': 'शुरुआत करें',
      'id': 'Memulai',
      'it': 'Per iniziare',
      'ja': 'はじめに',
      'ko': '시작하기',
      'pt': 'Primeiros passos',
      'ru': 'Начало работы',
      'tr': 'Başlarken',
      'ur': 'شروعات',
      'zh': '开始使用',
    },
    'onboardHeading': {
      'en': 'Create better product photos locally',
      'ar': 'أنشئ صور منتجات أفضل على جهازك',
      'de': 'Bessere Produktfotos direkt auf dem Gerät',
      'es': 'Crea mejores fotos de producto en tu dispositivo',
      'fa': 'عکس‌های بهتری از محصول، روی دستگاه خود بسازید',
      'fr': 'Créez de meilleures photos produit sur votre appareil',
      'hi': 'अपने डिवाइस पर बेहतर उत्पाद फ़ोटो बनाएँ',
      'id': 'Buat foto produk lebih baik di perangkat Anda',
      'it': 'Crea foto prodotto migliori sul tuo dispositivo',
      'ja': '端末上でより良い商品写真を作成',
      'ko': '기기에서 더 나은 상품 사진을 만드세요',
      'pt': 'Crie fotos de produto melhores no seu dispositivo',
      'ru': 'Создавайте лучшие фото товаров на своём устройстве',
      'tr': 'Cihazınızda daha iyi ürün fotoğrafları oluşturun',
      'ur': 'اپنے ڈیوائس پر بہتر پروڈکٹ تصاویر بنائیں',
      'zh': '在你的设备上制作更好的商品照片',
    },
    'onboardBody': {
      'en': 'Choose an image, remove its background or improve its light, and review every result before export. Local operations do not upload your images.',
      'ar': 'اختر صورة، أزل خلفيتها أو حسّن إضاءتها، وراجع كل نتيجة قبل التصدير. العمليات المحلية لا ترفع صورك.',
      'de': 'Wähle ein Bild, entferne den Hintergrund oder verbessere das Licht und prüfe jedes Ergebnis vor dem Export. Lokale Vorgänge laden deine Bilder nicht hoch.',
      'es': 'Elige una imagen, quita el fondo o mejora la luz y revisa cada resultado antes de exportar. Las operaciones locales no suben tus imágenes.',
      'fa': 'تصویری انتخاب کنید، پس‌زمینه‌اش را حذف یا نور آن را بهتر کنید و هر نتیجه را پیش از خروجی بررسی کنید. عملیات محلی تصاویر شما را آپلود نمی‌کند.',
      'fr': 'Choisissez une image, retirez son fond ou améliorez sa lumière, puis vérifiez chaque résultat avant l’export. Les opérations locales n’envoient pas vos images.',
      'hi': 'एक छवि चुनें, उसकी पृष्ठभूमि हटाएँ या रोशनी सुधारें, और निर्यात से पहले हर परिणाम की जाँच करें। स्थानीय संचालन आपकी छवियाँ अपलोड नहीं करते।',
      'id': 'Pilih gambar, hapus latarnya atau perbaiki pencahayaannya, lalu tinjau setiap hasil sebelum ekspor. Operasi lokal tidak mengunggah gambar Anda.',
      'it': 'Scegli un’immagine, rimuovi lo sfondo o migliora la luce e controlla ogni risultato prima dell’esportazione. Le operazioni locali non caricano le tue immagini.',
      'ja': '画像を選び、背景を削除したり光を整えたりして、書き出す前に結果を確認できます。ローカル処理では画像はアップロードされません。',
      'ko': '이미지를 고르고 배경을 지우거나 빛을 개선한 뒤, 내보내기 전에 결과를 확인하세요. 로컬 작업은 이미지를 업로드하지 않습니다.',
      'pt': 'Escolha uma imagem, remova o fundo ou melhore a luz e revise cada resultado antes de exportar. As operações locais não enviam suas imagens.',
      'ru': 'Выберите изображение, удалите фон или улучшите освещение и проверьте результат перед экспортом. Локальные операции не загружают ваши изображения.',
      'tr': 'Bir görsel seçin, arka planını kaldırın veya ışığını iyileştirin ve dışa aktarmadan önce her sonucu gözden geçirin. Yerel işlemler görsellerinizi yüklemez.',
      'ur': 'ایک تصویر منتخب کریں، اس کا پس منظر ہٹائیں یا روشنی بہتر کریں، اور ایکسپورٹ سے پہلے ہر نتیجہ کا جائزہ لیں۔ مقامی کارروائیاں آپ کی تصاویر اپ لوڈ نہیں کرتیں۔',
      'zh': '选择一张图片，去除背景或改善光线，并在导出前检查每一个结果。本地操作不会上传你的图片。',
    },
    'onboardStart': {
      'en': 'Start editing',
      'ar': 'ابدأ التعديل',
      'de': 'Jetzt bearbeiten',
      'es': 'Empezar a editar',
      'fa': 'شروع ویرایش',
      'fr': 'Commencer',
      'hi': 'संपादन शुरू करें',
      'id': 'Mulai mengedit',
      'it': 'Inizia a modificare',
      'ja': '編集を始める',
      'ko': '편집 시작',
      'pt': 'Começar a editar',
      'ru': 'Начать редактирование',
      'tr': 'Düzenlemeye başla',
      'ur': 'ترمیم شروع کریں',
      'zh': '开始编辑',
    },
    'aboutVersion': {
      'en': 'v{version} ({build})',
      'ar': 'الإصدار {version} ({build})',
      'de': 'v{version} ({build})',
      'es': 'v{version} ({build})',
      'fa': 'نسخه {version} ({build})',
      'fr': 'v{version} ({build})',
      'hi': 'v{version} ({build})',
      'id': 'v{version} ({build})',
      'it': 'v{version} ({build})',
      'ja': 'v{version} ({build})',
      'ko': 'v{version} ({build})',
      'pt': 'v{version} ({build})',
      'ru': 'v{version} ({build})',
      'tr': 'v{version} ({build})',
      'ur': 'v{version} ({build})',
      'zh': 'v{version}（{build}）',
    },
    'aboutWebsite': {
      'en': 'Website',
      'ar': 'الموقع',
      'de': 'Website',
      'es': 'Sitio web',
      'fa': 'وب‌سایت',
      'fr': 'Site web',
      'hi': 'वेबसाइट',
      'id': 'Situs web',
      'it': 'Sito web',
      'ja': 'ウェブサイト',
      'ko': '웹사이트',
      'pt': 'Site',
      'ru': 'Сайт',
      'tr': 'Web sitesi',
      'ur': 'ویب سائٹ',
      'zh': '网站',
    },
    'aboutContact': {
      'en': 'Contact',
      'ar': 'التواصل',
      'de': 'Kontakt',
      'es': 'Contacto',
      'fa': 'تماس',
      'fr': 'Contact',
      'hi': 'संपर्क',
      'id': 'Kontak',
      'it': 'Contatti',
      'ja': 'お問い合わせ',
      'ko': '문의',
      'pt': 'Contato',
      'ru': 'Контакты',
      'tr': 'İletişim',
      'ur': 'رابطہ',
      'zh': '联系方式',
    },
    'aboutPrivacy': {
      'en': 'Privacy Policy',
      'ar': 'سياسة الخصوصية',
      'de': 'Datenschutz',
      'es': 'Política de privacidad',
      'fa': 'سیاست حریم خصوصی',
      'fr': 'Politique de confidentialité',
      'hi': 'गोपनीयता नीति',
      'id': 'Kebijakan Privasi',
      'it': 'Informativa sulla privacy',
      'ja': 'プライバシーポリシー',
      'ko': '개인정보 처리방침',
      'pt': 'Política de privacidade',
      'ru': 'Политика конфиденциальности',
      'tr': 'Gizlilik Politikası',
      'ur': 'رازداری کی پالیسی',
      'zh': '隐私政策',
    },
    'aboutTerms': {
      'en': 'Terms of Service',
      'ar': 'شروط الخدمة',
      'de': 'Nutzungsbedingungen',
      'es': 'Términos del servicio',
      'fa': 'شرایط استفاده',
      'fr': 'Conditions d’utilisation',
      'hi': 'सेवा की शर्तें',
      'id': 'Ketentuan Layanan',
      'it': 'Termini di servizio',
      'ja': '利用規約',
      'ko': '서비스 약관',
      'pt': 'Termos de serviço',
      'ru': 'Условия использования',
      'tr': 'Hizmet Şartları',
      'ur': 'شرائطِ خدمت',
      'zh': '服务条款',
    },
    'aboutOpenSource': {
      'en': 'Open Source',
      'ar': 'المصدر المفتوح',
      'de': 'Open Source',
      'es': 'Código abierto',
      'fa': 'متن‌باز',
      'fr': 'Open source',
      'hi': 'ओपन सोर्स',
      'id': 'Sumber Terbuka',
      'it': 'Open source',
      'ja': 'オープンソース',
      'ko': '오픈 소스',
      'pt': 'Código aberto',
      'ru': 'Открытый код',
      'tr': 'Açık Kaynak',
      'ur': 'اوپن سورس',
      'zh': '开源',
    },
    'aboutModelLicenses': {
      'en': 'Model Licenses',
      'ar': 'تراخيص النماذج',
      'de': 'Modelllizenzen',
      'es': 'Licencias de modelos',
      'fa': 'مجوزهای مدل',
      'fr': 'Licences des modèles',
      'hi': 'मॉडल लाइसेंस',
      'id': 'Lisensi Model',
      'it': 'Licenze dei modelli',
      'ja': 'モデルライセンス',
      'ko': '모델 라이선스',
      'pt': 'Licenças de modelos',
      'ru': 'Лицензии моделей',
      'tr': 'Model Lisansları',
      'ur': 'ماڈل لائسنس',
      'zh': '模型许可',
    },
    'aboutView': {
      'en': 'View',
      'ar': 'عرض',
      'de': 'Ansehen',
      'es': 'Ver',
      'fa': 'مشاهده',
      'fr': 'Voir',
      'hi': 'देखें',
      'id': 'Lihat',
      'it': 'Apri',
      'ja': '表示',
      'ko': '보기',
      'pt': 'Ver',
      'ru': 'Открыть',
      'tr': 'Görüntüle',
      'ur': 'دیکھیں',
      'zh': '查看',
    },
    'aboutMadeWith': {
      'en': 'Made with care by the ProductChat Team',
      'ar': 'صُنع بعناية بواسطة فريق ProductChat',
      'de': 'Mit Sorgfalt vom ProductChat-Team',
      'es': 'Hecho con cuidado por el equipo de ProductChat',
      'fa': 'با دقت توسط تیم ProductChat ساخته شده',
      'fr': 'Fait avec soin par l’équipe ProductChat',
      'hi': 'ProductChat टीम द्वारा सावधानी से बनाया गया',
      'id': 'Dibuat dengan teliti oleh Tim ProductChat',
      'it': 'Realizzato con cura dal team ProductChat',
      'ja': 'ProductChat チームが心を込めて制作',
      'ko': 'ProductChat 팀이 정성을 담아 만들었습니다',
      'pt': 'Feito com cuidado pela equipe ProductChat',
      'ru': 'Сделано с заботой командой ProductChat',
      'tr': 'ProductChat ekibi tarafından özenle yapıldı',
      'ur': 'ProductChat ٹیم نے توجہ سے بنایا',
      'zh': '由 ProductChat 团队用心制作',
    },
  };

  const placeholders = <String, Map<String, dynamic>>{
    'aboutVersion': {
      'version': {'type': 'String'},
      'build': {'type': 'String'},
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
