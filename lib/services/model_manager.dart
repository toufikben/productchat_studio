// ignore_for_file: avoid_slow_async_io

import 'dart:async';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';

import '../core/constants.dart';

class ModelSpec {
  /// Stable id used by feature code and by the Models screen.
  final String id;

  /// Human-facing name. Never shown before the pack is actually usable.
  final String displayName;

  final String url;
  final String fileName;
  final String sha256;

  /// Exact byte length of the artifact. Used for the download progress bar and
  /// for a cheap size sanity check before the SHA-256 pass.
  final int sizeBytes;

  /// Which on-device runtime executes this artifact.
  final ModelRuntime runtime;

  /// Which user-visible pack this artifact belongs to. The UI groups by pack,
  /// never by file.
  final ModelPack pack;

  /// The user-visible feature ids this artifact serves. This is the field that
  /// lets the Models screen say "serves 6 features" instead of "114 MB file",
  /// and lets the test suite assert that every advertised feature has an
  /// artifact behind it.
  final List<String> featureIds;

  /// Minimum total device RAM for this artifact to be offered.
  final int minRamMb;

  /// True when this artifact is part of the pack downloaded on first launch.
  final bool corePack;

  const ModelSpec({
    required this.id,
    required this.displayName,
    required this.url,
    required this.fileName,
    required this.sha256,
    required this.sizeBytes,
    required this.runtime,
    required this.pack,
    required this.featureIds,
    this.minRamMb = 0,
    this.corePack = false,
  });

  // ─────────────────────────────────────────────────────────────────────────
  // Catalogue
  //
  // The catalogue lives on the spec type rather than on ModelManager so that
  // read-only callers (the Models screen, tests, feature gating) do not have to
  // construct a download object to ask what exists. ModelManager keeps thin
  // aliases for the download path it already exposed.
  // ─────────────────────────────────────────────────────────────────────────

  /// Every artifact, keyed by file name.
  ///
  /// One map, one source of truth. The old `_models` map and the separate
  /// `_shaFor(String)` substring matcher disagreed by construction — adding a
  /// fifth model made `_shaFor` return '' and `isCached` silently answer false
  /// forever. Everything reads from here.
  static const Map<String, ModelSpec> _byFileName = {
    'birefnet_lite_fp16.onnx': ModelSpec.birefnet,
    'migan.onnx': ModelSpec.migan,
    'modnet.onnx': ModelSpec.modnet,
    'u2netp.onnx': ModelSpec.u2net,
    // Pack A extras
    'interactive_segmentation.task': ModelSpec.magicTouch,
    'unisal_fp16.tflite': ModelSpec.unisal,
    // Pack B
    'depth_anything_v2_small_wi8_afp32.tflite': ModelSpec.depthAnything,
    'mlsd_fp16.tflite': ModelSpec.mlsd,
    'cpga_fp16.tflite': ModelSpec.cpgaLowLight,
    'yunet_fp16.tflite': ModelSpec.yuNet,
    'nima_aesthetic_fp16.tflite': ModelSpec.nimaAesthetic,
    'nima_technical_fp16.tflite': ModelSpec.nimaTechnical,
    // Pack C
    'nafnet_fp16.onnx': ModelSpec.nafNet,
    'edsr.tflite': ModelSpec.edsr,
    'realesr_general_x4v3.tflite': ModelSpec.esrganX4v3,
    // Pack D
    'ppocr_det_fp16.tflite': ModelSpec.ocrDet,
    'ppocr_rec_fp16.tflite': ModelSpec.ocrRec,
    'ppocrv5_dict.txt': ModelSpec.ocrDict,
    'selfie_multiclass_256x256.tflite': ModelSpec.selfieMulticlass,
  };

