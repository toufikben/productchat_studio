import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../services/storage_service.dart';
import '../../widgets/app_widgets.dart';

class ChatHistoryScreen extends ConsumerWidget {
  const ChatHistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final store = StorageService();
    final items = store.getHistory();

    return Scaffold(
      appBar: AppBar(
        title: Text(t.chatHistoryTitle),
        actions: [
          if (items.isNotEmpty)
            IconButton(
              icon: const Icon(Icons.delete_sweep_outlined),
              onPressed: () async {
                final ok = await showConfirmDialog(context,
                    title: t.chatHistoryClearTitle,
                    message: t.chatHistoryClearBody,
                    destructive: true);
                if (ok) {
                  await store.clearHistory();
                  if (context.mounted) (context as Element).markNeedsBuild();
                }
              },
            ),
        ],
      ),
      body: items.isEmpty
          ? EmptyState(
              icon: Icons.history,
              title: t.chatHistoryEmptyTitle,
              subtitle: t.chatHistoryEmptySub,
            )
          : ListView.separated(
              padding: const EdgeInsets.all(16),
              itemCount: items.length,
              separatorBuilder: (_, __) => const SizedBox(height: 8),
              itemBuilder: (_, i) => _HistoryCard(item: items[i]),
            ),
    );
  }
}

class _HistoryCard extends StatelessWidget {
  final Map<String, dynamic> item;
  const _HistoryCard({required this.item});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final output = item['output'] as String?;
    final op = item['op'] as String? ?? 'unknown';
    final ts = item['ts'] as String? ?? '';

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              width: 60,
              height: 60,
              child: output != null && File(output).existsSync()
                  ? Image.file(File(output), fit: BoxFit.cover)
                  : Container(
                      color: AppColors.surfaceAlt,
                      child: const Icon(Icons.image,
                          color: AppColors.textTertiary)),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
              child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(_labelFor(op, t),
                  style: const TextStyle(
                      color: AppColors.textPrimary,
                      fontSize: 14,
                      fontWeight: FontWeight.w600)),
              const SizedBox(height: 4),
              Text(_formatDate(ts, t),
                  style: const TextStyle(
                      color: AppColors.textTertiary, fontSize: 11)),
            ],
          )),
          if (output != null && File(output).existsSync())
            IconButton(
              icon: const Icon(Icons.share, size: 20),
              onPressed: () => Share.shareXFiles([XFile(output)]),
            ),
        ],
      ),
    );
  }

  /// Labels the operation that produced a history entry.
  ///
  /// Keyed by `EditOp.name`, which is what the chat controller writes, so the
  /// map has to cover the enum rather than the older hand-written op strings.
  /// An id with no label falls back to the id itself rather than to a blank
  /// row: seeing `unknown` tells us which id is missing, whereas an empty
  /// string looks like a rendering bug.
  String _labelFor(String op, AppLocalizations t) => switch (op) {
        'removeBg' => t.historyOpRemoveBg,
        'enhance' => t.historyOpEnhance,
        'shadow' => t.historyOpShadow,
        'relight' => t.historyOpRelight,
        'autoWhiteBalance' => t.historyOpWhiteBalance,
        'inpaint' => t.historyOpInpaint,
        'deblur' => t.historyOpDeblur,
        'lowLight' => t.historyOpLowLight,
        'upscaleFaithful' || 'upscaleCrisp' => t.historyOpUpscale,
        'portraitBlur' => t.historyOpPortraitBlur,
        'faceBrighten' => t.historyOpFaceBrighten,
        'autoStraighten' => t.historyOpStraighten,
        'perspectiveFix' => t.historyOpPerspectiveFix,
        'conversational' => t.historyOpAiEdit,
        _ => op,
      };

  String _formatDate(String iso, AppLocalizations t) {
    try {
      final dt = DateTime.parse(iso);
      final diff = DateTime.now().difference(dt);
      if (diff.inMinutes < 1) return t.timeJustNow;
      if (diff.inHours < 1) return t.timeMinutesAgo(diff.inMinutes);
      if (diff.inDays < 1) return t.timeHoursAgo(diff.inHours);
      if (diff.inDays < 7) return t.timeDaysAgo(diff.inDays);
      return '${dt.day}/${dt.month}/${dt.year}';
    } catch (_) {
      return iso;
    }
  }
}
