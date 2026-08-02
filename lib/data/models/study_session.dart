class StudySession {
  final String id;
  final String courseId;
  final DateTime startTime;
  final Duration duration;

  const StudySession({
    required this.id,
    required this.courseId,
    required this.startTime,
    required this.duration,
  });
}
