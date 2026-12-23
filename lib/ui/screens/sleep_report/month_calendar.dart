import 'package:flutter/material.dart';

import '../../../model/SleepSession.dart';
import '../../../model/sleep_night.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import 'phase_section.dart';

// How close a night was to its goal
enum GoalLevel {
  under80('Under 80%', AppColors.goalUnder80, AppColors.text),
  from80('80 to 89%', AppColors.goalFrom80, AppColors.text),
  from90('90 to 99%', AppColors.goalFrom90, AppColors.ground),
  reached('Goal reached', AppColors.goalReached, AppColors.ground);

  final String label;
  final Color color;
  final Color textColor;

  const GoalLevel(this.label, this.color, this.textColor);

  static GoalLevel of(SleepNight night) {
    final Duration goal = night.goal.targetGoal;
    if (night.duration >= goal) {
      return reached;
    } else if (night.duration >= goal * 0.9) {
      return from90;
    } else if (night.duration >= goal * 0.8) {
      return from80;
    }
    return under80;
  }
}

class MonthCalendar extends StatelessWidget {
  final DateTime firstNight;
  final int days;
  final Map<DateTime, SleepNight> nights; // never empty
  final ValueChanged<Sleepsession> onNightPressed;

  const MonthCalendar({
    super.key,
    required this.firstNight,
    required this.days,
    required this.nights,
    required this.onNightPressed,
  });

  @override
  Widget build(BuildContext context) {
    final byLength = nights.values.toList()
      ..sort((a, b) => b.duration.compareTo(a.duration));

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (final day in const ['M', 'Tu', 'W', 'Th', 'F', 'Sa', 'Su'])
              Expanded(
                child: Text(
                  day,
                  textAlign: TextAlign.center,
                  style: const TextStyle(fontSize: 13, color: AppColors.muted),
                ),
              ),
          ],
        ),
        const SizedBox(height: 5),
        GridView(
          shrinkWrap: true,
          padding: EdgeInsets.zero,
          physics: const NeverScrollableScrollPhysics(), // the page scrolls
          gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
            crossAxisCount: 7,
            mainAxisExtent: 44,
            mainAxisSpacing: 5,
            crossAxisSpacing: 5,
          ),
          children: [
            // Empty boxes, so the first night is under its weekday
            for (int i = 1; i < firstNight.weekday; i++) const SizedBox(),
            for (int i = 0; i < days; i++)
              _buildDay(
                DateTime(firstNight.year, firstNight.month, firstNight.day + i),
              ),
          ],
        ),
        const SizedBox(height: 12),
        for (final levels in const [
          [GoalLevel.under80, GoalLevel.from80],
          [GoalLevel.from90, GoalLevel.reached],
        ])
          Padding(
            padding: const EdgeInsets.only(bottom: 6),
            child: Row(
              children: [
                for (final level in levels)
                  Expanded(
                    child: LegendItem(color: level.color, label: level.label),
                  ),
              ],
            ),
          ),
        const SizedBox(height: 8),
        Row(
          spacing: 8,
          children: [
            _buildEnd('Longest night', byLength.first),
            _buildEnd('Shortest night', byLength.last),
          ],
        ),
      ],
    );
  }

  Widget _buildDay(DateTime date) {
    final SleepNight? night = nights[date];
    if (night == null) {
      return Semantics(
        label: '${longDayText(date)}, no data',
        excludeSemantics: true,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            border: Border.all(color: AppColors.muted.withValues(alpha: 0.25)),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Text(
            '${date.day}',
            style: const TextStyle(color: AppColors.muted),
          ),
        ),
      );
    }

    final level = GoalLevel.of(night);
    return Semantics(
      button: true,
      label: '${longDayText(date)}, ${shortLengthText(night.duration)}',
      excludeSemantics: true,
      onTap: () => onNightPressed(night.longestSession),
      child: Material(
        color: level.color,
        borderRadius: BorderRadius.circular(12),
        child: InkWell(
          borderRadius: BorderRadius.circular(12),
          onTap: () => onNightPressed(night.longestSession),
          child: Center(
            child: Text(
              '${date.day}',
              style: TextStyle(
                fontWeight: FontWeight.w600,
                color: level.textColor,
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildEnd(String label, SleepNight night) {
    final date = night.date;
    const small = TextStyle(fontSize: 13, color: AppColors.muted);

    return Expanded(
      child: Material(
        color: AppColors.raised,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: () => onNightPressed(night.longestSession),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label, style: small),
                Text(
                  shortLengthText(night.duration),
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  '${weekdayText(date).substring(0, 3)} ${dayText(date)}',
                  style: small,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
