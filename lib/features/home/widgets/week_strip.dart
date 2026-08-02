import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_metrics.dart';
import '../../../data/providers/task_provider.dart';
import '../../../data/providers/ui_providers.dart';

class WeekStrip extends ConsumerWidget {
  const WeekStrip({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(selectedDayProvider);
    final today = DateTime.now();
    final todayNormalized = DateTime(today.year, today.month, today.day);
    final days = List.generate(7, (i) => todayNormalized.add(Duration(days: i - 2)));

    return SizedBox(
      height: 92,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
        itemCount: days.length,
        separatorBuilder: (_, _) => const SizedBox(width: 10),
        itemBuilder: (context, index) {
          final day = days[index];
          final isSelected = day.year == selected.year && day.month == selected.month && day.day == selected.day;
          final isToday = day.year == today.year && day.month == today.month && day.day == today.day;
          final tasks = ref.watch(tasksForDayProvider(day));

          return _DayTile(
            day: day,
            isSelected: isSelected,
            isToday: isToday,
            taskCount: tasks.length,
            onTap: () => ref.read(selectedDayProvider.notifier).state = day,
          );
        },
      ),
    );
  }
}

class _DayTile extends StatelessWidget {
  const _DayTile({
    required this.day,
    required this.isSelected,
    required this.isToday,
    required this.taskCount,
    required this.onTap,
  });

  final DateTime day;
  final bool isSelected;
  final bool isToday;
  final int taskCount;
  final VoidCallback onTap;

  static const _weekdayLabels = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.normal,
        curve: Curves.easeOutCubic,
        width: 54,
        padding: const EdgeInsets.symmetric(vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? scheme.primary : theme.cardColor,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(
            color: isSelected ? Colors.transparent : (isToday ? scheme.primary.withValues(alpha: 0.5) : theme.dividerColor),
            width: isToday && !isSelected ? 1.4 : 1,
          ),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Text(
              _weekdayLabels[day.weekday - 1],
              style: theme.textTheme.labelSmall?.copyWith(
                color: isSelected ? scheme.onPrimary.withValues(alpha: 0.75) : theme.textTheme.bodySmall?.color,
              ),
            ),
            const SizedBox(height: 8),
            AnimatedDefaultTextStyle(
              duration: AppMotion.normal,
              style: theme.textTheme.titleMedium!.copyWith(
                color: isSelected ? scheme.onPrimary : theme.textTheme.bodyLarge?.color,
              ),
              child: Text('${day.day}'),
            ),
            const SizedBox(height: 8),
            SizedBox(
              height: 5,
              child: taskCount > 0
                  ? Container(
                      width: 5,
                      height: 5,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: isSelected ? scheme.onPrimary : AppColors.amber,
                      ),
                    )
                  : const SizedBox.shrink(),
            ),
          ],
        ),
      ),
    );
  }
}
