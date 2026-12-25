import 'package:flutter/material.dart';

import '../../../model/SleepSession.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/app_button.dart';
import '../../widgets/big_readout.dart';
import '../../widgets/sleep_timeline_bar.dart';

class SleepSessionScreen extends StatelessWidget {
  final Sleepsession session;
  final DateTime now;
  final VoidCallback onEndPressed;

  const SleepSessionScreen({
    super.key,
    required this.session,
    required this.now,
    required this.onEndPressed,
  });

  @override
  Widget build(BuildContext context) {
    final goal = session.goal; // the goal from when the session started
    final Duration slept = now.difference(session.startTime);

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Sleep',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                BigReadout(
                  caption:
                      'Tracking since ${clockText(timeOfDay(session.startTime))}',
                  value: timerText(slept),
                  child: SleepTimelineBar(
                    goal: goal,
                    bedtimeGap: session.bedtimeGap(),
                    slept: slept,
                  ),
                ),
                const SizedBox(height: 16),
                const Text(
                  'The microphone is off. You can open other tabs, and '
                  'tracking keeps going until you end it.',
                  style: TextStyle(color: AppColors.muted),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(20),
            child: AppButton(label: 'End sleep', onPressed: onEndPressed),
          ),
        ],
      ),
    );
  }
}