  /// Highest-quality cut-out. Serves the studio features too: shadow, relight,
  /// harmonisation and portrait blur all need the product's alpha edge.
  static const birefnet = ModelSpec(
    id: 'birefnet',
    displayName: 'Precision cut-out',
    url: AppConstants.modelBiRefNetUrl,
    fileName: 'birefnet_lite_fp16.onnx',
    sha256: AppConstants.modelBiRefNetSha256,
    sizeBytes: 114538221,
    runtime: ModelRuntime.onnx,
    pack: ModelPack.cutAndClean,
    featureIds: [
      'removeBg',
      'shadow',
      'relight',
      'portraitBlur',
      'replaceBg',
    ],
    // Measured, not guessed: the fp16 graph at 1024x1024 on the CPU EP peaks
    // at ~6.0GB PSS and was LMK-killed on an 8GB emulator (exit-info reason
    // LOW_MEMORY, run 48329649158). 4096MB advertised a floor the process
    // cannot stand on.
    minRamMb: 8192,
    corePack: true,
  );

  /// Object/text removal and canvas extension.
  static const migan = ModelSpec(
    id: 'migan',
    displayName: 'Object removal',
    url: AppConstants.modelMiganUrl,
    fileName: 'migan.onnx',
    sha256: AppConstants.modelMiganSha256,
    sizeBytes: 29546882,
    runtime: ModelRuntime.onnx,
    pack: ModelPack.cutAndClean,
    featureIds: ['inpaint', 'removeText', 'extendCanvas'],
    corePack: true,
  );

  /// Low-tier matting. 25.9MB instead of 114.5MB, so a device that cannot hold
  /// the BiRefNet session still gets a working cut-out.
  static const modnet = ModelSpec(
    id: 'modnet',
    displayName: 'Fast cut-out',
    url: AppConstants.modelModNetUrl,
    fileName: 'modnet.onnx',
    sha256: AppConstants.modelModNetSha256,
    sizeBytes: 25888640,
    runtime: ModelRuntime.onnx,
    pack: ModelPack.cutAndClean,
    featureIds: ['removeBg'],
    corePack: true,
  );

  /// Salient-object cut-out (U2Netp, 4.6MB fp32). The fast tier's primary:
  /// MODNet is portrait matting and measured degenerate (empty matte) on
  /// real product photos, while U2Netp segments the same photos cleanly
  /// (local ONNX verification + device sweep, Dec 2026).
  static const u2net = ModelSpec(
    id: 'u2netp',
    displayName: 'Product cut-out',
    url: AppConstants.modelU2NetUrl,
    fileName: 'u2netp.onnx',
    sha256: AppConstants.modelU2NetSha256,
    sizeBytes: 4574861,
    runtime: ModelRuntime.onnx,
    pack: ModelPack.cutAndClean,
    featureIds: ['removeBg', 'replaceBg'],
    minRamMb: 2048,
    corePack: true,
  );

  // ─────────────────────────────────────────────────────────────────────────
  // Pack A extras — cut & clean
  // ─────────────────────────────────────────────────────────────────────────

  /// Point-and-tap cut-out: the user taps the object and gets it away from
  /// the background. This is the answer to "select by typing" without shipping
  /// a 272MB CLIPSeg pair, and it works on objects BiRefNet's saliency misses
  /// (a bottle held in a hand, a watch on a wrist).
  ///
  /// 30.5MB for the encoder+decoder pair, 768² int8, ~30ms.
  static const magicTouch = ModelSpec(
    id: 'magic_touch',
    displayName: 'Tap to select',
    url: AppConstants.modelMagicTouchUrl,
    fileName: 'interactive_segmentation.task',
    sha256: AppConstants.modelMagicTouchSha256,
    sizeBytes: 30525312,
    runtime: ModelRuntime.litertTask,
    pack: ModelPack.cutAndClean,
    featureIds: ['tapToSelect', 'removeBg'],
    corePack: true,
  );

  /// Saliency ranking. Drives the "where is the product" crop suggestion and
  /// feeds the auto-framing rules; also a cheap second opinion that the
  /// cut-out kept the subject the user meant.
  ///
  /// 6.5MB, 3.66ms GPU — the cheapest model in the whole catalogue.
  static const unisal = ModelSpec(
    id: 'unisal',
    displayName: 'Subject finder',
    url: AppConstants.modelUniSalUrl,
    fileName: 'unisal_fp16.tflite',
    sha256: AppConstants.modelUniSalSha256,
    sizeBytes: 6532768,
    runtime: ModelRuntime.litertTflite,
    pack: ModelPack.cutAndClean,
    featureIds: ['autoFrame'],
  );

