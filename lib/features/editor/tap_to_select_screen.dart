import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/edit_request.dart';
import '../../services/error_l10n.dart';
import '../../services/operation_gate.dart';

/// Tap the object you want, then keep only it.
///
/// ## Why this screen exists instead of a button
///
/// Every other operation in the app can run on a photo and a fixed setting. This
/// one cannot: the whole point of the six-class model is that it segments *what
/// the user pointed at*, and there is no way to infer that from the picture
/// alone - that inference is exactly what the saliency model already gets
/// wrong. So the tap is the input, not a refinement of it.
///
/// The touch position is recorded in the photo's own pixel space rather than in
/// screen coordinates. A tap is delivered in the widget's local box, and the
/// photo is letterboxed inside it; converting at capture time is the only place
/// where both the displayed rectangle and the image size are known, and getting
/// it wrong puts the selection somewhere the user did not touch.
class TapToSelectScreen extends ConsumerStatefulWidget {
  const TapToSelectScreen({super.key, required this.imagePath});

  final String imagePath;

  @override
  ConsumerState<TapToSelectScreen> createState() => _TapToSelectScreenState();
}

class _TapToSelectScreenState extends ConsumerState<TapToSelectScreen> {
  Uint8List? _bytes;
  Size? _imageSize;
  Offset? _tap;
  bool _busy = false;
  String? _errorToken;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final file = File(widget.imagePath);
    if (!await file.exists()) {
      if (mounted) setState(() => _errorToken = 'IMAGE_NOT_FOUND');
      return;
    }
    final bytes = await file.readAsBytes();
    // The intrinsic size comes from the decoder, not from the widget: the tap
    // has to be converted into the photo's own pixels, and the displayed size is
    // whatever the layout decided.
    final decoded = await decodeImageFromList(bytes);
    if (!mounted) return;
    setState(() {
      _bytes = bytes;
      _imageSize = Size(decoded.width.toDouble(), decoded.height.toDouble());
    });
  }

  /// Converts a tap inside [box] to photo pixels.
  ///
  /// The image is shown with [BoxFit.contain], so it is letterboxed: the
  /// displayed rectangle is inset inside the widget by the aspect-ratio
  /// difference. Subtracting that inset before scaling is what keeps the
  /// selection under the finger on a portrait photo in a square box.
  Offset? _toImagePixels(Offset local, Size box) {
    final image = _imageSize;
    if (image == null || box.width <= 0 || box.height <= 0) return null;

    final scale = (box.width / image.width) < (box.height / image.height)
        ? box.width / image.width
        : box.height / image.height;
    final shownW = image.width * scale;
    final shownH = image.height * scale;
    final dx = (box.width - shownW) / 2;
    final dy = (box.height - shownH) / 2;

    final x = (local.dx - dx) / scale;
    final y = (local.dy - dy) / scale;
    if (x < 0 || y < 0 || x >= image.width || y >= image.height) return null;
    return Offset(x, y);
  }

  Future<void> _run() async {
    final tap = _tap;
    if (tap == null || _busy) return;

    final gate = OperationGate();
    final block = gate.blockReason(EditOp.tapToSelect);
    if (block != null) {
      setState(() => _errorToken = block);
      return;
    }

    setState(() {
      _busy = true;
      _errorToken = null;
    });

    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);

    final result = await gate.run(
      widget.imagePath,
      EditOp.tapToSelect,
      params: {'x': tap.dx, 'y': tap.dy},
    );

    if (!mounted) return;
    setState(() => _busy = false);

    if (!result.ok || result.outputPath == null) {
      messenger.showSnackBar(
        SnackBar(
          content: Text(localisedError(
            result.error,
            t,
            fallback: t.errorGeneric,
          )),
        ),
      );
      return;
    }
    router.push('/editor', extra: result.outputPath);
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(t.actionTapToSelect),
        actions: [
          TextButton(
            onPressed: _tap == null || _busy ? null : _run,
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
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 8),
            child: Text(
              t.tapToSelectHint,
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: AppColors.textSecondary,
                  ),
            ),
          ),
          Expanded(
            child: _bytes == null || _imageSize == null
                ? const Center(child: CircularProgressIndicator())
                : LayoutBuilder(
                    builder: (context, constraints) {
                      final box = Size(
                        constraints.maxWidth,
                        constraints.maxHeight,
                      );
                      return GestureDetector(
                        onTapDown: (d) {
                          final px = _toImagePixels(d.localPosition, box);
                          if (px != null) setState(() => _tap = px);
                        },
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            Image.memory(_bytes!, fit: BoxFit.contain),
                            if (_tap != null)
                              CustomPaint(
                                painter: _TapMarker(
                                  tap: _tap!,
                                  image: _imageSize!,
                                  box: box,
                                ),
                              ),
                          ],
                        ),
                      );
                    },
                  ),
          ),
          if (_errorToken != null)
            Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                localisedError(_errorToken, t, fallback: t.errorGeneric),
                style: const TextStyle(color: AppColors.danger),
              ),
            ),
        ],
      ),
    );
  }
}

/// Draws a ring where the user touched, in the photo's coordinates.
class _TapMarker extends CustomPainter {
  _TapMarker({required this.tap, required this.image, required this.box});

  final Offset tap;
  final Size image;
  final Size box;

  @override
  void paint(Canvas canvas, Size size) {
    // Same letterbox arithmetic as the hit test, repeated here because a painter
    // has no access to the widget's conversion helper and the two must agree.
    final scale = (box.width / image.width) < (box.height / image.height)
        ? box.width / image.width
        : box.height / image.height;
    final dx = (box.width - image.width * scale) / 2;
    final dy = (box.height - image.height * scale) / 2;
    final centre = Offset(dx + tap.dx * scale, dy + tap.dy * scale);

    canvas.drawCircle(
      centre,
      16,
      Paint()
        ..color = AppColors.primary
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    canvas.drawCircle(
      centre,
      3,
      Paint()..color = AppColors.primary,
    );
  }

  @override
  bool shouldRepaint(_TapMarker old) => old.tap != tap || old.box != box;
}
