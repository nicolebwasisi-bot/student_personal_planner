import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_metrics.dart';
import '../../data/providers/onboarding_provider.dart';

class _Slide {
  final IconData icon;
  final String headline;
  final String body;

  const _Slide({required this.icon, required this.headline, required this.body});
}

const _slides = [
  _Slide(
    icon: Icons.checklist_rounded,
    headline: 'Every deadline, one place',
    body: 'Add a task once and it shows up on your dashboard, your calendar, and the week strip. No digging through three different apps.',
  ),
  _Slide(
    icon: Icons.calendar_month_rounded,
    headline: 'See your week before it sees you',
    body: 'Flip between a calendar grid and a list, filter by course, and know what is due before it is overdue.',
  ),
  _Slide(
    icon: Icons.timer_rounded,
    headline: 'Study time, actually tracked',
    body: 'Start a timer per course and watch your weekly hours build into a chart, so you know where your time really goes.',
  ),
];

class OnboardingScreen extends ConsumerStatefulWidget {
  const OnboardingScreen({super.key});

  @override
  ConsumerState<OnboardingScreen> createState() => _OnboardingScreenState();
}

class _OnboardingScreenState extends ConsumerState<OnboardingScreen> {
  final _controller = PageController();
  int _page = 0;

  void _finish() {
    ref.read(hasSeenOnboardingProvider.notifier).state = true;
    context.go('/login');
  }

  void _next() {
    if (_page == _slides.length - 1) {
      _finish();
      return;
    }
    _controller.nextPage(duration: const Duration(milliseconds: 380), curve: Curves.easeOutCubic);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isLast = _page == _slides.length - 1;

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            SizedBox(
              height: 48,
              child: isLast
                  ? null
                  : Align(
                      alignment: Alignment.topRight,
                      child: Padding(
                        padding: const EdgeInsets.fromLTRB(0, AppSpacing.sm, AppSpacing.md, 0),
                        child: TextButton(onPressed: _finish, child: const Text('Skip')),
                      ),
                    ),
            ),
            Expanded(
              child: PageView.builder(
                controller: _controller,
                itemCount: _slides.length,
                onPageChanged: (i) => setState(() => _page = i),
                itemBuilder: (context, index) {
                  final slide = _slides[index];
                  return Padding(
                    padding: const EdgeInsets.symmetric(horizontal: AppSpacing.xl),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          width: 96,
                          height: 96,
                          decoration: BoxDecoration(
                            color: AppColors.amber.withValues(alpha: 0.14),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(slide.icon, size: 40, color: AppColors.amber),
                        ),
                        const SizedBox(height: AppSpacing.xl),
                        Text(
                          slide.headline,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.displaySmall,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Text(
                          slide.body,
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodyLarge?.copyWith(color: theme.textTheme.bodySmall?.color),
                        ),
                      ],
                    ),
                  );
                },
              ),
            ),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(_slides.length, (i) {
                final active = i == _page;
                return AnimatedContainer(
                  duration: AppMotion.fast,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  width: active ? 20 : 6,
                  height: 6,
                  decoration: BoxDecoration(
                    color: active ? theme.colorScheme.primary : theme.dividerColor,
                    borderRadius: BorderRadius.circular(AppRadius.pill),
                  ),
                );
              }),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.lg, AppSpacing.lg, AppSpacing.lg),
              child: ElevatedButton(
                onPressed: _next,
                child: Text(isLast ? 'Get started' : 'Next'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
