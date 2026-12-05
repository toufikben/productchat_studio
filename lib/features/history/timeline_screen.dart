import 'dart:io';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:share_plus/share_plus.dart';
import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';
import '../../services/storage_service.dart';
import '../../widgets/app_widgets.dart';
import 'history_l10n.dart';

class TimelineScreen extends ConsumerStatefulWidget {
  const TimelineScreen({super.key});
  @override
  ConsumerState<TimelineScreen> createState() => _TimelineScreenState();
}

class _TimelineScreenState extends ConsumerState<TimelineScreen> {
  String _filter = 'all';

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final all = StorageService().getHistory();
    final items =
        _filter == 'all' ? all : all.where((i) => i['op'] == _filter).toList();

    // Group by date
    final grouped = <String, List<Map<String, dynamic>>>{};
    for (final item in items) {
      final ts = item['ts'] as String? ?? '';
      final date = ts.isNotEmpty ? ts.substring(0, 10) : _unknownKey;
      grouped.putIfAbsent(date, () => []).add(item);
    }
    final sortedDates = grouped.keys.toList()..sort((a, b) => b.compareTo(a));

    return Scaffold(
      appBar: AppBar(
        title: Text(t?.timelineTitle ?? 'Timeline'),
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (v) => setState(() => _filter = v),
            itemBuilder: (_) => [
              PopupMenuItem(value: 'all', child: Text(t?.timelineAll ?? 'All')),
              // Built from the operations the app can still produce. The old
              // list was hard-coded and still offered Shadow, Relight and
              // Colorize, so a user could filter for something no newer entry
              // would ever match and conclude their edits had been lost.
              for (final op in HistoryOpL10n.filterableOps)
                PopupMenuItem(
                  value: op,
                  child: Text(t != null ? t.historyOpLabel(op) : op),
                ),
            ],
          ),
        ],
      ),
      body: items.isEmpty
          ? EmptyState(
              icon: Icons.timeline,
              title: t?.timelineEmptyTitle ?? 'No activity yet',
              subtitle: t?.timelineEmptySub ??
                  'Your edits will appear here in chronological order',
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: sortedDates.length,
              itemBuilder: (_, dateIndex) {
                final date = sortedDates[dateIndex];
                final dateItems = grouped[date]!;
                return _DateGroup(
                  date: date,
                  items: dateItems,
                  unknown: date == _unknownKey,
                );
              },
            ),
    );
  }

  /// Placeholder key for entries with no timestamp.
  ///
  /// A sentinel rather than the English word "Unknown": the grouping key is
  /// compared, sorted and only later turned into text, so it must not be
  /// language-dependent.
  static const _unknownKey = '__unknown__';
}

class _DateGroup extends StatelessWidget {
  final String date;
  final List<Map<String, dynamic>> items;
  final bool unknown;
  const _DateGroup({
    required this.date,
    required this.items,
    this.unknown = false,
  });

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.symmetric(vertical: 8),
          child: Row(
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: const BoxDecoration(
                  color: AppColors.primary,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                _formatDate(date, t),
                style: const TextStyle(
                  color: AppColors.textSecondary,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: 8),
              const Expanded(child: Divider(color: AppColors.border)),
              const SizedBox(width: 8),
              Text(
                '${items.length}',
                style: const TextStyle(
                  color: AppColors.textTertiary,
                  fontSize: 11,
                ),
              ),
            ],
          ),
        ),
        ...items.map((item) => _TimelineItem(item: item)),
        const SizedBox(height: 16),
      ],
    );
  }

  String _formatDate(String iso, AppLocalizations? t) {
    if (unknown) return t?.timelineUnknownDate ?? 'Unknown date';
    try {
      final dt = DateTime.parse(iso);
      final now = DateTime.now();
      if (dt.year == now.year && dt.month == now.month && dt.day == now.day) {
        return t?.timelineToday ?? 'Today';
      }
      final yesterday = now.subtract(const Duration(days: 1));
      if (dt.year == yesterday.year &&
          dt.month == yesterday.month &&
          dt.day == yesterday.day) {
        return t?.timelineYesterday ?? 'Yesterday';
      }
      // Day/month/year order is not universal, but a numeric date with a
      // four-digit year is unambiguous enough and avoids inventing a locale
      // date format the app does not otherwise ship.
      return '${dt.day}/${dt.month}/${dt.year}';
    } catch (_) {
      return iso;
    }
  }
}

class _TimelineItem extends StatelessWidget {
  final Map<String, dynamic> item;
  const _TimelineItem({required this.item});

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final output = item['output'] as String?;
    final op = item['op'] as String? ?? '';
    final ts = item['ts'] as String? ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 8, left: 16),
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.border),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: SizedBox(
              width: 48,
              height: 48,
              child: output != null && File(output).existsSync()
                  ? Image.file(File(output), fit: BoxFit.cover)
                  : Container(
                      color: AppColors.surfaceAlt,
                      child: Icon(_iconFor(op),
                          color: AppColors.textTertiary, size: 20),
                    ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  t != null ? t.historyOpLabel(op) : op,
                  style: const TextStyle(
                      fontSize: 13, fontWeight: FontWeight.w600),
                ),
                Text(
                  ts.length > 11 ? ts.substring(11, 16) : '',
                  style: const TextStyle(
                      color: AppColors.textTertiary, fontSize: 11),
                ),
              ],
            ),
          ),
          if (output != null && File(output).existsSync())
            IconButton(
              icon: const Icon(Icons.share, size: 18),
              onPressed: () => Share.shareXFiles([XFile(output)]),
            ),
        ],
      ),
    );
  }

  IconData _iconFor(String op) => switch (op) {
        'removeBg' => Icons.content_cut,
        'enhance' => Icons.high_quality,
        'shadow' => Icons.brightness_4,
        'relight' => Icons.light_mode,
        'colorize' => Icons.color_lens,
        'autoWhiteBalance' => Icons.tonality,
        'deblur' => Icons.blur_on,
        'lowLight' => Icons.nightlight_round,
        'upscaleCrisp' || 'upscaleFaithful' => Icons.zoom_out_map,
        'portraitBlur' => Icons.portrait,
        'faceBrighten' => Icons.face_retouching_natural,
        'autoStraighten' || 'perspectiveFix' => Icons.straighten,
        'inpaint' => Icons.healing,
        _ => Icons.image,
      };
}
