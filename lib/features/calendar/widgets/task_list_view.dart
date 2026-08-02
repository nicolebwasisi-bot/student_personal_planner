import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_metrics.dart';
import '../../../data/models/course.dart';
import '../../../data/models/task.dart';
import '../../../data/providers/course_provider.dart';
import '../../../data/providers/task_provider.dart';
import '../../../shared/animations/staggered_reveal.dart';
import '../../../shared/widgets/task_card.dart';

class TaskListView extends ConsumerStatefulWidget {
  const TaskListView({super.key});

  @override
  ConsumerState<TaskListView> createState() => _TaskListViewState();
}

class _TaskListViewState extends ConsumerState<TaskListView> {
  final _searchController = TextEditingController();
  String _query = '';
  String? _courseFilter;
  bool _showDone = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final courses = ref.watch(courseListProvider);
    final allTasks = ref.watch(taskListProvider);

    final filtered = allTasks.where((t) {
      if (_courseFilter != null && t.courseId != _courseFilter) return false;
      if (!_showDone && t.status != TaskStatus.pending) return false;
      if (_query.trim().isNotEmpty) {
        final q = _query.trim().toLowerCase();
        final courseName = t.courseId != null
            ? courses.firstWhere((c) => c.id == t.courseId, orElse: () => const Course(id: '', name: '', code: '', colorIndex: 0)).name.toLowerCase()
            : '';
        if (!t.title.toLowerCase().contains(q) && !t.description.toLowerCase().contains(q) && !courseName.contains(q)) {
          return false;
        }
      }
      return true;
    }).toList();

    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);

    final overdue = <Task>[];
    final todayList = <Task>[];
    final upcoming = <Task>[];
    final completed = <Task>[];
    final archived = <Task>[];

    for (final t in filtered) {
      if (t.status == TaskStatus.completed) {
        completed.add(t);
        continue;
      }
      if (t.status == TaskStatus.archived) {
        archived.add(t);
        continue;
      }
      if (t.dueDate == null) {
        upcoming.add(t);
        continue;
      }
      final due = DateTime(t.dueDate!.year, t.dueDate!.month, t.dueDate!.day);
      if (due.isBefore(today)) {
        overdue.add(t);
      } else if (due.isAtSameMomentAs(today)) {
        todayList.add(t);
      } else {
        upcoming.add(t);
      }
    }
    for (final list in [overdue, todayList, upcoming]) {
      list.sort((a, b) => (a.dueDate ?? DateTime(2100)).compareTo(b.dueDate ?? DateTime(2100)));
    }

    final sections = <(String, List<Task>)>[
      if (overdue.isNotEmpty) ('Overdue', overdue),
      if (todayList.isNotEmpty) ('Today', todayList),
      if (upcoming.isNotEmpty) ('Upcoming', upcoming),
      if (completed.isNotEmpty) ('Completed', completed),
      if (archived.isNotEmpty) ('Archived', archived),
    ];

    return CustomScrollView(
      slivers: [
        SliverPadding(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.sm),
          sliver: SliverToBoxAdapter(
            child: Column(
              children: [
                TextField(
                  controller: _searchController,
                  onChanged: (v) => setState(() => _query = v),
                  decoration: InputDecoration(
                    hintText: 'Search tasks, notes, courses',
                    prefixIcon: const Icon(Icons.search_rounded),
                    suffixIcon: _query.isEmpty
                        ? null
                        : IconButton(
                            icon: const Icon(Icons.close_rounded),
                            onPressed: () => setState(() {
                              _searchController.clear();
                              _query = '';
                            }),
                          ),
                  ),
                ),
                const SizedBox(height: AppSpacing.sm),
                SizedBox(
                  height: 36,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    children: [
                      _FilterChip(
                        label: 'All courses',
                        selected: _courseFilter == null,
                        onTap: () => setState(() => _courseFilter = null),
                      ),
                      for (final c in courses) ...[
                        const SizedBox(width: 8),
                        _FilterChip(
                          label: c.code,
                          selected: _courseFilter == c.id,
                          color: AppColors.courseColorFor(c.colorIndex),
                          onTap: () => setState(() => _courseFilter = c.id),
                        ),
                      ],
                      const SizedBox(width: 8),
                      _FilterChip(
                        label: 'Show finished',
                        selected: _showDone,
                        onTap: () => setState(() => _showDone = !_showDone),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
        if (sections.isEmpty)
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: AppSpacing.xxl),
              child: Center(
                child: Text('No tasks match that filter.', style: theme.textTheme.bodySmall),
              ),
            ),
          )
        else
          for (final section in sections) ...[
            SliverPadding(
              padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xs),
              sliver: SliverToBoxAdapter(
                child: Text(section.$1, style: theme.textTheme.labelLarge?.copyWith(color: theme.textTheme.bodySmall?.color)),
              ),
            ),
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
              sliver: SliverList.separated(
                itemCount: section.$2.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final task = section.$2[index];
                  return StaggeredReveal(
                    index: index,
                    baseDelay: const Duration(milliseconds: 25),
                    child: TaskCard(
                      task: task,
                      onTap: () => context.push('/task/${task.id}'),
                      onToggleComplete: (checked) => ref.read(taskListProvider.notifier).setStatus(
                            task.id,
                            checked ? TaskStatus.completed : TaskStatus.pending,
                          ),
                      onRestore: () => ref.read(taskListProvider.notifier).setStatus(task.id, TaskStatus.pending),
                    ),
                  );
                },
              ),
            ),
          ],
        const SliverToBoxAdapter(child: SizedBox(height: 140)),
      ],
    );
  }
}

class _FilterChip extends StatelessWidget {
  const _FilterChip({required this.label, required this.selected, required this.onTap, this.color});

  final String label;
  final bool selected;
  final VoidCallback onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final tint = color ?? theme.colorScheme.primary;

    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: AppMotion.fast,
        padding: const EdgeInsets.symmetric(horizontal: 14),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? tint.withValues(alpha: 0.18) : theme.cardColor,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: selected ? tint : theme.dividerColor),
        ),
        child: Text(
          label,
          style: theme.textTheme.labelMedium?.copyWith(color: selected ? tint : theme.textTheme.bodySmall?.color),
        ),
      ),
    );
  }
}
