import 'dart:io';
import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/edit_request.dart';
import '../../services/ai/backdrop_service.dart';
import '../../services/error_l10n.dart';
import '../../services/operation_gate.dart';

/// Pick a background for a product, straight from its cut-out.
///
/// ## Why a preview and not a colour picker
///
/// The question a seller is answering is not "which hex value" - it is "does
/// this product look right on white, or does it look better on grey". That can
/// only be answered by looking, so the screen renders every preset over the
/// actual product and lets the choice be visual. Custom hex exists for the
/// seller who has been told a brand colour, but it is one option among the
/// swatches rather than the interface.
///
/// ## Why the shadow is a switch
///
/// A product composited without one floats; with one it sits on a surface. The
/// difference is large enough to be worth a control, and small enough that the
/// default should be on.
class BackdropScreen extends ConsumerStatefulWidget {
  const BackdropScreen({super.key, required this.imagePath});

  final String imagePath;

  @override
  ConsumerState<BackdropScreen> createState() => _BackdropScreenState();
}

class _BackdropScreenState extends ConsumerState<BackdropScreen> {
  /// The cut-out, produced once and reused for every preview.
  ///
  /// Previewing each preset by running the whole pipeline would re-run a
  /// 114MB model on every tap. The expensive half is computed once and the
  /// previews only re-composite, which is arithmetic.
  String? _cutoutPath;
  Uint8List? _cutoutBytes;

  String _preset = 'white';
  bool _contactShadow = true;
  bool _busy = true;
  String? _errorToken;

  @override
  void initState() {
    super.initState();
    _prepare();
  }

  Future<void> _prepare() async {
    final gate = OperationGate();
    final block = gate.blockReason(EditOp.removeBg);
    if (block != null) {
      if (mounted) {
        setState(() {
          _busy = false;
          _errorToken = block;
        });
      }
      return;
    }

    // No quality tier here: the cut-out feeds a composite, and the tier that
    // used to be requested (`balanced`, BiRefNet) peaks at ~6GB PSS on CPU -
    // measured, then killed by the low-memory killer on an 8GB emulator.
    // MODNet's edge inside a coloured backdrop composite does not justify a
    // dead process, so this screen takes the standard cut-out.
    final result = await gate.run(
      widget.imagePath,
      EditOp.removeBg,
    );

    if (!mounted) return;
    if (!result.ok || result.outputPath == null) {
      setState(() {
        _busy = false;
        _errorToken = result.error ?? 'BACKDROP_CUTOUT_FAILED';
      });
      return;
    }

    final bytes = await File(result.outputPath!).readAsBytes();
    if (!mounted) return;
    setState(() {
      _cutoutPath = result.outputPath;
      _cutoutBytes = bytes;
      _busy = false;
    });
  }

  Future<void> _apply() async {
    final cutout = _cutoutPath;
    if (cutout == null || _busy) return;

    setState(() => _busy = true);

    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);

    final gate = OperationGate();
    final result = await gate.run(
      cutout,
      EditOp.replaceBg,
      params: {
        'cutout': true,
        'preset': _preset,
        'contactShadow': _contactShadow,
      },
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

  String _labelFor(String key, AppLocalizations t) => switch (key) {
        'white' => t.backdropWhite,
        'lightGrey' => t.backdropLightGrey,
        'warmGrey' => t.backdropWarmGrey,
        'cream' => t.backdropCream,
        'charcoal' => t.backdropCharcoal,
        _ => key,
      };

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(t.actionReplaceBg),
        actions: [
          TextButton(
            onPressed: _busy || _cutoutPath == null ? null : _apply,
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
      body: _errorToken != null
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  localisedError(_errorToken, t, fallback: t.errorGeneric),
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: AppColors.danger),
                ),
              ),
            )
          : Column(
              children: [
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                    child: _cutoutBytes == null
                        ? const Center(child: CircularProgressIndicator())
                        : Container(
                            decoration: BoxDecoration(
                              borderRadius: BorderRadius.circular(16),
                              // The swatch's own colour is the backdrop, so the
                              // preview needs no separate background layer.
                              color: _colourFor(_preset),
                              border: Border.all(color: AppColors.border),
                            ),
                            clipBehavior: Clip.antiAlias,
                            child: Image.memory(
                              _cutoutBytes!,
                              fit: BoxFit.contain,
                              // A cut-out on a light backdrop is nearly
                              // invisible if the preview draws it on the app's
                              // own surface, which is dark in this theme.
                              gaplessPlayback: true,
                            ),
                          ),
                  ),
                ),
                _SwatchRow(
                  selected: _preset,
                  labelFor: (k) => _labelFor(k, t),
                  onPick: (k) => setState(() => _preset = k),
                ),
                SwitchListTile(
                  value: _contactShadow,
                  onChanged: (v) => setState(() => _contactShadow = v),
                  title: Text(t.backdropContactShadow),
                  subtitle: Text(t.backdropContactShadowHint),
                ),
                const SizedBox(height: 8),
              ],
            ),
    );
  }

  /// The swatch colour, shared by the preview and the selector so they cannot
  /// disagree about what "warm grey" means.
  Color _colourFor(String key) {
    final argb = BackdropService.presets[key] ?? BackdropService.white;
    return Color(argb);
  }
}

/// The row of preset colours.
class _SwatchRow extends StatelessWidget {
  const _SwatchRow({
    required this.selected,
    required this.labelFor,
    required this.onPick,
  });

  final String selected;
  final String Function(String) labelFor;
  final ValueChanged<String> onPick;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 96,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 16),
        itemCount: BackdropService.presets.length,
        separatorBuilder: (_, __) => const SizedBox(width: 12),
        itemBuilder: (context, i) {
          final key = BackdropService.presets.keys.elementAt(i);
          final colour = Color(BackdropService.presets[key]!);
          final isSelected = key == selected;

          return GestureDetector(
            onTap: () => onPick(key),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Container(
                  width: 56,
                  height: 56,
                  decoration: BoxDecoration(
                    color: colour,
                    shape: BoxShape.circle,
                    border: Border.all(
                      color: isSelected ? AppColors.primary : AppColors.border,
                      width: isSelected ? 3 : 1,
                    ),
                  ),
                  child: isSelected
                      ? Icon(
                          Icons.check,
                          size: 22,
                          // Tick contrast has to follow the swatch: a white tick
                          // vanishes on the cream swatch and a dark one vanishes
                          // on charcoal.
                          color: colour.computeLuminance() > 0.5
                              ? Colors.black87
                              : Colors.white,
                        )
                      : null,
                ),
                const SizedBox(height: 6),
                Text(
                  labelFor(key),
                  style: Theme.of(context).textTheme.labelSmall,
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
