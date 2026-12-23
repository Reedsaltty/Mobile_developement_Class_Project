import 'package:flutter/material.dart';

import '../../../model/SoundSummary.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';

class SoundSection extends StatelessWidget {
  final Soundsummary summary;

  const SoundSection({super.key, required this.summary});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Sounds in the night',
          style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 12),
        Row(
          spacing: 10,
          children: [
            _SoundTile(
              label: 'Snoring',
              value: shortLengthText(summary.snoring),
            ),
            _SoundTile(label: 'Cough', value: '${summary.cough}'),
          ],
        ),
        const SizedBox(height: 10),
        Row(
          spacing: 10,
          children: [
            _SoundTile(label: 'Talking', value: '${summary.talking}'),
            _SoundTile(label: 'Noise', value: '${summary.noise}'),
          ],
        ),
      ],
    );
  }
}

class _SoundTile extends StatelessWidget {
  final String label;
  final String value;

  const _SoundTile({required this.label, required this.value});

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(20),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(fontSize: 24, fontWeight: FontWeight.bold),
            ),
            Text(label, style: const TextStyle(color: AppColors.muted)),
          ],
        ),
      ),
    );
  }
}
