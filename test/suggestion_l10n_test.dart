import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:productchat_studio/features/chat/suggestion_l10n.dart';
import 'package:productchat_studio/l10n/app_localizations_ar.dart';
import 'package:productchat_studio/l10n/app_localizations_en.dart';
import 'package:productchat_studio/services/smart_analysis_service.dart';

/// Guards the bridge between the analysis service and the translations.
///
/// The service emits eight suggestion ids and the UI turns each into a
/// sentence. Nothing in the type system connects the two, so an id the
/// extension does not know would silently fall back to English - visible to
/// every non-English user on the card that appears the moment they pick a
/// photo, and invisible to any test that only checks the ARBs.
///
/// These tests pin both directions: every id the service can emit has a
/// translation, and the two that quote a number put that number in the
/// sentence.
void main() {
  final en = AppLocalizationsEn();
  final ar = AppLocalizationsAr();

  AnalysisSuggestion make(
    String id, {
    int? imageWidth,
    int? imageHeight,
    int? percent,
  }) =>
      AnalysisSuggestion(
        id: id,
        title: 'fallback title',
        description: 'fallback description',
        iconName: 'icon',
        action: 'enhance',
        priority: 50,
        imageWidth: imageWidth,
        imageHeight: imageHeight,
        percent: percent,
      );

  /// The ids the service actually constructs. Kept here rather than derived
  /// from the source so that adding one to the service without translating it
  /// fails this test instead of passing by construction.
  const serviceIds = [
    'dark_image',
    'overexposed',
    'low_resolution',
    'complex_bg',
    'solid_bg',
    'no_shadow',
    'small_product',
    'aspect_ratio',
  ];

  test('every id the service emits has a translation', () {
    for (final id in serviceIds) {
      final s = make(id);
      expect(s.titleFor(en), isNot('fallback title'),
          reason: '"$id" has no translated title');
      expect(s.descriptionFor(en), isNot('fallback description'),
          reason: '"$id" has no translated description');
    }
  });

  test('the service source constructs exactly the ids the mapping knows', () {
    // The list above is only trustworthy if it matches reality; this reads the
    // service and compares, so a new `id:` added there fails here.
    final source = File('lib/services/smart_analysis_service.dart')
        .readAsStringSync();
    final found = RegExp(r"id:\s*'([a-z_]+)'")
        .allMatches(source)
        .map((m) => m.group(1)!)
        .toSet();
    expect(found, serviceIds.toSet());
  });

  test('the resolution suggestion quotes the real pixel size', () {
    final s = make('low_resolution', imageWidth: 812, imageHeight: 603);
    final text = s.descriptionFor(en);
    expect(text, contains('812'));
    expect(text, contains('603'));
  });

  test('the resolution suggestion puts the numbers where each language wants',
      () {
    // Same measurement, two languages. Both must contain the numbers, and the
    // Arabic one must be Arabic - the number placement is the message's job,
    // not the caller's.
    final s = make('low_resolution', imageWidth: 812, imageHeight: 603);
    expect(s.descriptionFor(ar), contains('812'));
    expect(RegExp(r'[\u0600-\u06FF]').hasMatch(s.descriptionFor(ar)), isTrue);
  });

  test('the coverage suggestion quotes the real percentage', () {
    final s = make('small_product', percent: 27);
    expect(s.descriptionFor(en), contains('27'));
    expect(s.descriptionFor(ar), contains('27'));
  });

  test('a missing measurement degrades to zero rather than throwing', () {
    // The fields are nullable so the service can omit them for the six
    // suggestions that do not need numbers. A caller that forgets one should
    // still get a sentence.
    final s = make('small_product');
    expect(s.descriptionFor(en), contains('0'));
  });

  test('an unknown id falls back to the service sentence, not a wrong one', () {
    final s = make('a_new_finding_the_ui_does_not_know');
    expect(s.titleFor(en), 'fallback title');
    expect(s.descriptionFor(en), 'fallback description');
  });

  test('no two ids share a translation', () {
    // A copy-paste slip in the switch would give two cards the same words,
    // which reads as a duplicate rather than a mistake.
    final titles = <String>{};
    for (final id in serviceIds) {
      final title = make(id).titleFor(en);
      expect(titles.add(title), isTrue, reason: '"$id" duplicates "$title"');
    }
  });

  test('the suggestion keys are present in every locale', () {
    const keys = [
      'suggestDarkTitle', 'suggestDarkBody',
      'suggestBrightTitle', 'suggestBrightBody',
      'suggestLowResTitle', 'suggestLowResBody',
      'suggestBusyBgTitle', 'suggestBusyBgBody',
      'suggestFlatBgTitle', 'suggestFlatBgBody',
      'suggestNoShadowTitle', 'suggestNoShadowBody',
      'suggestSmallTitle', 'suggestSmallBody',
      'suggestAspectTitle', 'suggestAspectBody',
    ];

    for (final locale in const [
      'en', 'ar', 'de', 'es', 'fa', 'fr', 'hi', 'id',
      'it', 'ja', 'ko', 'pt', 'ru', 'tr', 'ur', 'zh',
    ]) {
      final values = jsonDecode(
              File('lib/l10n/app_$locale.arb').readAsStringSync())
          as Map<String, dynamic>;
      for (final key in keys) {
        expect(values.containsKey(key), isTrue,
            reason: 'app_$locale.arb is missing "$key"');
      }
    }
  });
}
