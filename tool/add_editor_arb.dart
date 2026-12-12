import 'dart:convert';
import 'dart:io';

/// Adds the editor screen's hard-coded English strings to every ARB.
///
/// The toolbar had nineteen buttons labelled with plain Dart string literals
/// ("Deblur", "Straighten", "Auto frame"), plus an "Editor" title, "Reset" and
/// "Done" actions, and a couple of snackbar messages. None of them went through
/// `AppLocalizations`, so an Arabic user - the app's primary audience - saw an
/// English toolbar in an otherwise Arabic screen. Thirteen of the nineteen
/// labels already have keys (`actionRemoveBg` ... `actionFaceBrighten`); this
/// script adds the six that do not, and the screen chrome around them.
///
/// A script rather than PowerShell: `Get-Content` + `WriteAllLines` corrupts
/// UTF-8, and the console renders Arabic as `?` even when the bytes are right,
/// so the only safe check is a codepoint read afterwards (see
/// tool/verify_face_arb.dart).
void main() {
  /// key -> (translations by locale, optional placeholder metadata)
  const keys = <String, Map<String, String>>{
    'actionText': {
      'en': 'Text',
      'ar': 'نص',
      'de': 'Text',
      'es': 'Texto',
      'fa': 'متن',
      'fr': 'Texte',
      'hi': 'टेक्स्ट',
      'id': 'Teks',
      'it': 'Testo',
      'ja': 'テキスト',
      'ko': '텍스트',
      'pt': 'Texto',
      'ru': 'Текст',
      'tr': 'Metin',
      'ur': 'متن',
      'zh': '文字',
    },
    'actionLayers': {
      'en': 'Layers',
      'ar': 'طبقات',
      'de': 'Ebenen',
      'es': 'Capas',
      'fa': 'لایه‌ها',
      'fr': 'Calques',
      'hi': 'परतें',
      'id': 'Lapisan',
      'it': 'Livelli',
      'ja': 'レイヤー',
      'ko': '레이어',
      'pt': 'Camadas',
      'ru': 'Слои',
      'tr': 'Katmanlar',
      'ur': 'تہیں',
      'zh': '图层',
    },
    'actionStraighten': {
      'en': 'Straighten',
      'ar': 'تعديل الميل',
      'de': 'Begradigen',
      'es': 'Enderezar',
      'fa': 'تراز کردن',
      'fr': 'Redresser',
      'hi': 'सीधा करें',
      'id': 'Luruskan',
      'it': 'Raddrizza',
      'ja': '傾き補正',
      'ko': '수평 맞추기',
      'pt': 'Endireitar',
      'ru': 'Выровнять',
      'tr': 'Düzelt',
      'ur': 'سیدھا کریں',
      'zh': '拉直',
    },
    'actionFixAngle': {
      'en': 'Fix angle',
      'ar': 'تصحيح الزاوية',
      'de': 'Winkel korrigieren',
      'es': 'Corregir ángulo',
      'fa': 'اصلاح زاویه',
      'fr': "Corriger l'angle",
      'hi': 'कोण ठीक करें',
      'id': 'Perbaiki sudut',
      'it': "Correggi l'angolo",
      'ja': '角度補正',
      'ko': '각도 보정',
      'pt': 'Corrigir ângulo',
      'ru': 'Исправить угол',
      'tr': 'Açıyı düzelt',
      'ur': 'زاویہ درست کریں',
      'zh': '校正角度',
    },
    'actionQuality': {
      'en': 'Quality',
      'ar': 'الجودة',
      'de': 'Qualität',
      'es': 'Calidad',
      'fa': 'کیفیت',
      'fr': 'Qualité',
      'hi': 'गुणवत्ता',
      'id': 'Kualitas',
      'it': 'Qualità',
      'ja': '品質',
      'ko': '품질',
      'pt': 'Qualidade',
      'ru': 'Качество',
      'tr': 'Kalite',
      'ur': 'معیار',
      'zh': '质量',
    },
    'actionAutoFrame': {
      'en': 'Auto frame',
      'ar': 'تأطير تلقائي',
      'de': 'Auto-Zuschnitt',
      'es': 'Encuadre automático',
      'fa': 'قاب خودکار',
      'fr': 'Cadrage auto',
      'hi': 'ऑटो फ्रेम',
      'id': 'Bingkai otomatis',
      'it': 'Cornice auto',
      'ja': '自動フレーム',
      'ko': '자동 프레임',
      'pt': 'Enquadramento auto',
      'ru': 'Автокадрирование',
      'tr': 'Otomatik çerçeve',
      'ur': 'خودکار فریم',
      'zh': '自动构图',
    },
    'actionReadLabel': {
      'en': 'Read label',
      'ar': 'قراءة النص',
      'de': 'Etikett lesen',
      'es': 'Leer etiqueta',
      'fa': 'خواندن برچسب',
      'fr': "Lire l'étiquette",
      'hi': 'लेबल पढ़ें',
      'id': 'Baca label',
      'it': 'Leggi etichetta',
      'ja': 'ラベルを読む',
      'ko': '라벨 읽기',
      'pt': 'Ler rótulo',
      'ru': 'Прочитать этикетку',
      'tr': 'Etiketi oku',
      'ur': 'لیبل پڑھیں',
      'zh': '读取标签',
    },
    'editorTitle': {
      'en': 'Editor',
      'ar': 'المحرر',
      'de': 'Editor',
      'es': 'Editor',
      'fa': 'ویرایشگر',
      'fr': 'Éditeur',
      'hi': 'संपादक',
      'id': 'Editor',
      'it': 'Editor',
      'ja': 'エディター',
      'ko': '편집기',
      'pt': 'Editor',
      'ru': 'Редактор',
      'tr': 'Düzenleyici',
      'ur': 'ایڈیٹر',
      'zh': '编辑器',
    },
    'editorReset': {
      'en': 'Reset',
      'ar': 'إعادة ضبط',
      'de': 'Zurücksetzen',
      'es': 'Restablecer',
      'fa': 'بازنشانی',
      'fr': 'Réinitialiser',
      'hi': 'रीसेट',
      'id': 'Atur ulang',
      'it': 'Reimposta',
      'ja': 'リセット',
      'ko': '초기화',
      'pt': 'Redefinir',
      'ru': 'Сбросить',
      'tr': 'Sıfırla',
      'ur': 'ری سیٹ',
      'zh': '重置',
    },
    'editorDone': {
      'en': 'Done',
      'ar': 'تم',
      'de': 'Fertig',
      'es': 'Listo',
      'fa': 'انجام شد',
      'fr': 'Terminé',
      'hi': 'हो गया',
      'id': 'Selesai',
      'it': 'Fatto',
      'ja': '完了',
      'ko': '완료',
      'pt': 'Concluído',
      'ru': 'Готово',
      'tr': 'Tamam',
      'ur': 'ہو گیا',
      'zh': '完成',
    },
    'editorNoImage': {
      'en': 'Upload an image from chat first',
      'ar': 'أرسل صورة من المحادثة أولاً',
      'de': 'Lade zuerst ein Bild aus dem Chat',
      'es': 'Primero sube una imagen desde el chat',
      'fa': 'ابتدا یک تصویر از گفتگو بارگذاری کنید',
      'fr': "Chargez d'abord une image depuis le chat",
      'hi': 'पहले चैट से एक छवि अपलोड करें',
      'id': 'Unggah gambar dari chat dulu',
      'it': "Prima carica un'immagine dalla chat",
      'ja': '先にチャットから画像を読み込んでください',
      'ko': '먼저 채팅에서 이미지를 올리세요',
      'pt': 'Primeiro envie uma imagem do chat',
      'ru': 'Сначала загрузите изображение из чата',
      'tr': 'Önce sohbetten bir görsel yükleyin',
      'ur': 'پہلے چیٹ سے تصویر اپ لوڈ کریں',
      'zh': '请先从聊天中上传图片',
    },
    'editorNoText': {
      'en': 'No text was found in this photo.',
      'ar': 'لم يُعثر على نص في هذه الصورة.',
      'de': 'In diesem Bild wurde kein Text gefunden.',
      'es': 'No se encontró texto en esta foto.',
      'fa': 'در این تصویر متنی پیدا نشد.',
      'fr': 'Aucun texte trouvé dans cette photo.',
      'hi': 'इस फ़ोटो में कोई टेक्स्ट नहीं मिला।',
      'id': 'Tidak ada teks di gambar ini.',
      'it': 'Nessun testo trovato in questa foto.',
      'ja': 'この写真にはテキストが見つかりませんでした。',
      'ko': '이 사진에서 텍스트를 찾지 못했습니다.',
      'pt': 'Nenhum texto encontrado nesta foto.',
      'ru': 'В этом фото текст не найден.',
      'tr': 'Bu fotoğrafta metin bulunamadı.',
      'ur': 'اس تصویر میں کوئی متن نہیں ملا۔',
      'zh': '这张照片中没有找到文字。',
    },
    'editorExportFailed': {
      'en': 'Export failed. Please try again.',
      'ar': 'فشل التصدير. حاول مرة أخرى.',
      'de': 'Export fehlgeschlagen. Bitte erneut versuchen.',
      'es': 'Error al exportar. Inténtalo de nuevo.',
      'fa': 'خروجی ناموفق بود. دوباره تلاش کنید.',
      'fr': "Échec de l'export. Réessayez.",
      'hi': 'निर्यात विफल। फिर से कोशिश करें।',
      'id': 'Ekspor gagal. Coba lagi.',
      'it': 'Esportazione non riuscita. Riprova.',
      'ja': '書き出しに失敗しました。もう一度お試しください。',
      'ko': '내보내기에 실패했습니다. 다시 시도하세요.',
      'pt': 'Falha ao exportar. Tente novamente.',
      'ru': 'Не удалось экспортировать. Попробуйте снова.',
      'tr': 'Dışa aktarma başarısız. Tekrar deneyin.',
      'ur': 'برآمد ناکام۔ دوبارہ کوشش کریں۔',
      'zh': '导出失败，请重试。',
    },
    'editorExported': {
      'en': 'Exported',
      'ar': 'تم التصدير',
      'de': 'Exportiert',
      'es': 'Exportado',
      'fa': 'خروجی گرفته شد',
      'fr': 'Exporté',
      'hi': 'निर्यात हो गया',
      'id': 'Diekspor',
      'it': 'Esportato',
      'ja': '書き出しました',
      'ko': '내보냄',
      'pt': 'Exportado',
      'ru': 'Экспортировано',
      'tr': 'Dışa aktarıldı',
      'ur': 'برآمد ہو گیا',
      'zh': '已导出',
    },
  };

  var changed = 0;
  var skipped = 0;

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

    // Drop the closing brace so new keys can be appended before it. The last
    // existing key ends without a comma, so it needs one first.
    var close = lines.lastIndexWhere((l) => l.trim() == '}');
    if (close < 0) {
      stderr.writeln('no closing brace in ${file.path}');
      continue;
    }

    var added = 0;
    for (final entry in keys.entries) {
      if (lines.any((l) => l.contains('"${entry.key}"'))) {
        skipped++;
        continue;
      }
      final value = entry.value[locale];
      if (value == null) {
        stderr.writeln('no $locale translation for ${entry.key}');
        continue;
      }

      // The line above the closing brace must not end the JSON object.
      final lastKey = lines.lastIndexWhere(
        (l) => l.trim().startsWith('"') && l.trim().endsWith('"') == false,
        close,
      );
      if (lastKey >= 0 && !lines[lastKey].trimRight().endsWith(',')) {
        lines[lastKey] = '${lines[lastKey].trimRight()},';
      }

      close = lines.lastIndexWhere((l) => l.trim() == '}');
      lines.insert(close, '  "${entry.key}": ${jsonEncode(value)},');
      added++;
    }

    if (added > 0) {
      file.writeAsStringSync(lines.join('\n'));
      changed++;
      stdout.writeln('$locale: added $added');
    }
  }

  stdout.writeln('files changed: $changed, keys already present: $skipped');
}
