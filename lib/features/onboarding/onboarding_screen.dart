import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:go_router/go_router.dart';
import 'package:hive_flutter/hive_flutter.dart';

import '../../core/theme.dart';
import '../../l10n/app_localizations.dart';

/// The first-run walkthrough.
///
/// ## Why this exists
///
/// The app shipped with a single onboarding screen that no one ever saw: the
/// splash jumped straight to `/home`, so a new user landed in a grid of twenty
/// tool tiles with no idea what half of them do, whether any of it works
/// offline, or where their photos go. A feature nobody can find is not a
/// feature, and "is this private?" is the first question a seller asks before
/// pointing a camera at stock.
///
/// ## Structure
///
/// Five pages, each answering one question a new user actually has:
///
///   1. what is this app
///   2. how do I use it
///   3. does it need internet
///   4. are the results real
///   5. what happens to my photos
///
/// The fifth page is the privacy argument, and it is deliberately its own page
/// rather than a bullet on page one: local-first is the product's whole
/// difference from a cloud editor, so it gets a screen, a heading that says it
/// plainly, and four specific claims the user can check. A link opens the full
/// policy for anyone who wants the detail.
///
/// ## State
///
/// Completion is a single Hive flag, so it runs once. [reset] exists for the
/// settings screen, because "show me the intro again" is a reasonable request
/// and the alternative is reinstalling.
class OnboardingScreen extends StatefulWidget {
  const OnboardingScreen({super.key});

  /// Hive flag that records the walkthrough has been seen.
  static const seenKey = 'onboardingSeen';

  /// Whether the walkthrough still needs to run.
  static bool needsRun() {
    try {
      return Hive.box<dynamic>('settings').get(seenKey, defaultValue: false) !=
          true;
    } catch (_) {
      // If the box is unavailable, showing the intro is the safer failure: it
      // is a page the user can skip, not a wall they cannot pass.
      return true;
    }
  }

  /// Clears the flag so the walkthrough runs again on the next launch.
  static Future<void> reset() async {
    try {
      await Hive.box<dynamic>('settings').put(seenKey, false);
    } catch (_) {}
  }

  @override
  State<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends State<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  /// One entry per page. Keeping the copy in one list means the page count, the
  /// dots and the navigation all read the same number and cannot disagree.
  List<_Page> _pages(AppLocalizations t) => [
        _Page(
          icon: Icons.auto_awesome,
          accent: AppColors.primary,
          title: t.obP1Title,
          body: t.obP1Body,
          // The tool names come from the same localisation keys the dashboard
          // tiles use, so the first page shows what the app actually does
          // instead of describing it. If a tool is ever renamed on the home
          // screen, this strip changes with it.
          tools: [
            t.actionRemoveBg,
            t.actionEnhance,
            t.actionPortraitBlur,
            t.actionAutoFrame,
            t.actionRelight,
            t.actionUpscaleFaithful,
            t.actionReadLabel,
            t.actionRemoveText,
          ],
        ),
        _Page(
          icon: Icons.touch_app_outlined,
          accent: AppColors.primaryGlow,
          title: t.obP2Title,
          body: t.obP2Body,
        ),
        _Page(
          icon: Icons.cloud_off_outlined,
          accent: AppColors.success,
          title: t.obP3Title,
          body: t.obP3Body,
        ),
        _Page(
          icon: Icons.auto_fix_high_outlined,
          accent: AppColors.warning,
          title: t.obP4Title,
          body: t.obP4Body,
          privacy: false,
        ),
        _Page(
          icon: Icons.lock_outline,
          accent: AppColors.success,
          title: t.obP5Title,
          body: t.obP5Body,
          privacy: true,
        ),
      ];

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _finish() async {
    try {
      await Hive.box<dynamic>('settings').put(OnboardingScreen.seenKey, true);
    } catch (_) {}
    if (mounted) context.go('/home');
  }

  void _next(int last) {
    if (_page >= last) {
      _finish();
      return;
    }
    _controller.nextPage(
      duration: const Duration(milliseconds: 320),
      curve: Curves.easeOutCubic,
    );
  }

