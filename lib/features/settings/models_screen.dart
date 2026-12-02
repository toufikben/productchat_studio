import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme.dart';
import '../../services/model_manager.dart';
import '../../widgets/app_widgets.dart';

/// Download state of a single artifact.
enum ModelState { notDownloaded, downloading, verifying, ready, failed }

class ModelCenterState {
  /// Keyed by [ModelSpec.fileName].
  final Map<String, ModelState> states;
  final Map<String, double> progress;
  final Map<String, String> errors;

  const ModelCenterState({
    this.states = const {},
    this.progress = const {},
    this.errors = const {},
  });

  ModelCenterState copyWith({
    Map<String, ModelState>? states,
    Map<String, double>? progress,
    Map<String, String>? errors,
  }) =>
      ModelCenterState(
        states: states ?? this.states,
        progress: progress ?? this.progress,
        errors: errors ?? this.errors,
      );

  /// Ready state for an artifact.
  ModelState stateOf(ModelSpec s) =>
      states[s.fileName] ?? ModelState.notDownloaded;

  /// How many artifacts of this pack are usable.
  int readyIn(ModelPack pack) => ModelSpec.forPack(pack)
      .where((s) => stateOf(s) == ModelState.ready)
      .length;

  /// Total artifacts in this pack.
  int totalIn(ModelPack pack) => ModelSpec.forPack(pack).length;

  /// True only when every artifact of the pack is verified and present, which
  /// is the only condition under which the pack's features are all usable.
  bool packComplete(ModelPack pack) => readyIn(pack) == totalIn(pack);

  bool isBusy(ModelPack pack) => ModelSpec.forPack(pack).any((s) {
        final st = stateOf(s);
        return st == ModelState.downloading || st == ModelState.verifying;
      });
}

/// Drives every model download in the app.
///
/// Before this rewrite the screen kept its own `Dio` instance, its own
/// `kModels` list and its own SHA-256 check, entirely separate from
/// `ModelManager`. The two lists disagreed (the screen still offered LaMa,
/// which nothing could load) and the screen could not resume a partial
/// download. It now delegates every byte to [ModelManager]; there is one
/// download path, one checksum policy, one place to add a model.
class ModelCenter extends StateNotifier<ModelCenterState> {
  ModelCenter({ModelManager? models})
      : _models = models ?? ModelManager(),
        super(const ModelCenterState()) {
    _scan();
  }

  final ModelManager _models;
  bool _disposed = false;

  Future<void> _scan() async {
    final states = <String, ModelState>{};
    for (final spec in ModelSpec.all) {
      states[spec.fileName] = await _models.isReady(spec)
          ? ModelState.ready
          : ModelState.notDownloaded;
    }
    if (_disposed) return;
    state = state.copyWith(states: states);
  }

  /// Refreshes state from disk. Called when the screen is shown again.
  Future<void> refresh() => _scan();

  Future<void> download(ModelSpec spec) async {
    if (_disposed) return;
    if (state.stateOf(spec) == ModelState.downloading) return;

    _update(spec.fileName, ModelState.downloading, 0);
    try {
      await _models.download(
        spec.fileName,
        onProgress: (p) {
          if (_disposed) return;
          _update(spec.fileName, ModelState.downloading, p.clamp(0.0, 1.0));
        },
      );
      if (_disposed) return;
      _update(spec.fileName, ModelState.ready, 1);
    } catch (e) {
      if (_disposed) return;
      _update(spec.fileName, ModelState.failed, 0, error: _friendly(e));
    }
  }

  /// Downloads a whole pack in dependency-free order. Failure of one artifact
  /// stops the loop so the user sees the real cause instead of a cascade.
  Future<void> downloadPack(ModelPack pack) async {
    for (final spec in ModelSpec.forPack(pack)) {
      if (_disposed) return;
      if (state.stateOf(spec) == ModelState.ready) continue;
      await download(spec);
      if (state.stateOf(spec) != ModelState.ready) return;
    }
  }

  Future<void> delete(ModelSpec spec) async {
    await _models.delete(spec);
    if (_disposed) return;
    _update(spec.fileName, ModelState.notDownloaded, 0);
  }

  /// Percent of a pack already on disk, for the pack-level progress bar.
  Future<double> packDownloadedFraction(ModelPack pack) async {
    final total = ModelManager.packSizeBytes(pack);
    if (total == 0) return 0;
    final remaining = await _models.packRemainingBytes(pack);
    return ((total - remaining) / total).clamp(0.0, 1.0);
  }

  /// Turns a raw exception into a sentence a shopper can act on.
  static String _friendly(Object e) {
    if (e is ModelUnavailable) return e.reason;
    if (e is StateError) {
      final m = e.message;
      if (m.contains('SHA-256')) {
        return 'The download was corrupted. Tap Download to try again.';
      }
      return m;
    }
    return 'Download failed. Check your connection and try again.';
  }

