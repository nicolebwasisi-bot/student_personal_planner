import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_metrics.dart';
import '../../data/models/task.dart';
import '../../data/providers/task_provider.dart';
import '../../shared/animations/staggered_reveal.dart';
import '../../shared/widgets/archived_mark.dart';
import '../../shared/widgets/course_tag.dart';
import '../../shared/widgets/task_checkbox.dart';

class TaskDetailScreen extends ConsumerWidget {
  const TaskDetailScreen({super.key, required this.taskId});

  final String taskId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final task = ref.watch(taskByIdProvider(taskId));

    if (task == null) {
      return Scaffold(
        appBar: AppBar(),
        body: Center(child: Text('This task was removed.', style: theme.textTheme.bodyMedium)),
      );
    }

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => context.push('/task/${task.id}/edit'),
          ),
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert_rounded),
            onSelected: (value) {
              if (value == 'archive') {
                ref.read(taskListProvider.notifier).setStatus(task.id, TaskStatus.archived);
                context.pop();
              } else if (value == 'restore') {
                ref.read(taskListProvider.notifier).setStatus(task.id, TaskStatus.pending);
              } else if (value == 'delete') {
                ref.read(taskListProvider.notifier).deleteTask(task.id);
                context.pop();
              }
            },
            itemBuilder: (context) => [
              if (task.status == TaskStatus.archived)
                const PopupMenuItem(value: 'restore', child: Text('Restore to pending'))
              else
                const PopupMenuItem(value: 'archive', child: Text('Archive')),
              const PopupMenuItem(value: 'delete', child: Text('Delete')),
            ],
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.fromLTRB(AppSpacing.lg, 0, AppSpacing.lg, AppSpacing.xxl),
          children: [
            StaggeredReveal(
              index: 0,
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  if (task.status == TaskStatus.archived)
                    ArchivedMark(onTap: () => ref.read(taskListProvider.notifier).setStatus(task.id, TaskStatus.pending))
                  else
                    TaskCheckbox(
                      checked: task.isCompleted,
                      onChanged: (checked) => ref.read(taskListProvider.notifier).setStatus(
                            task.id,
                            checked ? TaskStatus.completed : TaskStatus.pending,
                          ),
                    ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(top: 6),
                      child: AnimatedDefaultTextStyle(
                        duration: AppMotion.normal,
                        style: theme.textTheme.displaySmall!.copyWith(
                          decoration: task.isCompleted ? TextDecoration.lineThrough : TextDecoration.none,
                          color: (task.isCompleted || task.status == TaskStatus.archived)
                              ? theme.textTheme.bodySmall?.color
                              : theme.textTheme.displaySmall?.color,
                        ),
                        child: Text(task.title),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.md),
            StaggeredReveal(
              index: 1,
              child: Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  if (task.courseId != null) CourseTag(courseId: task.courseId!),
                  if (task.dueDate != null) _InfoChip(icon: Icons.event_rounded, label: DateFormat('EEE, MMM d · h:mm a').format(task.dueDate!)),
                  if (task.syncedOffline) const _InfoChip(icon: Icons.cloud_off_rounded, label: 'Pending sync'),
                  _InfoChip(icon: _statusIcon(task.status), label: _statusLabel(task.status)),
                ],
              ),
            ),
            const SizedBox(height: AppSpacing.xl),
            if (task.description.isNotEmpty) ...[
              StaggeredReveal(index: 2, child: Text('Notes', style: theme.textTheme.labelLarge)),
              const SizedBox(height: 8),
              StaggeredReveal(
                index: 3,
                child: Text(task.description, style: theme.textTheme.bodyLarge),
              ),
              const SizedBox(height: AppSpacing.xl),
            ],
            if (task.reminderOffsets.isNotEmpty) ...[
              StaggeredReveal(index: 4, child: Text('Reminders', style: theme.textTheme.labelLarge)),
              const SizedBox(height: 8),
              for (var i = 0; i < task.reminderOffsets.length; i++)
                StaggeredReveal(
                  index: i + 5,
                  child: Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: Container(
                      padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                      decoration: BoxDecoration(
                        color: theme.cardColor,
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        border: Border.all(color: theme.dividerColor),
                      ),
                      child: Row(
                        children: [
                          Icon(Icons.notifications_outlined, size: 18, color: AppColors.amber),
                          const SizedBox(width: 10),
                          Text(_reminderLabel(task.reminderOffsets[i]), style: theme.textTheme.bodyMedium),
                        ],
                      ),
                    ),
                  ),
                ),
            ],
          ],
        ),
      ),
    );
  }

  static IconData _statusIcon(TaskStatus status) {
    switch (status) {
      case TaskStatus.pending:
        return Icons.radio_button_unchecked_rounded;
      case TaskStatus.completed:
        return Icons.check_circle_rounded;
      case TaskStatus.archived:
        return Icons.archive_outlined;
    }
  }

  static String _statusLabel(TaskStatus status) {
    switch (status) {
      case TaskStatus.pending:
        return 'Pending';
      case TaskStatus.completed:
        return 'Completed';
      case TaskStatus.archived:
        return 'Archived';
    }
  }

  static String _reminderLabel(Duration offset) {
    if (offset.inHours >= 24) return '${offset.inDays} day${offset.inDays > 1 ? 's' : ''} before';
    return '${offset.inHours} hour${offset.inHours > 1 ? 's' : ''} before';
  }
}

class _InfoChip extends StatelessWidget {
  const _InfoChip({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: theme.cardColor,
        borderRadius: BorderRadius.circular(AppRadius.pill),
        border: Border.all(color: theme.dividerColor),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 14, color: theme.textTheme.bodySmall?.color),
          const SizedBox(width: 6),
          Text(label, style: theme.textTheme.labelMedium),
        ],
      ),
    );
  }
}
