import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

// Shown when there is no sleep to report on yet.
class EmptyReport extends StatelessWidget {
  const EmptyReport({super.key});

  @override
  Widget build(BuildContext context) {
    return const Padding(
      padding: EdgeInsets.symmetric(vertical: 56, horizontal: 12),
      child: Column(
        spacing: 14,
        children: [
          Icon(Icons.bedtime_outlined, size: 56, color: AppColors.accent),
          Text(
            'No sleep saved here yet',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
          ),
          Text(
            'Track a night and it shows up in this report.',
            textAlign: TextAlign.center,
            style: TextStyle(color: AppColors.muted),
          ),
        ],
      ),
    );
  }
}