  void _update(String fileName, ModelState s, double p, {String? error}) {
    final states = Map<String, ModelState>.from(state.states);
    final progress = Map<String, double>.from(state.progress);
    final errors = Map<String, String>.from(state.errors);
    states[fileName] = s;
    progress[fileName] = p;
    if (error != null) errors[fileName] = error;
    state = state.copyWith(states: states, progress: progress, errors: errors);
  }

  @override
  void dispose() {
    _disposed = true;
    super.dispose();
  }
}

final modelCenterProvider =
    StateNotifierProvider<ModelCenter, ModelCenterState>(
  (ref) => ModelCenter(),
);

/// User-facing name and one-line purpose per pack.
///
/// The user is never shown a file, a runtime or a checksum: they choose what the
/// app *does*, and the app decides which graphs that needs.
extension ModelPackCopy on ModelPack {
  String get title => switch (this) {
        ModelPack.cutAndClean => 'Cut & Clean',
        ModelPack.lightAndDepth => 'Light & Shape',
        ModelPack.detail => 'Detail & Sharpness',
        ModelPack.text => 'Text & Detection',
      };

  String get subtitle => switch (this) {
        ModelPack.cutAndClean =>
          'Background removal, object erasing, and selecting any product by touch',
        ModelPack.lightAndDepth =>
          'Real depth, grounding shadows, studio lighting, and quality scoring',
        ModelPack.detail => 'Faithful upscaling, detail repair, and denoising',
        ModelPack.text =>
          'Read the label, erase printed text, and separate people from products',
      };

  IconData get icon => switch (this) {
        ModelPack.cutAndClean => Icons.auto_fix_high,
        ModelPack.lightAndDepth => Icons.wb_sunny_outlined,
        ModelPack.detail => Icons.hd_outlined,
        ModelPack.text => Icons.text_fields,
      };
}

class ModelsScreen extends ConsumerStatefulWidget {
  const ModelsScreen({super.key});

  @override
  ConsumerState<ModelsScreen> createState() => _ModelsScreenState();
}

class _ModelsScreenState extends ConsumerState<ModelsScreen> {
  @override
  void initState() {
    super.initState();
    // Re-read the disk on entry: a download finishing while the screen was
    // closed must show as ready, not as available.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(modelCenterProvider.notifier).refresh();
    });
  }

  @override
  Widget build(BuildContext context) {
    final state = ref.watch(modelCenterProvider);
    final notifier = ref.read(modelCenterProvider.notifier);
    final packs = ModelPack.values;

    return Scaffold(
      appBar: AppBar(title: const Text('Enhancements')),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 8, 16, 24),
        children: [
          _Header(state: state),
          const SizedBox(height: 20),
          for (final pack in packs) ...[
            _PackCard(
              pack: pack,
              state: state,
              onDownloadArtifact: (s) => notifier.download(s),
              onDownloadPack: () => notifier.downloadPack(pack),
              onDeleteArtifact: (s) => notifier.delete(s),
            ),
            const SizedBox(height: 12),
          ],
          const SizedBox(height: 8),
          Text(
            'Enhancements run on this phone. Nothing you edit is uploaded.',
            textAlign: TextAlign.center,
            style: Theme.of(context).textTheme.labelSmall,
          ),
        ],
      ),
    );
  }
}

class _Header extends StatelessWidget {
  final ModelCenterState state;

  const _Header({required this.state});

