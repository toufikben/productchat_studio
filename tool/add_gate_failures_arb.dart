import 'dart:convert';
import 'dart:io';

/// Adds the three gate failure sentences the guard test found.
///
/// These are not refusals the gate decides in advance - they are failures that
/// happen *during* the operation: the watermark could not be applied, or the
/// charge failed because the balance moved between the check and the spend.
/// They reach the user through the same path, so they were English too.
void main() {
  const keys = <String, Map<String, String>>{
    'errWatermark': {
      'en': 'The Free watermark could not be applied, so nothing was saved.',
      'ar': 'تعذّر تطبيق العلامة المائية المجانية، لذا لم يُحفظ شيء.',
      'de': 'Das kostenlose Wasserzeichen konnte nicht angewandt werden, daher wurde nichts gespeichert.',
      'es': 'No se pudo aplicar la marca de agua gratuita, así que no se guardó nada.',
      'fa': 'واترمارک رایگان اعمال نشد، بنابراین چیزی ذخیره نشد.',
      'fr': 'Le filigrane gratuit n\'a pas pu être appliqué, rien n\'a été enregistré.',
      'hi': 'मुफ़्त वॉटरमार्क लगाया नहीं जा सका, इसलिए कुछ सहेजा नहीं गया।',
      'id': 'Tanda air gratis tidak dapat diterapkan, jadi tidak ada yang disimpan.',
      'it': 'Non è stato possibile applicare la filigrana gratuita, quindi non è stato salvato nulla.',
      'ja': '無料の透かしを適用できなかったため、保存していません。',
      'ko': '무료 워터마크를 적용할 수 없어 아무것도 저장하지 않았습니다.',
      'pt': 'Não foi possível aplicar a marca d\'água gratuita, então nada foi salvo.',
      'ru': 'Не удалось нанести бесплатный водяной знак, поэтому ничего не сохранено.',
      'tr': 'Ücretsiz filigran uygulanamadı, bu yüzden hiçbir şey kaydedilmedi.',
      'ur': 'مفت واٹر مارک لگایا نہیں جا سکا، اس لیے کچھ محفوظ نہیں ہوا۔',
      'zh': '无法添加免费水印，因此没有保存。',
    },
    'errCreditsMoved': {
      'en': 'Your credits changed before the edit finished. Try again.',
      'ar': 'تغيّر رصيدك قبل انتهاء التحرير. حاول مجدداً.',
      'de': 'Deine Credits haben sich vor Abschluss geändert. Bitte erneut versuchen.',
      'es': 'Tus créditos cambiaron antes de terminar. Inténtalo de nuevo.',
      'fa': 'اعتبار شما پیش از پایان تغییر کرد. دوباره تلاش کنید.',
      'fr': 'Vos crédits ont changé avant la fin. Réessayez.',
      'hi': 'संपादन पूरा होने से पहले क्रेडिट बदल गए। फिर कोशिश करें।',
      'id': 'Kredit Anda berubah sebelum selesai. Coba lagi.',
      'it': 'I crediti sono cambiati prima della fine. Riprova.',
      'ja': '編集の完了前にクレジットが変わりました。もう一度お試しください。',
      'ko': '편집이 끝나기 전에 크레딧이 변경되었습니다. 다시 시도하세요.',
      'pt': 'Seus créditos mudaram antes de terminar. Tente de novo.',
      'ru': 'Кредиты изменились до завершения. Попробуйте ещё раз.',
      'tr': 'Krediniz işlem bitmeden değişti. Tekrar deneyin.',
      'ur': 'ترمیم مکمل ہونے سے پہلے کریڈٹس بدل گئے۔ دوبارہ کوشش کریں۔',
      'zh': '编辑完成前额度已发生变化。请重试。',
    },
    'errQuotaRace': {
      'en': 'Your free images ran out before the edit finished. Upgrade to Pro to continue.',
      'ar': 'نفدت صورك المجانية قبل انتهاء التحرير. رقِّ إلى الاحترافية للمتابعة.',
      'de': 'Deine kostenlosen Bilder waren vor Abschluss aufgebraucht. Upgrade auf Pro.',
      'es': 'Tus imágenes gratis se agotaron antes de terminar. Mejora a Pro.',
      'fa': 'عکس‌های رایگان پیش از پایان تمام شد. برای ادامه به نسخه حرفه‌ای ارتقا دهید.',
      'fr': 'Vos images gratuites ont été épuisées avant la fin. Passez à Pro.',
      'hi': 'संपादन पूरा होने से पहले मुफ़्त तस्वीरें ख़त्म हो गईं। प्रो लें।',
      'id': 'Gambar gratis habis sebelum selesai. Tingkatkan ke Pro.',
      'it': 'Le immagini gratuite sono finite prima della fine. Passa a Pro.',
      'ja': '編集の完了前に無料枠がなくなりました。Pro にアップグレードしてください。',
      'ko': '편집이 끝나기 전에 무료 장수가 소진되었습니다. Pro로 업그레이드하세요.',
      'pt': 'Suas imagens grátis acabaram antes de terminar. Melhore para Pro.',
      'ru': 'Бесплатные фото закончились до завершения. Оформите Pro.',
      'tr': 'Ücretsiz görseller işlem bitmeden bitti. Pro\'ya geçin.',
      'ur': 'ترمیم مکمل ہونے سے پہلے مفت تصاویر ختم ہو گئیں۔ پرو لیں۔',
      'zh': '编辑完成前免费张数已用完。请升级专业版。',
    },
  };

  var added = 0;
  for (final locale in const [
    'en', 'ar', 'de', 'es', 'fa', 'fr', 'hi', 'id',
    'it', 'ja', 'ko', 'pt', 'ru', 'tr', 'ur', 'zh',
  ]) {
    final file = File('lib/l10n/app_$locale.arb');
    if (!file.existsSync()) continue;
    final lines = file.readAsStringSync().split('\n');
    var close = lines.lastIndexWhere((l) => l.trim() == '}');
    if (close < 0) continue;

    for (final entry in keys.entries) {
      if (lines.any((l) => l.trim().startsWith('"${entry.key}":'))) continue;
      final value = entry.value[locale];
      if (value == null) continue;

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
  stdout.writeln('added: $added');

  var bad = 0;
  for (final file in Directory('lib/l10n')
      .listSync()
      .whereType<File>()
      .where((f) => f.path.endsWith('.arb'))) {
    try {
      jsonDecode(file.readAsStringSync());
    } catch (e) {
      stdout.writeln('${file.uri.pathSegments.last}: INVALID - $e');
      bad++;
    }
  }
  stdout.writeln(bad == 0 ? 'all ARBs parse' : '$bad broken');
  exit(bad == 0 ? 0 : 1);
}
