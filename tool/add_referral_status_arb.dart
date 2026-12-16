import 'dart:convert';
import 'dart:io';

/// Status words for a referral code attempt.
///
/// `ReferralResult.status` is a machine token - "success", "alreadyUsed",
/// "ownCode", "limitReached", "invalid". The referral screen was showing it
/// straight to the user, so a rejected code rendered as the literal
/// "alreadyUsed". The token stays (it is compared in code and is stable); this
/// adds the wording.
void main() {
  const keys = <String, Map<String, String>>{
    'referralStatusSuccess': {
      'en': 'Code applied. {count} credits added.',
      'ar': 'تم تطبيق الرمز. أُضيفت {count} رصيداً.',
      'de': 'Code angewendet. {count} Credits hinzugefügt.',
      'es': 'Código aplicado. Se añadieron {count} créditos.',
      'fa': 'کد اعمال شد. {count} اعتبار افزوده شد.',
      'fr': 'Code appliqué. {count} crédits ajoutés.',
      'hi': 'कोड लागू हुआ। {count} क्रेडिट जोड़े गए।',
      'id': 'Kode diterapkan. {count} kredit ditambahkan.',
      'it': 'Codice applicato. Aggiunti {count} crediti.',
      'ja': 'コードを適用しました。{count} クレジットを追加しました。',
      'ko': '코드가 적용되었습니다. 크레딧 {count}개를 추가했습니다.',
      'pt': 'Código aplicado. {count} créditos adicionados.',
      'ru': 'Код применён. Добавлено кредитов: {count}.',
      'tr': 'Kod uygulandı. {count} kredi eklendi.',
      'ur': 'کوڈ لاگو ہو گیا۔ {count} کریڈٹس شامل کیے گئے۔',
      'zh': '邀请码已应用，已增加 {count} 积分。',
    },
    'referralStatusInvalid': {
      'en': 'That code is not valid.',
      'ar': 'هذا الرمز غير صالح.',
      'de': 'Dieser Code ist ungültig.',
      'es': 'Ese código no es válido.',
      'fa': 'این کد معتبر نیست.',
      'fr': 'Ce code n’est pas valide.',
      'hi': 'यह कोड मान्य नहीं है।',
      'id': 'Kode itu tidak valid.',
      'it': 'Questo codice non è valido.',
      'ja': 'そのコードは無効です。',
      'ko': '해당 코드는 유효하지 않습니다.',
      'pt': 'Esse código não é válido.',
      'ru': 'Этот код недействителен.',
      'tr': 'Bu kod geçerli değil.',
      'ur': 'یہ کوڈ درست نہیں ہے۔',
      'zh': '该邀请码无效。',
    },
    'referralStatusAlreadyUsed': {
      'en': 'You have already used that code.',
      'ar': 'استخدمت هذا الرمز من قبل.',
      'de': 'Du hast diesen Code bereits verwendet.',
      'es': 'Ya usaste ese código.',
      'fa': 'قبلاً از این کد استفاده کرده‌اید.',
      'fr': 'Vous avez déjà utilisé ce code.',
      'hi': 'आप यह कोड पहले ही उपयोग कर चुके हैं।',
      'id': 'Anda sudah memakai kode itu.',
      'it': 'Hai già usato questo codice.',
      'ja': 'そのコードは既に使用済みです。',
      'ko': '이미 사용한 코드입니다.',
      'pt': 'Você já usou esse código.',
      'ru': 'Вы уже использовали этот код.',
      'tr': 'Bu kodu zaten kullandınız.',
      'ur': 'آپ یہ کوڈ پہلے استعمال کر چکے ہیں۔',
      'zh': '你已使用过该邀请码。',
    },
    'referralStatusOwnCode': {
      'en': 'That is your own code.',
      'ar': 'هذا رمزك انت.',
      'de': 'Das ist dein eigener Code.',
      'es': 'Ese es tu propio código.',
      'fa': 'این کد خود شماست.',
      'fr': 'C’est votre propre code.',
      'hi': 'यह आपका अपना कोड है।',
      'id': 'Itu kode Anda sendiri.',
      'it': 'È il tuo codice.',
      'ja': 'それはあなた自身のコードです。',
      'ko': '본인의 코드입니다.',
      'pt': 'Esse é o seu próprio código.',
      'ru': 'Это ваш собственный код.',
      'tr': 'Bu sizin kendi kodunuz.',
      'ur': 'یہ آپ کا اپنا کوڈ ہے۔',
      'zh': '这是你自己的邀请码。',
    },
    'referralStatusLimitReached': {
      'en': 'You have reached the referral limit.',
      'ar': 'بلغت حدّ الإحالات.',
      'de': 'Du hast das Einladungslimit erreicht.',
      'es': 'Has alcanzado el límite de referidos.',
      'fa': 'به محدودیت دعوت رسیده‌اید.',
      'fr': 'Vous avez atteint la limite de parrainages.',
      'hi': 'आप रेफ़रल सीमा तक पहुँच गए हैं।',
      'id': 'Anda telah mencapai batas rujukan.',
      'it': 'Hai raggiunto il limite di inviti.',
      'ja': '紹介の上限に達しました。',
      'ko': '추천 한도에 도달했습니다.',
      'pt': 'Você atingiu o limite de indicações.',
      'ru': 'Вы достигли предела приглашений.',
      'tr': 'Davet sınırına ulaştınız.',
      'ur': 'آپ ریفرل کی حد تک پہنچ گئے ہیں۔',
      'zh': '你已达到邀请上限。',
    },
  };

  const placeholders = <String, Map<String, dynamic>>{
    'referralStatusSuccess': {
      'count': {'type': 'int'},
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
