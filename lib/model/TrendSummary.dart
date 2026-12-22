import 'phase_segment.dart';

enum TrendPeriod {
  week(7),
  month(30);

  final int days;
  const TrendPeriod(this.days);
}

class TrendSummary {
  final int _count;
  final Duration? _averageDuration;
  final int? _averageRating;
  final double? _averageQuality;
  final bool _isPartial;
  final int? _averageScore; // null until nights are analysed
  final Map<SleepPhase, double> _averagePhaseShares;

  TrendSummary(
    this._count,
    this._averageDuration,
    this._averageRating,
    this._averageQuality,
    this._isPartial, [
    this._averageScore,
    Map<SleepPhase, double> averagePhaseShares = const {},
  ]) : _averagePhaseShares = Map.unmodifiable(averagePhaseShares);

  int get count => _count;
  Duration? get averageDuration => _averageDuration;
  int? get averageRating => _averageRating;
  double? get averageQuality => _averageQuality;
  bool get isPartial => _isPartial;
  int? get averageScore => _averageScore;
  Map<SleepPhase, double> get averagePhaseShares => _averagePhaseShares;
}
