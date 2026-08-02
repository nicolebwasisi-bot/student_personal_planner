import '../models/course.dart';
import '../models/study_session.dart';
import '../models/student_user.dart';
import '../models/task.dart';

/// Fake data so every screen has something believable to animate against.
/// Dates are generated relative to "now" so the app never looks stale.
class MockData {
  MockData._();

  static const currentUser = StudentUser(
    id: 'u1',
    name: 'Amara Bosco',
    email: 'amara.bosco@algonquinlive.com',
  );

  static final List<Course> courses = [
    const Course(id: 'c1', name: 'Data Structures & Algorithms', code: 'CST8306', colorIndex: 0),
    const Course(id: 'c2', name: 'Mobile App Development', code: 'CST8256', colorIndex: 1),
    const Course(id: 'c3', name: 'Database Design', code: 'CST8102', colorIndex: 2),
    const Course(id: 'c4', name: 'Web Programming', code: 'CST8265', colorIndex: 3),
  ];

  static Course courseById(String? id) {
    return courses.firstWhere(
      (c) => c.id == id,
      orElse: () => courses.first,
    );
  }

  static List<Task> buildTasks() {
    final now = DateTime.now();
    DateTime day(int offset, [int hour = 23, int minute = 59]) {
      final d = now.add(Duration(days: offset));
      return DateTime(d.year, d.month, d.day, hour, minute);
    }

    return [
      Task(
        id: 't1',
        title: 'Submit ER diagram revision',
        description: 'Fix the cardinality notation flagged in review and re-export as PNG.',
        dueDate: day(0, 17, 0),
        courseId: 'c3',
        reminderOffsets: const [Duration(hours: 1)],
      ),
      Task(
        id: 't2',
        title: 'Read chapter 6, functional dependencies',
        dueDate: day(0, 20, 0),
        courseId: 'c3',
      ),
      Task(
        id: 't3',
        title: 'Push feature branch for calendar view',
        description: 'Open PR and request review from Jennifer before standup.',
        dueDate: day(1, 9, 0),
        courseId: 'c2',
        reminderOffsets: const [Duration(hours: 24), Duration(hours: 1)],
      ),
      Task(
        id: 't4',
        title: 'Problem set 4, binary search trees',
        dueDate: day(2, 23, 59),
        courseId: 'c1',
      ),
      Task(
        id: 't5',
        title: 'Group standup notes',
        dueDate: day(1, 14, 0),
        status: TaskStatus.completed,
      ),
      Task(
        id: 't6',
        title: 'Study session, indexing strategies',
        dueDate: day(3, 18, 0),
        courseId: 'c3',
      ),
      Task(
        id: 't7',
        title: 'Sprint 4 retro prep',
        dueDate: day(4, 11, 0),
      ),
      Task(
        id: 't8',
        title: 'Refactor task repository interface',
        dueDate: day(-1, 16, 0),
        courseId: 'c2',
        status: TaskStatus.completed,
      ),
      Task(
        id: 't9',
        title: 'Draft architecture diagram notes',
        dueDate: day(-2, 12, 0),
        courseId: 'c1',
        status: TaskStatus.archived,
      ),
      Task(
        id: 't10',
        title: 'Lab exercise, HTTP request handling',
        dueDate: day(6, 21, 0),
        courseId: 'c4',
      ),
    ];
  }

  static List<StudySession> buildStudySessions() {
    final now = DateTime.now();
    final sessions = <StudySession>[];
    final hoursByDayAndCourse = <List<double>>[
      [1.2, 0.5, 0.0, 0.8],
      [0.6, 1.0, 0.4, 0.0],
      [0.0, 0.7, 1.3, 0.5],
      [0.9, 0.0, 0.6, 0.4],
      [1.4, 0.6, 0.0, 0.3],
      [0.3, 0.2, 0.9, 0.0],
      [0.7, 0.4, 0.5, 0.6],
    ];

    for (var dayOffset = 6; dayOffset >= 0; dayOffset--) {
      final date = now.subtract(Duration(days: dayOffset));
      final hours = hoursByDayAndCourse[6 - dayOffset];
      for (var courseIndex = 0; courseIndex < hours.length; courseIndex++) {
        final h = hours[courseIndex];
        if (h <= 0) continue;
        sessions.add(
          StudySession(
            id: 's_${dayOffset}_$courseIndex',
            courseId: courses[courseIndex].id,
            startTime: DateTime(date.year, date.month, date.day, 19),
            duration: Duration(minutes: (h * 60).round()),
          ),
        );
      }
    }
    return sessions;
  }
}
