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
import '../../services/free_quota_service.dart';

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
    final billing = ref.watch(billingProvider);
    final isPro = billing.proService.isPro;
    // A Free user never spends credits - the monthly allowance is the currency,
    // and credit packs are not offered on the paywall. So `credits` is a dead 0
    // that can never move. Showing it was a real defect measured on the phone
    // (Dec 2026): the home pill read "0" next to a paywall that says "Free
    // monthly images 26/30". Free users now see the number they actually burn.
    final quota = ref.watch(freeQuotaProvider);
    final badgeCount = isPro ? billing.credits : quota.remaining;
    final badgeAccent = isPro ? AppColors.warning : AppColors.primary;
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
                    color: badgeAccent.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                        color: badgeAccent.withValues(alpha: 0.3)),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(isPro ? Icons.bolt : Icons.photo_outlined,
                          size: 16, color: badgeAccent),
                      const SizedBox(width: 4),
                      Text('$badgeCount',
                          style: TextStyle(
                            color: badgeAccent,
                            fontWeight: FontWeight.w600,
                          )),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Text(t.homeQuickActions,
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 4),
            Text(
              t.homePickHint,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textTertiary,
                  ),
            ),
            const SizedBox(height: 16),
            // Every action picks its own photo and runs its own operation, so
            // the label is a description of what will happen rather than a
            // navigation to a screen that then has nothing to work on.
            //
            // The dashboard used to show seven tiles against twenty-one
            // implemented operations, which undersold the app badly: most of
            // what it can do was reachable only from the editor toolbar. The
            // groups below mirror the four download packs, so the dashboard and
            // the Models screen describe the same app.
            _ActionSection(
              title: t.homeSectionClean,
              actions: [
                _HomeAction(Icons.content_cut, t.actionRemoveBg,
                    AppColors.primary, EditOp.removeBg),
                _HomeAction(Icons.auto_fix_high, t.actionEnhance,
                    AppColors.success, EditOp.enhance),
                _HomeAction(Icons.blur_on, t.actionPortraitBlur,
                    AppColors.primaryGlow, EditOp.portraitBlur),
                _HomeAction(Icons.crop_free, t.actionAutoFrame,
                    AppColors.primaryGlow, EditOp.autoFrame),
              ],
            ),
            _ActionSection(
              title: t.homeSectionLight,
              actions: [
                _HomeAction(Icons.brightness_4, t.actionShadow,
                    AppColors.warning, EditOp.shadow),
                _HomeAction(Icons.light_mode, t.actionRelight,
                    AppColors.warning, EditOp.relight),
                _HomeAction(Icons.wb_sunny_outlined, t.actionWhiteBalance,
                    AppColors.primary, EditOp.autoWhiteBalance),
                _HomeAction(Icons.face_retouching_natural, t.actionFaceBrighten,
                    AppColors.success, EditOp.faceBrighten),
                _HomeAction(Icons.straighten, t.actionStraighten,
                    AppColors.textSecondary, EditOp.autoStraighten),
                _HomeAction(Icons.rotate_right, t.actionFixAngle,
                    AppColors.textSecondary, EditOp.perspectiveFix),
              ],
            ),
            _ActionSection(
              title: t.homeSectionDetail,
              actions: [
                _HomeAction(Icons.auto_awesome, t.actionDeblur,
                    AppColors.success, EditOp.deblur),
                _HomeAction(Icons.nightlight_round, t.actionLowLight,
                    AppColors.primaryGlow, EditOp.lowLight),
                _HomeAction(Icons.hd_outlined, t.actionUpscaleFaithful,
                    AppColors.primary, EditOp.upscaleFaithful),
                _HomeAction(Icons.auto_awesome_motion, t.actionUpscaleCrisp,
                    AppColors.primaryGlow, EditOp.upscaleCrisp),
              ],
            ),
            _ActionSection(
              title: t.homeSectionText,
              actions: [
                _HomeAction(Icons.text_fields, t.actionReadLabel,
                    AppColors.warning, EditOp.readLabel),
                _HomeAction(Icons.format_color_reset, t.actionRemoveText,
                    AppColors.danger, EditOp.removeText),
                _HomeAction(Icons.manage_search, t.actionSearchableExport,
                    AppColors.primary, EditOp.searchableExport),
                _HomeAction(Icons.person_outline, t.actionPortraitCutout,
                    AppColors.primaryGlow, EditOp.portraitCutout),
                _HomeAction(Icons.touch_app_outlined, t.actionTapToSelect,
                    AppColors.primary, null,
                    route: '/tap-select'),
                _HomeAction(Icons.wallpaper_outlined, t.actionReplaceBg,
                    AppColors.success, null,
                    route: '/backdrop'),
                _HomeAction(Icons.storefront_outlined, t.actionPublish,
                    AppColors.primary, null,
                    route: '/publish'),
                _HomeAction(Icons.open_in_full, t.actionExtend,
                    AppColors.primaryGlow, null,
                    route: '/extend'),
                _HomeAction(Icons.face_retouching_natural, t.actionBeautyLight,
                    AppColors.warning, EditOp.beautyLight),
                _HomeAction(Icons.grade_outlined, t.actionQuality,
                    AppColors.success, EditOp.qualityCheck),
                _HomeAction(Icons.memory, t.actionModelPacks,
                    AppColors.textSecondary, null),
              ],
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

/// One action on the dashboard: an icon, a label, a colour, and either an
/// operation to run or null for a plain navigation.
class _HomeAction {
  final IconData icon;
  final String label;
  final Color color;

  /// The operation to run, or null when the tile does not run one directly.
  final EditOp? op;

  /// A route to push after the photo is picked, for operations that need the
  /// photo's own pixels before they can start - tap-to-select has to know where
  /// the user touched, which cannot be collected before the image exists.
  final String? route;

  const _HomeAction(this.icon, this.label, this.color, this.op, {this.route});
}

/// A titled group of action tiles.
///
/// The tile width comes from the box this row is actually given, never from
/// `MediaQuery.sizeOf`: the latter reports the window, so any padding between
/// window and row is invisible to it, which is how three tiles once ended up
/// too wide for their own row on a 320dp phone and wrapped one per line.
class _ActionSection extends ConsumerWidget {
  const _ActionSection({required this.title, required this.actions});

  final String title;
  final List<_HomeAction> actions;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Padding(
          padding: const EdgeInsets.only(bottom: 8),
          child: Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
                  color: AppColors.textTertiary,
                  fontWeight: FontWeight.w600,
                  letterSpacing: .4,
                ),
          ),
        ),
        LayoutBuilder(
          builder: (context, constraints) {
            const gap = 10.0;

            // Four columns when they fit, three when they do not. The width is
            // solved for the column count rather than clamped afterwards: a
            // 320dp phone leaves 280dp after the page padding, and four 64dp
            // tiles plus three 10dp gaps need 286, so a fixed four-column
            // formula would push the last tile onto its own row and turn the
            // grid back into a ragged list. Dropping to three columns keeps
            // every row full at every width the app supports.
            var columns = 4;
            var side = (constraints.maxWidth - gap * (columns - 1)) / columns;
            while (side < 64 && columns > 2) {
              columns--;
              side = (constraints.maxWidth - gap * (columns - 1)) / columns;
            }
            side = side.clamp(64.0, 110.0).toDouble();
            return Wrap(
              spacing: gap,
              runSpacing: gap,
              children: [
                for (final a in actions)
                  _QuickActionTile(
                    side: side,
                    icon: a.icon,
                    label: a.label,
                    color: a.color,
                    onTap: () => a.route != null
                        ? _pickThenPush(context, a.route!)
                        : a.op == null
                            ? context.push('/models')
                            : _run(context, a.op!),
                  ),
              ],
            );
          },
        ),
        const SizedBox(height: 20),
      ],
    );
  }
}

