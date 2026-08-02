import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_metrics.dart';
import '../../data/models/task.dart';
import 'archived_mark.dart';
import 'course_tag.dart';
import 'task_checkbox.dart';

class TaskCard extends StatelessWidget {
  const TaskCard({
    super.key,
    required this.task,
    required this.onTap,
    required this.onToggleComplete,
    this.onRestore,
  });

  final Task task;
  final VoidCallback onTap;
  final ValueChanged<bool> onToggleComplete;

  /// Only used for archived tasks, where a checkbox would lie about what
  /// tapping it does. Leave null to just render the archive mark as inert.
  final VoidCallback? onRestore;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isArchived = task.status == TaskStatus.archived;
    final isDone = task.isCompleted;
    final timeLabel = task.dueDate != null ? DateFormat('h:mm a').format(task.dueDate!) : null;

    return Material(
      color: theme.cardColor,
      borderRadius: BorderRadius.circular(AppRadius.md),
      child: InkWell(
        borderRadius: BorderRadius.circular(AppRadius.md),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: theme.dividerColor),
          ),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.sm),
          child: Row(
            children: [
              if (isArchived)
                ArchivedMark(onTap: onRestore)
              else
                TaskCheckbox(checked: isDone, onChanged: onToggleComplete),
              const SizedBox(width: AppSpacing.xs),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    AnimatedDefaultTextStyle(
                      duration: AppMotion.fast,
                      style: theme.textTheme.bodyLarge!.copyWith(
                        decoration: isDone ? TextDecoration.lineThrough : TextDecoration.none,
                        color: (isDone || isArchived) ? theme.textTheme.bodySmall?.color : theme.textTheme.bodyLarge?.color,
                      ),
                      child: Text(task.title, maxLines: 2, overflow: TextOverflow.ellipsis),
                    ),
                    const SizedBox(height: 6),
                    Row(
                      children: [
                        if (task.courseId != null) ...[
                          CourseTag(courseId: task.courseId!, dense: true),
                          const SizedBox(width: 8),
                        ],
                        if (timeLabel != null)
                          Text(timeLabel, style: theme.textTheme.bodySmall),
                        if (task.syncedOffline) ...[
                          const SizedBox(width: 8),
                          Icon(Icons.cloud_off_rounded, size: 13, color: theme.textTheme.bodySmall?.color),
                        ],
                      ],
                    ),
                  ],
                ),
              ),
              Icon(Icons.chevron_right_rounded, color: theme.textTheme.bodySmall?.color, size: 20),
            ],
          ),
        ),
      ),
    );
  }
}