  // ─────────────────────────────────────────────────────────────────────────
  // Pack B — light & depth
  // ─────────────────────────────────────────────────────────────────────────

  /// Metric monocular depth. One graph serves four visible features: portrait
  /// bokeh that respects the product's real silhouette, the depth-aware
  /// shadow, the relight pass, and the "3D tilt" preview.
  ///
  /// wi8_afp32 (27.7MB) rather than the 99.5MB fp16 export: int8 weights with
  /// fp32 activations keep the depth values metric, and it is what makes the
  /// pack worth downloading on a mid-range phone.
  ///
  /// Requires `GpuOptions(enforce_f32=True)`; without it the delegate computes
  /// in FP16 and the depth map comes back with banding.
  static const depthAnything = ModelSpec(
    id: 'depth_anything',
    displayName: 'Depth engine',
    url: AppConstants.modelDepthAnythingUrl,
    fileName: 'depth_anything_v2_small_wi8_afp32.tflite',
    sha256: AppConstants.modelDepthAnythingSha256,
    sizeBytes: 27733680,
    runtime: ModelRuntime.litertTflite,
    pack: ModelPack.lightAndDepth,
    featureIds: ['portraitBlur', 'shadow', 'relight', 'autoFrame'],
    corePack: true,
  );

  /// Straight-line detection. Detects the product's edges and the horizon so
  /// the auto-straighten and the perspective-correction feature have real
  /// geometry instead of a guessed angle.
  ///
  /// 1.4MB, 6.17ms GPU, correlation 0.997 against the reference output.
  static const mlsd = ModelSpec(
    id: 'mlsd',
    displayName: 'Edge & horizon',
    url: AppConstants.modelMlsdUrl,
    fileName: 'mlsd_fp16.tflite',
    sha256: AppConstants.modelMlsdSha256,
    sizeBytes: 1389952,
    runtime: ModelRuntime.litertTflite,
    pack: ModelPack.lightAndDepth,
    featureIds: ['autoStraighten', 'perspectiveFix'],
  );

  /// Low-light rescue. Lifts a photo shot in a dim room before anything else
  /// touches it, which matters because every later stage amplifies noise.
  ///
  /// 94KB — 0.09MB for a feature competitors put behind a subscription.
  static const cpgaLowLight = ModelSpec(
    id: 'cpga_lowlight',
    displayName: 'Low-light rescue',
    url: AppConstants.modelCpgaLowLightUrl,
    fileName: 'cpga_fp16.tflite',
    sha256: AppConstants.modelCpgaLowLightSha256,
    sizeBytes: 93820,
    runtime: ModelRuntime.litertTflite,
    pack: ModelPack.lightAndDepth,
    featureIds: ['lowLight'],
  );

  /// Face detection. The anchor for every portrait feature: which face to
  /// brighten, where the beauty pass applies, and whether a shot is a product
  /// photo or a person wearing it.
  ///
  /// 256KB, 320×320.
  ///
  /// It declares only `faceBrighten`. It used to declare `portraitBlur` too,
  /// which was wrong: the portrait blur is driven by the depth map, so the
  /// model list said this 256KB file was needed for a blur it never touched,
  /// and downloading it changed nothing. `forFeature` is what decides which
  /// pack a tool asks the user to download, so a false claim there costs the
  /// user a download for no feature.
  static const yuNet = ModelSpec(
    id: 'yunet',
    displayName: 'Face finder',
    url: AppConstants.modelYuNetUrl,
    fileName: 'yunet_fp16.tflite',
    sha256: AppConstants.modelYuNetSha256,
    sizeBytes: 256228,
    runtime: ModelRuntime.litertTflite,
    pack: ModelPack.lightAndDepth,
    featureIds: ['faceBrighten'],
  );

