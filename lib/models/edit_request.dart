enum EditOp {
  removeBg,
  enhance,
  shadow,
  relight,
  autoWhiteBalance,
  export,
  batch,
  recipe,
  conversational,
  inpaint,
  portraitBlur,
  deblur,
  lowLight,
  upscaleFaithful,
  upscaleCrisp,
  readLabel,
  removeText,
  searchableExport,
  autoStraighten,
  perspectiveFix,
  qualityCheck,
  autoFrame,
  faceBrighten,
  portraitCutout,
  beautyLight,
  tapToSelect,
  replaceBg,
  publish,
  extendCanvas,
}

class EditRequest {
  final EditOp op;
  final String? prompt;
  final Map<String, dynamic> params;

  const EditRequest({
    required this.op,
    this.prompt,
    this.params = const {},
  });
}

class EditResult {
  final bool ok;
  final String? outputPath;
  final String? error;
  final int creditsUsed;
  final Duration? duration;

  /// Text that must survive re-encoding, keyed by PNG chunk keyword.
  ///
  /// A searchable export is a picture plus the words in it. The Free tier's
  /// watermark re-encodes the picture, and a re-encode keeps only the chunks
  /// the encoder knows how to write — so the words would be gone and the file
  /// would look correct while being useless for the one thing it was for.
  /// Carrying them on the result lets the gate put them back after drawing.
  final Map<String, String> metadata;

  const EditResult({
    required this.ok,
    this.outputPath,
    this.error,
    this.creditsUsed = 0,
    this.duration,
    this.metadata = const {},
  });

  const EditResult.failure(this.error)
      : ok = false,
        outputPath = null,
        creditsUsed = 0,
        duration = null,
        metadata = const {};

  const EditResult.success({
    required this.outputPath,
    this.creditsUsed = 0,
    this.duration,
    this.metadata = const {},
  })  : ok = true,
        error = null;
}

/// What an operation actually returns, which decides what may be done to it.
///
/// The billing gate used to assume every successful result was a picture and
/// ran the Free watermark over it. That was true when the only operations were
/// picture operations. It stopped being true the moment a tool could return the
/// text it read: the watermark decodes its input as an image, so a `.txt` result
/// made it return null, and the gate turned a successful read into
/// "Unable to apply the Free watermark." The user lost the text, and the tool
/// never worked for a Free user at all.
extension EditOpOutput on EditOp {
  /// Returns a document, not a picture.
  bool get producesText => this == EditOp.readLabel;

  /// Whether the Free watermark can be drawn on the result.
  ///
  /// Only a picture can carry branding. A read result is a text file, so
  /// decoding it as an image fails — which is why this has to be asked rather
  /// than assumed.
  bool get canWatermark => !producesText;
}

class HistoryItem {
  final String id;
  final String inputPath;
  final String outputPath;
  final EditOp op;
  final DateTime timestamp;

  const HistoryItem({
    required this.id,
    required this.inputPath,
    required this.outputPath,
    required this.op,
    required this.timestamp,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'input': inputPath,
        'output': outputPath,
        'op': op.name,
        'ts': timestamp.toIso8601String(),
      };

  factory HistoryItem.fromMap(Map<dynamic, dynamic> m) => HistoryItem(
        id: m['id'] as String? ?? '',
        inputPath: m['input'] as String? ?? '',
        outputPath: m['output'] as String? ?? '',
        op: EditOp.values.firstWhere(
          (e) => e.name == m['op'],
          orElse: () => EditOp.removeBg,
        ),
        timestamp:
            DateTime.tryParse(m['ts'] as String? ?? '') ?? DateTime.now(),
      );
}
