import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'theme.dart';
import '../l10n/app_localizations.dart';
import '../features/splash/splash_screen.dart';
import '../features/onboarding/onboarding_screen.dart';
import '../features/home/home_screen.dart';
import '../features/chat/chat_screen.dart';
import '../features/chat/chat_studio_screen.dart';
import '../features/chat/chat_history_screen.dart';
import '../features/editor/editor_screen.dart';
import '../features/editor/backdrop_screen.dart';
import '../features/editor/mask_painter_screen.dart';
import '../features/editor/tap_to_select_screen.dart';
import '../features/editor/publish_screen.dart';
import '../features/editor/extend_screen.dart';
import '../features/editor/presets_screen.dart';
import '../features/editor/filters_screen.dart';
import '../features/editor/compare_screen.dart';
import '../features/recipes/recipes_screen.dart';
import '../features/compliance/compliance_screen.dart';
import '../features/settings/settings_screen.dart';
import '../features/settings/faq_screen.dart';
import '../features/settings/support_screen.dart';
import '../features/settings/legal_screen.dart';
import '../features/settings/models_screen.dart';
import '../features/settings/brand_screen.dart';
import '../features/settings/developer_screen.dart';
import '../features/developer/crash_logs_screen.dart';
import '../features/settings/marketplace_screen.dart';
import '../features/settings/about_screen.dart';
import '../features/settings/feedback_screen.dart';
import '../features/settings/update_screen.dart';
import '../features/settings/favorites_screen.dart';
import '../features/settings/referral_screen.dart';
import '../features/settings/analytics_screen.dart';
import '../features/settings/roadmap_screen.dart';
import '../features/settings/voice_settings_screen.dart';
import '../features/settings/voice_presets_screen.dart';
import '../features/settings/onboarding_tips_screen.dart';
import '../features/chat/voice_search_screen.dart';
import '../features/billing/paywall_screen.dart';
import '../features/billing/subscription_status_screen.dart';
import '../features/billing/promo_code_screen.dart';
import '../features/billing/refund_policy_screen.dart';
import '../features/history/history_screen.dart';
import '../features/history/timeline_screen.dart';
import '../features/batch/batch_screen.dart';
import '../features/advanced/ai_description_screen.dart';

final routerProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/splash',
    routes: [
      // ─── Splash & Onboarding ───
      GoRoute(path: '/splash', builder: (_, __) => const SplashScreen()),
      GoRoute(
          path: '/onboarding', builder: (_, __) => const OnboardingScreen()),

      // ─── Home (with Floating Nav) ───
      GoRoute(path: '/', builder: (_, __) => const HomeScreen()),
      GoRoute(path: '/home', builder: (_, __) => const HomeScreen()),

      // ─── Chat ───
      GoRoute(path: '/chat', builder: (_, __) => const ChatScreen()),
      GoRoute(
          path: '/chat-studio', builder: (_, __) => const ChatStudioScreen()),
      GoRoute(
          path: '/chat-history', builder: (_, __) => const ChatHistoryScreen()),

      // ─── Editor ───
      GoRoute(
        path: '/editor',
        builder: (_, s) => EditorScreen(
          imagePath: _stringExtra(s.extra) ??
              _stringExtra(s.uri.queryParameters['imagePath']),
        ),
      ),
      GoRoute(
        path: '/mask-painter',
        builder: (_, s) {
          final path = _stringExtra(s.extra);
          return path == null
              ? const _InvalidRouteScreen(message: 'ROUTE_IMAGE_REQUIRED')
              : MaskPainterScreen(imagePath: path);
        },
      ),
      // Replace background collects a colour choice, so it opens on the photo
      // rather than running from a tile.
      GoRoute(
        path: '/backdrop',
        builder: (_, s) {
          final path = _stringExtra(s.extra);
          return path == null
              ? const _InvalidRouteScreen(message: 'ROUTE_IMAGE_REQUIRED')
              : BackdropScreen(imagePath: path);
        },
      ),
      // Tap to select needs the photo before it opens: the gesture it collects
      // is meaningless without one.
      GoRoute(
        path: '/tap-select',
        builder: (_, s) {
          final path = _stringExtra(s.extra);
          return path == null
              ? const _InvalidRouteScreen(message: 'ROUTE_IMAGE_REQUIRED')
              : TapToSelectScreen(imagePath: path);
        },
      ),
      // Preparing a listing needs the photo, because the marketplace choice
      // determines how that photo is reshaped.
      GoRoute(
        path: '/publish',
        builder: (_, s) {
          final path = _stringExtra(s.extra);
          return path == null
              ? const _InvalidRouteScreen(message: 'ROUTE_IMAGE_REQUIRED')
              : PublishScreen(imagePath: path);
        },
      ),
      // Extending the canvas needs the photo twice over: its size determines
      // every plan the screen offers.
      GoRoute(
        path: '/extend',
        builder: (_, s) {
          final path = _stringExtra(s.extra);
          return path == null
              ? const _InvalidRouteScreen(message: 'ROUTE_IMAGE_REQUIRED')
              : ExtendScreen(imagePath: path);
        },
      ),
      GoRoute(path: '/presets', builder: (_, __) => const PresetsScreen()),
      GoRoute(
        path: '/filters',
        builder: (_, s) {
          final path = _stringExtra(s.extra);
          return path == null
              ? const _InvalidRouteScreen(message: 'ROUTE_IMAGE_REQUIRED')
              : FiltersScreen(imagePath: path);
        },
      ),
      GoRoute(
        path: '/compare',
        builder: (_, s) {
          final args = _stringMapExtra(s.extra);
          final before = args?['before'];
          final after = args?['after'];
          if (before == null || after == null) {
            return const _InvalidRouteScreen(
                message: 'ROUTE_COMPARISON_REQUIRED');
          }
          return CompareScreen(
            beforePath: before,
            afterPath: after,
          );
        },
      ),

      // ─── Advanced ───
      GoRoute(
        path: '/ai-description',
        builder: (_, s) {
          final path = _stringExtra(s.extra);
          return path == null
              ? const _InvalidRouteScreen(message: 'ROUTE_IMAGE_REQUIRED')
              : AIDescriptionScreen(imagePath: path);
        },
      ),

      // ─── Features ───
      GoRoute(path: '/recipes', builder: (_, __) => const RecipesScreen()),
      GoRoute(
          path: '/compliance', builder: (_, __) => const ComplianceScreen()),
      GoRoute(path: '/batch', builder: (_, __) => const BatchScreen()),
      GoRoute(path: '/history', builder: (_, __) => const HistoryScreen()),
      GoRoute(path: '/tips', builder: (_, __) => const OnboardingTipsScreen()),
      GoRoute(path: '/timeline', builder: (_, __) => const TimelineScreen()),

      // ─── Billing ───
      GoRoute(path: '/paywall', builder: (_, __) => const PaywallScreen()),
      GoRoute(
          path: '/subscription-status',
          builder: (_, __) => const SubscriptionStatusScreen()),
      GoRoute(path: '/promo-code', builder: (_, __) => const PromoCodeScreen()),
      GoRoute(
          path: '/refund-policy',
          builder: (_, __) => const RefundPolicyScreen()),

      // ─── Settings ───
      GoRoute(path: '/settings', builder: (_, __) => const SettingsScreen()),
      GoRoute(path: '/models', builder: (_, __) => const ModelsScreen()),
      GoRoute(path: '/brand', builder: (_, __) => const BrandScreen()),
      GoRoute(
          path: '/developer',
          redirect: (_, __) => kDebugMode ? null : '/',
          builder: (_, __) => const DeveloperScreen()),
      GoRoute(path: '/crash-logs', builder: (_, __) => const CrashLogsScreen()),
      GoRoute(
          path: '/marketplace', builder: (_, __) => const MarketplaceScreen()),
      GoRoute(path: '/about', builder: (_, __) => const AboutScreen()),
      GoRoute(path: '/feedback', builder: (_, __) => const FeedbackScreen()),
      GoRoute(path: '/update', builder: (_, __) => const UpdateScreen()),
      GoRoute(path: '/favorites', builder: (_, __) => const FavoritesScreen()),
      GoRoute(path: '/referral', builder: (_, __) => const ReferralScreen()),
      GoRoute(path: '/analytics', builder: (_, __) => const AnalyticsScreen()),
      GoRoute(path: '/roadmap', builder: (_, __) => const RoadmapScreen()),
      GoRoute(
          path: '/voice-settings',
          builder: (_, __) => const VoiceSettingsScreen()),
      GoRoute(
          path: '/voice-presets',
          builder: (_, __) => const VoicePresetsScreen()),
      GoRoute(
          path: '/voice-search', builder: (_, __) => const VoiceSearchScreen()),

      // ─── Support ───
      GoRoute(path: '/faq', builder: (_, __) => const FAQScreen()),
      GoRoute(path: '/support', builder: (_, __) => const SupportScreen()),

      // ─── Legal ───
      GoRoute(
        path: '/privacy',
        builder: (_, __) => const LegalScreen(),
      ),
      GoRoute(
        path: '/terms',
        builder: (_, __) => const LegalScreen(),
      ),
    ],
    errorBuilder: (c, s) => Scaffold(
      body: Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.error_outline, size: 64, color: AppColors.danger),
            const SizedBox(height: 16),
            Text(AppLocalizations.of(c)?.routePageNotFound ?? 'Page not found',
                style: Theme.of(c).textTheme.titleLarge),
            const SizedBox(height: 16),
            FilledButton(
              onPressed: () => c.go('/home'),
              child: Text(AppLocalizations.of(c)?.routeGoHome ?? 'Go Home'),
            ),
          ],
        ),
      ),
    ),
  );
});

String? _stringExtra(Object? extra) =>
    extra is String && extra.trim().isNotEmpty ? extra : null;

Map<String, String>? _stringMapExtra(Object? extra) {
  if (extra is! Map) return null;
  final result = <String, String>{};
  for (final entry in extra.entries) {
    if (entry.key is String && entry.value is String) {
      result[entry.key as String] = entry.value as String;
    }
  }
  return result;
}

class _InvalidRouteScreen extends StatelessWidget {
  final String message;
  const _InvalidRouteScreen({required this.message});

  /// Resolves the route's token into the user's language.
  ///
  /// The route table writes `ROUTE_IMAGE_REQUIRED`, not a sentence: a builder
  /// in the route table has no BuildContext, so a finished string there could
  /// never be translated. Anything that is not a known token passes through
  /// unchanged, so a route added later with a real message still renders.
  String _resolve(BuildContext context, String token) {
    final t = AppLocalizations.of(context);
    if (t == null) return token;
    switch (token) {
      case 'ROUTE_IMAGE_REQUIRED':
        return t.routeImageRequired;
      case 'ROUTE_COMPARISON_REQUIRED':
        return t.routeComparisonRequired;
      default:
        return token;
    }
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        appBar: AppBar(
            title: Text(AppLocalizations.of(context)?.routeUnableToOpen ??
                'Unable to open')),
        body: Center(child: Text(_resolve(context, message))),
      );
}
