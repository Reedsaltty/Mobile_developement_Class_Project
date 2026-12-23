import 'package:flutter/material.dart';

import '../../theme/app_theme.dart';

// Rows of a name on the left and its value on the right
class StatList extends StatelessWidget {
  final Map<String, String> stats;

  const StatList({super.key, required this.stats});

  @override
  Widget build(BuildContext context) {
    final rows = stats.entries.toList();

    return Column(
      children: [
        for (int i = 0; i < rows.length; i++) ...[
          if (i > 0) const Divider(height: 1, color: AppColors.raised),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 9),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    rows[i].key,
                    style: const TextStyle(color: AppColors.muted),
                  ),
                ),
                const SizedBox(width: 12),
                Text(
                  rows[i].value,
                  style: const TextStyle(fontWeight: FontWeight.w600),
                ),
              ],
            ),
          ),
        ],
      ],
    );
  }
}
