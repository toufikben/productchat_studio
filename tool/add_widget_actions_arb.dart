import 'dart:convert';
import 'dart:io';

/// The last few strings the main-path widgets still had in English.
void main() {
  const keys = <String, Map<String, String>>{
    'later': {
      'en': 'Later',
      'ar': 'لاحقاً',
      'de': 'Später',
      'es': 'Más tarde',
      'fa': 'بعداً',
      'fr': 'Plus tard',
      'hi': 'बाद में',
      'id': 'Nanti',
      'it': 'Più tardi',
      'ja': 'あとで',
      'ko': '나중에',
      'pt': 'Depois',
      'ru': 'Позже',
      'tr': 'Sonra',
      'ur': 'بعد میں',
      'zh': '稍后',
    },
    'ratingBody': {
      'en': 'Your rating helps us improve and reach more sellers.',
      'ar': 'تقييمك يساعدنا على التحسّن والوصول إلى بائعين أكثر.',
      'de': 'Deine Bewertung hilft uns, besser zu werden und mehr Verkäufer zu erreichen.',
      'es': 'Tu valoración nos ayuda a mejorar y llegar a más vendedores.',
      'fa': 'امتیاز شما به ما کمک می‌کند بهتر شویم و به فروشندگان بیشتری برسیم.',
      'fr': 'Votre note nous aide à progresser et à toucher plus de vendeurs.',
      'hi': 'आपकी रेटिंग हमें बेहतर बनने और अधिक विक्रेताओं तक पहुँचने में मदद करती है।',
      'id': 'Penilaian Anda membantu kami berkembang dan menjangkau lebih banyak penjual.',
      'it': 'La tua valutazione ci aiuta a migliorare e a raggiungere più venditori.',
      'ja': '評価は、私たちの改善と、より多くの販売者への到達に役立ちます。',
      'ko': '평가는 저희가 개선하고 더 많은 판매자에게 다가가는 데 도움이 됩니다.',
      'pt': 'Sua avaliação nos ajuda a melhorar e a alcançar mais vendedores.',
      'ru': 'Ваша оценка помогает нам стать лучше и охватить больше продавцов.',
      'tr': 'Değerlendirmeniz daha iyi olmamıza ve daha çok satıcıya ulaşmamıza yardımcı olur.',
      'ur': 'آپ کی درجہ بندی ہمیں بہتر بننے اور زیادہ فروخت کنندگان تک پہنچنے میں مدد دیتی ہے۔',
      'zh': '你的评分能帮助我们改进，并触达更多卖家。',
    },
    'errorDetails': {
      'en': 'Error Details',
      'ar': 'تفاصيل الخطأ',
      'de': 'Fehlerdetails',
      'es': 'Detalles del error',
      'fa': 'جزئیات خطا',
      'fr': 'Détails de l’erreur',
      'hi': 'त्रुटि विवरण',
      'id': 'Detail Kesalahan',
      'it': 'Dettagli errore',
      'ja': 'エラーの詳細',
      'ko': '오류 세부정보',
      'pt': 'Detalhes do erro',
      'ru': 'Подробности ошибки',
      'tr': 'Hata Ayrıntıları',
      'ur': 'خرابی کی تفصیل',
      'zh': '错误详情',
    },
    'debugDetails': {
      'en': 'Details',
      'ar': 'التفاصيل',
      'de': 'Details',
      'es': 'Detalles',
      'fa': 'جزئیات',
      'fr': 'Détails',
      'hi': 'विवरण',
      'id': 'Detail',
      'it': 'Dettagli',
      'ja': '詳細',
      'ko': '세부정보',
      'pt': 'Detalhes',
      'ru': 'Подробности',
      'tr': 'Ayrıntılar',
      'ur': 'تفصیل',
      'zh': '详情',
    },
    'errorUnknown': {
      'en': 'Unknown',
      'ar': 'غير معروف',
      'de': 'Unbekannt',
      'es': 'Desconocido',
      'fa': 'نامشخص',
      'fr': 'Inconnu',
      'hi': 'अज्ञात',
      'id': 'Tidak diketahui',
      'it': 'Sconosciuto',
      'ja': '不明',
      'ko': '알 수 없음',
      'pt': 'Desconhecido',
      'ru': 'Неизвестно',
      'tr': 'Bilinmiyor',
      'ur': 'نامعلوم',
      'zh': '未知',
    },
    'errorNoStack': {
      'en': 'No stack trace',
      'ar': 'لا يوجد تتبّع للمكدّس',
      'de': 'Kein Stack-Trace',
      'es': 'Sin traza de pila',
      'fa': 'ردیابی پشته موجود نیست',
      'fr': 'Aucune trace de pile',
      'hi': 'कोई स्टैक ट्रेस नहीं',
      'id': 'Tidak ada jejak tumpukan',
      'it': 'Nessuna traccia dello stack',
      'ja': 'スタックトレースなし',
      'ko': '스택 추적 없음',
      'pt': 'Sem rastreamento de pilha',
      'ru': 'Нет трассировки стека',
      'tr': 'Yığın izi yok',
      'ur': 'کوئی اسٹیک ٹریس نہیں',
      'zh': '没有堆栈跟踪',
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
