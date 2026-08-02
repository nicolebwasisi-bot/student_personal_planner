import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_metrics.dart';
import '../../data/models/course.dart';
import '../../data/providers/course_provider.dart';
import '../../data/providers/study_session_provider.dart';
import '../../shared/animations/staggered_reveal.dart';
import '../courses/widgets/course_form_sheet.dart';
import 'widgets/timer_ring.dart';
import 'widgets/weekly_hours_chart.dart';

class StudyScreen extends ConsumerWidget {
  const StudyScreen({super.key});

  String _format(Duration d) {
    String two(int n) => n.toString().padLeft(2, '0');
    final hours = d.inHours;
    final minutes = d.inMinutes % 60;
    final seconds = d.inSeconds % 60;
    if (hours > 0) return '${two(hours)}:${two(minutes)}:${two(seconds)}';
    return '${two(minutes)}:${two(seconds)}';
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final timer = ref.watch(studyTimerProvider);
    final courses = ref.watch(courseListProvider);
    final hoursByCourse = ref.watch(weeklyHoursByCourseProvider);
    final totalWeekHours = hoursByCourse.values.fold<double>(0, (sum, list) => sum + list.fold(0.0, (a, b) => a + b));

    return Scaffold(
      appBar: AppBar(title: const Text('Study')),
      body: SafeArea(
        top: false,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, 140),
          children: [
            StaggeredReveal(
              index: 0,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('Pick a course', style: theme.textTheme.labelLarge),
                  GestureDetector(
                    onTap: () => context.push('/courses'),
                    child: Text('Manage', style: theme.textTheme.labelMedium?.copyWith(color: theme.colorScheme.primary)),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 10),
            StaggeredReveal(
              index: 1,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  for (final course in courses)
                    _CoursePill(
                      label: course.code,
                      color: AppColors.courseColorFor(course.colorIndex),
                      selected: timer.courseId == course.id,
                      enabled: !timer.isRunning,
                      onTap: () => ref.read(studyTimerProvider.notifier).selectCourse(course.id),
                    ),
                  _CoursePill(
                    label: '+ New',
                    color: theme.colorScheme.primary,
                    selected: false,
                    enabled: !timer.isRunning,
                    onTap: () async {
                      final created = await showCourseFormSheet(context);
                      if (created != null) ref.read(studyTimerProvider.notifier).selectCourse(created.id);
                    },
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            Center(
              child: StaggeredReveal(
                index: 2,
                child: TimerRing(
                  isRunning: timer.isRunning,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        _format(timer.elapsed),
                        style: theme.textTheme.displayLarge?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        timer.courseId == null
                            ? 'Select a course'
                            : courses
                                .firstWhere(
                                  (c) => c.id == timer.courseId,
                                  orElse: () => const Course(id: '', name: 'Uncategorized', code: '', colorIndex: 0),
                                )
                                .name,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            StaggeredReveal(
              index: 3,
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: timer.courseId == null && timer.elapsed == Duration.zero
                          ? null
                          : () => ref.read(studyTimerProvider.notifier).stopAndSave(),
                      icon: const Icon(Icons.stop_rounded),
                      label: const Text('Stop & save'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: ElevatedButton.icon(
                      onPressed: timer.courseId == null
                          ? null
                          : () => timer.isRunning
                              ? ref.read(studyTimerProvider.notifier).pause()
                              : ref.read(studyTimerProvider.notifier).start(),
                      icon: Icon(timer.isRunning ? Icons.pause_rounded : Icons.play_arrow_rounded),
                      label: Text(timer.isRunning ? 'Pause' : 'Start'),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xxl),
            StaggeredReveal(
              index: 4,
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text('This week', style: theme.textTheme.headlineSmall),
                  Text('${totalWeekHours.toStringAsFixed(1)} hrs total', style: theme.textTheme.bodySmall),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            StaggeredReveal(
              index: 5,
              child: Container(
                padding: const EdgeInsets.fromLTRB(AppSpacing.sm, AppSpacing.md, AppSpacing.md, AppSpacing.xs),
                height: 200,
                decoration: BoxDecoration(
                  color: theme.cardColor,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(color: theme.dividerColor),
                ),
                child: WeeklyHoursChart(hoursByCourse: hoursByCourse, courses: courses),
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            StaggeredReveal(
              index: 6,
              child: Column(
                children: [
                  for (final course in courses)
                    Padding(
                      padding: const EdgeInsets.only(bottom: 8),
                      child: _CourseHoursRow(
                        color: AppColors.courseColorFor(course.colorIndex),
                        name: course.name,
                        hours: (hoursByCourse[course.id] ?? const []).fold(0.0, (a, b) => a + b),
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

class _CoursePill extends StatelessWidget {
  const _CoursePill({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
    this.enabled = true,
  });

  final String label;
  final Color color;
  final bool selected;
  final bool enabled;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Opacity(
      opacity: enabled ? 1 : 0.5,
      child: GestureDetector(
        onTap: enabled ? onTap : null,
        child: AnimatedContainer(
          duration: AppMotion.fast,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            color: selected ? color.withValues(alpha: 0.18) : theme.cardColor,
            borderRadius: BorderRadius.circular(AppRadius.pill),
            border: Border.all(color: selected ? color : theme.dividerColor),
          ),
          child: Text(label, style: theme.textTheme.labelMedium?.copyWith(color: selected ? color : theme.textTheme.bodySmall?.color)),
        ),
      ),
    );
  }
}

class _CourseHoursRow extends StatelessWidget {
  const _CourseHoursRow({required this.color, required this.name, required this.hours});

  final Color color;
  final String name;
  final double hours;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Row(
      children: [
        Container(width: 8, height: 8, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
        const SizedBox(width: 10),
        Expanded(child: Text(name, style: theme.textTheme.bodyMedium)),
        Text('${hours.toStringAsFixed(1)}h', style: theme.textTheme.bodyMedium?.copyWith(color: theme.textTheme.bodySmall?.color)),
      ],
    );
  }
}
