import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../utils/format.dart';

class SleepTimelineBar extends StatelessWidget {
  final Duration slept;
  final Duration goal;

  const SleepTimelineBar({super.key, required this.slept, required this.goal});

  @override
  Widget build(BuildContext context) {
    final double progress = slept.inMinutes / goal.inMinutes; // 0.5 is half
    final int percent = (progress * 100).round();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        LinearProgressIndicator(
          value: progress,
          minHeight: 16,
          borderRadius: BorderRadius.circular(8),
          color: AppColors.accent,
          backgroundColor: AppColors.raised,
        ),
        const SizedBox(height: 8),
        Text('$percent% of your ${lengthText(goal)} goal'),
      ],
    );
  }
}
