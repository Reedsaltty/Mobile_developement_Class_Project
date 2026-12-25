import 'SleepGoal.dart';
import 'SoundEvent.dart';
import 'phase_segment.dart';
import 'sleep_metrics.dart';

class Sleepsession {
  final DateTime _start;
  DateTime? _end;
  final SleepGoal _goal;
  final List<Soundevent> _events = [];
  final List<PhaseSegment> _segments = []; // owned: filled once by analysis
  SleepMetrics? _metrics; // owned: null until the night is analysed
  int? _perceivedQuality;
  final bool _recordSound;

  Sleepsession(this._start, this._goal, this._recordSound);

  Duration get duration {
    _checkFinished();
    return _end!.difference(_start);
  }
  int? get perceivedQuality => _perceivedQuality ;
  bool get recordSound => _recordSound ;
  SleepGoal get goal => _goal ;
  DateTime get startTime => _start;
  DateTime get endTime {
    _checkFinished();
    return _end! ;
  }
  DateTime get plannedWakeTime {
    final wake = _clockTime(_start, _goal.waketime.inMinutes);
    if (wake.isBefore(_start)) {
      return _clockTime(_start, _goal.waketime.inMinutes + 1440); // next day
    }
    return wake;
  }

  DateTime get plannedBedTime => _clockTime(
    plannedWakeTime,
    _goal.waketime.inMinutes - _goal.targetGoal.inMinutes,
  );

  /// The clock time on that date, also on days when the clocks change.
  /// Adding a Duration to midnight would be an hour off on those days
  DateTime _clockTime(DateTime date, int minutes) =>
      DateTime(date.year, date.month, date.day, 0, minutes);

  /// False for a nap or a morning sleep, which has no useful bedtime gap.
  bool get touchesGoalHours =>
      _start.isBefore(plannedWakeTime) && endTime.isAfter(plannedBedTime);

  List<Soundevent> get events => List.unmodifiable(_events);
  List<PhaseSegment> get segments => List.unmodifiable(_segments);
  SleepMetrics? get metrics => _metrics;
  bool get isAnalysed => _metrics != null;

  /// Stores the result of analysing the finished night. Allowed once.
  /// Segments must be in order, must not overlap and must stay inside the
  /// session. Nothing is stored if any check fails.
  void attachAnalysis(
    List<PhaseSegment> segments,
    SleepMetrics metrics, [
    List<Soundevent> events = const [],
  ]) {
    _checkFinished();
    if (isAnalysed) {
      throw Exception("Session is already analysed");
    }
    if (segments.isEmpty) {
      throw Exception("An analysed night needs at least one phase segment");
    }
    if (events.isNotEmpty && !_recordSound) {
      throw Exception("Event can not be added while recording is off");
    }
    DateTime previousEnd = _start;
    for (final s in segments) {
      if (s.start.isBefore(previousEnd)) {
        throw Exception("Segments must be in order and must not overlap");
      }
      if (s.end.isAfter(_end!)) {
        throw Exception("Segments must stay inside the session");
      }
      previousEnd = s.end;
    }
    _segments.addAll(segments);
    _events.addAll(events);
    _metrics = metrics;
  }

  bool isRecording() => _end == null ;

  void finish(DateTime at) {
    if (!isRecording()) {
      throw Exception("Session is already end");
    }
    if (at.isBefore(_start)) {
      throw Exception("Finish time can not be before start time");
    }
    _end = at;
  }

  void addEvents(Soundevent e) {
    if (!_recordSound) {
      throw Exception("Event can not be added while recording is off");
    }
    _events.add(e);
  }
 
  void rateQuality(int q) {
    if (q < 1 || q > 5) {
      throw Exception("The rating quality and must be between 1-5");
    }
    _perceivedQuality = q;
  }

  Duration bedtimeGap() {
    return _start.difference(plannedBedTime);
  }

  Duration waketimeGap() {
    _checkFinished();
    return _end!.difference(plannedWakeTime);
  }

  int rating() {
    return ((duration.inMinutes / _goal.targetGoal.inMinutes) * 100)
        .round()
        .clamp(0, 100);
  }

  Duration nightDebt() {
    return _goal.targetGoal.inMinutes > duration.inMinutes
        ? _goal.targetGoal - duration
        : Duration.zero;
  }

  void _checkFinished() {
    if (_end == null) {
      throw Exception('Session is still running');
    }
  }
}

///
