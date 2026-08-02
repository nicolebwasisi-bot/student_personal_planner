import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/theme/app_colors.dart';
import '../mock/mock_data.dart';
import '../models/course.dart';
import 'study_session_provider.dart';
import 'task_provider.dart';

class CourseNotifier extends StateNotifier<List<Course>> {
  CourseNotifier(this._ref) : super(MockData.courses);

  final Ref _ref;

  Course addCourse({required String name, required String code}) {
    final colorIndex = state.length % AppColors.courseTagPalette.length;
    final course = Course(
      id: 'course_${DateTime.now().microsecondsSinceEpoch}',
      name: name,
      code: code,
      colorIndex: colorIndex,
    );
    state = [...state, course];
    return course;
  }

  void updateCourse(Course updated) {
    state = [
      for (final c in state)
        if (c.id == updated.id) updated else c,
    ];
  }

  void removeCourse(String id) {
    state = state.where((c) => c.id != id).toList();
    _ref.read(taskListProvider.notifier).clearCourseReferences(id);
    _ref.read(studyTimerProvider.notifier).clearCourseIfMatches(id);
  }
}

final courseListProvider = StateNotifierProvider<CourseNotifier, List<Course>>((ref) {
  return CourseNotifier(ref);
});
