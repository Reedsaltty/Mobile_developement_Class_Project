import 'package:flutter/material.dart';

import '../../../model/SleepGoal.dart';
import '../../theme/app_theme.dart';
import '../../utils/format.dart';
import '../../widgets/app_button.dart';
import '../../widgets/input_row.dart';
import '../../widgets/message_banner.dart';

class SleepGoalScreen extends StatefulWidget {
  final SleepGoal goal;

  const SleepGoalScreen({super.key, required this.goal});

  @override
  State<SleepGoalScreen> createState() => _SleepGoalScreenState();
}

class _SleepGoalScreenState extends State<SleepGoalScreen> {
  int targetMinutes = 0;
  int wakeMinutes = 0; // minutes after midnight

  @override
  void initState() {
    super.initState();
    // Start with the saved goal
    targetMinutes = widget.goal.targetGoal.inMinutes;
    wakeMinutes = widget.goal.waketime.inMinutes;
  }

  SleepGoal get newGoal => SleepGoal(
    targetGoal: Duration(minutes: targetMinutes),
    wakeTime: Duration(minutes: wakeMinutes),
  );

  void onTargetChanged(int change) {
    final int newMinutes = targetMinutes + change;

    // Stop at 3 h and 13 h: past the limits, so the user can see the error
    if (newMinutes >= 180 && newMinutes <= 780) {
      setState(() {
        targetMinutes = newMinutes;
      });
    }
  }

  void onWakeChanged(int change) {
    setState(() {
      wakeMinutes = (wakeMinutes + change) % 1440; // 1440 minutes in a day
    });
  }

  void onSavePressed() {
    Navigator.pop(context, newGoal);
  }

  @override
  Widget build(BuildContext context) {
    final bool isGoalValid = newGoal.isValid();

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Goal',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
      ),
      body: SafeArea(
        child: Column(
          children: [
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  InputRow(
                    label: 'Sleep duration',
                    value: lengthText(newGoal.targetGoal),
                    onLess: () => onTargetChanged(-15),
                    onMore: () => onTargetChanged(15),
                  ),
                  const SizedBox(height: 16),
                  InputRow(
                    label: 'Wake time',
                    value: clockText(newGoal.waketime),
                    onLess: () => onWakeChanged(-15),
                    onMore: () => onWakeChanged(15),
                  ),
                  const SizedBox(height: 16),
                  if (isGoalValid)
                    Text(
                      'Be in bed by ${clockText(newGoal.bedtime)} '
                      'to wake at ${clockText(newGoal.waketime)}.',
                      style: const TextStyle(color: AppColors.muted),
                    )
                  else
                    MessageBanner(
                      icon: Icons.error_outline,
                      message:
                          'Goal must be 4 to 12 hours. Your saved goal of '
                          '${lengthText(widget.goal.targetGoal)} is kept.',
                    ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: AppButton(
                label: 'Save goal',
                onPressed: isGoalValid ? onSavePressed : null,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