  /// Aesthetic score. Ranks the candidate framings the app can produce, so
  /// "auto enhance" returns the best-looking result rather than the only one.
  ///
  /// 6.4MB each; the pair costs 12.9MB and replaces a subjective guess with a
  /// measurable one.
  static const nimaAesthetic = ModelSpec(
    id: 'nima_aesthetic',
    displayName: 'Composition score',
    url: AppConstants.modelNimaAestheticUrl,
    fileName: 'nima_aesthetic_fp16.tflite',
    sha256: AppConstants.modelNimaAestheticSha256,
    sizeBytes: 6448632,
    runtime: ModelRuntime.litertTflite,
    pack: ModelPack.lightAndDepth,
    featureIds: ['qualityCheck'],
  );

  static const nimaTechnical = ModelSpec(
    id: 'nima_technical',
    displayName: 'Quality score',
    url: AppConstants.modelNimaTechnicalUrl,
    fileName: 'nima_technical_fp16.tflite',
    sha256: AppConstants.modelNimaTechnicalSha256,
    sizeBytes: 6449632,
    runtime: ModelRuntime.litertTflite,
    pack: ModelPack.lightAndDepth,
    featureIds: ['qualityCheck'],
  );

  // ─────────────────────────────────────────────────────────────────────────
  // Pack C — detail
  // ─────────────────────────────────────────────────────────────────────────

  /// Motion-deblur and denoise in one graph. NAFNet-GoPro restores a photo
  /// taken one-handed, which is the common case for a seller photographing a
  /// product on a table.
  ///
  /// ONNX form of the litert-community weights (75.8MB fp32 graph): the
  /// tflite form explodes into confetti on dark HDR tiles under Android
  /// LiteRT 2.4.1 (GPU and CPU, ARM and x86_64 — measured Dec 2026) while
  /// the same weights are sane under desktop LiteRT and ORT. ORT CPU
  /// kernels keep the LayerNorm activations in fp32 range on those tiles.
  static const nafNet = ModelSpec(
    id: 'nafnet',
    displayName: 'Sharpen & steady',
    url: AppConstants.modelNafNetUrl,
    fileName: 'nafnet_fp16.onnx',
    sha256: AppConstants.modelNafNetSha256,
    sizeBytes: 75757684,
    runtime: ModelRuntime.onnx,
    pack: ModelPack.detail,
    featureIds: ['deblur'],
  );

  /// Faithful 4x upscale. Adds pixels without inventing detail, which is what
  /// a product listing legally needs: the item must look like the item.
  ///
  /// 7.7MB — a tenth of the ONNX EDSR it replaces in this role.
  static const edsr = ModelSpec(
    id: 'edsr',
    displayName: 'True upscale',
    url: AppConstants.modelEdsrUrl,
    fileName: 'edsr.tflite',
    sha256: AppConstants.modelEdsrSha256,
    sizeBytes: 7714836,
    runtime: ModelRuntime.litertTflite,
    pack: ModelPack.detail,
    featureIds: ['upscaleFaithful'],
  );

  /// Detail-inventing 4x upscale. The pair exists because these are different
  /// promises: ESRGAN makes a small photo look sharp, EDSR keeps it honest.
  /// Offering only one of them forces the user into the wrong one half the
  /// time.
  ///
  /// 3.5MB, 12.3ms GPU.
  static const esrganX4v3 = ModelSpec(
    id: 'esrgan_x4v3',
    displayName: 'Crisp upscale',
    url: AppConstants.modelEsrganX4v3Url,
    fileName: 'realesr_general_x4v3.tflite',
    sha256: AppConstants.modelEsrganX4v3Sha256,
    sizeBytes: 3549456,
    runtime: ModelRuntime.litertTflite,
    pack: ModelPack.detail,
    featureIds: ['upscaleCrisp'],
  );

  // ─────────────────────────────────────────────────────────────────────────
  // Pack D — text
  // ─────────────────────────────────────────────────────────────────────────

  /// Text detection: finds the words, the recognition graph reads them.
  /// Together they power label reading, searchable exports and text removal.
  ///
  /// Split into two artifacts because that is how PP-OCR ships and because
  /// detection alone is enough for "find and erase the label".
  static const ocrDet = ModelSpec(
    id: 'ocr_det',
    displayName: 'Text finder',
    url: AppConstants.modelOcrDetUrl,
    fileName: 'ppocr_det_fp16.tflite',
    sha256: AppConstants.modelOcrDetSha256,
    sizeBytes: 10094464,
    runtime: ModelRuntime.litertTflite,
    pack: ModelPack.text,
    featureIds: ['readLabel', 'removeText', 'searchableExport'],
    corePack: true,
  );

