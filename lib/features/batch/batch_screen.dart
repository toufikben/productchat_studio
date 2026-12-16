import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:file_picker/file_picker.dart';
import '../../l10n/app_localizations.dart';
import '../../services/batch_service.dart';
import '../../services/billing_service.dart';
import '../../core/feature_flags.dart';

class BatchScreen extends ConsumerWidget {
  const BatchScreen({super.key});
  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final p = ref.watch(batchProvider);
    final service = ref.read(batchProvider.notifier);
    if (!FeatureFlags.batchProcessing) {
      return Scaffold(
        appBar: AppBar(title: Text(t.batchTitle)),
        body: Center(child: Text(t.batchUnderDevelopment)),
      );
    }
    return Scaffold(
        appBar: AppBar(title: Text(t.batchTitle)),
        body: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Card(
                    child: ListTile(
                      leading: Icon(
                        billingService.proService.isPro
                            ? Icons.verified_outlined
                            : Icons.lock_outline,
                      ),
                      title: Text(
                        billingService.proService.isPro
                            ? t.batchEnabled
                            : t.batchRequiresPro,
                      ),
                      subtitle: Text(t.batchUpTo100),
                    ),
                  ),
                  FilledButton.icon(
                      onPressed: p.running || !billingService.proService.isPro
                          ? null
                          : () async {
                              final picked = await FilePicker.platform
                                  .pickFiles(
                                      allowMultiple: true,
                                      type: FileType.image);
                              final paths = picked?.files
                                      .map((f) => f.path)
                                      .whereType<String>()
                                      .toList() ??
                                  [];
                              if (paths.isNotEmpty && context.mounted) {
                                final addShadow = await showDialog<bool>(
                                  context: context,
                                  builder: (dialogContext) => AlertDialog(
                                    title: Text(t.batchChooseOperation),
                                    content: Text(t.batchSameOperation),
                                    actions: [
                                      TextButton(
                                        onPressed: () =>
                                            Navigator.pop(dialogContext, false),
                                        child: Text(t.chatRemoveBg),
                                      ),
                                      FilledButton(
                                        onPressed: () =>
                                            Navigator.pop(dialogContext, true),
                                        child: Text(t.batchAddShadow),
                                      ),
                                    ],
                                  ),
                                );
                                if (addShadow != null) {
                                  await service.processAll(paths,
                                      addShadow: addShadow);
                                }
                              }
                            },
                      icon: const Icon(Icons.add_photo_alternate),
                      label: Text(t.batchSelectImages)),
                  if (p.jobs.isNotEmpty) ...[
                    const SizedBox(height: 16),
                    LinearProgressIndicator(value: p.fraction),
                    const SizedBox(height: 8),
                  ],
                  if (p.error != null)
                    Text(
                      p.error!,
                      style:
                          TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  if (p.jobs.isNotEmpty)
                    Text(t.batchProgress(p.completed, p.jobs.length)),
                  if (p.running)
                    Row(
                      children: [
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed:
                                p.paused ? service.resume : service.pause,
                            icon:
                                Icon(p.paused ? Icons.play_arrow : Icons.pause),
                            label:
                                Text(p.paused ? t.batchResume : t.batchPause),
                          ),
                        ),
                        const SizedBox(width: 8),
                        Expanded(
                          child: OutlinedButton.icon(
                            onPressed: service.cancel,
                            icon: const Icon(Icons.cancel_outlined),
                            label: Text(t.cancel),
                          ),
                        ),
                      ],
                    ),
                  if (!p.running && p.failedCount > 0)
                    OutlinedButton.icon(
                      onPressed: service.retryFailed,
                      icon: const Icon(Icons.refresh),
                      label: Text(t.batchRetryFailed(p.failedCount)),
                    ),
                  const SizedBox(height: 16),
                  Expanded(
                      child: ListView.builder(
                          itemCount: p.jobs.length,
                          itemBuilder: (_, i) {
                            final j = p.jobs[i];
                            return ListTile(
                                leading: Icon(
                                    j.error == null && j.output != null
                                        ? Icons.check_circle
                                        : Icons.image),
                                title: Text(j.input.split('/').last),
                                subtitle: Text(
                                  j.error ?? j.output ?? j.status.name,
                                ),
                                trailing: !p.running &&
                                        j.status.name == 'failed'
                                    ? IconButton(
                                        tooltip: t.batchRetryItem,
                                        onPressed: () => service.retrySingle(i),
                                        icon: const Icon(Icons.refresh),
                                      )
                                    : null);
                          })),
                  if (p.jobs.isNotEmpty && !p.running)
                    OutlinedButton(
                        onPressed: service.reset, child: Text(t.clear))
                ])));
  }
}
