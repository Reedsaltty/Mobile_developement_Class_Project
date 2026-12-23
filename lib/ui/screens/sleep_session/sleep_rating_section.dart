import 'package:flutter/material.dart';

import '../../widgets/app_button.dart';
import '../../widgets/segmented_control.dart';

// Gives back 1 to 5, or null when the user skips
class SleepRatingSection extends StatefulWidget {
  final String sleptText;

  const SleepRatingSection({super.key, required this.sleptText});

  @override
  State<SleepRatingSection> createState() => _SleepRatingSectionState();
}

class _SleepRatingSectionState extends State<SleepRatingSection> {
  int quality = 0; // 0: nothing is selected yet

  void onQualityPressed(int number) {
    setState(() {
      quality = number;
    });
  }

  void onSubmitPressed() {
    Navigator.pop(context, quality);
  }

  void onSkipPressed() {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min, // only as tall as its content
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'How well did you sleep?',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            Text(widget.sleptText),
            const SizedBox(height: 16),
            SegmentedControl(
              options: const ['1', '2', '3', '4', '5'],
              selected: {quality},
              onPressed: onQualityPressed,
            ),
            const SizedBox(height: 8),
            const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [Text('Very poorly'), Text('Very well')],
            ),
            const SizedBox(height: 16),
            AppButton(
              label: 'Submit rating',
              onPressed: quality == 0 ? null : onSubmitPressed,
            ),
            const SizedBox(height: 8),
            Center(
              child: TextButton(
                onPressed: onSkipPressed,
                child: const Text('Skip'),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
