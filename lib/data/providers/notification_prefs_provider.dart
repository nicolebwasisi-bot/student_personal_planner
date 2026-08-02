import 'package:flutter_riverpod/flutter_riverpod.dart';

class NotificationPrefs {
  final bool taskReminders;
  final bool studySessionNudges;
  final bool dailyDigest;

  const NotificationPrefs({
    this.taskReminders = true,
    this.studySessionNudges = true,
    this.dailyDigest = false,
  });

  NotificationPrefs copyWith({bool? taskReminders, bool? studySessionNudges, bool? dailyDigest}) {
    return NotificationPrefs(
      taskReminders: taskReminders ?? this.taskReminders,
      studySessionNudges: studySessionNudges ?? this.studySessionNudges,
      dailyDigest: dailyDigest ?? this.dailyDigest,
    );
  }
}

class NotificationPrefsNotifier extends StateNotifier<NotificationPrefs> {
  NotificationPrefsNotifier() : super(const NotificationPrefs());

  void setTaskReminders(bool value) => state = state.copyWith(taskReminders: value);
  void setStudySessionNudges(bool value) => state = state.copyWith(studySessionNudges: value);
  void setDailyDigest(bool value) => state = state.copyWith(dailyDigest: value);
}

final notificationPrefsProvider = StateNotifierProvider<NotificationPrefsNotifier, NotificationPrefs>((ref) {
  return NotificationPrefsNotifier();
});
