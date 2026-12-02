import '../model/SleepSession.dart';
import '../model/TrendSummary.dart';

class SleepTrendService {
  TrendSummary averageFor(
    List<Sleepsession> sessions,
    TrendPeriod period,
    DateTime now,
  ) {
    final kept = _within(sessions, period, now);
    final isPartial = _countNights(kept) < period.days;
    if (kept.isEmpty) {
      return TrendSummary(0, null, null, null, isPartial);
    }

    Duration totalDuration = Duration.zero;
    int totalRating = 0;
    int totalQuality = 0;
    int ratedCount = 0;
    for (final s in kept) {
      totalDuration += s.duration;
      totalRating += s.rating();
      final quality = s.perceivedQuality;
      if (quality != null) {
        totalQuality += quality;
        ratedCount++;
      }
    }

    return TrendSummary(
      kept.length,
      totalDuration ~/ kept.length,
      (totalRating / kept.length).round(),
      ratedCount == 0 ? null : totalQuality / ratedCount,
      isPartial,
    );
  }

  TrendSummary weeklyStats(List<Sleepsession> sessions, DateTime now) =>
      averageFor(sessions, TrendPeriod.week, now);

  Duration weeklyDebt(List<Sleepsession> sessions, DateTime now) {
    Duration debt = Duration.zero;
    for (final s in _within(sessions, TrendPeriod.week, now)) {
      debt += s.nightDebt();
    }
    return debt;
  }

  // Sessions starting on the same date count as one night
  int _countNights(List<Sleepsession> sessions) {
    return sessions
        .map(
          (s) => DateTime(s.startTime.year, s.startTime.month, s.startTime.day),
        )
        .toSet()
        .length;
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
