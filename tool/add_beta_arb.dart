import 'dart:convert';
import 'dart:io';

/// Strings for the beta / coming-soon badges and their sheet.
///
/// The badge itself is a tiny tag, but tapping it opens a sheet that explains
/// what "beta" means for that feature - and that sheet was entirely English,
/// including the per-feature explanations that `FeatureFlags` carried as
/// literal strings. Those now live here, keyed by flag id, so the flag registry
/// stays data-only.
void main() {
  const keys = <String, Map<String, String>>{
    'betaBadge': {
      'en': 'BETA',
      'ar': 'تجريبي',
      'de': 'BETA',
      'es': 'BETA',
      'fa': 'آزمایشی',
      'fr': 'BÊTA',
      'hi': 'बीटा',
      'id': 'BETA',
      'it': 'BETA',
      'ja': 'ベータ',
      'ko': '베타',
      'pt': 'BETA',
      'ru': 'БЕТА',
      'tr': 'BETA',
      'ur': 'بیٹا',
      'zh': '测试版',
    },
    'soonBadge': {
      'en': 'SOON',
      'ar': 'قريباً',
      'de': 'BALD',
      'es': 'PRONTO',
      'fa': 'به‌زودی',
      'fr': 'BIENTÔT',
      'hi': 'जल्द',
      'id': 'SEGERA',
      'it': 'PRESTO',
      'ja': '近日',
      'ko': '곧',
      'pt': 'EM BREVE',
      'ru': 'СКОРО',
      'tr': 'YAKINDA',
      'ur': 'جلد',
      'zh': '即将',
    },
    'betaFeatureTitle': {
      'en': 'Beta Feature',
      'ar': 'ميزة تجريبية',
      'de': 'Beta-Funktion',
      'es': 'Función en beta',
      'fa': 'قابلیت آزمایشی',
      'fr': 'Fonction en bêta',
      'hi': 'बीटा सुविधा',
      'id': 'Fitur Beta',
      'it': 'Funzione in beta',
      'ja': 'ベータ機能',
      'ko': '베타 기능',
      'pt': 'Recurso em beta',
      'ru': 'Бета-функция',
      'tr': 'Beta Özellik',
      'ur': 'بیٹا خصوصیت',
      'zh': '测试版功能',
    },
    'betaFeatureBody': {
      'en': 'This feature is in beta. Your feedback helps us improve it.',
      'ar': 'هذه الميزة تجريبية. ملاحظاتك تساعدنا على تحسينها.',
      'de': 'Diese Funktion ist in der Beta. Dein Feedback hilft uns, sie zu verbessern.',
      'es': 'Esta función está en beta. Tus comentarios nos ayudan a mejorarla.',
      'fa': 'این قابلیت آزمایشی است. بازخورد شما به بهبود آن کمک می‌کند.',
      'fr': 'Cette fonction est en bêta. Vos retours nous aident à l’améliorer.',
      'hi': 'यह सुविधा बीटा में है। आपकी प्रतिक्रिया इसे बेहतर बनाने में मदद करती है।',
      'id': 'Fitur ini masih beta. Masukan Anda membantu kami memperbaikinya.',
      'it': 'Questa funzione è in beta. Il tuo parere ci aiuta a migliorarla.',
      'ja': 'この機能はベータ版です。ご意見が改善に役立ちます。',
      'ko': '이 기능은 베타입니다. 의견을 보내주시면 개선에 도움이 됩니다.',
      'pt': 'Este recurso está em beta. Seu retorno nos ajuda a melhorá-lo.',
      'ru': 'Эта функция в бете. Ваш отзыв помогает нам её улучшить.',
      'tr': 'Bu özellik beta aşamasında. Geri bildiriminiz geliştirmemize yardımcı olur.',
      'ur': 'یہ خصوصیت بیٹا میں ہے۔ آپ کی رائے ہمیں بہتر بنانے میں مدد دیتی ہے۔',
      'zh': '此功能处于测试阶段。你的反馈能帮助我们改进。',
    },
    'betaMiGan': {
      'en': 'First use requires a ~30MB model download',
      'ar': 'الاستخدام الأول يتطلّب تنزيل نموذج بحجم ~30 ميغابايت',
      'de': 'Die erste Nutzung lädt ein Modell von ~30 MB herunter',
      'es': 'El primer uso descarga un modelo de ~30 MB',
      'fa': 'اولین استفاده به دانلود مدلی حدود ۳۰ مگابایت نیاز دارد',
      'fr': 'La première utilisation télécharge un modèle de ~30 Mo',
      'hi': 'पहले उपयोग में ~30MB का मॉडल डाउनलोड होगा',
      'id': 'Pemakaian pertama mengunduh model ~30MB',
      'it': 'Il primo uso scarica un modello di ~30 MB',
      'ja': '初回利用時に約30MBのモデルをダウンロードします',
      'ko': '처음 사용할 때 약 30MB 모델을 내려받습니다',
      'pt': 'O primeiro uso baixa um modelo de ~30 MB',
      'ru': 'При первом запуске скачивается модель ~30 МБ',
      'tr': 'İlk kullanımda ~30MB model indirilir',
      'ur': 'پہلی بار استعمال میں ~30MB ماڈل ڈاؤن لوڈ ہوگا',
      'zh': '首次使用需下载约 30MB 的模型',
    },
    'betaRealEsrgan': {
      'en': 'First use requires a ~67MB model download',
      'ar': 'الاستخدام الأول يتطلّب تنزيل نموذج بحجم ~67 ميغابايت',
      'de': 'Die erste Nutzung lädt ein Modell von ~67 MB herunter',
      'es': 'El primer uso descarga un modelo de ~67 MB',
      'fa': 'اولین استفاده به دانلود مدلی حدود ۶۷ مگابایت نیاز دارد',
      'fr': 'La première utilisation télécharge un modèle de ~67 Mo',
      'hi': 'पहले उपयोग में ~67MB का मॉडल डाउनलोड होगा',
      'id': 'Pemakaian pertama mengunduh model ~67MB',
      'it': 'Il primo uso scarica un modello di ~67 MB',
      'ja': '初回利用時に約67MBのモデルをダウンロードします',
      'ko': '처음 사용할 때 약 67MB 모델을 내려받습니다',
      'pt': 'O primeiro uso baixa um modelo de ~67 MB',
      'ru': 'При первом запуске скачивается модель ~67 МБ',
      'tr': 'İlk kullanımda ~67MB model indirilir',
      'ur': 'پہلی بار استعمال میں ~67MB ماڈل ڈاؤن لوڈ ہوگا',
      'zh': '首次使用需下载约 67MB 的模型',
    },
    'betaBatch': {
      'en': 'Beta: batches up to 50 images recommended',
      'ar': 'تجريبي: يُنصح بدفعات لا تتجاوز 50 صورة',
      'de': 'Beta: Stapel bis 50 Bilder empfohlen',
      'es': 'Beta: se recomiendan lotes de hasta 50 imágenes',
      'fa': 'آزمایشی: دسته‌های تا ۵۰ تصویر توصیه می‌شود',
      'fr': 'Bêta : lots de 50 images maximum recommandés',
      'hi': 'बीटा: 50 तक की छवियों के बैच की सलाह दी जाती है',
      'id': 'Beta: disarankan batch maksimal 50 gambar',
      'it': 'Beta: consigliati lotti fino a 50 immagini',
      'ja': 'ベータ版：1回50枚までを推奨します',
      'ko': '베타: 한 번에 최대 50장 권장',
      'pt': 'Beta: recomendados lotes de até 50 imagens',
      'ru': 'Бета: рекомендуются пакеты до 50 изображений',
      'tr': 'Beta: 50 görsele kadar parti önerilir',
      'ur': 'بیٹا: زیادہ سے زیادہ 50 تصاویر کے بیچ تجویز کیے جاتے ہیں',
      'zh': '测试版：建议每批不超过 50 张',
    },
    'betaBrand': {
      'en': 'Beta — your feedback helps us improve',
      'ar': 'تجريبي — ملاحظاتك تساعدنا على التحسّن',
      'de': 'Beta — dein Feedback hilft uns, besser zu werden',
      'es': 'Beta: tus comentarios nos ayudan a mejorar',
      'fa': 'آزمایشی — بازخورد شما به بهبود کمک می‌کند',
      'fr': 'Bêta — vos retours nous aident à progresser',
      'hi': 'बीटा — आपकी प्रतिक्रिया सुधार में मदद करती है',
      'id': 'Beta — masukan Anda membantu kami berkembang',
      'it': 'Beta: il tuo parere ci aiuta a migliorare',
      'ja': 'ベータ版 — ご意見が改善に役立ちます',
      'ko': '베타 — 의견을 보내주시면 개선에 도움이 됩니다',
      'pt': 'Beta — seu retorno nos ajuda a melhorar',
      'ru': 'Бета — ваш отзыв помогает нам стать лучше',
      'tr': 'Beta — geri bildiriminiz gelişmemize yardımcı olur',
      'ur': 'بیٹا — آپ کی رائے بہتری میں مدد دیتی ہے',
      'zh': '测试版 — 你的反馈能帮助我们改进',
    },
    'betaRecipes': {
      'en': 'One-tap recipes — beta quality',
      'ar': 'وصفات بلمسة واحدة — جودة تجريبية',
      'de': 'Rezepte mit einem Tipp — Beta-Qualität',
      'es': 'Recetas con un toque — calidad beta',
      'fa': 'دستورهای تک‌لمسی — کیفیت آزمایشی',
      'fr': 'Recettes en un geste — qualité bêta',
      'hi': 'एक टैप की रेसिपी — बीटा गुणवत्ता',
      'id': 'Resep sekali ketuk — kualitas beta',
      'it': 'Ricette con un tocco — qualità beta',
      'ja': 'ワンタップレシピ — ベータ品質',
      'ko': '원탭 레시피 — 베타 품질',
      'pt': 'Receitas com um toque — qualidade beta',
      'ru': 'Рецепты в одно касание — бета-качество',
      'tr': 'Tek dokunuşla tarifler — beta kalitesi',
      'ur': 'ایک ٹیپ کی ترکیبیں — بیٹا معیار',
      'zh': '一键配方 — 测试版质量',
    },
    'betaRelight': {
      'en': 'Advanced lighting — feedback appreciated',
      'ar': 'إضاءة متقدّمة — نرحّب بملاحظاتك',
      'de': 'Erweiterte Beleuchtung — Feedback willkommen',
      'es': 'Iluminación avanzada: se agradece tu opinión',
      'fa': 'نور پیشرفته — از بازخورد شما سپاسگزاریم',
      'fr': 'Éclairage avancé — vos retours sont bienvenus',
      'hi': 'उन्नत रोशनी — प्रतिक्रिया का स्वागत है',
      'id': 'Pencahayaan lanjutan — masukan sangat diharapkan',
      'it': 'Illuminazione avanzata: il tuo parere è benvenuto',
      'ja': '高度な照明 — ご意見をお待ちしています',
      'ko': '고급 조명 — 의견을 환영합니다',
      'pt': 'Iluminação avançada — seu retorno é bem-vindo',
      'ru': 'Продвинутое освещение — ждём ваших отзывов',
      'tr': 'Gelişmiş ışıklandırma — geri bildiriminiz değerli',
      'ur': 'جدید روشنی — آپ کی رائے کا خیرمقدم ہے',
      'zh': '高级打光 — 欢迎反馈',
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