  /// Text recognition. fp16 rather than the 32.9MB fp32 export: same accuracy
  /// at half the download, and this runs on the GPU path anyway.
  static const ocrRec = ModelSpec(
    id: 'ocr_rec',
    displayName: 'Text reader',
    url: AppConstants.modelOcrRecUrl,
    fileName: 'ppocr_rec_fp16.tflite',
    sha256: AppConstants.modelOcrRecSha256,
    sizeBytes: 17173552,
    runtime: ModelRuntime.litertTflite,
    pack: ModelPack.text,
    featureIds: ['readLabel', 'searchableExport'],
    corePack: true,
  );

  /// The recogniser's alphabet, fetched beside it.
  ///
  /// Modelled as a catalogue entry rather than a Flutter asset for one reason:
  /// it must be able to change without shipping a new app. The recogniser emits
  /// indices into this file, so the two are version-locked, and a dictionary
  /// shipped in the APK would silently decode a future graph's indices into the
  /// wrong characters. Its size is its download cost: 74KB.
  static const ocrDict = ModelSpec(
    id: 'ocr_dict',
    displayName: 'Text alphabet',
    url: AppConstants.modelOcrDictUrl,
    fileName: 'ppocrv5_dict.txt',
    sha256: AppConstants.modelOcrDictSha256,
    sizeBytes: 74012,
    runtime: ModelRuntime.data,
    pack: ModelPack.text,
    featureIds: ['readLabel', 'searchableExport'],
    corePack: true,
  );

  /// Portrait layer separation: hair, skin, clothing, background as distinct
  /// classes rather than one foreground mask. This is what lets the app cut a
  /// person out of a scene, or relight only the skin.
  ///
  /// 16.4MB, 256×256, six classes.
  ///
  /// It does not declare `faceBrighten`, though the class list makes it look
  /// like it should. The face lift is answered by YuNet at 256KB, and a
  /// `featureIds` entry is what `forFeature` turns into a download prompt — so
  /// claiming this file as well would ask the user for 16MB to do a job that
  /// 256KB already does.
  static const selfieMulticlass = ModelSpec(
    id: 'selfie_multiclass',
    displayName: 'Portrait layers',
    url: AppConstants.modelSelfieMulticlassUrl,
    fileName: 'selfie_multiclass_256x256.tflite',
    sha256: AppConstants.modelSelfieMulticlassSha256,
    sizeBytes: 16371837,
    runtime: ModelRuntime.litertTflite,
    pack: ModelPack.text,
    featureIds: ['portraitCutout', 'beautyLight'],
  );

  /// Every known artifact.
  static Iterable<ModelSpec> get all => _byFileName.values;

  /// Every artifact in a pack, ordered core-first and then cheapest-first.
  static List<ModelSpec> forPack(ModelPack pack) =>
      all.where((m) => m.pack == pack).toList(growable: false)
        ..sort((a, b) {
          if (a.corePack == b.corePack) {
            return a.sizeBytes.compareTo(b.sizeBytes);
          }
          return a.corePack ? -1 : 1;
        });

  /// The artifacts a feature depends on. Empty means the feature is
  /// deterministic and needs no download at all.
  static List<ModelSpec> forFeature(String featureId) => all
      .where((m) => m.featureIds.contains(featureId))
      .toList(growable: false);

  /// Resolves a file name to its spec, or null when the name is unknown.
  static ModelSpec? specFor(String fileName) => _byFileName[fileName];

  /// Total bytes of every artifact in a pack, for the "this pack is N MB" line.
  static int packSizeBytes(ModelPack pack) =>
      forPack(pack).fold(0, (sum, m) => sum + m.sizeBytes);

  /// Every feature id the catalogue can serve. The Models screen and the test
  /// suite both ask this question: the screen to print "N features" without
  /// hardcoding a count, the suite to assert that no feature is advertised
  /// without an artifact behind it.
  static Set<String> get allFeatureIds =>
      {for (final m in all) ...m.featureIds};

