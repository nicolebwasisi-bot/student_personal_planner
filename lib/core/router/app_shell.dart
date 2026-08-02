import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../data/providers/study_session_provider.dart';
import '../../shared/widgets/floating_nav_bar.dart';

class AppShell extends ConsumerWidget {
  const AppShell({super.key, required this.navigationShell});

  final StatefulNavigationShell navigationShell;

  static const _items = [
    NavDestinationItem(icon: Icons.home_outlined, activeIcon: Icons.home_rounded, label: 'Home'),
    NavDestinationItem(icon: Icons.calendar_month_outlined, activeIcon: Icons.calendar_month_rounded, label: 'Calendar'),
    NavDestinationItem(icon: Icons.timer_outlined, activeIcon: Icons.timer_rounded, label: 'Study'),
    NavDestinationItem(icon: Icons.person_outline_rounded, activeIcon: Icons.person_rounded, label: 'Profile'),
  ];

  static const _studyTabIndex = 2;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final timerRunning = ref.watch(studyTimerProvider.select((s) => s.isRunning));

    ref.listen(studyNudgeDueProvider, (previous, isDue) {
      if (isDue != true) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Still going? You've been studying for over 90 minutes straight.")),
      );
      ref.read(studyTimerProvider.notifier).acknowledgeNudge();
    });

    return Scaffold(
      extendBody: true,
      body: navigationShell,
      bottomNavigationBar: FloatingNavBar(
        items: _items,
        currentIndex: navigationShell.currentIndex,
        liveIndexes: timerRunning ? const {_studyTabIndex} : const {},
        onTap: (index) => navigationShell.goBranch(
          index,
          initialLocation: index == navigationShell.currentIndex,
        ),
      ),
    );
  }
}
