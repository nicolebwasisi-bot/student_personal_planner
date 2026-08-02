import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_metrics.dart';
import '../../data/models/course.dart';
import '../../data/providers/course_provider.dart';
import '../../data/providers/task_provider.dart';
import '../../shared/animations/staggered_reveal.dart';
import 'widgets/course_form_sheet.dart';

class CoursesScreen extends ConsumerWidget {
  const CoursesScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final courses = ref.watch(courseListProvider);
    final tasks = ref.watch(taskListProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Courses')),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showCourseFormSheet(context),
        icon: const Icon(Icons.add_rounded),
        label: const Text('Course'),
      ),
      body: SafeArea(
        top: false,
        child: courses.isEmpty
            ? Center(
                child: Padding(
                  padding: const EdgeInsets.all(AppSpacing.xl),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.school_outlined, size: 40, color: theme.textTheme.bodySmall?.color),
                      const SizedBox(height: 12),
                      Text('No courses yet', style: theme.textTheme.titleMedium),
                      const SizedBox(height: 4),
                      Text(
                        'Add a course so you can tag tasks and study time to it.',
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              )
            : ListView.separated(
                padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, 100),
                itemCount: courses.length,
                separatorBuilder: (_, _) => const SizedBox(height: 10),
                itemBuilder: (context, index) {
                  final course = courses[index];
                  final taskCount = tasks.where((t) => t.courseId == course.id).length;
                  final color = AppColors.courseColorFor(course.colorIndex);

                  return StaggeredReveal(
                    index: index,
                    baseDelay: const Duration(milliseconds: 30),
                    child: Material(
                      color: theme.cardColor,
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      child: InkWell(
                        borderRadius: BorderRadius.circular(AppRadius.md),
                        onTap: () => showCourseFormSheet(context, existing: course),
                        child: Container(
                          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.md, vertical: AppSpacing.sm),
                          decoration: BoxDecoration(
                            borderRadius: BorderRadius.circular(AppRadius.md),
                            border: Border.all(color: theme.dividerColor),
                          ),
                          child: Row(
                            children: [
                              Container(width: 10, height: 10, decoration: BoxDecoration(color: color, shape: BoxShape.circle)),
                              const SizedBox(width: 14),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(course.name, style: theme.textTheme.bodyLarge),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${course.code} · $taskCount ${taskCount == 1 ? 'task' : 'tasks'}',
                                      style: theme.textTheme.bodySmall,
                                    ),
                                  ],
                                ),
                              ),
                              PopupMenuButton<String>(
                                icon: Icon(Icons.more_vert_rounded, size: 19, color: theme.textTheme.bodySmall?.color),
                                onSelected: (value) {
                                  if (value == 'edit') {
                                    showCourseFormSheet(context, existing: course);
                                  } else if (value == 'delete') {
                                    _confirmDelete(context, ref, course, taskCount);
                                  }
                                },
                                itemBuilder: (context) => const [
                                  PopupMenuItem(value: 'edit', child: Text('Edit')),
                                  PopupMenuItem(value: 'delete', child: Text('Delete')),
                                ],
                              ),
                            ],
                          ),
                        ),
                      ),
                    ),
                  );
                },
              ),
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, Course course, int taskCount) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text('Delete ${course.name}?'),
        content: Text(
          taskCount > 0
              ? '$taskCount ${taskCount == 1 ? 'task' : 'tasks'} tagged to this course will become uncategorized.'
              : 'This course has no tasks tagged to it yet.',
        ),
        actions: [
          TextButton(onPressed: () => Navigator.of(context).pop(false), child: const Text('Cancel')),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text('Delete', style: TextStyle(color: AppColors.danger)),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      ref.read(courseListProvider.notifier).removeCourse(course.id);
    }
  }
}
