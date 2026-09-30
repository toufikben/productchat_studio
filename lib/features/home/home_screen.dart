import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import '../../core/theme.dart';
import '../../core/feature_flags.dart';
import '../../widgets/floating_nav_bar.dart';
import '../chat/chat_screen.dart';
import '../editor/editor_screen.dart';
import '../batch/batch_screen.dart';
import '../settings/settings_screen.dart';
import '../../services/history_service.dart';
import '../../services/billing_service.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});
  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  int _navIndex = 0;

  final _navItems = const [
    NavItem(icon: Icons.home_outlined, activeIcon: Icons.home, label: 'Home'),
    NavItem(icon: Icons.chat_outlined, activeIcon: Icons.chat, label: 'Chat'),
    NavItem(icon: Icons.edit_outlined, activeIcon: Icons.edit, label: 'Editor'),
    NavItem(
        icon: Icons.layers_outlined, activeIcon: Icons.layers, label: 'Batch'),
    NavItem(
        icon: Icons.settings_outlined,
        activeIcon: Icons.settings,
        label: 'Settings'),
  ];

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
              items: _navItems,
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
    final credits = ref.watch(billingProvider).credits;
    final history = historyService.all();
    // The floating bar lifts itself by the system inset, so the scrollable
    // content has to make the same amount of room or the last row hides
    // behind it.
    final navClearance = 20.0 + NavBarClearance.of(context);

    return SafeArea(
      child: Padding(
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
                      Text('Welcome 👋',
                          style: Theme.of(context).textTheme.bodyLarge),
                      const SizedBox(height: 4),
                      FittedBox(
                        fit: BoxFit.scaleDown,
                        alignment: Alignment.centerLeft,
                        child: Text('ProductChat Studio',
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
            Text('Quick Actions',
                style: Theme.of(context).textTheme.titleLarge),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: _QuickAction(
                    icon: Icons.content_cut,
                    label: 'Remove BG',
                    color: AppColors.primary,
                    onTap: () => context.push('/chat'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _QuickAction(
                    icon: Icons.auto_awesome,
                    label: 'Enhance',
                    color: AppColors.success,
                    onTap: () => context.push('/editor'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: _QuickAction(
                    icon: Icons.brightness_4,
                    label: 'Shadow',
                    color: AppColors.warning,
                    onTap: () => context.push('/editor'),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Recent', style: Theme.of(context).textTheme.titleLarge),
                TextButton(
                    onPressed: () => context.push('/history'),
                    child: const Text('See all')),
              ],
            ),
            const SizedBox(height: 12),
            Expanded(
              child: history.isEmpty
                  ? Center(
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          const Icon(Icons.photo_library_outlined, size: 44),
                          const SizedBox(height: 8),
                          const Text('No projects yet'),
                          TextButton(
                              onPressed: () => context.push('/chat'),
                              child: const Text(
                                  'Create your first product photo')),
                        ],
                      ),
                    )
                  : GridView.builder(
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
                        final validPath =
                            path != null && File(path).existsSync();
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
                                        color: AppColors.textTertiary,
                                        size: 24)),
                          ),
                        );
                      },
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

class _QuickAction extends StatelessWidget {
  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback onTap;

  const _QuickAction({
    required this.icon,
    required this.label,
    required this.color,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(16),
      child: Container(
        padding: const EdgeInsets.all(14),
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
            Text(label,
                style: const TextStyle(
                  fontSize: 11,
                  color: AppColors.textPrimary,
                )),
          ],
        ),
      ),
    );
  }
}
