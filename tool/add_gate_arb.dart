import 'dart:convert';
import 'dart:io';

/// Adds the three paywall-gate sentences.
///
/// `OperationGate.blockReason` returns the reason a tool is unavailable, and
/// those three sentences are what a Free user sees most often in the whole app -
/// every gated tap produces one. They were English like the rest of the error
/// path.
void main() {
  const keys = <String, Map<String, String>>{
    'errGatePro': {
      'en': 'This tool needs Pro. Tap the pill to upgrade.',
      'ar': 'هذه الأداة تتطلب النسخة الاحترافية. اضغط الشارة للترقية.',
      'de': 'Dieses Werkzeug braucht Pro. Tippe zum Upgraden auf die Plakette.',
      'es': 'Esta herramienta requiere Pro. Toca la insignia para mejorar.',
      'fa': 'این ابزار به نسخه حرفه‌ای نیاز دارد. برای ارتقا روی نشان بزنید.',
      'fr': 'Cet outil nécessite Pro. Touchez la pastille pour passer à Pro.',
      'hi': 'इस टूल के लिए प्रो चाहिए। अपग्रेड के लिए बैज दबाएँ।',
      'id': 'Alat ini memerlukan Pro. Ketuk lencana untuk meningkatkan.',
      'it': 'Questo strumento richiede Pro. Tocca il badge per aggiornare.',
      'ja': 'このツールには Pro が必要です。バッジをタップしてアップグレードしてください。',
      'ko': '이 도구에는 Pro가 필요합니다. 배지를 눌러 업그레이드하세요.',
      'pt': 'Esta ferramenta exige Pro. Toque no selo para melhorar.',
      'ru': 'Для этого инструмента нужен Pro. Нажмите на значок, чтобы обновиться.',
      'tr': 'Bu araç Pro gerektiriyor. Yükseltmek için rozete dokunun.',
      'ur': 'اس اوزار کے لیے پرو درکار ہے۔ اپ گریڈ کے لیے بیج دبائیں۔',
      'zh': '此工具需要专业版。点按徽章升级。',
    },
    'errGateQuota': {
      'en': 'Your {count} free images this month are used up. Upgrade to Pro to keep editing.',
      'ar': 'استُهلكت صورك المجانية الـ{count} لهذا الشهر. رقِّ إلى الاحترافية لمتابعة التحرير.',
      'de': 'Deine {count} kostenlosen Bilder diesen Monat sind aufgebraucht. Upgrade auf Pro.',
      'es': 'Tus {count} imágenes gratis de este mes se agotaron. Mejora a Pro para seguir.',
      'fa': '{count} عکس رایگان این ماه شما تمام شد. برای ادامه به نسخه حرفه‌ای ارتقا دهید.',
      'fr': 'Vos {count} images gratuites du mois sont épuisées. Passez à Pro pour continuer.',
      'hi': 'इस महीने की आपकी {count} मुफ़्त तस्वीरें ख़त्म हो गईं। जारी रखने के लिए प्रो लें।',
      'id': '{count} gambar gratis bulan ini sudah habis. Tingkatkan ke Pro untuk lanjut.',
      'it': 'Le tue {count} immagini gratuite del mese sono finite. Passa a Pro per continuare.',
      'ja': '今月の無料{count}枚を使い切りました。続けるには Pro にアップグレードしてください。',
      'ko': '이번 달 무료 {count}장을 모두 사용했습니다. 계속하려면 Pro로 업그레이드하세요.',
      'pt': 'Suas {count} imagens grátis do mês acabaram. Melhore para Pro para continuar.',
      'ru': 'Ваши {count} бесплатных фото в этом месяце закончились. Оформите Pro, чтобы продолжить.',
      'tr': 'Bu ayki {count} ücretsiz görseliniz bitti. Devam etmek için Pro\'ya geçin.',
      'ur': 'اس ماہ کی آپ کی {count} مفت تصاویر ختم ہو گئیں۔ جاری رکھنے کے لیے پرو لیں۔',
      'zh': '本月 {count} 张免费图片已用完。升级专业版以继续编辑。',
    },
    'errGateCredits': {
      'en': 'Not enough credits for this tool. Open the Credits screen.',
      'ar': 'الأرصدة غير كافية لهذه الأداة. افتح شاشة الأرصدة.',
      'de': 'Nicht genug Credits für dieses Werkzeug. Öffne den Credits-Bildschirm.',
      'es': 'No hay créditos suficientes. Abre la pantalla de créditos.',
      'fa': 'اعتبار کافی برای این ابزار نیست. صفحه اعتبار را باز کنید.',
      'fr': 'Crédits insuffisants pour cet outil. Ouvrez l\'écran Crédits.',
      'hi': 'इस टूल के लिए पर्याप्त क्रेडिट नहीं। क्रेडिट स्क्रीन खोलें।',
      'id': 'Kredit tidak cukup untuk alat ini. Buka layar Kredit.',
      'it': 'Crediti insufficienti per questo strumento. Apri la schermata Crediti.',
      'ja': 'このツールに必要なクレジットが足りません。クレジット画面を開いてください。',
      'ko': '이 도구에 필요한 크레딧이 부족합니다. 크레딧 화면을 여세요.',
      'pt': 'Créditos insuficientes para esta ferramenta. Abra a tela de Créditos.',
      'ru': 'Недостаточно кредитов для этого инструмента. Откройте экран кредитов.',
      'tr': 'Bu araç için yeterli kredi yok. Kredi ekranını açın.',
      'ur': 'اس اوزار کے لیے کافی کریڈٹس نہیں۔ کریڈٹس اسکرین کھولیں۔',
      'zh': '此工具所需额度不足。请打开额度页面。',
    },
  };

  const placeholders = <String, Map<String, dynamic>>{
    'errGateQuota': {
      'count': {'type': 'int'},
    },
  };

  const descriptions = <String, String>{
    'errGateQuota': 'The monthly Free allowance, when it is used up.',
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
