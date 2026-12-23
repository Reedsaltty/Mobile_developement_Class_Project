import 'dart:math';

import 'package:flutter/material.dart';

import '../../../model/SleepGoal.dart';
import '../../../model/SleepSession.dart';
import '../../../model/sleep_night.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import 'phase_section.dart';

// One row for each night on the same clock, with the goal hours behind.
// Times are in minutes from midnight: 23:00 is -60 and 07:00 is 420
class WeekChart extends StatelessWidget {
  final DateTime firstNight;
  final Map<DateTime, SleepNight> nights;
  final SleepGoal goal;
  final ValueChanged<Sleepsession> onNightPressed;

  const WeekChart({
    super.key,
    required this.firstNight,
    required this.nights,
    required this.goal,
    required this.onNightPressed,
  });

  static const double dayWidth = 44;
  static const double lengthWidth = 64;

  int get goalStart => goalEnd - goal.targetGoal.inMinutes;
  int get goalEnd => goal.waketime.inMinutes;

  int minutesOf(DateTime night, DateTime time) {
    final midnight = DateTime(night.year, night.month, night.day + 1);
    return time.difference(midnight).inMinutes;
  }

  @override
  Widget build(BuildContext context) {
    int earliest = goalStart;
    int latest = goalEnd;
    for (final night in nights.values) {
      for (final session in night.sessions) {
        final int start = minutesOf(night.date, session.startTime);
        final int end = minutesOf(night.date, session.endTime);
        // A nap outside the goal hours must not stretch the clock
        if (start < goalEnd && end > goalStart) {
          earliest = min(earliest, start);
          latest = max(latest, end);
        }
      }
    }
    // Start on a half hour and show about 16 hours at most, but always the
    // whole goal
    final int from = ((earliest - 20) / 30).floor() * 30;
    final int to = max(goalEnd + 20, min(from + 960, latest + 20));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(
          height: 22,
          child: Row(
            children: [
              const SizedBox(width: dayWidth),
              Expanded(
                child: LayoutBuilder(
                  builder: (context, constraints) {
                    double x(int minutes) =>
                        (minutes - from) / (to - from) * constraints.maxWidth;
                    return Stack(
                      clipBehavior: Clip.none,
                      children: [
                        for (final time in [goalStart, goalEnd])
                          Positioned(
                            left: x(time) - 24,
                            width: 48,
                            child: Text(
                              clockText(Duration(minutes: time % 1440)),
                              textAlign: TextAlign.center,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.muted,
                              ),
                            ),
                          ),
                      ],
                    );
                  },
                ),
              ),
              const SizedBox(width: lengthWidth),
            ],
          ),
        ),
        for (int i = 0; i < 7; i++)
          _buildNight(
            DateTime(firstNight.year, firstNight.month, firstNight.day + i),
            from,
            to,
          ),
        const SizedBox(height: 12),
        const Wrap(
          spacing: 16,
          runSpacing: 6,
          children: [
            LegendItem(color: AppColors.accent, label: '90% of goal or more'),
            LegendItem(color: AppColors.lavender, label: 'Less'),
          ],
        ),
      ],
    );
  }

  Widget _buildNight(DateTime date, int from, int to) {
    final SleepNight? night = nights[date];
    final row = SizedBox(
      height: 46,
      child: Row(
        children: [
          SizedBox(
            width: dayWidth,
            child: Text(
              weekdayText(date).substring(0, 3),
              style: const TextStyle(fontSize: 13, color: AppColors.muted),
            ),
          ),
          Expanded(
            child: LayoutBuilder(
              builder: (context, constraints) {
                double x(int minutes) =>
                    (minutes - from) / (to - from) * constraints.maxWidth;
                return Stack(
                  children: [
                    Positioned(
                      left: x(goalStart),
                      width: x(goalEnd) - x(goalStart),
                      top: 0,
                      bottom: 0,
                      child: Container(
                        decoration: BoxDecoration(
                          color: AppColors.text.withValues(alpha: 0.05),
                          border: Border.symmetric(
                            vertical: BorderSide(
                              color: AppColors.muted.withValues(alpha: 0.4),
                            ),
                          ),
                        ),
                      ),
                    ),
                    for (final session in night?.sessions ?? <Sleepsession>[])
                      Positioned(
                        left: x(minutesOf(date, session.startTime)),
                        width:
                            x(minutesOf(date, session.endTime)) -
                            x(minutesOf(date, session.startTime)),
                        top: 11,
                        height: 24,
                        child: Container(
                          decoration: BoxDecoration(
                            color: isNearGoal(night!)
                                ? AppColors.accent
                                : AppColors.lavender,
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                      ),
                  ],
                );
              },
            ),
          ),
          SizedBox(
            width: lengthWidth,
            child: Text(
              night == null ? 'No data' : shortLengthText(night.duration),
              textAlign: TextAlign.right,
              style: night == null
                  ? const TextStyle(fontSize: 13, color: AppColors.muted)
                  : const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );

    if (night == null) {
      return row;
    }
    return Semantics(
      button: true,
      label: '${longDayText(date)}, ${shortLengthText(night.duration)}',
      excludeSemantics: true,
      onTap: () => onNightPressed(night.longestSession),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque, // the empty space works too
        onTap: () => onNightPressed(night.longestSession),
        child: row,
      ),
    );
  }

  bool isNearGoal(SleepNight night) =>
      night.duration >= night.goal.targetGoal * 0.9;
}
