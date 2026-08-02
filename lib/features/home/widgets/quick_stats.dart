import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_metrics.dart';
import '../../../data/models/task.dart';
import '../../../data/providers/study_session_provider.dart';
import '../../../data/providers/task_provider.dart';
import '../../../data/providers/ui_providers.dart';

class QuickStats extends ConsumerWidget {
  const QuickStats({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selectedDay = ref.watch(selectedDayProvider);
    final dayTasks = ref.watch(tasksForDayProvider(selectedDay));
    final completed = dayTasks.where((t) => t.status == TaskStatus.completed).length;
    final weeklyHours = ref.watch(weeklyHoursByCourseProvider);
    final totalWeekHours = weeklyHours.values.fold<double>(0, (sum, list) => sum + list.fold(0.0, (a, b) => a + b));

    return Row(
      children: [
        Expanded(
          child: _StatCard(
            label: 'Tasks',
            value: dayTasks.length.toDouble(),
            suffix: dayTasks.length == 1 ? 'task' : 'tasks',
            color: AppColors.amber,
            icon: Icons.checklist_rounded,
            footnote: dayTasks.isEmpty ? 'nothing due' : '$completed done',
          ),
        ),
        const SizedBox(width: AppSpacing.sm),
        Expanded(
          child: _StatCard(
            label: 'This week',
            value: totalWeekHours,
            suffix: 'hrs studied',
            color: AppColors.sage,
            icon: Icons.local_fire_department_rounded,
            footnote: 'across ${weeklyHours.keys.length} courses',
            decimals: 1,
          ),
        ),
      ],
    );
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.label,
    required this.value,
    required this.suffix,
    required this.color,
    required this.icon,
    required this.footnote,
    this.decimals = 0,
  });

  final String label;
  final double value;
  final String suffix;
  final Color color;
  final IconData icon;
  final String footnote;
  final int decimals;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(6),
                decoration: BoxDecoration(color: color.withValues(alpha: 0.16), shape: BoxShape.circle),
                child: Icon(icon, size: 15, color: color),
              ),
              const SizedBox(width: 8),
              Text(label, style: theme.textTheme.labelMedium),
            ],
          ),
          const SizedBox(height: 12),
          TweenAnimationBuilder<double>(
            tween: Tween(begin: 0, end: value),
            duration: const Duration(milliseconds: 900),
            curve: Curves.easeOutCubic,
            builder: (context, animatedValue, _) {
              return RichText(
                text: TextSpan(
                  style: theme.textTheme.displaySmall,
                  children: [
                    TextSpan(text: animatedValue.toStringAsFixed(decimals)),
                    TextSpan(text: ' $suffix', style: theme.textTheme.bodySmall),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 4),
          Text(footnote, style: theme.textTheme.bodySmall),
        ],
      ),
    );
  }
}
