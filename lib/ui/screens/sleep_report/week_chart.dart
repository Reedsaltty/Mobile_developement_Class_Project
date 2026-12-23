import 'dart:math';

import 'package:flutter/material.dart';

import '../../../model/SleepGoal.dart';
import '../../../model/SleepSession.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import 'phase_section.dart';

// One row for each night on the same clock, with the goal hours behind.
// Times are in minutes from midnight: 23:00 is -60 and 07:00 is 420
class WeekChart extends StatelessWidget {
  final DateTime firstNight;
  final Map<DateTime, Sleepsession> nights;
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
    for (final MapEntry(key: night, value: session) in nights.entries) {
      earliest = min(earliest, minutesOf(night, session.startTime));
      latest = max(latest, minutesOf(night, session.endTime));
    }
    // Start on a half hour and show 16 hours at most
    final int from = ((earliest - 20) / 30).floor() * 30;
    final int to = min(from + 960, latest + 20);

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

  Widget _buildNight(DateTime night, int from, int to) {
    final Sleepsession? session = nights[night];
    final row = SizedBox(
      height: 46,
      child: Row(
        children: [
          SizedBox(
            width: dayWidth,
            child: Text(
              weekdayText(night).substring(0, 3),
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
                    if (session != null)
                      Positioned(
                        left: x(minutesOf(night, session.startTime)),
                        width:
                            x(minutesOf(night, session.endTime)) -
                            x(minutesOf(night, session.startTime)),
                        top: 11,
                        height: 24,
                        child: Container(
                          decoration: BoxDecoration(
                            color: isNearGoal(session)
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
              session == null ? 'No data' : shortLengthText(session.duration),
              textAlign: TextAlign.right,
              style: session == null
                  ? const TextStyle(fontSize: 13, color: AppColors.muted)
                  : const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );

    if (session == null) {
      return row;
    }
    return Semantics(
      button: true,
      label: '${longDayText(night)}, ${shortLengthText(session.duration)}',
      excludeSemantics: true,
      onTap: () => onNightPressed(session),
      child: GestureDetector(
        behavior: HitTestBehavior.opaque, // the empty space works too
        onTap: () => onNightPressed(session),
        child: row,
      ),
    );
  }

  bool isNearGoal(Sleepsession session) =>
      session.duration >= session.goal.targetGoal * 0.9;
}
