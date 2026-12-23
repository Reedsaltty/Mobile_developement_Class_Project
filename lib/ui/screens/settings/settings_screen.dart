import 'package:flutter/material.dart';

import '../../../model/Reminder.dart';
import '../../../model/SleepGoal.dart';
import '../../../service/reminder_service.dart';
import '../../../service/sleep_goal_service.dart';
import '../../utils/format.dart';
import '../../widgets/big_readout.dart';
import '../../widgets/metric_row.dart';
import '../bedtime_reminder/bedtime_reminder_screen.dart';
import '../sleep_goal/sleep_goal_screen.dart';

class SettingsScreen extends StatefulWidget {
  final SleepGoalService goalService;
  final ReminderService reminderService;

  const SettingsScreen({
    super.key,
    required this.goalService,
    required this.reminderService,
  });

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  void onGoalPressed() async {
    final SleepGoal? newGoal = await Navigator.push<SleepGoal>(
      context,
      MaterialPageRoute(
        builder: (context) =>
            SleepGoalScreen(goal: widget.goalService.currentGoal),
      ),
    );

    if (newGoal != null) {
      setState(() {
        saveGoal(newGoal);
      });
    }
  }

  void saveGoal(SleepGoal newGoal) {
    final Reminder? reminder = widget.reminderService.reminder;
    // Read it before the goal changes
    final int before = widget.reminderService.minutesBefore;

    widget.goalService.setGoal(
      targetGoal: newGoal.targetGoal,
      wakeTime: newGoal.waketime,
    );

    // The bedtime is new, so the reminder moves with it
    if (reminder != null) {
      widget.reminderService.setReminder(
        time: reminderTime(newGoal.bedtime, before),
        repeatDays: reminder.repeatDays,
        enabled: reminder.enabled,
      );
    }
  }

  void onReminderPressed() async {
    final Reminder? newReminder = await Navigator.push<Reminder>(
      context,
      MaterialPageRoute(
        builder: (context) => BedtimeReminderScreen(
          reminder: widget.reminderService.reminder,
          bedtime: widget.goalService.currentGoal.bedtime,
          minutesBefore: widget.reminderService.minutesBefore,
        ),
      ),
    );

    if (newReminder != null) {
      setState(() {
        widget.reminderService.setReminder(
          time: newReminder.time,
          repeatDays: newReminder.repeatDays,
          enabled: newReminder.enabled,
        );
      });
    }
  }

  String get reminderText {
    final reminder = widget.reminderService.reminder;
    if (reminder == null || !reminder.enabled) {
      return 'Off';
    }
    return 'On, ${clockText(reminder.time)}';
  }

  @override
  Widget build(BuildContext context) {
    final goal = widget.goalService.currentGoal;

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Setting',
          style: TextStyle(fontSize: 28, fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          BigReadout(
            caption: 'Your sleep goal',
            value: lengthText(goal.targetGoal),
            facts: [
              FactTile(label: 'Bed', value: clockText(goal.bedtime)),
              FactTile(label: 'Wake', value: clockText(goal.waketime)),
            ],
          ),
          const SizedBox(height: 16),
          MetricRow(
            icon: Icons.schedule,
            label: 'Sleep goal',
            value: 'Change duration and wake time',
            onTap: onGoalPressed,
          ),
          const SizedBox(height: 16),
          MetricRow(
            icon: Icons.notifications_none,
            label: 'Bedtime reminder',
            value: reminderText,
            onTap: onReminderPressed,
          ),
        ],
      ),
    );
  }
}
