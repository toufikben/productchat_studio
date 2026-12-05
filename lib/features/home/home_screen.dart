import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:image_picker/image_picker.dart';
import '../../core/theme.dart';
import '../../core/feature_flags.dart';
import '../../l10n/app_localizations.dart';
import '../../models/edit_request.dart';
import '../../widgets/floating_nav_bar.dart';
import '../chat/chat_screen.dart';
import '../editor/editor_screen.dart';
import '../batch/batch_screen.dart';
import '../settings/settings_screen.dart';
import '../../services/operation_gate.dart';
import '../../services/error_l10n.dart';
import '../../services/history_service.dart';
import '../../services/billing_service.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _navIndex = 0;

  List<NavItem> _navItems(BuildContext context) {
    final t = AppLocalizations.of(context);
    return [
      NavItem(
          icon: Icons.home_outlined, activeIcon: Icons.home, label: t.navHome),
      NavItem(
          icon: Icons.chat_outlined, activeIcon: Icons.chat, label: t.navChat),
      NavItem(
          icon: Icons.edit_outlined,
          activeIcon: Icons.edit,
          label: t.navEditor),
      NavItem(
          icon: Icons.layers_outlined,
          activeIcon: Icons.layers,
          label: t.navBatch),
      NavItem(
          icon: Icons.settings_outlined,
          activeIcon: Icons.settings,
          label: t.navSettings),
    ];
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.bg,
      body: Stack(
        children: [
          NavBarClearance(
            value: FeatureFlags.floatingNavBar
                ? FloatingNavBar.clearance(
                    MediaQuery.viewPaddingOf(context).bottom)
                : 0,
            child: _buildPage(),
          ),
          if (FeatureFlags.floatingNavBar)
            FloatingNavBar(
              currentIndex: _navIndex,
              onTap: (i) => setState(() => _navIndex = i),
              items: _navItems(context),
            ),
        ],
      ),
    );
  }

  Widget _buildPage() {
    switch (_navIndex) {
      case 0:
        return const _HomeDashboard();
      case 1:
        return const ChatScreen();
      case 2:
        return const EditorScreen();
      case 3:
        return const BatchScreen();
      case 4:
        return const SettingsScreen();
      default:
        return const _HomeDashboard();
    }
  }
}

class _HomeDashboard extends ConsumerWidget {
  const _HomeDashboard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final t = AppLocalizations.of(context);
    final credits = ref.watch(billingProvider).credits;
    final history = historyService.all();
    // The floating bar lifts itself by the system inset, so the scrollable
    // content has to make the same amount of room or the last row hides
    // behind it.
    final navClearance = 20.0 + NavBarClearance.of(context);

