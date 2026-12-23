import 'package:flutter/material.dart';

import '../../../model/SleepGoal.dart';
import '../../../model/SleepSession.dart';
import '../../../model/SoundSummary.dart';
import '../../../model/TrendSummary.dart';
import '../../../service/sleep_trend_service.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/title_card.dart';
import 'month_calendar.dart';
import 'phase_section.dart';
import 'report_header.dart';
import 'sound_section.dart';
import 'stat_list.dart';
import 'week_chart.dart';

// The report of a week or a month
class TrendReport extends StatelessWidget {
  final TrendPeriod period;
  final DateTime firstNight;
  final List<Sleepsession> sessions; // never empty
  final TrendSummary summary; // the averages of the sessions
  final SleepGoal goal;
  final ValueChanged<Sleepsession> onNightPressed;

  const TrendReport({
    super.key,
    required this.period,
    required this.firstNight,
    required this.sessions,
    required this.summary,
    required this.goal,
    required this.onNightPressed,
  });

  // One session for each date. A night with two sessions shows the longest
  Map<DateTime, Sleepsession> get nights {
    final nights = <DateTime, Sleepsession>{};
    for (final session in sessions) {
      final night = SleepTrendService.nightOf(session.startTime);
      final other = nights[night];
      if (other == null || session.duration > other.duration) {
        nights[night] = session;
      }
    }
    return nights;
  }

  Duration get totalDebt {
    Duration debt = Duration.zero;
    for (final session in sessions) {
      debt += session.nightDebt();
    }
    return debt;
  }

  @override
  Widget build(BuildContext context) {
    final nights = this.nights;
    final quality = summary.averageQuality;
    final recorded = sessions.where((s) => s.recordSound).toList();

    return Column(
      spacing: 16,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        ReportHeader(
          value: shortLengthText(summary.averageDuration ?? Duration.zero),
          caption: 'Average sleep per night',
          score: summary.averageScore,
          scoreLabel: 'Average score',
        ),
        if (nights.length < period.days)
          Text(
            'Partial data: ${nights.length} of ${period.days} nights.',
            style: const TextStyle(fontSize: 13, color: AppColors.muted),
          ),
        if (period == TrendPeriod.week)
          TitleCard(
            title: 'When you slept',
            child: WeekChart(
              firstNight: firstNight,
              nights: nights,
              goal: goal,
              onNightPressed: onNightPressed,
            ),
          )
        else
          TitleCard(
            title: 'Sleep against your goal',
            child: MonthCalendar(
              firstNight: firstNight,
              days: period.days,
              nights: nights,
              onNightPressed: onNightPressed,
            ),
          ),
        if (summary.averagePhaseShares.isNotEmpty)
          TitleCard(
            title: 'Average sleep phases',
            child: PhaseShareBar(shares: summary.averagePhaseShares),
          ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(20),
          ),
          child: StatList(
            stats: {
              'Goal reached': '${summary.averageRating ?? 0}%',
              'Total sleep debt': shortLengthText(totalDebt),
              'Average rating': quality == null
                  ? 'Not rated'
                  : '${quality.toStringAsFixed(1)} of 5',
            },
          ),
        ),
        if (recorded.isNotEmpty)
          SoundSection(
            summary: Soundsummary.fromEvents([
              for (final session in recorded) ...session.events,
            ]),
          ),
      ],
    );
  }
}
