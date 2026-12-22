import 'phase_segment.dart';

/// The KPIs and score of one analysed night. Computed once, never changed.
class SleepMetrics {
  final Duration _timeInBed;
  final Duration _latency;
  final Duration _totalSleep;
  final double _efficiency; // % of time in bed spent asleep
  final int _awakenings;
  final Map<SleepPhase, double> _phaseShares; // % of total sleep
  final int _cycles;
  final Duration _snoring;
  final int _noiseEvents;
  final int _noiseAwakenings;
  final Duration _sleepDebt;
  final int _score; // 0-100

  SleepMetrics({
    required this._timeInBed,
    required this._latency,
    required this._totalSleep,
    required this._efficiency,
    required this._awakenings,
    required Map<SleepPhase, double> phaseShares,
    required this._cycles,
    required this._snoring,
    required this._noiseEvents,
    required this._noiseAwakenings,
    required this._sleepDebt,
    required this._score,
  }) : _phaseShares = Map.unmodifiable(phaseShares) {
    for (final d in [_timeInBed, _latency, _totalSleep, _snoring, _sleepDebt]) {
      if (d.isNegative) {
        throw Exception("Durations can't be negative");
      }
    }
    if (_totalSleep > _timeInBed) {
      throw Exception("Total sleep can't be longer than time in bed");
    }
    if (_efficiency < 0 || _efficiency > 100) {
      throw Exception("Efficiency must be between 0 and 100");
    }
    if (_score < 0 || _score > 100) {
      throw Exception("Score must be between 0 and 100");
    }
    if (_awakenings < 0 || _cycles < 0 || _noiseEvents < 0) {
      throw Exception("Counts can't be negative");
    }
    if (_noiseAwakenings < 0 || _noiseAwakenings > _awakenings) {
      throw Exception("Noise awakenings must be between 0 and the awakenings");
    }
    if (_phaseShares.containsKey(SleepPhase.awake)) {
      throw Exception("Phase shares cover sleep phases only");
    }
    for (final share in _phaseShares.values) {
      if (share < 0 || share > 100) {
        throw Exception("Each phase share must be between 0 and 100");
      }
    }
  }

  Duration get timeInBed => _timeInBed;
  Duration get latency => _latency;
  Duration get totalSleep => _totalSleep;
  double get efficiency => _efficiency;
  int get awakenings => _awakenings;
  Map<SleepPhase, double> get phaseShares => _phaseShares;
  double phaseShare(SleepPhase phase) => _phaseShares[phase] ?? 0;
  int get cycles => _cycles;
  Duration get snoring => _snoring;
  double get snoringShare => _totalSleep == Duration.zero
      ? 0
      : _snoring.inSeconds / _totalSleep.inSeconds * 100;
  int get noiseEvents => _noiseEvents;
  int get noiseAwakenings => _noiseAwakenings;
  Duration get sleepDebt => _sleepDebt;
  int get score => _score;
  bool get forgotToStop => _timeInBed > const Duration(hours: 16);
}
