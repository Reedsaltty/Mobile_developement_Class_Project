import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import 'title_card.dart';

class InputRow extends StatelessWidget {
  final String label;
  final String value;
  final VoidCallback onLess;
  final VoidCallback onMore;

  const InputRow({
    super.key,
    required this.label,
    required this.value,
    required this.onLess,
    required this.onMore,
  });

  @override
  Widget build(BuildContext context) {
    return TitleCard(
      title: label,
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          CircleAvatar(
            radius: 26,
            backgroundColor: AppColors.raised,
            child: IconButton(
              onPressed: onLess,
              icon: const Icon(Icons.remove, color: AppColors.text),
              tooltip: '$label, less',
            ),
          ),
          Text(
            value,
            style: const TextStyle(fontSize: 32, fontWeight: FontWeight.bold),
          ),
          CircleAvatar(
            radius: 26,
            backgroundColor: AppColors.raised,
            child: IconButton(
              onPressed: onMore,
              icon: const Icon(Icons.add, color: AppColors.text),
              tooltip: '$label, more',
            ),
          ),
        ],
      ),
    );
  }
}
