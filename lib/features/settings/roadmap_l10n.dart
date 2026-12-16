import '../../l10n/app_localizations.dart';

/// Words for a roadmap entry, supplied by the UI layer.
///
/// `FeatureRoadmapService` holds a `static const` list of data with no
/// BuildContext, so it cannot translate. The service keeps the English text as
/// the fallback and this extension supplies the user's language by `id` - the
/// same split as `SuggestionL10n` for Smart Analysis.
///
/// An unknown id returns the service's own English rather than a blank row or a
/// thrown error: a roadmap entry added before its translation lands still shows
/// something true, and a typo in an id is visible instead of silent.
extension RoadmapL10n on AppLocalizations {
  String roadmapTitleFor(String id, String fallback) => switch (id) {
        'virtual_models' => roadmapVirtualModelsTitle,
        'image_to_video' => roadmapImageToVideoTitle,
        'color_change' => roadmapColorChangeTitle,
        'lifestyle_scenes' => roadmapLifestyleTitle,
        'ab_testing' => roadmapAbTestingTitle,
        'competitor_analysis' => roadmapCompetitorTitle,
        '3d_visualization' => roadmap3dTitle,
        'ar_preview' => roadmapArTitle,
        'b2b_api' => roadmapB2bTitle,
        'cloud_sync' => roadmapCloudTitle,
        _ => fallback,
      };

  String roadmapBodyFor(String id, String fallback) => switch (id) {
        'virtual_models' => roadmapVirtualModelsBody,
        'image_to_video' => roadmapImageToVideoBody,
        'color_change' => roadmapColorChangeBody,
        'lifestyle_scenes' => roadmapLifestyleBody,
        'ab_testing' => roadmapAbTestingBody,
        'competitor_analysis' => roadmapCompetitorBody,
        '3d_visualization' => roadmap3dBody,
        'ar_preview' => roadmapArBody,
        'b2b_api' => roadmapB2bBody,
        'cloud_sync' => roadmapCloudBody,
        _ => fallback,
      };
}
