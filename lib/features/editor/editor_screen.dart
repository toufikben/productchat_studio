import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'editor_controller.dart';
import 'layer_panel.dart';
import 'text_panel.dart';
import 'export_dialog.dart';
import '../../core/theme.dart';
import '../../widgets/floating_nav_bar.dart';
import '../../services/compliance_service.dart';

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
    if (s.imagePath == null) {
      return Scaffold(
          appBar: AppBar(title: const Text('Editor')),
          body: const Center(child: Text('Upload an image from chat first')));
    }
    final display =
        s.showBefore && s.originalPath != null ? s.originalPath! : s.imagePath!;
    final navClearance = NavBarClearance.of(context);
    return Scaffold(
        appBar: AppBar(title: const Text('Editor'), actions: [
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
          _tools(c),
          if (s.error != null)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
              child: Text(
                s.error!,
                textAlign: TextAlign.center,
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              ),
            ),
          if (s.showLayers) const LayerPanel(),
          if (s.selectedTextIndex != null) const TextPanel(),
          if (s.readText != null) _readTextPanel(s.readText!),
          Padding(
              padding: EdgeInsets.fromLTRB(10, 10, 10, 10 + navClearance),
              child: Row(children: [
                Expanded(
                    child: OutlinedButton(
                        onPressed: c.reset, child: const Text('Reset'))),
                const SizedBox(width: 10),
                Expanded(
                    child: FilledButton(
                        onPressed: () => Navigator.pop(context, s.imagePath),
                        child: const Text('Done')))
              ]))
        ])));
  }

  /// Shows what the label says, selectable so it can be copied.
  ///
  /// The alternative — a snack bar — is the wrong surface for text a user may
  /// need to read carefully or copy into a listing. This stays until the next
  /// operation replaces it.
  Widget _readTextPanel(String text) {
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
          text.trim().isEmpty ? 'No text was found in this photo.' : text,
          style: const TextStyle(fontSize: 14, height: 1.4),
        ),
      ),
    );
  }

  Widget _tools(EditorController c) {
    return Container(
        height: 64,
        color: AppColors.surface,
        child: ListView(scrollDirection: Axis.horizontal, children: [
          _tool('BG', c.removeBg),
          // No "(Pro)" here. These tools are not Pro-only: the gate limits Free
          // users by a monthly allowance of operations, not by tool. The labels
          // used to say (Pro) on seven of them, which told a Free user those
          // tools were unavailable when they were not — the opposite of the
          // "lots of features" the app is trying to show.
          _tool('Shadow', c.addShadow),
          _tool('Enhance', c.enhance),
          _tool('Text', c.addText),
          _tool('Layers', c.toggleLayers),
          _tool('Relight', c.relight),
          // Restore first in reading order after the basics: a blurred or dark
          // photo should be fixed before the other operations amplify its
          // defects. They are ordered as the pipeline should run.
          _tool('Deblur', c.deblur),
          _tool('Low light', c.lowLight),
          _tool('Portrait blur', c.portraitBlur),
          // Two upscalers, labelled by what they promise rather than by their
          // architecture: one keeps the product honest, one makes it look
          // sharper than it is. The seller picks, because a marketplace may
          // only accept the first.
          _tool('Upscale true', c.upscaleFaithful),
          _tool('Upscale crisp', c.upscaleCrisp),
          // Geometry. Grouped after the pixel tools because they change the
          // frame, not the surface: a seller squares the photo first, then
          // fixes how the product looks inside it.
          _tool('Straighten', c.autoStraighten),
          _tool('Fix angle', c.perspectiveFix),
          // The only tool that judges instead of changing: it tells the seller
          // whether the photo is worth listing before they spend time editing.
          _tool('Quality', c.qualityCheck),
          // Crops where a buyer looks, not where the seller pointed.
          _tool('Auto frame', c.autoFrame),
          // Colour before incision: the cast is a property of the light, so it
          // is corrected before any tool that works on the pixels themselves.
          _tool('White balance', c.autoWhiteBalance),
          // Only meaningful on a photo with a person in it, and it refuses
          // rather than guessing when there is none - so it sits last, after
          // the tools a product shot always needs.
          _tool('Brighten face', c.faceBrighten),
          _tool('Read label', c.readLabel),
        ]));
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
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Exported: ${output.path}')),
      );
    } catch (_) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Export failed. Please try again.')),
      );
    }
  }
}