/// Picks a photo, runs [op] on it, and opens the editor on the result.
///
/// `imageQuality` is deliberately **not** passed. Supplying it forces
/// image_picker onto the legacy `ACTION_GET_CONTENT` path, which opens a
/// *multi-select* picker whose "Done" returned null on the test device - so
/// every Quick Action silently did nothing. Without it, Android 13+ uses the
/// system photo picker in single-select mode: one tap returns the photo and the
/// operation runs. The extra re-encode `imageQuality` buys is not worth a
/// picker that never delivers a file.
///
/// The failure path matters as much as the success path: every native AI
/// service returns an `EditResult` with `ok == false` rather than throwing,
/// so a caller that only checks for an exception reports success on a
/// no-op. This shows the service's own message instead.
Future<void> _run(
  BuildContext context,
  EditOp op,
) async {
  final picked = await ImagePicker().pickImage(
    source: ImageSource.gallery,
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
          content:
              Text(localisedError(result.error, t, fallback: t.errorGeneric))),
    );
    return;
  }
  navigator.push('/editor', extra: result.outputPath);
}

/// Picks a photo, then opens [route] on it.
///
/// Separate from `_run` because the operation cannot be dispatched from here:
/// tap-to-select needs a point inside the photo, and that gesture belongs on a
/// screen that owns the image's coordinates.
Future<void> _pickThenPush(BuildContext context, String route) async {
  final picked = await ImagePicker().pickImage(
    source: ImageSource.gallery,
  );
  if (picked == null || !context.mounted) return;
  context.push(route, extra: picked.path);
}
