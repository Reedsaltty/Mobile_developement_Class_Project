enum SleepPhase {
  awake,
  light,
  deep,
  rem;

  bool get isAsleep => this != SleepPhase.awake;
}

/// A continuous stretch of the night spent in one sleep phase.
class PhaseSegment {
  final SleepPhase _phase;
  final DateTime _start;
  final DateTime _end;

  PhaseSegment(this._phase, this._start, this._end) {
    if (!_end.isAfter(_start)) {
      throw Exception("Segment end must be after its start");
    }
  }

  SleepPhase get phase => _phase;
  DateTime get start => _start;
  DateTime get end => _end;
  Duration get duration => _end.difference(_start);
}
