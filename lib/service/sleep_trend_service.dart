import '../model/SleepSession.dart';
import '../model/TrendSummary.dart';
import '../model/phase_segment.dart';
import '../model/sleep_metrics.dart';
import '../model/sleep_night.dart';

class SleepTrendService {
  TrendSummary averageFor(
    List<Sleepsession> sessions,
    TrendPeriod period,
    DateTime now,
  ) {
    final kept = _within(sessions, period, now);
    final nights = nightsOf(kept);
    final isPartial = nights.length < period.days;
    if (kept.isEmpty) {
      return TrendSummary(0, null, null, null, isPartial);
    }

    Duration totalDuration = Duration.zero;
    int totalRating = 0;
    for (final night in nights) {
      totalDuration += night.duration;
      totalRating += night.rating();
    }

    int totalQuality = 0;
    int ratedCount = 0;
    for (final s in kept) {
      final quality = s.perceivedQuality;
      if (quality != null) {
        totalQuality += quality;
        ratedCount++;
      }
    }

    return TrendSummary(
      kept.length,
      totalDuration ~/ nights.length,
      (totalRating / nights.length).round(),
      ratedCount == 0 ? null : totalQuality / ratedCount,
      isPartial,
      _averageScore(kept),
      _averagePhaseShares(kept),
    );
  }

  /// The date a night belongs to. Going to bed after midnight still counts
  /// for the evening before, so a start before noon is the previous date.
  static DateTime nightOf(DateTime start) {
    final day = start.hour < 12 ? start.day - 1 : start.day;
    return DateTime(start.year, start.month, day);
  }

  /// Groups the sessions by night. Sessions of the same night are added up.
  List<SleepNight> nightsOf(List<Sleepsession> sessions) {
    final byDate = <DateTime, List<Sleepsession>>{};
    for (final s in sessions) {
      byDate.putIfAbsent(nightOf(s.startTime), () => []).add(s);
    }
    return [
      for (final MapEntry(key: date, value: sessions) in byDate.entries)
        SleepNight(date, sessions),
    ];
  }

  /// The sessions of the nights in the period, where [lastNight] is the last.
  List<Sleepsession> sessionsUntil(
    List<Sleepsession> sessions,
    TrendPeriod period,
    DateTime lastNight,
  ) => _within(sessions, period, _endOfNight(lastNight));

  /// Same as [averageFor], for the nights of the period ending on [lastNight].
  TrendSummary averageUntil(
    List<Sleepsession> sessions,
    TrendPeriod period,
    DateTime lastNight,
  ) => averageFor(sessions, period, _endOfNight(lastNight));

  /// The sleep debt of the nights of the period ending on [lastNight].
  Duration debtUntil(
    List<Sleepsession> sessions,
    TrendPeriod period,
    DateTime lastNight,
  ) => _debtOf(sessionsUntil(sessions, period, lastNight));

  TrendSummary weeklyStats(List<Sleepsession> sessions, DateTime now) =>
      averageFor(sessions, TrendPeriod.week, now);

  Duration weeklyDebt(List<Sleepsession> sessions, DateTime now) =>
      _debtOf(_within(sessions, TrendPeriod.week, now));

  Duration _debtOf(List<Sleepsession> sessions) {
    Duration debt = Duration.zero;
    for (final night in nightsOf(sessions)) {
      debt += night.debt();
    }
    return debt;
  }

  // Just before noon on the next day, see nightOf
  DateTime _endOfNight(DateTime night) => DateTime(
    night.year,
    night.month,
    night.day + 1,
    12,
  ).subtract(const Duration(microseconds: 1));

  List<SleepMetrics> _metricsOf(List<Sleepsession> sessions) =>
      sessions.map((s) => s.metrics).nonNulls.toList();

  // Only analysed nights have a score
  int? _averageScore(List<Sleepsession> sessions) {
    final metrics = _metricsOf(sessions);
    if (metrics.isEmpty) {
      return null;
    }
    int total = 0;
    for (final m in metrics) {
      total += m.score;
    }
    return (total / metrics.length).round();
  }

  Map<SleepPhase, double> _averagePhaseShares(List<Sleepsession> sessions) {
    // A night without any sleep has no phases to average
    final metrics = _metricsOf(
      sessions,
    ).where((m) => m.totalSleep > Duration.zero).toList();
    if (metrics.isEmpty) {
      return const {};
    }
    final averages = <SleepPhase, double>{};
    for (final phase in SleepPhase.values.where((p) => p.isAsleep)) {
      double total = 0;
      for (final m in metrics) {
        total += m.phaseShare(phase);
      }
      averages[phase] = total / metrics.length;
    }
    return averages;
  }

  List<Sleepsession> _within(
    List<Sleepsession> sessions,
    TrendPeriod period,
    DateTime now,
  ) {
    final from = now.subtract(Duration(days: period.days));
    return sessions
        .where((s) => s.startTime.isAfter(from) && !s.startTime.isAfter(now))
        .toList();
  }
}
