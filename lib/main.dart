import 'package:flutter/material.dart';

import 'model/SoundEvent.dart';
import 'model/night_profile.dart';
import 'repository/mock_sleep_sample_repository.dart';
import 'service/reminder_service.dart';
import 'service/sleep_analysis_service.dart';
import 'service/sleep_goal_service.dart';
import 'service/sleep_session_service.dart';
import 'service/sleep_trend_service.dart';
import 'ui/app_shell.dart';
import 'ui/theme/app_theme.dart';

void main() async {
  final goalService = SleepGoalService();
  final reminderService = ReminderService(goalService);
  final sessionService = SleepSessionService(goalService, SleepTrendService());

  await addDemoNights(sessionService);

  runApp(
    SleepTrackerApp(
      goalService: goalService,
      reminderService: reminderService,
      sessionService: sessionService,
    ),
  );
}

// Fills the report with the last 7 nights. Only start and end are made up,
// the phases and scores come from the analysis service
Future<void> addDemoNights(SleepSessionService sessionService) async {
  final DateTime now = DateTime.now();
  final List<int> minutesSlept = [450, 480, 375, 465, 420, 490, 440];

  for (int i = 0; i < minutesSlept.length; i++) {
    final int daysAgo = minutesSlept.length - i;
    final start = DateTime(now.year, now.month, now.day - daysAgo, 23, i * 5);
    final end = start.add(Duration(minutes: minutesSlept[i]));
    if (end.isAfter(now)) break; // last night is not over yet

    final bool hasSounds = i == 6; // only last night has a sound summary
    final session = sessionService.startSession(start, recordSound: hasSounds);
    if (hasSounds) addDemoSounds(sessionService, start);
    sessionService.stopSession(end);

    // One bad night, so the scores are not all the same
    final profile = i == 4 ? NightProfile.restless : NightProfile.good;
    final analysis = SleepAnalysisService(MockSleepSampleRepository(profile));
    await analysis.analyse(session);
  }
}

// The sounds of one night. They must be added before the session stops
void addDemoSounds(SleepSessionService sessionService, DateTime start) {
  final List<Soundevent> sounds = [
    Soundevent(
      SoundType.snoring,
      const Duration(minutes: 25),
      start.add(const Duration(hours: 1)),
      0.9, // 90% sure it is snoring
    ),
    Soundevent(
      SoundType.cough,
      const Duration(seconds: 2),
      start.add(const Duration(hours: 2)),
      0.8,
    ),
    Soundevent(
      SoundType.talking,
      const Duration(seconds: 10),
      start.add(const Duration(hours: 3)),
      0.7,
    ),
    Soundevent(
      SoundType.snoring,
      const Duration(minutes: 15),
      start.add(const Duration(hours: 4)),
      0.9,
    ),
    Soundevent(
      SoundType.noise,
      const Duration(seconds: 5),
      start.add(const Duration(hours: 5)),
      0.8,
    ),
  ];

  for (final sound in sounds) {
    sessionService.recordSoundEvent(sound);
  }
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
