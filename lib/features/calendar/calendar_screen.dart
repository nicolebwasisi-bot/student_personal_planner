import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';
import 'package:table_calendar/table_calendar.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_metrics.dart';
import '../../data/models/task.dart';
import '../../data/providers/task_provider.dart';
import '../../data/providers/ui_providers.dart';
import '../../shared/animations/staggered_reveal.dart';
import '../../shared/widgets/offline_banner.dart';
import '../../shared/widgets/segmented_toggle.dart';
import '../../shared/widgets/task_card.dart';
import 'widgets/task_list_view.dart';

class CalendarScreen extends ConsumerStatefulWidget {
  const CalendarScreen({super.key});

  @override
  ConsumerState<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends ConsumerState<CalendarScreen> {
  int _viewMode = 0;

  @override
  Widget build(BuildContext context) {
    final selectedDay = ref.watch(selectedDayProvider);
    final focusedDay = ref.watch(focusedDayProvider);
    final allTasks = ref.watch(taskListProvider);
    final dayTasks = ref.watch(tasksForDayProvider(selectedDay));

    return Scaffold(
      appBar: AppBar(title: const Text('Calendar')),
      body: SafeArea(
        top: false,
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.md),
              child: SegmentedToggle(
                labels: const ['Calendar', 'List'],
                selectedIndex: _viewMode,
                onChanged: (i) => setState(() => _viewMode = i),
              ),
            ),
            const Padding(
              padding: EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              child: OfflineBanner(),
            ),
            Expanded(
              child: AnimatedSwitcher(
                duration: AppMotion.normal,
                switchInCurve: Curves.easeOutCubic,
                switchOutCurve: Curves.easeInCubic,
                transitionBuilder: (child, animation) => FadeTransition(
                  opacity: animation,
                  child: SlideTransition(
                    position: Tween<Offset>(begin: const Offset(0, 0.03), end: Offset.zero).animate(animation),
                    child: child,
                  ),
                ),
                child: _viewMode == 0
                    ? _CalendarBody(
                        key: const ValueKey('calendar'),
                        focusedDay: focusedDay,
                        selectedDay: selectedDay,
                        allTasks: allTasks,
                        dayTasks: dayTasks,
                      )
                    : const TaskListView(key: ValueKey('list')),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _CalendarBody extends ConsumerWidget {
  const _CalendarBody({
    super.key,
    required this.focusedDay,
    required this.selectedDay,
    required this.allTasks,
    required this.dayTasks,
  });

  final DateTime focusedDay;
  final DateTime selectedDay;
  final List<Task> allTasks;
  final List<Task> dayTasks;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;

    return ListView(
      padding: const EdgeInsets.only(bottom: 140),
      children: [
        Container(
          margin: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          padding: const EdgeInsets.all(AppSpacing.sm),
          decoration: BoxDecoration(
            color: theme.cardColor,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: theme.dividerColor),
          ),
          child: TableCalendar<Task>(
            firstDay: DateTime.utc(2024, 1, 1),
            lastDay: DateTime.utc(2030, 12, 31),
            focusedDay: focusedDay,
            selectedDayPredicate: (day) =>
                day.year == selectedDay.year && day.month == selectedDay.month && day.day == selectedDay.day,
            onDaySelected: (selected, focused) {
              ref.read(selectedDayProvider.notifier).state = DateTime(selected.year, selected.month, selected.day);
              ref.read(focusedDayProvider.notifier).state = focused;
            },
            onPageChanged: (focused) => ref.read(focusedDayProvider.notifier).state = focused,
            eventLoader: (day) => allTasks
                .where((t) => t.dueDate != null && t.dueDate!.year == day.year && t.dueDate!.month == day.month && t.dueDate!.day == day.day)
                .toList(),
            headerStyle: HeaderStyle(
              formatButtonVisible: false,
              titleCentered: true,
              titleTextStyle: theme.textTheme.titleMedium!,
              leftChevronIcon: Icon(Icons.chevron_left_rounded, color: theme.textTheme.bodySmall?.color),
              rightChevronIcon: Icon(Icons.chevron_right_rounded, color: theme.textTheme.bodySmall?.color),
            ),
            daysOfWeekStyle: DaysOfWeekStyle(
              weekdayStyle: theme.textTheme.labelSmall!,
              weekendStyle: theme.textTheme.labelSmall!.copyWith(color: AppColors.clay),
            ),
            calendarStyle: CalendarStyle(
              outsideDaysVisible: false,
              defaultTextStyle: theme.textTheme.bodyMedium!,
              weekendTextStyle: theme.textTheme.bodyMedium!.copyWith(color: AppColors.clay),
              todayDecoration: BoxDecoration(
                shape: BoxShape.circle,
                border: Border.all(color: scheme.primary, width: 1.4),
              ),
              todayTextStyle: theme.textTheme.bodyMedium!,
              selectedDecoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.amber),
              selectedTextStyle: theme.textTheme.bodyMedium!.copyWith(color: const Color(0xFF241704), fontWeight: FontWeight.w700),
              markerDecoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.clay),
              markersMaxCount: 3,
              cellMargin: const EdgeInsets.all(4),
            ),
            calendarBuilders: CalendarBuilders(
              markerBuilder: (context, day, events) {
                if (events.isEmpty) return null;
                return Positioned(
                  bottom: 4,
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: List.generate(
                      events.length > 3 ? 3 : events.length,
                      (i) => Container(
                        width: 4,
                        height: 4,
                        margin: const EdgeInsets.symmetric(horizontal: 1),
                        decoration: const BoxDecoration(shape: BoxShape.circle, color: AppColors.clay),
                      ),
                    ),
                  ),
                );
              },
            ),
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(DateFormat('EEEE, MMM d').format(selectedDay), style: theme.textTheme.headlineSmall),
              Text('${dayTasks.length} ${dayTasks.length == 1 ? 'item' : 'items'}', style: theme.textTheme.bodySmall),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        if (dayTasks.isEmpty)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg, vertical: AppSpacing.lg),
            child: Text('No tasks on this day.', style: theme.textTheme.bodySmall),
          )
        else
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            child: Column(
              children: [
                for (var i = 0; i < dayTasks.length; i++) ...[
                  StaggeredReveal(
                    index: i,
                    baseDelay: const Duration(milliseconds: 30),
                    child: TaskCard(
                      task: dayTasks[i],
                      onTap: () => context.push('/task/${dayTasks[i].id}'),
                      onToggleComplete: (checked) => ref.read(taskListProvider.notifier).setStatus(
                            dayTasks[i].id,
                            checked ? TaskStatus.completed : TaskStatus.pending,
                          ),
                      onRestore: () => ref.read(taskListProvider.notifier).setStatus(dayTasks[i].id, TaskStatus.pending),
                    ),
                  ),
                  if (i != dayTasks.length - 1) const SizedBox(height: 10),
                ],
              ],
            ),
          ),
      ],
    );
  }
}
