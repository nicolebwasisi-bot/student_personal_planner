import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_metrics.dart';
import '../animations/breathing_pulse.dart';

class NavDestinationItem {
  final IconData icon;
  final IconData activeIcon;
  final String label;

  const NavDestinationItem({required this.icon, required this.activeIcon, required this.label});
}

/// A floating pill nav bar with a sliding capsule indicator behind the
/// active icon, instead of the stock Material bottom nav. Feels closer to
/// something bespoke than "default Flutter app".
class FloatingNavBar extends StatelessWidget {
  const FloatingNavBar({
    super.key,
    required this.items,
    required this.currentIndex,
    required this.onTap,
    this.liveIndexes = const {},
  });

  final List<NavDestinationItem> items;
  final int currentIndex;
  final ValueChanged<int> onTap;

  /// Tabs that have something running behind them right now (currently
  /// just an active study timer) and should show a small live dot.
  final Set<int> liveIndexes;

  static const double _indicatorSize = 36;
  static const double _indicatorTop = 8;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return SafeArea(
      minimum: const EdgeInsets.fromLTRB(AppSpacing.md, 0, AppSpacing.md, AppSpacing.sm),
      child: Container(
        height: 68,
        padding: const EdgeInsets.symmetric(horizontal: 10),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: theme.dividerColor),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha: theme.brightness == Brightness.dark ? 0.28 : 0.08),
              blurRadius: 24,
              offset: const Offset(0, 12),
            ),
          ],
        ),
        child: LayoutBuilder(
          builder: (context, constraints) {
            final slotWidth = constraints.maxWidth / items.length;
            return Stack(
              alignment: Alignment.centerLeft,
              children: [
                AnimatedPositioned(
                  duration: AppMotion.normal,
                  curve: Curves.easeOutCubic,
                  left: slotWidth * currentIndex + (slotWidth - _indicatorSize) / 2,
                  top: _indicatorTop,
                  child: Container(
                    width: _indicatorSize,
                    height: _indicatorSize,
                    decoration: BoxDecoration(
                      color: scheme.primary.withValues(alpha: 0.16),
                      shape: BoxShape.circle,
                    ),
                  ),
                ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: List.generate(items.length, (index) {
                    final selected = index == currentIndex;
                    final item = items[index];
                    return Expanded(
                      child: InkWell(
                        onTap: () => onTap(index),
                        customBorder: const CircleBorder(),
                        child: Column(
                          mainAxisAlignment: MainAxisAlignment.start,
                          children: [
                            const SizedBox(height: _indicatorTop),
                            // Fixed to the same height and top offset as the
                            // sliding indicator behind it, so the circle
                            // always wraps the icon instead of drifting
                            // toward the label underneath.
                            SizedBox(
                              height: _indicatorSize,
                              child: Center(
                                child: Stack(
                                  clipBehavior: Clip.none,
                                  children: [
                                    AnimatedScale(
                                      scale: selected ? 1.08 : 1.0,
                                      duration: AppMotion.fast,
                                      curve: Curves.easeOutBack,
                                      child: Icon(
                                        selected ? item.activeIcon : item.icon,
                                        color: selected ? scheme.primary : theme.textTheme.bodySmall?.color,
                                        size: 22,
                                      ),
                                    ),
                                    if (liveIndexes.contains(index))
                                      Positioned(
                                        top: -2,
                                        right: -3,
                                        child: BreathingPulse(
                                          minScale: 0.85,
                                          maxScale: 1.15,
                                          duration: const Duration(milliseconds: 1000),
                                          child: Container(
                                            width: 7,
                                            height: 7,
                                            decoration: BoxDecoration(
                                              color: AppColors.amber,
                                              shape: BoxShape.circle,
                                              border: Border.all(color: theme.cardColor, width: 1.4),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ),
                            ),
                            const SizedBox(height: 4),
                            AnimatedDefaultTextStyle(
                              duration: AppMotion.fast,
                              style: theme.textTheme.labelSmall!.copyWith(
                                color: selected ? scheme.primary : theme.textTheme.bodySmall?.color,
                                fontSize: 10,
                              ),
                              child: Text(item.label),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
