import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../mock/mock_data.dart';
import '../models/task.dart';

class TaskListNotifier extends StateNotifier<List<Task>> {
  TaskListNotifier() : super(MockData.buildTasks());

  void addTask(Task task) {
    state = [...state, task];
  }

  void updateTask(Task task) {
    state = [
      for (final t in state)
        if (t.id == task.id) task else t,
    ];
  }

  void setStatus(String taskId, TaskStatus status) {
    state = [
      for (final t in state)
        if (t.id == taskId) t.copyWith(status: status) else t,
    ];
  }

  void deleteTask(String taskId) {
    state = state.where((t) => t.id != taskId).toList();
  }

  /// Called when a course gets deleted so its tasks fall back to
  /// uncategorized instead of pointing at a course that no longer exists.
  void clearCourseReferences(String courseId) {
    state = [
      for (final t in state)
        if (t.courseId == courseId) t.copyWith(clearCourse: true) else t,
    ];
  }

  /// Simulates the reconnect step of the offline queue: anything written
  /// while offline gets marked synced, same as the real sync would.
  int syncPendingTasks() {
    final pending = state.where((t) => t.syncedOffline).length;
    state = [
      for (final t in state)
        if (t.syncedOffline) t.copyWith(syncedOffline: false) else t,
    ];
    return pending;
  }
}

final taskListProvider = StateNotifierProvider<TaskListNotifier, List<Task>>((ref) {
  return TaskListNotifier();
});

final tasksForDayProvider = Provider.family<List<Task>, DateTime>((ref, day) {
  final tasks = ref.watch(taskListProvider);
  return tasks.where((t) {
    if (t.dueDate == null) return false;
    return t.dueDate!.year == day.year && t.dueDate!.month == day.month && t.dueDate!.day == day.day;
  }).toList()
    ..sort((a, b) => a.dueDate!.compareTo(b.dueDate!));
});

final upcomingTasksProvider = Provider<List<Task>>((ref) {
  final tasks = ref.watch(taskListProvider);
  final pending = tasks.where((t) => t.status == TaskStatus.pending && t.dueDate != null).toList();
  pending.sort((a, b) => a.dueDate!.compareTo(b.dueDate!));
  return pending;
});

final taskByIdProvider = Provider.family<Task?, String>((ref, id) {
  final tasks = ref.watch(taskListProvider);
  for (final t in tasks) {
    if (t.id == id) return t;
  }
  return null;
});
