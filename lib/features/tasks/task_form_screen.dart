import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:intl/intl.dart';

import '../../core/theme/app_colors.dart';
import '../../core/theme/app_metrics.dart';
import '../../data/models/task.dart';
import '../../data/providers/connectivity_provider.dart';
import '../../data/providers/course_provider.dart';
import '../../data/providers/notification_prefs_provider.dart';
import '../../data/providers/task_provider.dart';
import '../../shared/animations/staggered_reveal.dart';
import '../courses/widgets/course_form_sheet.dart';

const _reminderOptions = <Duration>[
  Duration(minutes: 10),
  Duration(hours: 1),
  Duration(hours: 24),
  Duration(days: 3),
];

String _reminderLabel(Duration d) {
  if (d.inHours >= 24) return '${d.inDays}d before';
  if (d.inMinutes >= 60) return '${d.inHours}h before';
  return '${d.inMinutes}m before';
}

class TaskFormScreen extends ConsumerStatefulWidget {
  const TaskFormScreen({super.key, this.taskId});

  final String? taskId;

  @override
  ConsumerState<TaskFormScreen> createState() => _TaskFormScreenState();
}

class _TaskFormScreenState extends ConsumerState<TaskFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _descriptionController = TextEditingController();
  DateTime? _dueDate;
  TimeOfDay? _dueTime;
  String? _courseId;
  final Set<Duration> _reminders = {};

  bool get _isEditing => widget.taskId != null;

  @override
  void initState() {
    super.initState();
    if (_isEditing) {
      final existing = ref.read(taskByIdProvider(widget.taskId!));
      if (existing != null) {
        _titleController.text = existing.title;
        _descriptionController.text = existing.description;
        _dueDate = existing.dueDate;
        _dueTime = existing.dueDate != null ? TimeOfDay.fromDateTime(existing.dueDate!) : null;
        _courseId = existing.courseId;
        _reminders.addAll(existing.reminderOffsets);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final courses = ref.watch(courseListProvider);
    final remindersEnabled = ref.watch(notificationPrefsProvider).taskReminders;

    return Scaffold(
      appBar: AppBar(title: Text(_isEditing ? 'Edit task' : 'New task')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.sm, AppSpacing.lg, AppSpacing.xxl),
            children: [
              if (!_isEditing)
                Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.lg),
                  child: StaggeredReveal(
                    index: 0,
                    child: Container(
                      width: 52,
                      height: 52,
                      decoration: BoxDecoration(color: theme.colorScheme.primary, shape: BoxShape.circle),
                      child: const Icon(Icons.add_task_rounded, color: Color(0xFF241704)),
                    ),
                  ),
                ),
              StaggeredReveal(
                index: 0,
                child: TextFormField(
                  controller: _titleController,
                  style: theme.textTheme.titleLarge,
                  decoration: const InputDecoration(hintText: 'What do you need to do?'),
                  validator: (v) => (v == null || v.trim().isEmpty) ? 'Give this task a title' : null,
                  textCapitalization: TextCapitalization.sentences,
                ),
              ),
              const SizedBox(height: AppSpacing.md),
              StaggeredReveal(
                index: 1,
                child: TextFormField(
                  controller: _descriptionController,
                  maxLines: 3,
                  decoration: const InputDecoration(hintText: 'Notes (optional)'),
                  textCapitalization: TextCapitalization.sentences,
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              StaggeredReveal(index: 2, child: Text('Due', style: theme.textTheme.labelLarge)),
              const SizedBox(height: 10),
              StaggeredReveal(
                index: 3,
                child: Row(
                  children: [
                    Expanded(
                      child: _PickerTile(
                        icon: Icons.calendar_today_rounded,
                        label: _dueDate == null ? 'Pick a date' : DateFormat('MMM d, yyyy').format(_dueDate!),
                        onTap: () async {
                          final picked = await showDatePicker(
                            context: context,
                            initialDate: _dueDate ?? DateTime.now(),
                            firstDate: DateTime.now().subtract(const Duration(days: 365)),
                            lastDate: DateTime.now().add(const Duration(days: 730)),
                          );
                          if (picked != null) setState(() => _dueDate = picked);
                        },
                        onClear: _dueDate == null ? null : () => setState(() => _dueDate = null),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _PickerTile(
                        icon: Icons.schedule_rounded,
                        label: _dueTime == null ? 'Pick a time' : _dueTime!.format(context),
                        onTap: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: _dueTime ?? TimeOfDay.now(),
                          );
                          if (picked != null) setState(() => _dueTime = picked);
                        },
                        onClear: _dueTime == null ? null : () => setState(() => _dueTime = null),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              StaggeredReveal(index: 4, child: Text('Course', style: theme.textTheme.labelLarge)),
              const SizedBox(height: 10),
              StaggeredReveal(
                index: 5,
                child: Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    _ChoicePill(
                      label: 'None',
                      selected: _courseId == null,
                      onTap: () => setState(() => _courseId = null),
                    ),
                    for (final course in courses)
                      _ChoicePill(
                        label: course.code,
                        selected: _courseId == course.id,
                        color: AppColors.courseColorFor(course.colorIndex),
                        onTap: () => setState(() => _courseId = course.id),
                      ),
                    _ChoicePill(
                      label: '+ New',
                      selected: false,
                      onTap: () async {
                        final created = await showCourseFormSheet(context);
                        if (created != null) setState(() => _courseId = created.id);
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.xl),
              StaggeredReveal(index: 6, child: Text('Remind me', style: theme.textTheme.labelLarge)),
              const SizedBox(height: 10),
              if (!remindersEnabled)
                StaggeredReveal(
                  index: 7,
                  child: Text(
                    'Task reminders are turned off. Enable them in Profile to set alerts.',
                    style: theme.textTheme.bodySmall,
                  ),
                ),
              StaggeredReveal(
                index: 7,
                child: IgnorePointer(
                  ignoring: !remindersEnabled,
                  child: Opacity(
                    opacity: remindersEnabled ? 1 : 0.4,
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final option in _reminderOptions)
                          _ChoicePill(
                            label: _reminderLabel(option),
                            selected: _reminders.contains(option),
                            onTap: () => setState(() {
                              _reminders.contains(option) ? _reminders.remove(option) : _reminders.add(option);
                            }),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: AppSpacing.xxl),
              StaggeredReveal(
                index: 8,
                child: ElevatedButton(
                  onPressed: _save,
                  child: Text(_isEditing ? 'Save changes' : 'Add task'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    DateTime? dueDate;
    if (_dueDate != null) {
      final time = _dueTime ?? const TimeOfDay(hour: 23, minute: 59);
      dueDate = DateTime(_dueDate!.year, _dueDate!.month, _dueDate!.day, time.hour, time.minute);
    }

    if (_isEditing) {
      final existing = ref.read(taskByIdProvider(widget.taskId!));
      if (existing != null) {
        ref.read(taskListProvider.notifier).updateTask(
              existing.copyWith(
                title: _titleController.text.trim(),
                description: _descriptionController.text.trim(),
                dueDate: dueDate,
                clearDueDate: dueDate == null,
                courseId: _courseId,
                clearCourse: _courseId == null,
                reminderOffsets: _reminders.toList(),
              ),
            );
      }
    } else {
      ref.read(taskListProvider.notifier).addTask(
            Task(
              id: 'task_${DateTime.now().microsecondsSinceEpoch}',
              title: _titleController.text.trim(),
              description: _descriptionController.text.trim(),
              dueDate: dueDate,
              courseId: _courseId,
              reminderOffsets: _reminders.toList(),
              syncedOffline: ref.read(isOfflineProvider),
            ),
          );
    }
    context.pop();
  }

  @override
  void dispose() {
    _titleController.dispose();
    _descriptionController.dispose();
    super.dispose();
  }
}

class _PickerTile extends StatelessWidget {
  const _PickerTile({required this.icon, required this.label, required this.onTap, this.onClear});

  final IconData icon;
  final String label;
  final VoidCallback onTap;
  final VoidCallback? onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return InkWell(
      borderRadius: BorderRadius.circular(AppRadius.md),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: AppSpacing.sm, vertical: AppSpacing.sm),
        decoration: BoxDecoration(
          color: theme.cardColor,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: theme.dividerColor),
        ),
        child: Row(
          children: [
            Icon(icon, size: 18, color: theme.textTheme.bodySmall?.color),
            const SizedBox(width: 8),
            Expanded(child: Text(label, style: theme.textTheme.bodyMedium, overflow: TextOverflow.ellipsis)),
            if (onClear != null)
              GestureDetector(
                onTap: onClear,
                child: Icon(Icons.close_rounded, size: 16, color: theme.textTheme.bodySmall?.color),
              ),
          ],
        ),
      ),
    );
  }
}

class _ChoicePill extends StatelessWidget {
  const _ChoicePill({required this.label, required this.selected, required this.onTap, this.color});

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
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
        decoration: BoxDecoration(
          color: selected ? tint.withValues(alpha: 0.18) : theme.cardColor,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: selected ? tint : theme.dividerColor),
        ),
        child: Text(label, style: theme.textTheme.labelMedium?.copyWith(color: selected ? tint : theme.textTheme.bodySmall?.color)),
      ),
    );
  }
}
