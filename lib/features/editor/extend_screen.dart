import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image/image.dart' as img;

import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/edit_request.dart';
import '../../services/ai/canvas_extend_service.dart';
import '../../services/error_l10n.dart';
import '../../services/operation_gate.dart';

/// Grows the frame around a photo to fit a shape it was not shot in.
///
/// ## The problem this solves
///
/// A seller photographs a bottle straight on and gets a tall image. The
/// marketplace wants square, or the story wants 9:16. The two options without
/// this screen are to crop - which cuts the top off the bottle - or to give up
/// and shoot again. Every competitor solves it by generating the margin, and it
/// is one of the few features people switch apps for.
///
/// ## Why the preview shows the margins as bands
///
/// The percentage of the result that is model output is a fact the seller
/// should have before they tap, not after. A square photo extended to 9:16 is
/// nearly half generated content, and the screen says so in those terms rather
/// than presenting the result as a photograph.
///
/// ## Why the shape is chosen before the photo is processed
///
/// Rendering every ratio to show a comparison would run the inpainting graph
/// four times per tap. The plan is pure arithmetic, so the framed preview is
/// drawn from it and only the chosen ratio costs a graph run.
class ExtendScreen extends ConsumerStatefulWidget {
  const ExtendScreen({super.key, required this.imagePath});

  final String imagePath;

  @override
  ConsumerState<ExtendScreen> createState() => _ExtendScreenState();
}

class _ExtendScreenState extends ConsumerState<ExtendScreen> {
  String _choice = 'square';
  int _width = 0;
  int _height = 0;
  bool _busy = false;
  String? _errorToken;

  @override
  void initState() {
    super.initState();
    _readSize();
  }

  /// Reads the photo's own size so the plans can be real rather than indicative.
  Future<void> _readSize() async {
    final decoded = img.decodeImage(await File(widget.imagePath).readAsBytes());
    if (!mounted || decoded == null) return;
    setState(() {
      _width = decoded.width;
      _height = decoded.height;
    });
  }

  double get _aspect => CanvasExtendService.aspects[_choice] ?? 1.0;

  Future<void> _apply() async {
    if (_busy || _width == 0) return;
    setState(() {
      _busy = true;
      _errorToken = null;
    });

    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);

    final gate = OperationGate();
    final block = gate.blockReason(EditOp.extendCanvas);
    if (block != null) {
      setState(() {
        _busy = false;
        _errorToken = block;
      });
      return;
    }

    final result = await gate.run(
      widget.imagePath,
      EditOp.extendCanvas,
      params: {'aspect': _aspect},
    );

    if (!mounted) return;
    setState(() => _busy = false);

    if (!result.ok || result.outputPath == null) {
      setState(() => _errorToken = result.error ?? 'EXTEND_FAILED');
      messenger.showSnackBar(
        SnackBar(content: Text(localisedError(result.error, t))),
      );
      return;
    }

    router.push('/editor', extra: result.outputPath);
  }

  String _labelFor(String key, AppLocalizations t) => switch (key) {
        'square' => t.extendSquare,
        'portrait45' => t.extendPortrait45,
        'story916' => t.extendStory,
        'wide169' => t.extendWide,
        _ => key,
      };

  /// A short description of the chosen shape, e.g. "1080 × 1080".
  String _sizeFor(AppLocalizations t) {
    if (_width == 0) return '';
    final plan = CanvasExtendService.planCanvas(_width, _height, _aspect);
    return t.extendSize(plan.canvasWidth, plan.canvasHeight);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final ready = _width > 0;
    final plan =
        ready ? CanvasExtendService.planCanvas(_width, _height, _aspect) : null;

    return Scaffold(
      appBar: AppBar(
        title: Text(t.actionExtend),
        actions: [
          TextButton(
            onPressed:
                _busy || !ready || (plan?.isNoop ?? true) ? null : _apply,
            child: _busy
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2),
                  )
                : Text(t.apply),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
        children: [
          if (!ready)
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 40),
              child: Center(child: CircularProgressIndicator()),
            )
          else ...[
            // The framed preview: the photo in its real position inside the
            // chosen canvas, with the generated margin visibly distinct.
            AspectRatio(
              aspectRatio: _aspect,
              child: Container(
                decoration: BoxDecoration(
                  color: AppColors.surfaceAlt,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppColors.border),
                ),
                clipBehavior: Clip.antiAlias,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    // A hatch pattern would read as "loading"; a flat dim tint
                    // reads as "this part is not from your photo", which is the
                    // truth being communicated.
                    const ColoredBox(color: Color(0xFF1A2030)),
                    Center(
                      child: AspectRatio(
                        aspectRatio: _width / _height,
                        child: Image.file(
                          File(widget.imagePath),
                          fit: BoxFit.contain,
                          errorBuilder: (_, __, ___) => const SizedBox.shrink(),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (plan != null && plan.addedShare > 0.02) ...[
              const SizedBox(height: 10),
              Row(
                children: [
                  const Icon(Icons.auto_awesome,
                      size: 14, color: AppColors.textTertiary),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      t.extendGenerated((plan.addedShare * 100).round()),
                      style: Theme.of(context).textTheme.bodySmall?.copyWith(
                            color: AppColors.textTertiary,
                          ),
                    ),
                  ),
                ],
              ),
            ],
            const SizedBox(height: 18),
            Text(
              t.extendChooseShape,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
            const SizedBox(height: 10),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final key in CanvasExtendService.aspects.keys)
                  if (key != 'original')
                    ChoiceChip(
                      label: Text(_labelFor(key, t)),
                      selected: key == _choice,
                      onSelected:
                          _busy ? null : (_) => setState(() => _choice = key),
                    ),
              ],
            ),
            if (plan != null && plan.isNoop) ...[
              const SizedBox(height: 14),
              Text(
                t.extendAlreadyThisShape,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textTertiary,
                ),
              ),
            ],
            if (_sizeFor(t).isNotEmpty) ...[
              const SizedBox(height: 14),
              Text(
                _sizeFor(t),
                style: const TextStyle(
                    fontSize: 12, color: AppColors.textTertiary),
              ),
            ],
            if (_errorToken != null) ...[
              const SizedBox(height: 16),
              Text(
                localisedError(_errorToken, t, fallback: t.errorGeneric),
                style: const TextStyle(color: AppColors.danger),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
