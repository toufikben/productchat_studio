import 'package:flutter/material.dart';

import '../core/theme.dart';
import '../services/voice_service.dart';
import '../features/chat/chat_studio_screen.dart';
import '../features/home/home_screen.dart';
import '../widgets/floating_nav_bar.dart';

export '../core/theme.dart' show AppColors, AppTheme;
export '../services/voice_service.dart'
    show VoiceService, VoiceState, voiceProvider;
export '../features/chat/chat_studio_screen.dart' show ChatStudioScreen;
export '../features/home/home_screen.dart' show HomeScreen;
export '../widgets/floating_nav_bar.dart' show FloatingNavBar, NavItem;

/// Shared entry points for the redesigned UI.
///
/// The `FeatureFlags` class that used to live here was a second, unrelated
/// source of truth: a bag of `const bool` with different values from the real
/// registry in `core/feature_flags.dart`. Nothing imported it, and it would
/// have silently disagreed with the registry the moment either side changed.
/// `core/feature_flags.dart` is the only switchboard; use it.
class ProductChatUiOverhaul {
  const ProductChatUiOverhaul._();
  static ThemeData get darkTheme => AppTheme.dark;
  static ThemeData get lightTheme => AppTheme.light;
}
