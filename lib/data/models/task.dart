enum TaskStatus { pending, completed, archived }

class Task {
  final String id;
  final String title;
  final String description;
  final DateTime? dueDate;
  final String? courseId;
  final TaskStatus status;
  final List<Duration> reminderOffsets;
  final bool syncedOffline;

  const Task({
    required this.id,
    required this.title,
    this.description = '',
    this.dueDate,
    this.courseId,
    this.status = TaskStatus.pending,
    this.reminderOffsets = const [],
    this.syncedOffline = false,
  });

  bool get isCompleted => status == TaskStatus.completed;

  Task copyWith({
    String? title,
    String? description,
    DateTime? dueDate,
    bool clearDueDate = false,
    String? courseId,
    bool clearCourse = false,
    TaskStatus? status,
    List<Duration>? reminderOffsets,
    bool? syncedOffline,
  }) {
    return Task(
      id: id,
      title: title ?? this.title,
      description: description ?? this.description,
      dueDate: clearDueDate ? null : (dueDate ?? this.dueDate),
      courseId: clearCourse ? null : (courseId ?? this.courseId),
      status: status ?? this.status,
      reminderOffsets: reminderOffsets ?? this.reminderOffsets,
      syncedOffline: syncedOffline ?? this.syncedOffline,
    );
  }
}