  /// The pack that owns a feature, or null when the feature is deterministic.
  static ModelPack? packForFeature(String featureId) {
    for (final m in all) {
      if (m.featureIds.contains(featureId)) return m.pack;
    }
    return null;
  }

  /// The pack whose title matches [title], or null.
  ///
  /// `MODEL_NOT_READY` failures name the pack as a human title ("Cut & Clean"),
  /// which is the only name a service may use: the UI translates the sentence
  /// around it, and a file name would leak the runtime into a user-facing
  /// string. This is the reverse lookup that turns that title back into a pack
  /// the gate can install, so the repair action and the message cannot drift.
  static ModelPack? packForTitle(String title) {
    final wanted = title.trim().toLowerCase();
    for (final pack in ModelPack.values) {
      if (pack.title.toLowerCase() == wanted) return pack;
    }
    return null;
  }
}

/// Which native runtime executes an artifact.
enum ModelRuntime {
  /// ONNX Runtime via the existing Kotlin bridges (minSdk 24).
  onnx,

  /// LiteRT `CompiledModel` over a `.tflite` graph (minSdk 24 for this path).
  litertTflite,

  /// A MediaPipe `.task` bundle (a zip of `.tflite` graphs plus metadata).
  /// Kept distinct from [litertTflite] because it is unpacked rather than
  /// compiled directly.
  litertTask,

  /// A file the runtime reads rather than executes — a vocabulary, a label map.
  ///
  /// It belongs in the catalogue because it has the same three properties that
  /// matter to a download: a URL, a size the user pays for, and a checksum that
  /// decides whether it is usable. It is not a graph, so nothing compiles it.
  data,
}

/// A user-visible bundle of models. The UI groups by pack; the user never sees
/// a file name, a runtime or a SHA-256.
enum ModelPack {
  cutAndClean('Cut & Clean'),
  lightAndDepth('Light & Shape'),
  detail('Detail & Sharpness'),
  text('Text & Detection');

  const ModelPack(this.title);

  /// What the pack is called wherever the user has to choose or be told about
  /// one — the Models screen, and a failure that needs a download.
  ///
  /// On the enum rather than in the screen because the error path needs it too:
  /// telling a user "MODEL_NOT_READY" and telling them "download Light & Shape"
  /// are the same event, and two copies of the name would eventually disagree.
  final String title;
}

class ModelManager {
  // Aliases for the catalogue, which lives on [ModelSpec]. Kept so existing
  // call sites (`ModelManager.migan`, `ModelManager.forFeature`) keep working.
  static const birefnet = ModelSpec.birefnet;
  static const migan = ModelSpec.migan;
  static const modnet = ModelSpec.modnet;
  static const u2net = ModelSpec.u2net;
  static const magicTouch = ModelSpec.magicTouch;
  static const unisal = ModelSpec.unisal;
  static const depthAnything = ModelSpec.depthAnything;
  static const mlsd = ModelSpec.mlsd;
  static const cpgaLowLight = ModelSpec.cpgaLowLight;
  static const yuNet = ModelSpec.yuNet;
  static const nimaAesthetic = ModelSpec.nimaAesthetic;
  static const nimaTechnical = ModelSpec.nimaTechnical;
  static const nafNet = ModelSpec.nafNet;
  static const edsr = ModelSpec.edsr;
  static const esrganX4v3 = ModelSpec.esrganX4v3;
  static const ocrDet = ModelSpec.ocrDet;
  static const ocrRec = ModelSpec.ocrRec;
  static const selfieMulticlass = ModelSpec.selfieMulticlass;

  static Iterable<ModelSpec> get all => ModelSpec.all;
  static List<ModelSpec> forPack(ModelPack pack) => ModelSpec.forPack(pack);
  static List<ModelSpec> forFeature(String featureId) =>
      ModelSpec.forFeature(featureId);
  static ModelSpec? specFor(String fileName) => ModelSpec.specFor(fileName);
  static int packSizeBytes(ModelPack pack) => ModelSpec.packSizeBytes(pack);
  static Set<String> get allFeatureIds => ModelSpec.allFeatureIds;
  static ModelPack? packForFeature(String f) => ModelSpec.packForFeature(f);

