import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../models/edit_request.dart';
import '../../services/voice_presets_service.dart';
import '../../widgets/app_widgets.dart';

final voicePresetsProvider =
    StateNotifierProvider<VoicePresetsNotifier, List<VoicePreset>>(
        (_) => VoicePresetsNotifier());

class VoicePresetsNotifier extends StateNotifier<List<VoicePreset>> {
  VoicePresetsNotifier() : super([]) {
    _load();
  }

  final _service = VoicePresetsService();

  void _load() {
    state = _service.getAll();
  }

  Future<void> add(String phrase, EditOp op,
      {Map<String, dynamic> params = const {}}) async {
    await _service.add(phrase: phrase, operation: op, params: params);
    _load();
  }

  Future<void> remove(String id) async {
    await _service.remove(id);
    _load();
  }

  Future<void> seedDefaults() async {
    await _service.seedDefaults();
    _load();
  }
}

class VoicePresetsScreen extends ConsumerWidget {
  const VoicePresetsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final presets = ref.watch(voicePresetsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(t?.voicePresets ?? 'Voice Presets'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddDialog(context, ref),
          ),
        ],
      ),
      body: presets.isEmpty
          ? Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  AppIcons.circle(Icons.record_voice_over, size: 88),
                  const SizedBox(height: 16),
                  Text(t?.voicePresetsEmptyTitle ?? 'No presets yet',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.w600)),
                  const SizedBox(height: 8),
                  Text(
                      t?.voicePresetsEmptySub ??
                          'Save your common voice commands',
                      style: const TextStyle(color: AppColors.textSecondary)),
                  const SizedBox(height: 24),
                  FilledButton.icon(
                    onPressed: () =>
                        ref.read(voicePresetsProvider.notifier).seedDefaults(),
                    icon: const Icon(Icons.download),
                    label: Text(t?.voicePresetsLoadDefaults ?? 'Load Defaults'),
                  ),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: presets.length,
              itemBuilder: (_, i) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: AppIcons.outline(Icons.mic, size: 40),
                  title: Text('"${presets[i].phrase}"'),
                  // The operation name is a stored enum identifier, not prose:
                  // it is matched against the preset, so it is shown as stored.
                  subtitle: Text(presets[i].operation),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline,
                        color: AppColors.danger),
                    onPressed: () => ref
                        .read(voicePresetsProvider.notifier)
                        .remove(presets[i].id),
                  ),
                ),
              ),
            ),
    );
  }

  Future<void> _showAddDialog(BuildContext context, WidgetRef ref) async {
    final t = AppLocalizations.of(context);
    final phraseCtrl = TextEditingController();
    EditOp selectedOp = EditOp.removeBg;

    await showDialog(
      context: context,
      builder: (c) => StatefulBuilder(
        builder: (c, setState) => AlertDialog(
          title: Text(t?.voicePresetNew ?? 'New Voice Preset'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: phraseCtrl,
                decoration: InputDecoration(
                  labelText: t?.voicePresetPhrase ?? 'Voice phrase',
                  hintText: t?.voicePresetPhraseHint ?? 'remove background',
                ),
              ),
              const SizedBox(height: 12),
              DropdownButtonFormField<EditOp>(
                value: selectedOp,
                decoration: InputDecoration(
                    labelText: t?.voicePresetOperation ?? 'Operation'),
                items: EditOp.values
                    .map((op) =>
                        DropdownMenuItem(value: op, child: Text(op.name)))
                    .toList(),
                onChanged: (v) => setState(() => selectedOp = v!),
              ),
            ],
          ),
          actions: [
            TextButton(
                onPressed: () => Navigator.pop(c),
                child: Text(t?.cancel ?? 'Cancel')),
            FilledButton(
              onPressed: () {
                if (phraseCtrl.text.isNotEmpty) {
                  ref
                      .read(voicePresetsProvider.notifier)
                      .add(phraseCtrl.text, selectedOp);
                  Navigator.pop(c);
                }
              },
              child: Text(t?.save ?? 'Save'),
            ),
          ],
        ),
      ),
    );
    phraseCtrl.dispose();
  }
}
