import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

class MetricRow extends StatelessWidget {
  final IconData? icon; // null: no icon
  final String label;
  final String value;
  final VoidCallback? onTap; // null: the row only shows a value

  const MetricRow({
    super.key,
    this.icon,
    required this.label,
    required this.value,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return ListTile(
      tileColor: AppColors.surface,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      leading: icon == null ? null : Icon(icon, color: AppColors.accent),
      title: Text(label, style: const TextStyle(fontWeight: FontWeight.bold)),
      subtitle: Text(value, style: const TextStyle(color: AppColors.muted)),
      trailing: onTap == null ? null : const Icon(Icons.chevron_right),
      onTap: onTap,
    );
  }
}
