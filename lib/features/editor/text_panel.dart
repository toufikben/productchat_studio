import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../l10n/app_localizations.dart';
import 'editor_controller.dart';

class TextPanel extends ConsumerStatefulWidget {
  const TextPanel({super.key});
  @override
  ConsumerState<TextPanel> createState() => _TextPanelState();
}

class _TextPanelState extends ConsumerState<TextPanel> {
  final _controller = TextEditingController();
  int? _boundIndex;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final s = ref.watch(editorProvider);
    final i = s.selectedTextIndex;
    if (i == null || i >= s.texts.length) {
      _boundIndex = null;
      return const SizedBox.shrink();
    }
    if (_boundIndex != i) {
      _controller.text = s.texts[i].text;
      _boundIndex = i;
    }
    return Padding(
        padding: const EdgeInsets.all(12),
        child: Row(children: [
          Expanded(
              child: TextField(
                  controller: _controller,
                  onSubmitted: (v) =>
                      ref.read(editorProvider.notifier).updateText(i, v),
                  decoration: InputDecoration(
                      labelText: AppLocalizations.of(context).actionText))),
          IconButton(
              onPressed: () => ref
                  .read(editorProvider.notifier)
                  .updateText(i, _controller.text),
              icon: const Icon(Icons.check))
        ]));
  }
}
