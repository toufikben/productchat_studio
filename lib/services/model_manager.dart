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
    'real_esrgan_x4.onnx': ModelSpec.realEsrgan,
    'modnet.onnx': ModelSpec.modnet,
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
      'removeBgPrecise',
      'studioShadow',
      'studioRelight',
      'harmonize',
      'portraitBlur',
    ],
    minRamMb: 4096,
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
    featureIds: [
      'removeObject',
      'removeText',
      'ghostMannequin',
      'extendCanvas',
    ],
    corePack: true,
  );

  /// Faithful-but-detailed upscaling.
  static const realEsrgan = ModelSpec(
    id: 'real_esrgan',
    displayName: 'Detail upscale',
    url: AppConstants.modelRealEsrganUrl,
    fileName: 'real_esrgan_x4.onnx',
    sha256: AppConstants.modelRealEsrganSha256,
    sizeBytes: 67051616,
    runtime: ModelRuntime.onnx,
    pack: ModelPack.detail,
    featureIds: ['upscaleDetailed', 'autoEnhance'],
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
    featureIds: ['removeBgFast', 'removeBgPreview'],
    corePack: true,
  );

  /// Every known artifact.
  static Iterable<ModelSpec> get all => _byFileName.values;

  /// Every artifact in a pack, ordered core-first and then cheapest-first.
  static List<ModelSpec> forPack(ModelPack pack) => all
      .where((m) => m.pack == pack)
      .toList(growable: false)
    ..sort((a, b) {
      if (a.corePack == b.corePack) return a.sizeBytes.compareTo(b.sizeBytes);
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
}

/// Which native runtime executes an artifact.
enum ModelRuntime {
  /// ONNX Runtime via the existing Kotlin bridges (minSdk 24).
  onnx,

  /// LiteRT `CompiledModel` over a `.tflite` graph (minSdk 24 for this path).
  litertTflite,
}

/// A user-visible bundle of models. The UI groups by pack; the user never sees
/// a file name, a runtime or a SHA-256.
enum ModelPack { cutAndClean, lightAndDepth, detail, text }

class ModelManager {
  // Aliases for the catalogue, which lives on [ModelSpec]. Kept so existing
  // call sites (`ModelManager.migan`, `ModelManager.forFeature`) keep working.
  static const birefnet = ModelSpec.birefnet;
  static const migan = ModelSpec.migan;
  static const realEsrgan = ModelSpec.realEsrgan;
  static const modnet = ModelSpec.modnet;

  static Iterable<ModelSpec> get all => ModelSpec.all;
  static List<ModelSpec> forPack(ModelPack pack) => ModelSpec.forPack(pack);
  static List<ModelSpec> forFeature(String featureId) =>
      ModelSpec.forFeature(featureId);
  static ModelSpec? specFor(String fileName) => ModelSpec.specFor(fileName);
  static int packSizeBytes(ModelPack pack) => ModelSpec.packSizeBytes(pack);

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

  Future<void> deleteModel(String name) async =>
      delete(specFor(name) ??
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
    final name = modelKey is ModelSpec
        ? modelKey.fileName
        : modelKey.toString();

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
        onProgress: onProgress == null
            ? null
            : (p) => onProgress(spec, p),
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