  /// The artifacts a feature needs, by file name. Used for `_shaFor`.
  static final Map<String, String> _shaByName = {
    for (final m in ModelSpec.all) m.fileName: m.sha256,
  };

  final Dio _dio;
  final Future<Directory> Function()? _directoryProvider;

  ModelManager({Dio? dio, Future<Directory> Function()? directoryProvider})
      : _dio = dio ??
            Dio(BaseOptions(
                receiveTimeout: const Duration(minutes: 15),
                connectTimeout: const Duration(seconds: 30))),
        _directoryProvider = directoryProvider;

  Future<Directory> _modelsDir() async {
    final dir =
        await (_directoryProvider?.call() ?? getApplicationSupportDirectory());
    final models = Directory('${dir.path}/models');
    if (!await models.exists()) await models.create(recursive: true);
    return models;
  }

  Future<File> modelFile(ModelSpec model) async {
    final dir = await _modelsDir();
    return File('${dir.path}/${model.fileName}');
  }

  Future<bool> isReady(ModelSpec model) async {
    final file = await modelFile(model);
    if (!await file.exists()) return false;
    final expected = model.sha256;
    if (expected.isEmpty) return false;
    return _verifySha256(file, expected);
  }

  Future<File> download(String name,
      {void Function(double)? onProgress, CancelToken? cancelToken}) async {
    final dir = await _modelsDir();
    final target = File('${dir.path}/$name');
    final part = File('${dir.path}/$name.part');
    final spec = specFor(name);
    if (spec == null) {
      throw StateError('Unknown model: $name');
    }
    if (await target.exists()) {
      final expected = spec.sha256;
      if (expected.isNotEmpty && await _verifySha256(target, expected)) {
        onProgress?.call(1.0);
        return target;
      }
      await target.delete();
    }
    final url = spec.url;
    if (url.isEmpty) throw StateError('Model has no URL: $name');
    var startByte = await part.exists() ? await part.length() : 0;
    var response = await _dio.get<ResponseBody>(url,
        options: Options(
            responseType: ResponseType.stream,
            headers: startByte > 0 ? {'Range': 'bytes=$startByte-'} : null),
        cancelToken: cancelToken);
    if (startByte > 0 && response.statusCode == HttpStatus.ok) {
      await part.delete();
      startByte = 0;
      response = await _dio.get<ResponseBody>(url,
          options: Options(responseType: ResponseType.stream),
          cancelToken: cancelToken);
    }
    final totalBytes =
        int.tryParse(response.headers.value('content-length') ?? '') ?? 0;
    final sink =
        part.openWrite(mode: startByte > 0 ? FileMode.append : FileMode.write);
    var received = startByte;
    try {
      await for (final chunk in response.data!.stream) {
        sink.add(chunk);
        received += chunk.length;
        if (totalBytes > 0) {
          onProgress?.call(received / (totalBytes + startByte));
        }
      }
      await sink.close();
    } catch (_) {
      await sink.close();
      rethrow;
    }
    final expectedSha = spec.sha256;
    if (expectedSha.isEmpty || !await _verifySha256(part, expectedSha)) {
      await part.delete();
      throw StateError('SHA-256 mismatch for $name');
    }
    if (await target.exists()) await target.delete();
    await part.rename(target.path);
    onProgress?.call(1.0);
    return target;
  }

  String _shaFor(String name) => _shaByName[name] ?? '';

  Future<bool> _verifySha256(File file, String expected) async {
    try {
      final digest = await sha256.bind(file.openRead()).first;
      return digest.toString().toLowerCase() == expected.toLowerCase();
    } catch (_) {
      return false;
    }
  }

  Future<bool> isCached(String name) async {
    final expected = _shaFor(name);

    final file = File(
      '${(await _modelsDir()).path}/$name',
    );

    if (!await file.exists()) return false;

    if (await file.length() <= 0) return false;

    if (expected.isEmpty) return false;
    return _verifySha256(file, expected);
  }

