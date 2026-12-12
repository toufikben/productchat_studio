import '../../l10n/app_localizations.dart';

/// Labels for a history entry's operation id.
///
/// Three screens show history - the chat's history list, the local history
/// screen, and the timeline - and each had its own copy of this mapping. They
/// had already drifted: the chat copy knew about `autoWhiteBalance`,
/// `faceBrighten` and the upscalers, while the timeline copy still offered
/// `shadow`, `relight` and `colorize` as filter options, two of which no longer
/// exist as operations. One map, so they cannot drift again.
///
/// Keyed by `EditOp.name`, which is what the editor and chat controllers write
/// into history. An id with no label falls back to the id itself rather than to
/// a blank row: seeing `unknownOp` tells us which id is missing, whereas an
/// empty string looks like a rendering bug.
extension HistoryOpL10n on AppLocalizations {
  String historyOpLabel(String op) => switch (op) {
        'removeBg' => historyOpRemoveBg,
        'enhance' => historyOpEnhance,
        'shadow' => historyOpShadow,
        'relight' => historyOpRelight,
        'autoWhiteBalance' => historyOpWhiteBalance,
        'inpaint' => historyOpInpaint,
        'deblur' => historyOpDeblur,
        'lowLight' => historyOpLowLight,
        // Both upscalers produce the same visible outcome to a user: a bigger
        // picture. The difference is how they get there, which belongs in the
        // editor's tooltip, not in a one-line history row.
        'upscaleFaithful' || 'upscaleCrisp' => historyOpUpscale,
        'portraitBlur' => historyOpPortraitBlur,
        'faceBrighten' => historyOpFaceBrighten,
        'autoStraighten' => historyOpStraighten,
        'perspectiveFix' => historyOpPerspectiveFix,
        'conversational' => historyOpAiEdit,
        _ => op,
      };

  /// Operation ids that a new entry can still carry.
  ///
  /// The timeline's filter menu is built from this, not from a hard-coded list.
  /// `shadow`, `relight` and `colorize` are deliberately absent: shadow and
  /// relight were replaced by the lighting engine and colourising was replaced
  /// by white balance, so offering them as filters would filter for something
  /// the app can no longer produce. Entries written by older builds still
  /// render - [historyOpLabel] still knows those ids - they just cannot be
  /// filtered for.
  static const List<String> filterableOps = [
    'removeBg',
    'enhance',
    'autoWhiteBalance',
    'inpaint',
    'deblur',
    'lowLight',
    'upscaleCrisp',
    'portraitBlur',
    'faceBrighten',
    'autoStraighten',
    'perspectiveFix',
  ];
}
