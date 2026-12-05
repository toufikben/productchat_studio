import 'dart:ui';
import 'package:flutter/material.dart';
import '../core/theme.dart';

class NavItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;
  const NavItem(
      {required this.icon, required this.activeIcon, required this.label});
}

/// Publishes the bottom space the overlay [FloatingNavBar] claims, so the page
/// underneath it can keep its last row clear. The same screens are also pushed
/// as standalone routes with no bar over them, and there this reads 0.
class NavBarClearance extends InheritedWidget {
  final double value;
  const NavBarClearance({
    super.key,
    required this.value,
    required super.child,
  });

  static double of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<NavBarClearance>()?.value ?? 0;

  @override
  bool updateShouldNotify(NavBarClearance oldWidget) =>
      value != oldWidget.value;
}

class FloatingNavBar extends StatelessWidget {
  final int currentIndex;
  final ValueChanged<int> onTap;
  final List<NavItem> items;

  const FloatingNavBar({
    super.key,
    required this.currentIndex,
    required this.onTap,
    required this.items,
  });

  static const double barHeight = 64;
  static const double edgeMargin = 20;

  /// Bottom space scrollable content needs so the last row is not hidden
  /// behind the floating bar. Pass the same viewPadding used by the bar.
  static double clearance(double systemInset) =>
      barHeight + edgeMargin * 2 + systemInset;

  @override
  Widget build(BuildContext context) {
    // viewPadding, not padding: the system gesture bar height must not shrink
    // when the keyboard opens, or the bar jumps.
    final systemInset = MediaQuery.viewPaddingOf(context).bottom;
    return Positioned(
      left: edgeMargin,
      right: edgeMargin,
      bottom: edgeMargin + systemInset,
      child: ClipRRect(
        borderRadius: BorderRadius.circular(28),
        child: BackdropFilter(
          filter: ImageFilter.blur(sigmaX: 20, sigmaY: 20),
          child: Container(
            height: 64,
            decoration: BoxDecoration(
              color: AppColors.surface.withValues(alpha: 0.75),
              borderRadius: BorderRadius.circular(28),
              border: Border.all(
                color: AppColors.border.withValues(alpha: 0.5),
                width: 1,
              ),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.2),
                  blurRadius: 20,
                  offset: const Offset(0, 8),
                ),
              ],
            ),
            // A 320dp phone is the narrowest width the app supports, and the
            // bar only gets 320 - 40 (edge margins) = 280dp of it. The selected
            // item grows a text label, which costs about 116dp on its own while
            // the other four need 46dp each - 300dp of content in a 280dp box,
            // so Flutter overflowed the Row by 15px and painted the band over
            // the bar. Below 344dp the labels are dropped: the icons stay
            // legible and the selected item is still marked by its tinted pill,
            // so nothing is lost but the words.
            child: LayoutBuilder(
              builder: (context, constraints) {
                final showLabels = constraints.maxWidth >= 344;
                return Row(
                  mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                  children: items.asMap().entries.map((e) {
                    final i = e.key;
                    final item = e.value;
                    final selected = i == currentIndex;
                    return GestureDetector(
                      onTap: () => onTap(i),
                      behavior: HitTestBehavior.opaque,
                      child: AnimatedContainer(
                        duration: const Duration(milliseconds: 250),
                        padding: EdgeInsets.symmetric(
                          horizontal: selected ? 16 : 12,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: selected
                              ? AppColors.primary.withValues(alpha: 0.15)
                              : Colors.transparent,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Row(
                          children: [
                            Icon(
                              selected ? item.activeIcon : item.icon,
                              color: selected
                                  ? AppColors.primary
                                  : AppColors.textSecondary,
                              size: 22,
                            ),
                            if (selected && showLabels) ...[
                              const SizedBox(width: 6),
                              Text(
                                item.label,
                                style: const TextStyle(
                                  color: AppColors.primary,
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    );
                  }).toList(),
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}
