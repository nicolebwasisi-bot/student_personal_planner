import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../mock/mock_data.dart';
import '../models/study_session.dart';
import 'course_provider.dart';
import 'notification_prefs_provider.dart';

/// How long a session has to run before the "still going?" nudge shows.
const studyNudgeThreshold = Duration(minutes: 90);

class StudySessionNotifier extends StateNotifier<List<StudySession>> {
  StudySessionNotifier() : super(MockData.buildStudySessions());

  void addSession(StudySession session) {
    state = [...state, session];
  }
}

final studySessionProvider = StateNotifierProvider<StudySessionNotifier, List<StudySession>>((ref) {
  return StudySessionNotifier();
});

/// Hours spent per course over the last 7 days, oldest first.
final weeklyHoursByCourseProvider = Provider<Map<String, List<double>>>((ref) {
  final sessions = ref.watch(studySessionProvider);
  final courses = ref.watch(courseListProvider);
  final now = DateTime.now();
  final result = <String, List<double>>{
    for (final c in courses) c.id: List.filled(7, 0.0),
  };

  for (final session in sessions) {
    final dayDiff = DateTime(now.year, now.month, now.day)
        .difference(DateTime(session.startTime.year, session.startTime.month, session.startTime.day))
        .inDays;
    final slot = 6 - dayDiff;
    if (slot < 0 || slot > 6) continue;
    final list = result[session.courseId];
    if (list == null) continue;
    list[slot] += session.duration.inMinutes / 60.0;
  }
  return result;
});

class TimerState {
  final bool isRunning;
  final Duration elapsed;
  final String? courseId;
  final bool nudgeDismissed;

  const TimerState({
    this.isRunning = false,
    this.elapsed = Duration.zero,
    this.courseId,
    this.nudgeDismissed = false,
  });

  TimerState copyWith({bool? isRunning, Duration? elapsed, String? courseId, bool? nudgeDismissed}) {
    return TimerState(
      isRunning: isRunning ?? this.isRunning,
      elapsed: elapsed ?? this.elapsed,
      courseId: courseId ?? this.courseId,
      nudgeDismissed: nudgeDismissed ?? this.nudgeDismissed,
    );
  }
}

class StudyTimerNotifier extends StateNotifier<TimerState> {
  StudyTimerNotifier(this._ref) : super(const TimerState());

  final Ref _ref;
  Timer? _ticker;
  DateTime? _startedAt;

  void selectCourse(String courseId) {
    if (state.isRunning) return;
    state = state.copyWith(courseId: courseId);
  }

  /// Called when a course gets deleted so a stale id never sits loaded in
  /// the timer, whether or not a session against it is currently running.
  void clearCourseIfMatches(String courseId) {
    if (state.courseId != courseId) return;
    _ticker?.cancel();
    state = const TimerState();
  }

  void start() {
    if (state.isRunning || state.courseId == null) return;
    _startedAt = DateTime.now().subtract(state.elapsed);
    state = state.copyWith(isRunning: true);
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      state = state.copyWith(elapsed: DateTime.now().difference(_startedAt!));
    });
  }

  void pause() {
    _ticker?.cancel();
    state = state.copyWith(isRunning: false);
  }

  void acknowledgeNudge() {
    state = state.copyWith(nudgeDismissed: true);
  }

  void reset() {
    _ticker?.cancel();
    state = TimerState(courseId: state.courseId);
  }

  void stopAndSave() {
    _ticker?.cancel();
    if (state.courseId != null && state.elapsed.inSeconds > 0) {
      _ref.read(studySessionProvider.notifier).addSession(
            StudySession(
              id: 'session_${DateTime.now().microsecondsSinceEpoch}',
              courseId: state.courseId!,
              startTime: _startedAt ?? DateTime.now(),
              duration: state.elapsed,
            ),
          );
    }
    state = TimerState(courseId: state.courseId);
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}

final studyTimerProvider = StateNotifierProvider<StudyTimerNotifier, TimerState>((ref) {
  return StudyTimerNotifier(ref);
});

/// True for exactly one frame once a running session crosses the nudge
/// threshold, so the UI can show it and immediately mark it acknowledged.
final studyNudgeDueProvider = Provider<bool>((ref) {
  final timer = ref.watch(studyTimerProvider);
  final nudgesOn = ref.watch(notificationPrefsProvider).studySessionNudges;
  return nudgesOn && timer.isRunning && !timer.nudgeDismissed && timer.elapsed >= studyNudgeThreshold;
});
