import '../model/Reminder.dart';
import 'sleep_goal_service.dart';

class ReminderService {
  static const int maxMinutesBefore = 240; // 4 hours

  final SleepGoalService _goals;
  Reminder? _reminder;

  ReminderService(this._goals);

  Reminder? get reminder => _reminder;

  Duration suggestBedtime() {
    final minutes = _goals.currentGoal.bedtime.inMinutes - 30;
    return Duration(minutes: minutes % 1440); // 00:15 - 30 min = 23:45
  }

  // 22:30 with bedtime 23:00: 30 minutes
  int minutesToBedtime(Duration time) {
    final minutes = _goals.currentGoal.bedtime.inMinutes - time.inMinutes;
    return minutes % 1440;
  }

  // How long before bedtime the saved reminder is
  int get minutesBefore {
    final reminder = _reminder;
    if (reminder == null) {
      return 30; // same as suggestBedtime
    }
    return minutesToBedtime(reminder.time);
  }

  Reminder setReminder({
    Duration? time,
    Set<int> repeatDays = const {},
    bool enabled = true,
  }) {
    for (final day in repeatDays) {
      if (day < 1 || day > 7) {
        throw Exception('Days must be 1 (Monday) to 7 (Sunday)');
      }
    }
    // ?? means: use time if it is not null, otherwise the suggestion
    final reminderTime = time ?? suggestBedtime();
    if (minutesToBedtime(reminderTime) > maxMinutesBefore) {
      throw Exception('Reminder must be 0 to 4 hours before bedtime');
    }
    final reminder = Reminder(reminderTime, Set.of(repeatDays), enabled);
    _reminder = reminder;
    return reminder;
  }
}
