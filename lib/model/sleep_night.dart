import 'SleepGoal.dart';
import 'SleepSession.dart';

/// All sessions of one night. Waking up and going back to sleep gives two
/// sessions, but it is still one night.
class SleepNight {
  final DateTime _date;
  final List<Sleepsession> _sessions; // finished, oldest first

  SleepNight(this._date, List<Sleepsession> sessions)
    : _sessions = List.unmodifiable(sessions) {
    if (_sessions.isEmpty) {
      throw Exception("A night needs at least one session");
    }
  }

  DateTime get date => _date;
  List<Sleepsession> get sessions => _sessions;
  SleepGoal get goal => _sessions.first.goal; // the goal the night began with

  Duration get duration {
    Duration total = Duration.zero;
    for (final s in _sessions) {
      total += s.duration;
    }
    return total;
  }

  Sleepsession get longestSession =>
      _sessions.reduce((a, b) => b.duration > a.duration ? b : a);

  int rating() {
    return ((duration.inMinutes / goal.targetGoal.inMinutes) * 100)
        .round()
        .clamp(0, 100);
  }

  Duration debt() {
    return goal.targetGoal.inMinutes > duration.inMinutes
        ? goal.targetGoal - duration
        : Duration.zero;
  }
}
