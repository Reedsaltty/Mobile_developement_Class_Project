import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class SessionStatusBar extends StatelessWidget {
  final String time;
  final VoidCallback onTap;

  const SessionStatusBar({super.key, required this.time, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return ListTile(
      tileColor: AppColors.hero,
      leading: const Icon(Icons.bedtime, color: AppColors.accent),
      title: const Text('Tracking your sleep'),
      trailing: Text(
        time,
        style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
      ),
      onTap: onTap,
    );
  }
}