    return SafeArea(
      child: SingleChildScrollView(
        padding: EdgeInsets.fromLTRB(20, 20, 20, navClearance),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(t.homeWelcomeBack,
                          style: Theme.of(context).textTheme.bodyLarge),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text(t.appName,
                            maxLines: 1,
                            style: Theme.of(context).textTheme.displayLarge),
                      ),
                    ],
                  ),
                ),
                Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                  decoration: BoxDecoration(
                    color: AppColors.warning.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: AppColors.warning.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      const Icon(Icons.bolt,
                          size: 16, color: AppColors.warning),
                      const SizedBox(width: 4),
                      Text('$credits',
                          style: const TextStyle(
                            color: AppColors.warning,
                            fontWeight: FontWeight.w600,
                          )),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Text(AppLocalizations.of(context).homeQuickActions,
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              AppLocalizations.of(context).homePickHint,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textTertiary,
                  ),
            ),
            const SizedBox(height: 12),
            // Every action here used to be a plain navigation to `/editor` or
            // `/chat` with no image and no operation attached. Tapping "Shadow"
            // opened the editor, which then said "Upload an image from chat
            // first" — a dead end with no way to load a photo from it. The
            // label promised a result and delivered a screen.
            //
            // Each action now picks its own photo and performs its own
            // operation, so the label is a description of what will happen.
            // The tile width has to come from the box the Wrap actually gets,
            // not from the screen. `MediaQuery.sizeOf` reports the window, so
            // any padding between the window and this row is invisible to it -
            // and the old formula subtracted a hard-coded 40 that only matched
            // the dashboard's own padding by coincidence. On a 320dp phone the
            // 88dp floor then forced 3x88 + 2x12 = 288 into 280 available and
            // silently dropped the third tile onto its own row.
            LayoutBuilder(
              builder: (context, constraints) {
                const gap = 12.0;
                final side =
                    ((constraints.maxWidth - gap * 2) / 3).clamp(72.0, 132.0);
                return Wrap(
                  spacing: gap,
                  runSpacing: gap,
                  children: [
                    _QuickActionTile(
                      side: side,
                      icon: Icons.content_cut,
                      label: AppLocalizations.of(context).actionRemoveBg,
                      color: AppColors.primary,
                      onTap: () => _run(context, ref, EditOp.removeBg),
                    ),
                    _QuickActionTile(
                      side: side,
                      icon: Icons.auto_awesome,
                      label: AppLocalizations.of(context).actionEnhance,
                      color: AppColors.success,
                      onTap: () => _run(context, ref, EditOp.enhance),
                    ),
                    _QuickActionTile(
                      side: side,
                      icon: Icons.blur_on,
                      label: AppLocalizations.of(context).actionPortraitBlur,
                      color: AppColors.primaryGlow,
                      onTap: () => _run(context, ref, EditOp.portraitBlur),
                    ),
                    _QuickActionTile(
                      side: side,
                      icon: Icons.brightness_4,
                      label: AppLocalizations.of(context).actionShadow,
                      color: AppColors.warning,
                      onTap: () => _run(context, ref, EditOp.shadow),
                    ),
                    _QuickActionTile(
                      side: side,
                      icon: Icons.light_mode,
                      label: AppLocalizations.of(context).actionRelight,
                      color: AppColors.warning,
                      onTap: () => _run(context, ref, EditOp.relight),
                    ),
                    _QuickActionTile(
                      side: side,
                      icon: Icons.wb_sunny_outlined,
                      label: AppLocalizations.of(context).actionWhiteBalance,
                      color: AppColors.primary,
                      onTap: () => _run(context, ref, EditOp.autoWhiteBalance),
                    ),
                    _QuickActionTile(
                      side: side,
                      icon: Icons.memory,
                      label: AppLocalizations.of(context).actionModelPacks,
                      color: AppColors.textSecondary,
                      onTap: () => context.push('/models'),
                    ),
                  ],
                );
              },
            ),
            const SizedBox(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(AppLocalizations.of(context).homeRecent,
                    style: Theme.of(context).textTheme.titleLarge),
                TextButton(
                    onPressed: () => context.push('/history'),
                    child: Text(AppLocalizations.of(context).homeSeeAll)),
              ],
            ),
            const SizedBox(height: 12),
            // A scroll view cannot host Expanded: there is no bounded height for
            // it to fill. The recent grid therefore takes its own intrinsic
            // height instead, and the whole page scrolls - which is also what
            // makes the last row reachable on a short phone instead of fighting
            // the floating bar for pixels that do not exist.
            history.isEmpty
                ? Padding(
                    padding: const EdgeInsets.symmetric(vertical: 28),
                    child: Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.photo_library_outlined, size: 44),
                          const SizedBox(height: 8),
                          Text(t.homeNoProjects),
                          TextButton(
                              onPressed: () => context.push('/chat'),
                              child: Text(t.homeCreateFirst)),
                        ],
                      ),
                    ),
                  )
                : GridView.builder(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 3,
                      crossAxisSpacing: 10,
                      mainAxisSpacing: 10,
                    ),
                    itemCount: history.length,
                    itemBuilder: (_, i) {
                      final entry = history[i];
                      final path = entry.path;
                      final validPath = File(path).existsSync();
                      return InkWell(
                        onTap: !validPath
                            ? null
                            : () => context.push('/editor', extra: path),
                        child: Container(
                          decoration: BoxDecoration(
                            color: AppColors.surfaceAlt,
                            borderRadius: BorderRadius.circular(12),
                            border: Border.all(color: AppColors.border),
                          ),
                          child: validPath
                              ? Image.file(File(path), fit: BoxFit.cover)
                              : const Center(
                                  child: Icon(Icons.image_outlined,
                                      color: AppColors.textTertiary, size: 24)),
                        ),
                      );
                    },
                  ),
          ],
        ),
      ),
    );
  }

  /// Picks a photo, runs [op] on it, and opens the editor on the result.
  ///
  /// The failure path matters as much as the success path: every native AI
  /// service returns an `EditResult` with `ok == false` rather than throwing,
  /// so a caller that only checks for an exception reports success on a
  /// no-op. This shows the service's own message instead.
  Future<void> _run(
    BuildContext context,
    WidgetRef ref,
    EditOp op,
  ) async {
    final picked = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      imageQuality: 95,
    );
    if (picked == null) return;
    if (!context.mounted) return;

    // Read before the next await: the widget may be gone by the time the
    // snackbar is built, and a lookup then would throw.
    final t = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = GoRouter.of(context);

    // Inline progress: the graph compile plus inference can take seconds on a
    // mid-range phone, and a frozen screen reads as a crash. Not `const`,
    // because the label comes from the localisation lookup.
    final progress = showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (_) => Center(
        child: Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(
                  width: 20,
                  height: 20,
                  child: CircularProgressIndicator(strokeWidth: 2),
                ),
                const SizedBox(width: 14),
                Text(AppLocalizations.of(context).homeWorking),
              ],
            ),
          ),
        ),
      ),
    );

    // Routed through the gate, not straight to AiService: the dashboard actions
    // bypassed billing entirely, so every one of them was free for every user
    // while the same operation from the editor charged. Same operation, two
    // prices, depending on which button was pressed.
    final result = await OperationGate().run(picked.path, op);

    // Close the progress dialog by its own route, not the router: the dialog is
    // pushed on the Navigator, and calling `GoRouter.pop` here would pop the
    // page underneath it instead.
    if (context.mounted) Navigator.of(context, rootNavigator: true).pop();
    await progress;

    if (!result.ok || result.outputPath == null) {
      messenger.showSnackBar(
        SnackBar(
            content: Text(
                localisedError(result.error, t, fallback: t.errorGeneric))),
      );
      return;
    }
    navigator.push('/editor', extra: result.outputPath);
  }
}

class _QuickActionTile extends StatelessWidget {
  final double side;
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickActionTile({
    required this.side,
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    // The width is decided by the row that owns these tiles, from the width it
    // was actually given. Reading MediaQuery here would report the window and
    // ignore the padding around it, which is how three tiles ended up 8dp too
    // wide for their own row on a 320dp phone.
    return SizedBox(
      width: side,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 8),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            children: [
              Container(
                width: 40,
                height: 40,
                decoration: BoxDecoration(
                  color: color.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(icon, color: color, size: 20),
              ),
              const SizedBox(height: 8),
              Text(
                label,
                maxLines: 2,
                textAlign: TextAlign.center,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
