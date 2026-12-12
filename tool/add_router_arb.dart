import 'dart:convert';
import 'dart:io';

/// Strings for the router's two failure screens.
///
/// These are the screens a user reaches when a deep link or an internal
/// navigation is malformed - for example an editor route with no image. They
/// were passing finished English sentences into a `const` widget from the route
/// table, which is why they could not be translated: a route builder has no
/// BuildContext at the point the message is written. They pass a token now and
/// the widget resolves it in its own build.
void main() {
  const keys = <String, Map<String, String>>{
    'routePageNotFound': {
      'en': 'Page not found',
      'ar': 'الصفحة غير موجودة',
      'de': 'Seite nicht gefunden',
      'es': 'Página no encontrada',
      'fa': 'صفحه پیدا نشد',
      'fr': 'Page introuvable',
      'hi': 'पेज नहीं मिला',
      'id': 'Halaman tidak ditemukan',
      'it': 'Pagina non trovata',
      'ja': 'ページが見つかりません',
      'ko': '페이지를 찾을 수 없습니다',
      'pt': 'Página não encontrada',
      'ru': 'Страница не найдена',
      'tr': 'Sayfa bulunamadı',
      'ur': 'صفحہ نہیں ملا',
      'zh': '找不到页面',
    },
    'routeGoHome': {
      'en': 'Go Home',
      'ar': 'العودة للرئيسية',
      'de': 'Zur Startseite',
      'es': 'Ir al inicio',
      'fa': 'بازگشت به خانه',
      'fr': 'Retour à l’accueil',
      'hi': 'होम पर जाएँ',
      'id': 'Ke Beranda',
      'it': 'Vai alla home',
      'ja': 'ホームへ戻る',
      'ko': '홈으로 가기',
      'pt': 'Ir para o início',
      'ru': 'На главную',
      'tr': 'Ana Sayfaya Dön',
      'ur': 'ہوم پر جائیں',
      'zh': '返回首页',
    },
    'routeUnableToOpen': {
      'en': 'Unable to open',
      'ar': 'تعذّر الفتح',
      'de': 'Öffnen nicht möglich',
      'es': 'No se pudo abrir',
      'fa': 'باز کردن ممکن نشد',
      'fr': 'Ouverture impossible',
      'hi': 'खोलने में असमर्थ',
      'id': 'Tidak dapat dibuka',
      'it': 'Impossibile aprire',
      'ja': '開けませんでした',
      'ko': '열 수 없습니다',
      'pt': 'Não foi possível abrir',
      'ru': 'Не удалось открыть',
      'tr': 'Açılamadı',
      'ur': 'کھولا نہیں جا سکا',
      'zh': '无法打开',
    },
    'routeImageRequired': {
      'en': 'An image is required.',
      'ar': 'يلزم وجود صورة.',
      'de': 'Ein Bild ist erforderlich.',
      'es': 'Se requiere una imagen.',
      'fa': 'یک تصویر لازم است.',
      'fr': 'Une image est requise.',
      'hi': 'एक छवि आवश्यक है।',
      'id': 'Gambar diperlukan.',
      'it': 'È necessaria un’immagine.',
      'ja': '画像が必要です。',
      'ko': '이미지가 필요합니다.',
      'pt': 'É necessária uma imagem.',
      'ru': 'Требуется изображение.',
      'tr': 'Bir görsel gerekli.',
      'ur': 'ایک تصویر درکار ہے۔',
      'zh': '需要一张图片。',
    },
    'routeComparisonRequired': {
      'en': 'Two images are required for comparison.',
      'ar': 'يلزم وجود صورتين للمقارنة.',
      'de': 'Für den Vergleich sind zwei Bilder erforderlich.',
      'es': 'Se requieren dos imágenes para comparar.',
      'fa': 'برای مقایسه دو تصویر لازم است.',
      'fr': 'Deux images sont requises pour la comparaison.',
      'hi': 'तुलना के लिए दो छवियाँ आवश्यक हैं।',
      'id': 'Dua gambar diperlukan untuk perbandingan.',
      'it': 'Sono necessarie due immagini per il confronto.',
      'ja': '比較には画像が2枚必要です。',
      'ko': '비교하려면 이미지 두 장이 필요합니다.',
      'pt': 'São necessárias duas imagens para comparar.',
      'ru': 'Для сравнения нужны два изображения.',
      'tr': 'Karşılaştırma için iki görsel gerekli.',
      'ur': 'موازنے کے لیے دو تصاویر درکار ہیں۔',
      'zh': '对比需要两张图片。',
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
