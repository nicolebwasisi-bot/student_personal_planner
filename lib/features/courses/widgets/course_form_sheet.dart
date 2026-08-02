import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_metrics.dart';
import '../../../data/models/course.dart';
import '../../../data/providers/course_provider.dart';

/// Add mode when [existing] is null, edit mode otherwise. Resolves with
/// the created or updated course, or null if the sheet was dismissed.
Future<Course?> showCourseFormSheet(BuildContext context, {Course? existing}) {
  return showModalBottomSheet<Course>(
    context: context,
    isScrollControlled: true,
    builder: (context) => Padding(
      padding: EdgeInsets.only(bottom: MediaQuery.of(context).viewInsets.bottom),
      child: _CourseForm(existing: existing),
    ),
  );
}

class _CourseForm extends ConsumerStatefulWidget {
  const _CourseForm({this.existing});
  final Course? existing;

  @override
  ConsumerState<_CourseForm> createState() => _CourseFormState();
}

class _CourseFormState extends ConsumerState<_CourseForm> {
  final _formKey = GlobalKey<FormState>();
  late final _nameController = TextEditingController(text: widget.existing?.name ?? '');
  late final _codeController = TextEditingController(text: widget.existing?.code ?? '');
  late int _colorIndex = widget.existing?.colorIndex ?? 0;

  bool get _isEditing => widget.existing != null;

  @override
  void dispose() {
    _nameController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  void _save() {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    final notifier = ref.read(courseListProvider.notifier);

    if (_isEditing) {
      final updated = widget.existing!.copyWith(
        name: _nameController.text.trim(),
        code: _codeController.text.trim(),
        colorIndex: _colorIndex,
      );
      notifier.updateCourse(updated);
      Navigator.of(context).pop(updated);
    } else {
      final created = notifier.addCourse(name: _nameController.text.trim(), code: _codeController.text.trim());
      if (_colorIndex != created.colorIndex) {
        final recolored = created.copyWith(colorIndex: _colorIndex);
        notifier.updateCourse(recolored);
        Navigator.of(context).pop(recolored);
      } else {
        Navigator.of(context).pop(created);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(AppSpacing.lg, AppSpacing.md, AppSpacing.lg, AppSpacing.xl),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(color: theme.dividerColor, borderRadius: BorderRadius.circular(4)),
              ),
            ),
            const SizedBox(height: AppSpacing.lg),
            Text(_isEditing ? 'Edit course' : 'Add course', style: theme.textTheme.headlineSmall),
            const SizedBox(height: AppSpacing.lg),
            TextFormField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Course name'),
              textCapitalization: TextCapitalization.words,
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a course name' : null,
            ),
            const SizedBox(height: AppSpacing.md),
            TextFormField(
              controller: _codeController,
              decoration: const InputDecoration(labelText: 'Course code'),
              textCapitalization: TextCapitalization.characters,
              validator: (v) => (v == null || v.trim().isEmpty) ? 'Enter a course code' : null,
            ),
            const SizedBox(height: AppSpacing.lg),
            Text('Color', style: theme.textTheme.labelLarge),
            const SizedBox(height: 10),
            Row(
              children: [
                for (var i = 0; i < AppColors.courseTagPalette.length; i++) ...[
                  GestureDetector(
                    onTap: () => setState(() => _colorIndex = i),
                    child: AnimatedContainer(
                      duration: AppMotion.fast,
                      width: 36,
                      height: 36,
                      decoration: BoxDecoration(
                        color: AppColors.courseTagPalette[i],
                        shape: BoxShape.circle,
                        border: Border.all(
                          color: _colorIndex == i ? theme.textTheme.bodyLarge!.color! : Colors.transparent,
                          width: 2.4,
                        ),
                      ),
                      child: _colorIndex == i ? const Icon(Icons.check_rounded, color: Colors.white, size: 18) : null,
                    ),
                  ),
                  if (i != AppColors.courseTagPalette.length - 1) const SizedBox(width: 12),
                ],
              ],
            ),
            const SizedBox(height: AppSpacing.xl),
            ElevatedButton(
              onPressed: _save,
              child: Text(_isEditing ? 'Save changes' : 'Add course'),
            ),
          ],
        ),
      ),
    );
  }
}
