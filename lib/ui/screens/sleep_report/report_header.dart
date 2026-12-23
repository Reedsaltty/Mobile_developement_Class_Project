import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

// The big sleep length, with the score next to it
class ReportHeader extends StatelessWidget {
  final String value;
  final String caption;
  final int? score; // null: the night is not analysed, so no score is shown
  final String scoreLabel;

  const ReportHeader({
    super.key,
    required this.value,
    required this.caption,
    required this.score,
    required this.scoreLabel,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: [
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  value,
                  style: const TextStyle(
                    fontSize: 46,
                    height: 1.15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              Text(caption, style: const TextStyle(color: AppColors.muted)),
            ],
          ),
        ),
        if (score != null) ...[
          const SizedBox(width: 12),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: BoxDecoration(
              color: AppColors.accent,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Text(
                  '$score',
                  style: const TextStyle(
                    fontSize: 30,
                    height: 1,
                    fontWeight: FontWeight.bold,
                    color: AppColors.onAccent,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  scoreLabel,
                  style: const TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w500,
                    color: AppColors.onAccent,
                  ),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
