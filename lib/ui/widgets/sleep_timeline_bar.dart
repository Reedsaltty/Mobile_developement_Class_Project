import 'dart:math';

import 'package:flutter/material.dart';

import '../../model/SleepGoal.dart';
import '../theme/app_theme.dart';
import '../utils/format.dart';

// The night from bedtime (left) to wake time (right). The moon is now
class SleepTimelineBar extends StatelessWidget {
  final SleepGoal goal;
  final Duration bedtimeGap; // how late the session started
  final Duration slept;

  const SleepTimelineBar({
    super.key,
    required this.goal,
    required this.bedtimeGap,
    required this.slept,
  });

  static const double moonSize = 28;

  @override
  Widget build(BuildContext context) {
    final int goalMinutes = goal.targetGoal.inMinutes;
    final int percent = (slept.inMinutes / goalMinutes * 100).round();

    return Column(
      children: [
        SizedBox(
          height: moonSize,
          child: LayoutBuilder(
            builder: (context, constraints) {
              final double width = constraints.maxWidth;
              // From minutes to pixels. It never leaves the bar
              double x(int minutes) =>
                  min(max(minutes / goalMinutes, 0), 1) * width;

              final int startMinutes = max(bedtimeGap.inMinutes, 0);
              final double start = x(startMinutes);
              final double end = x(startMinutes + slept.inMinutes);

              return Stack(
                alignment: Alignment.centerLeft,
                children: [
                  Container(
                    height: 16,
                    decoration: BoxDecoration(
                      color: AppColors.ground.withValues(alpha: 0.5),
                      borderRadius: BorderRadius.circular(8),
                    ),
                  ),
                  Positioned(
                    left: start,
                    width: end - start,
                    height: 16,
                    child: Container(
                      decoration: BoxDecoration(
                        color: AppColors.accent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  Positioned(
                    left: min(max(end - moonSize / 2, 0), width - moonSize),
                    child: const CircleAvatar(
                      radius: moonSize / 2,
                      backgroundColor: AppColors.text,
                      child: Icon(
                        Icons.bedtime_outlined,
                        size: 16,
                        color: AppColors.onAccent,
                      ),
                    ),
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Text(clockText(goal.bedtime)),
            Expanded(
              child: Text('$percent% of goal', textAlign: TextAlign.center),
            ),
            Text(clockText(goal.waketime)),
          ],
        ),
      ],
    );
  }
}
