import 'package:flutter/material.dart';

import 'service/reminder_service.dart';
import 'service/sleep_goal_service.dart';
import 'service/sleep_session_service.dart';
import 'service/sleep_trend_service.dart';
import 'ui/app_shell.dart';
import 'ui/theme/app_theme.dart';

void main() {
  // Created once, so all screens share the same data
  final goalService = SleepGoalService();
  final reminderService = ReminderService(goalService);
  final sessionService = SleepSessionService(goalService, SleepTrendService());

  runApp(
    SleepTrackerApp(
      goalService: goalService,
      reminderService: reminderService,
      sessionService: sessionService,
    ),
  );
}

class SleepTrackerApp extends StatelessWidget {
  final SleepGoalService goalService;
  final ReminderService reminderService;
  final SleepSessionService sessionService;

  const SleepTrackerApp({
    super.key,
    required this.goalService,
    required this.reminderService,
    required this.sessionService,
  });

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Sleep Tracker',
      theme: appTheme,
      home: AppShell(
        goalService: goalService,
        reminderService: reminderService,
        sessionService: sessionService,
      ),
    );
  }
}
