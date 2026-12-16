import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/router.dart';
import 'core/theme.dart';
import 'l10n/app_localizations.dart';
import 'services/ai/litert_service.dart';
import 'services/platform/locale_service.dart';
import 'services/platform/theme_service.dart';
import 'services/shortcut_handler_service.dart';
import 'widgets/error_boundary.dart';

class ProductChatApp extends ConsumerStatefulWidget {
  const ProductChatApp({super.key});
  @override
  ConsumerState<ProductChatApp> createState() => _ProductChatAppState();
}

class _ProductChatAppState extends ConsumerState<ProductChatApp>
    with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    // Models are released when the app leaves the foreground, because that is
    // the moment the memory is worth more to whatever the user switched to than
    // to a graph they may not return to. The idle timer covers a user who stays
    // in the app but stops editing; this covers the far more common case of
    // leaving it.
    WidgetsBinding.instance.addObserver(this);
    ShortcutHandlerService.init(_handleShortcut);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.paused ||
        state == AppLifecycleState.detached) {
      // Not awaited: the platform is telling us we are leaving and will not
      // wait for a channel round trip. The native side releases its sessions
      // when the engine goes away anyway, so this is a head start, not a
      // requirement.
      unawaited(LitertService.shared.unloadAll());
    }
  }

  void _handleShortcut(String type) {
    final router = ref.read(routerProvider);
    switch (type) {
      case 'new_edit':
      case 'scan':
        router.go('/chat');
      case 'batch':
        router.go('/batch');
      case 'history':
        router.go('/timeline');
    }
  }

  @override
  Widget build(BuildContext context) {
    final themeMode = ref.watch(themeModeProvider);
    final locale = ref.watch(localeProvider);
    return MaterialApp.router(
      title: 'ProductChat Studio',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light,
      darkTheme: AppTheme.dark,
      themeMode: themeMode.mode,
      locale: locale.locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      routerConfig: ref.watch(routerProvider),
      // The boundary sits *inside* the MaterialApp so its fallback has a
      // Localizations ancestor and can be translated. Wrapping the app from
      // outside would leave the one screen a user sees after a crash as the
      // only untranslated surface in the app.
      builder: (context, child) => ErrorBoundary(child: child ?? const SizedBox()),
    );
  }
}