  Future<Map<String, bool>> cacheStatus() async =>
      {for (final n in _shaByName.keys) n: await isCached(n)};

  Future<void> deleteModel(String name) async => delete(specFor(name) ??
      ModelSpec(
        id: name,
        displayName: name,
        url: '',
        fileName: name,
        sha256: '',
        sizeBytes: 0,
        runtime: ModelRuntime.onnx,
        pack: ModelPack.cutAndClean,
        featureIds: const [],
      ));

  Future<void> delete(ModelSpec model) async {
    final dir = await _modelsDir();
    final file = File('${dir.path}/${model.fileName}');
    final part = File('${dir.path}/${model.fileName}.part');
    if (await file.exists()) await file.delete();
    if (await part.exists()) await part.delete();
  }

  Future<void> clearAll() async {
    final dir = await _modelsDir();
    if (await dir.exists()) await dir.delete(recursive: true);
  }

  Future<String?> readyPath(Object modelKey) async {
    final name =
        modelKey is ModelSpec ? modelKey.fileName : modelKey.toString();

    final file = File(
      '${(await _modelsDir()).path}/$name',
    );

    if (!await file.exists()) return null;

    if (await file.length() <= 0) return null;

    final expected = _shaFor(name);

    if (expected.isNotEmpty) {
      final valid = await _verifySha256(
        file,
        expected,
      );

      if (!valid) {
        try {
          await file.delete();
        } catch (_) {}

        return null;
      }
    }

    return file.path;
  }

  // ───────────────────────────────────────────────────────────────────────────
  // Silent pack delivery
  //
  // The user never picks a model. Feature code asks for a feature; this makes
  // sure the artifact behind it exists before the feature runs. On a device that
  // cannot hold it, the caller gets a typed exception it can turn into a clear
  // message instead of a crash or a silent no-op.
  // ───────────────────────────────────────────────────────────────────────────

  /// Ensures every artifact [featureId] needs is present and verified.
  ///
  /// Returns the ready artifacts (empty when the feature is deterministic).
  /// Throws [ModelUnavailable] when the device cannot hold an artifact, and
  /// rethrows download/verification failures unchanged.
  Future<List<ModelSpec>> ensureForFeature(
    String featureId, {
    required int deviceRamMb,
    void Function(ModelSpec spec, double progress)? onProgress,
  }) async {
    final specs = ModelSpec.forFeature(featureId);
    if (specs.isEmpty) return const [];

    for (final spec in specs) {
      if (spec.minRamMb > 0 && deviceRamMb < spec.minRamMb) {
        throw ModelUnavailable(
          spec: spec,
          reason: 'This device has ${deviceRamMb}MB RAM; '
              '${spec.displayName} needs ${spec.minRamMb}MB.',
        );
      }
    }

    final ready = <ModelSpec>[];
    for (final spec in specs) {
      if (await isReady(spec)) {
        ready.add(spec);
        continue;
      }
      await download(
        spec.fileName,
        onProgress: onProgress == null ? null : (p) => onProgress(spec, p),
      );
      ready.add(spec);
    }
    return ready;
  }

  /// Ensures a whole pack is present. Used by the first-run core-pack fetch.
  Future<void> ensurePack(
    ModelPack pack, {
    void Function(ModelSpec spec, double progress)? onProgress,
  }) async {
    for (final spec in ModelSpec.forPack(pack)) {
      if (await isReady(spec)) continue;
      await download(
        spec.fileName,
        onProgress: onProgress == null ? null : (p) => onProgress(spec, p),
      );
    }
  }

  /// Bytes of a pack that are not on disk yet.
  Future<int> packRemainingBytes(ModelPack pack) async {
    var total = 0;
    for (final spec in ModelSpec.forPack(pack)) {
      if (!await isReady(spec)) total += spec.sizeBytes;
    }
    return total;
  }
}

/// Thrown when a model exists but this device cannot run it.
class ModelUnavailable implements Exception {
  final ModelSpec spec;
  final String reason;

  const ModelUnavailable({required this.spec, required this.reason});

  @override
  String toString() => 'ModelUnavailable(${spec.id}): $reason';
}