  @override
  Widget build(BuildContext context) {
    final t = AppLocalizations.of(context);
    final pages = _pages(t);
    final last = pages.length - 1;
    final isLast = _page == last;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            // Skip on every page but the last, where the primary action already
            // means "done". A skip that stays on the last page is a button that
            // does nothing.
            SizedBox(
              height: 48,
              child: Align(
                alignment: AlignmentDirectional.centerEnd,
                child: isLast
                    ? const SizedBox.shrink()
                    : TextButton(
                        onPressed: _finish,
                        child: Text(t.obSkip),
                      ),
              ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: pages.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (_, i) => _PageView(
                  page: pages[i],
                  t: t,
                ),
              ),
            ),
            _Dots(count: pages.length, active: _page),
            Padding(
              padding: const EdgeInsets.fromLTRB(24, 16, 24, 24),
              child: Row(
                children: [
                  // The back control is intrinsic and the primary action takes
                  // whatever is left. A fixed-width primary button overflowed
                  // this row at 360 dp in English and by 32 px in Arabic at
                  // 1.6x font - the two cases this row has to survive. Letting
                  // the primary action grow instead of fixing its width makes
                  // overflow impossible and reads better on the last page,
                  // where "start creating" is the only control.
                  if (_page > 0) ...[
                    TextButton(
                      onPressed: () => _controller.previousPage(
                        duration: const Duration(milliseconds: 280),
                        curve: Curves.easeOutCubic,
                      ),
                      child: Text(t.obBack),
                    ),
                    const SizedBox(width: 12),
                  ],
                  Expanded(
                    child: FilledButton(
                      onPressed: () => _next(last),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                      child: Text(isLast ? t.obStart : t.obNext),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Page {
  final IconData icon;
  final Color accent;
  final String title;
  final String body;

  /// When true the page also renders the four privacy guarantees and the link
  /// to the full policy.
  final bool privacy;

  /// Real tool names, shown as chips under the copy on the first page. Empty
  /// everywhere else.
  final List<String> tools;

  const _Page({
    required this.icon,
    required this.accent,
    required this.title,
    required this.body,
    this.privacy = false,
    this.tools = const [],
  });
}

class _PageView extends StatelessWidget {
  final _Page page;
  final AppLocalizations t;

  const _PageView({required this.page, required this.t});

  @override
  Widget build(BuildContext context) {
    final text = Theme.of(context).textTheme;
    // Centre the content in the available height instead of pinning it to the
    // top. Before this, pages one to four left a third of the screen empty
    // below the body and the dots sat stranded at the bottom. The
    // ConstrainedBox keeps a minimum height equal to the viewport so the
    // centring applies, while the scroll view still takes over when a long
    // translation or an enlarged system font makes the content taller than the
    // screen - centring must never clip.
    return LayoutBuilder(
      builder: (context, constraints) => SingleChildScrollView(
        padding: const EdgeInsets.symmetric(horizontal: 32),
        child: ConstrainedBox(
          constraints: BoxConstraints(minHeight: constraints.maxHeight),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              const SizedBox(height: 16),
              Container(
                width: 132,
                height: 132,
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  gradient: RadialGradient(
                    colors: [
                      page.accent.withValues(alpha: 0.32),
                      page.accent.withValues(alpha: 0.04),
                    ],
                  ),
                  border: Border.all(
                    color: page.accent.withValues(alpha: 0.45),
                    width: 1.5,
                  ),
                ),
                child: Icon(page.icon, size: 62, color: page.accent),
              )
                  .animate(key: ValueKey(page.title))
                  .scale(duration: 420.ms, curve: Curves.easeOutBack)
                  .fadeIn(duration: 260.ms),
              const SizedBox(height: 32),
              Text(
                page.title,
                textAlign: TextAlign.center,
                style: text.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                  height: 1.25,
                ),
              ).animate(key: ValueKey('t${page.title}')).fadeIn(delay: 80.ms),
              const SizedBox(height: 16),
              Text(
                page.body,
                textAlign: TextAlign.center,
                style: text.bodyLarge?.copyWith(
                  color: AppColors.textSecondary,
                  height: 1.55,
                ),
              ).animate(key: ValueKey('b${page.title}')).fadeIn(delay: 160.ms),
              if (page.tools.isNotEmpty) ...[
                const SizedBox(height: 26),
                _ToolStrip(tools: page.tools, accent: page.accent),
              ],
              if (page.privacy) ...[
                const SizedBox(height: 24),
                _PrivacyGuarantees(t: t),
              ],
              const SizedBox(height: 24),
            ],
          ),
        ),
      ),
    );
  }
}

/// The tool names the app actually ships, as chips.
///
/// Page one says "twenty tools"; this shows them. A user scanning the intro
/// wants to see "Remove BG, Enhance, Portrait blur, Upscale" rather than trust
/// a number, and a wrap that flows to as many lines as it needs keeps the strip
/// correct in every language instead of assuming eight chips fit one row.
class _ToolStrip extends StatelessWidget {
  final List<String> tools;
  final Color accent;
  const _ToolStrip({required this.tools, required this.accent});

  @override
  Widget build(BuildContext context) {
    return Wrap(
      alignment: WrapAlignment.center,
      spacing: 8,
      runSpacing: 8,
      children: [
        for (final tool in tools)
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
            decoration: BoxDecoration(
              color: accent.withValues(alpha: 0.10),
              borderRadius: BorderRadius.circular(20),
              border: Border.all(color: accent.withValues(alpha: 0.28)),
            ),
            child: Text(
              tool,
              style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ),
      ],
    );
  }
}

/// The four claims a local-first app can make, each one specific enough to be
/// falsifiable. "We care about privacy" is a sentence any app can print; "no
/// image ever leaves this device" is a claim the user can verify by turning on
/// airplane mode, which is why these are worded that way.
class _PrivacyGuarantees extends StatelessWidget {
  final AppLocalizations t;
  const _PrivacyGuarantees({required this.t});

  @override
  Widget build(BuildContext context) {
    final items = [t.obPrivB1, t.obPrivB2, t.obPrivB3, t.obPrivB4];
    return Column(
      children: [
        for (final item in items)
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 5),
            child: Row(
              children: [
                const Icon(Icons.check_circle,
                    size: 20, color: AppColors.success),
                const SizedBox(width: 10),
                Expanded(
                  child: Text(
                    item,
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                          color: AppColors.textPrimary,
                          height: 1.4,
                        ),
                  ),
                ),
              ],
            ),
          ),
        const SizedBox(height: 12),
        TextButton.icon(
          onPressed: () => context.push('/privacy'),
          icon: const Icon(Icons.open_in_new, size: 18),
          label: Text(t.obPrivReadFull),
        ),
      ],
    );
  }
}

class _Dots extends StatelessWidget {
  final int count;
  final int active;
  const _Dots({required this.count, required this.active});

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.center,
      children: [
        for (var i = 0; i < count; i++)
          AnimatedContainer(
            duration: const Duration(milliseconds: 250),
            margin: const EdgeInsets.symmetric(horizontal: 4),
            width: i == active ? 22 : 8,
            height: 8,
            decoration: BoxDecoration(
              color: i == active
                  ? AppColors.primary
                  : AppColors.textTertiary.withValues(alpha: 0.45),
              borderRadius: BorderRadius.circular(4),
            ),
          ),
      ],
    );
  }
}
