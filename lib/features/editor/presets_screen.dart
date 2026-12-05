import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';
import 'package:uuid/uuid.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../widgets/app_widgets.dart';

class EditorPreset {
  final String id;
  final String name;
  final Map<String, dynamic> operations;
  final DateTime createdAt;

  EditorPreset({
    required this.id,
    required this.name,
    required this.operations,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() => {
        'id': id,
        'name': name,
        'operations': operations,
        'createdAt': createdAt.toIso8601String(),
      };

  factory EditorPreset.fromMap(Map<String, dynamic> m) => EditorPreset(
        id: m['id'] as String? ?? '',
        name: m['name'] as String? ?? '',
        operations: m['operations'] is Map
            ? Map<String, dynamic>.from(m['operations'] as Map)
            : <String, dynamic>{},
        createdAt: DateTime.tryParse(m['createdAt'] as String? ?? '') ??
            DateTime.now(),
      );
}

final presetsProvider =
    StateNotifierProvider<PresetsNotifier, List<EditorPreset>>(
        (_) => PresetsNotifier());

class PresetsNotifier extends StateNotifier<List<EditorPreset>> {
  PresetsNotifier() : super([]) {
    _load();
  }

  void _load() {
    final box = Hive.box<dynamic>('presets');
    state = box.values
        .where((e) => e is Map)
        .map((e) => EditorPreset.fromMap(Map<String, dynamic>.from(e as Map)))
        .toList();
  }

  Future<void> add(String name, Map<String, dynamic> operations) async {
    final preset = EditorPreset(
      id: const Uuid().v4(),
      name: name,
      operations: operations,
      createdAt: DateTime.now(),
    );
    await Hive.box<dynamic>('presets').add(preset.toMap());
    _load();
  }

  Future<void> remove(String id) async {
    final box = Hive.box<dynamic>('presets');
    final keys = box.keys.where((k) {
      final m = Map<String, dynamic>.from(box.get(k) as Map);
      return m['id'] == id;
    }).toList();
    for (final k in keys) await box.delete(k);
    _load();
  }
}

class PresetsScreen extends ConsumerStatefulWidget {
  const PresetsScreen({super.key});
  @override
  ConsumerState<PresetsScreen> createState() => _PresetsScreenState();
}

class _PresetsScreenState extends ConsumerState<PresetsScreen> {
  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final presets = ref.watch(presetsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(t?.presetsTitle ?? 'Editor Presets'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () => _showAddDialog(context, ref),
          ),
        ],
      ),
      body: presets.isEmpty
          ? EmptyState(
              icon: Icons.tune,
              title: t?.presetsEmptyTitle ?? 'No presets yet',
              subtitle: t?.presetsEmptySub ??
                  'Save your favourite combinations of operations',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: presets.length,
              itemBuilder: (_, i) => Card(
                margin: const EdgeInsets.only(bottom: 8),
                child: ListTile(
                  leading: AppIcons.outline(Icons.tune, size: 40),
                  title: Text(presets[i].name),
                  subtitle: Text(
                      t?.presetsCount(presets[i].operations.length) ??
                          '${presets[i].operations.length} operations'),
                  trailing: IconButton(
                    icon: const Icon(Icons.delete_outline,
                        color: AppColors.danger),
                    onPressed: () => ref
                        .read(presetsProvider.notifier)
                        .remove(presets[i].id),
                  ),
                  onTap: () => Navigator.pop(context, presets[i]),
                ),
              ),
            ),
    );
  }

  Future<void> _showAddDialog(BuildContext context, WidgetRef ref) async {
    final ctrl = TextEditingController();
    final name = await showDialog<String>(
      context: context,
      builder: (c) => AlertDialog(
        title: Text(AppLocalizations.of(c)?.presetsNew ?? 'New Preset'),
        content: TextField(
          controller: ctrl,
          decoration: InputDecoration(
              hintText:
                  AppLocalizations.of(c)?.presetsNameHint ?? 'Preset name'),
        ),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(c),
              child: Text(AppLocalizations.of(c)?.cancel ?? 'Cancel')),
          FilledButton(
            onPressed: () => Navigator.pop(c, ctrl.text),
            child: Text(AppLocalizations.of(c)?.save ?? 'Save'),
          ),
        ],
      ),
    );
    ctrl.dispose();
    if (name != null && name.isNotEmpty) {
      await ref.read(presetsProvider.notifier).add(name, {'sample': true});
      if (context.mounted) showSuccessSnack(context, 'Preset saved');
    }
  }
}
