import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'editor_controller.dart';
import 'layer_panel.dart';
import 'text_panel.dart';
import 'export_dialog.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/floating_nav_bar.dart';
import '../../services/compliance_service.dart';
import '../../services/error_l10n.dart';

class EditorScreen extends ConsumerStatefulWidget {
  final String? imagePath;
  const EditorScreen({super.key, this.imagePath});
  @override
  ConsumerState<EditorScreen> createState() => _EditorScreenState();
}

class _EditorScreenState extends ConsumerState<EditorScreen> {
  @override
  void initState() {
    super.initState();
    if (widget.imagePath != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) =>
          ref.read(editorProvider.notifier).loadImage(widget.imagePath!));
    }
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(editorProvider);
    final c = ref.read(editorProvider.notifier);
    final t = AppLocalizations.of(context);
    if (s.imagePath == null) {
      return Scaffold(
          appBar: AppBar(title: Text(t.editorTitle)),
          body: Center(child: Text(t.editorNoImage)));
    }
    final display =
        s.showBefore && s.originalPath != null ? s.originalPath! : s.imagePath!;
    final navClearance = NavBarClearance.of(context);
    return Scaffold(
        appBar: AppBar(title: Text(t.editorTitle), actions: [
          IconButton(
              onPressed: s.canUndo ? c.undo : null,
              icon: const Icon(Icons.undo)),
          IconButton(
              onPressed: s.canRedo ? c.redo : null,
              icon: const Icon(Icons.redo)),
          IconButton(onPressed: _export, icon: const Icon(Icons.download))
        ]),
        body: SafeArea(
            child: Column(children: [
          Expanded(
              child: GestureDetector(
                  onLongPress: c.toggleBefore,
                  child: Stack(children: [
                    Center(
                        child: Opacity(
                            opacity: s.showBefore ? .5 : 1,
                            child: Image.file(File(display),
                                fit: BoxFit.contain))),
                    ...s.texts.asMap().entries.map((e) => Positioned(
                        left: e.value.position.dx,
                        top: e.value.position.dy,
                        child: GestureDetector(
                            onPanUpdate: (d) => c.moveText(e.key, d.delta),
                            onTap: () => c.selectText(e.key),
                            child: Text(e.value.text,
                                style: TextStyle(
                                    color: e.value.color,
                                    fontSize: e.value.fontSize,
                                    fontWeight: e.value.bold
                                        ? FontWeight.bold
                                        : FontWeight.normal))))),
                    if (s.busy)
                      const ColoredBox(
                          color: Colors.black54,
                          child: Center(child: CircularProgressIndicator()))
                  ]))),
          _tools(c, t),
          if (s.error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Text(
                localisedError(s.error, AppLocalizations.of(context)),
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          if (s.showLayers) const LayerPanel(),
          if (s.selectedTextIndex != null) const TextPanel(),
          if (s.readText != null) _readTextPanel(s.readText!, t),
          Padding(
              padding: EdgeInsets.fromLTRB(10, 10, 10, 10 + navClearance),
              child: Row(children: [
                Expanded(
                    child: OutlinedButton(
                        onPressed: c.reset, child: Text(t.editorReset))),
                const SizedBox(width: 10),
                Expanded(
                    child: FilledButton(
                        onPressed: () => Navigator.pop(context, s.imagePath),
                        child: Text(t.editorDone)))
              ]))
        ])));
  }

  /// Shows what the label says, selectable so it can be copied.
  ///
  /// The alternative — a snack bar — is the wrong surface for text a user may
  /// need to read carefully or copy into a listing. This stays until the next
  /// operation replaces it.
  Widget _readTextPanel(String text, AppLocalizations t) {
    return Container(
      constraints: const BoxConstraints(maxHeight: 180),
      margin: const EdgeInsets.symmetric(horizontal: 12),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Theme.of(context).dividerColor),
      ),
      child: SingleChildScrollView(
        child: SelectableText(
          text.trim().isEmpty ? t.editorNoText : text,
          style: const TextStyle(fontSize: 14, height: 1.4),
        ),
      ),
    );
  }

  Widget _tools(EditorController c, AppLocalizations t) {
    return Container(
        height: 64,
        color: AppColors.surface,
        child: ListView(scrollDirection: Axis.horizontal, children: [
          _tool(t.actionRemoveBg, c.removeBg),
          // No "(Pro)" here. These tools are not Pro-only: the gate limits Free
          // users by a monthly allowance of operations, not by tool. The labels
          // used to say (Pro) on seven of them, which told a Free user those
          // tools were unavailable when they were not — the opposite of the
          // "lots of features" the app is trying to show.
          _tool(t.actionShadow, c.addShadow),
          _tool(t.actionEnhance, c.enhance),
          _tool(t.actionText, c.addText),
          _tool(t.actionLayers, c.toggleLayers),
          _tool(t.actionRelight, c.relight),
          // Restore first in reading order after the basics: a blurred or dark
          // photo should be fixed before the other operations amplify its
          // defects. They are ordered as the pipeline should run.
          _tool(t.actionDeblur, c.deblur),
          _tool(t.actionLowLight, c.lowLight),
          _tool(t.actionPortraitBlur, c.portraitBlur),
          // Two upscalers, labelled by what they promise rather than by their
          // architecture: one keeps the product honest, one makes it look
          // sharper than it is. The seller picks, because a marketplace may
          // only accept the first.
          _tool(t.actionUpscaleFaithful, c.upscaleFaithful),
          _tool(t.actionUpscaleCrisp, c.upscaleCrisp),
          // Geometry. Grouped after the pixel tools because they change the
          // frame, not the surface: a seller squares the photo first, then
          // fixes how the product looks inside it.
          _tool(t.actionStraighten, c.autoStraighten),
          _tool(t.actionFixAngle, c.perspectiveFix),
          // The only tool that judges instead of changing: it tells the seller
          // whether the photo is worth listing before they spend time editing.
          _tool(t.actionQuality, c.qualityCheck),
          // Crops where a buyer looks, not where the seller pointed.
          _tool(t.actionAutoFrame, c.autoFrame),
          // Colour before incision: the cast is a property of the light, so it
          // is corrected before any tool that works on the pixels themselves.
          _tool(t.actionWhiteBalance, c.autoWhiteBalance),
          // Only meaningful on a photo with a person in it, and it refuses
          // rather than guessing when there is none - so it sits last, after
          // the tools a product shot always needs.
          _tool(t.actionFaceBrighten, c.faceBrighten),
          // Portrait, next to face brighten because all three only do anything
          // on a photo with a person in it. Cut-out is not a second removeBg:
          // it keeps hair, skin and clothes and drops everything else, which is
          // what a photo of a model needs and a photo of a product does not.
          _tool(t.actionPortraitCutout, c.portraitCutout),
          _tool(t.actionBeautyLight, c.beautyLight),
          // Text. Reading is what a seller needs before writing a description,
          // and erasing is what the read often reveals is necessary - a label
          // with a competitor's phone number on it. Both were reachable from the
          // dashboard only, which meant the screen a seller works in could not
          // do the two things they most often came to do.
          _tool(t.actionReadLabel, c.readLabel),
          _tool(t.actionRemoveText, c.erasePhotoText),
          _tool(t.actionSearchableExport, c.exportSearchable),
          // The three tools that need the photo's pixels before they can open,
          // so they push a screen rather than running from here: tap-to-select
          // needs a point inside the image, a backdrop needs a colour choice,
          // and publishing needs a marketplace choice. Without these the editor
          // offered twenty-four tools and silently lacked the newest five.
          _tool(t.actionTapToSelect, () => _pushOnImage('/tap-select')),
          _tool(t.actionReplaceBg, () => _pushOnImage('/backdrop')),
          _tool(t.actionPublish, () => _pushOnImage('/publish')),
          _tool(t.actionExtend, () => _pushOnImage('/extend')),
        ]));
  }

  /// Opens [route] on the image the editor is currently showing.
  ///
  /// The *current* image, not the original: a seller who has already fixed the
  /// white balance should prepare that version for the marketplace, and sending
  /// the untouched original would silently undo everything they just did.
  void _pushOnImage(String route) {
    final path = ref.read(editorProvider).imagePath;
    if (path == null) return;
    context.push(route, extra: path);
  }

  Widget _tool(String label, VoidCallback onTap) => Padding(
      padding: const EdgeInsets.all(8),
      child: OutlinedButton(onPressed: onTap, child: Text(label)));
  Future<void> _export() async {
    final options = await showModalBottomSheet<ExportOptions>(
        context: context, builder: (_) => const ExportDialog());
    final input = ref.read(editorProvider).imagePath;
    if (!mounted || options == null || input == null) return;
    try {
      final output = await ComplianceExportService().export(
        input,
        format: options.format,
        size: options.size,
        quality: (options.quality * 100).round(),
      );
      if (!mounted) return;
      final t = AppLocalizations.of(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('${t.editorExported}: ${output.path}')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text(AppLocalizations.of(context).editorExportFailed)),
      );
    }
  }
}
