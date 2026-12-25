import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class BigReadout extends StatelessWidget {
  final String caption;
  final String value;
  final List<FactTile> facts; // the small boxes under the value
  final Widget? child; // shown under the value, for example a bar

  const BigReadout({
    super.key,
    required this.caption,
    required this.value,
    this.facts = const [],
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: AppColors.hero,
        borderRadius: BorderRadius.circular(28),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(caption),
          Text(
            value,
            style: const TextStyle(fontSize: 56, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 12),
          if (facts.isNotEmpty)
            Row(
              spacing: 8,
              children: [for (final fact in facts) Expanded(child: fact)],
            ),
          ?child,
        ],
      ),
    );
  }
}

class FactTile extends StatelessWidget {
  final String label;
  final String value;

  const FactTile({super.key, required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: AppColors.heroTile,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        children: [
          Text(label),
          Text(
            value,
            style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
        ],
      ),
    );
  }
}
