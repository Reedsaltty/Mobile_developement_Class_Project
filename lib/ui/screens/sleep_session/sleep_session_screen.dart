import 'package:flutter/material.dart';

import '../../../model/SleepSession.dart';
import '../../utils/format.dart';
import '../../widgets/app_button.dart';
import '../../widgets/big_readout.dart';
import '../../widgets/message_banner.dart';
import '../../widgets/sleep_timeline_bar.dart';
import '../../widgets/title_card.dart';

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
                  facts: [
                    FactTile(label: 'Bed', value: clockText(goal.bedtime)),
                    FactTile(label: 'Wake', value: clockText(goal.waketime)),
                  ],
                ),
                const SizedBox(height: 16),
                TitleCard(
                  title: 'Progress',
                  child: SleepTimelineBar(slept: slept, goal: goal.targetGoal),
                ),
                const SizedBox(height: 16),
                const MessageBanner(
                  icon: Icons.mic_off,
                  message: 'The microphone is off, so this night is tracked without sounds.',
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