  @override
  Widget build(BuildContext context) {
    final all = ModelSpec.all.toList(growable: false);
    final ready = all.where((s) => state.stateOf(s) == ModelState.ready).length;
    final remaining = all
        .where((s) => state.stateOf(s) != ModelState.ready)
        .fold<int>(0, (sum, s) => sum + s.sizeBytes);
    final mb = (remaining / (1024 * 1024)).round();

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [AppColors.primary, AppColors.primaryGlow],
        ),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          AppIcons.circle(Icons.memory, size: 48, color: Colors.white),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  '$ready of ${all.length} engines ready',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  remaining == 0
                      ? 'Every feature is available offline'
                      : '$mb MB left to install · download once, then offline',
                  style: const TextStyle(color: Colors.white70, fontSize: 13),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PackCard extends StatelessWidget {
  final ModelPack pack;
  final ModelCenterState state;
  final void Function(ModelSpec spec) onDownloadArtifact;
  final VoidCallback onDownloadPack;
  final void Function(ModelSpec spec) onDeleteArtifact;

  const _PackCard({
    required this.pack,
    required this.state,
    required this.onDownloadArtifact,
    required this.onDownloadPack,
    required this.onDeleteArtifact,
  });

  @override
  Widget build(BuildContext context) {
    final specs = ModelSpec.forPack(pack);
    final ready = state.readyIn(pack);
    final total = state.totalIn(pack);
    final complete = state.packComplete(pack);
    final busy = state.isBusy(pack);
    final mb = (ModelManager.packSizeBytes(pack) / (1024 * 1024)).round();

    // Every feature the pack advertises, de-duplicated and sorted.
    final features = <String>{
      for (final s in specs) ...s.featureIds,
    };

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: complete
              ? AppColors.success.withValues(alpha: 0.4)
              : AppColors.border,
          width: complete ? 1.5 : 1,
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              AppIcons.outline(
                pack.icon,
                size: 40,
                color: complete ? AppColors.success : AppColors.primary,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Flexible(
                          child: Text(
                            pack.title,
                            style: Theme.of(context).textTheme.titleLarge,
                          ),
                        ),
                        const SizedBox(width: 8),
                        if (complete)
                          _badge('Ready', AppColors.success)
                        else if (ready > 0)
                          _badge('$ready/$total', AppColors.warning),
                      ],
                    ),
                    const SizedBox(height: 4),
                    Text(
                      pack.subtitle,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      '${features.length} features · $mb MB',
                      style: Theme.of(context).textTheme.labelSmall,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          // Per-artifact rows. Shown because a user on a small phone may want
          // only the cheap half of a pack, and because a partially failed
          // download needs a visible retry target.
          for (final spec in specs) ...[
            _ArtifactRow(
              spec: spec,
              state: state.stateOf(spec),
              progress: state.progress[spec.fileName] ?? 0,
              error: state.errors[spec.fileName],
              onDownload: () => onDownloadArtifact(spec),
              onDelete: () => onDeleteArtifact(spec),
            ),
            const SizedBox(height: 8),
          ],
          Row(
            children: [
              Expanded(
                child: FilledButton.tonal(
                  onPressed: complete || busy ? null : onDownloadPack,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppColors.primary.withValues(alpha: 0.15),
                    foregroundColor: AppColors.primary,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  child: Text(
                    complete
                        ? 'Installed'
                        : busy
                            ? 'Installing…'
                            : 'Install $mb MB',
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _badge(String text, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
        decoration: BoxDecoration(
          color: color.withValues(alpha: 0.15),
          borderRadius: BorderRadius.circular(8),
        ),
        child: Text(
          text,
          style: TextStyle(
            color: color,
            fontSize: 11,
            fontWeight: FontWeight.w600,
          ),
        ),
      );
}

class _ArtifactRow extends StatelessWidget {
  final ModelSpec spec;
  final ModelState state;
  final double progress;
  final String? error;
  final VoidCallback onDownload;
  final VoidCallback onDelete;

  const _ArtifactRow({
    required this.spec,
    required this.state,
    required this.progress,
    this.error,
    required this.onDownload,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final busy =
        state == ModelState.downloading || state == ModelState.verifying;
    final mb = (spec.sizeBytes / (1024 * 1024)).toStringAsFixed(1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Icon(
              _iconFor(state),
              size: 18,
              color: _colorFor(state),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    spec.displayName,
                    style: Theme.of(context).textTheme.bodyMedium,
                  ),
                  Text(
                    '${spec.featureIds.length} features · $mb MB',
                    style: Theme.of(context).textTheme.labelSmall,
                  ),
                ],
              ),
            ),
            if (state == ModelState.ready)
              IconButton(
                icon: const Icon(Icons.delete_outline,
                    size: 20, color: AppColors.danger),
                tooltip: 'Remove ${spec.displayName}',
                onPressed: onDelete,
              )
            else if (!busy)
              TextButton(
                onPressed: onDownload,
                child: Text(
                  state == ModelState.failed ? 'Retry' : 'Install',
                  style: const TextStyle(fontSize: 13),
                ),
              ),
          ],
        ),
        if (busy || state == ModelState.failed) ...[
          const SizedBox(height: 4),
          ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: LinearProgressIndicator(
              value: state == ModelState.verifying ? null : progress,
              minHeight: 4,
              backgroundColor: AppColors.surfaceAlt,
              valueColor: AlwaysStoppedAnimation(
                state == ModelState.verifying
                    ? AppColors.warning
                    : AppColors.primary,
              ),
            ),
          ),
          if (state == ModelState.failed)
            Padding(
              padding: const EdgeInsets.only(top: 4),
              child: Text(
                error ?? 'Download failed',
                style: Theme.of(context)
                    .textTheme
                    .labelSmall
                    ?.copyWith(color: AppColors.danger),
              ),
            ),
        ],
      ],
    );
  }

  static IconData _iconFor(ModelState s) => switch (s) {
        ModelState.ready => Icons.check_circle,
        ModelState.downloading => Icons.downloading,
        ModelState.verifying => Icons.verified_outlined,
        ModelState.failed => Icons.error_outline,
        ModelState.notDownloaded => Icons.cloud_download_outlined,
      };

  static Color _colorFor(ModelState s) => switch (s) {
        ModelState.ready => AppColors.success,
        ModelState.failed => AppColors.danger,
        ModelState.verifying => AppColors.warning,
        _ => AppColors.primary,
      };
}
