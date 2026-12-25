import 'dart:async';

import 'package:flutter/material.dart';

import '../model/night_profile.dart';
import '../repository/mock_sleep_sample_repository.dart';
import '../service/reminder_service.dart';
import '../service/sleep_analysis_service.dart';
import '../service/sleep_goal_service.dart';
import '../service/sleep_session_service.dart';
import '../service/sleep_trend_service.dart';
import 'screens/home/home_screen.dart';
import 'screens/settings/settings_screen.dart';
import 'screens/sleep_report/report_screen.dart';
import 'screens/sound_library/sound_library_screen.dart';
import 'theme/app_theme.dart';
import 'utils/format.dart';
import 'widgets/session_status_bar.dart';

class AppShell extends StatefulWidget {
  final SleepGoalService goalService;
  final ReminderService reminderService;
  final SleepSessionService sessionService;

  const AppShell({
    super.key,
    required this.goalService,
    required this.reminderService,
    required this.sessionService,
  });

  @override
  State<AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<AppShell> {
  // Only calculates and keeps no data, so it does not need to be shared
  final SleepTrendService trendService = SleepTrendService();
  final SleepAnalysisService analysisService = SleepAnalysisService(
    MockSleepSampleRepository(NightProfile.good),
  );
  int _tab = 0;
  // Only the widgets that show a clock listen to this
  final ValueNotifier<DateTime> now = ValueNotifier(DateTime.now());
  Timer? timer;

  @override
  void initState() {
    super.initState();
    // Runs every second, so the clocks on the screen move
    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      if (_tab == 0 || widget.sessionService.currentSession != null) {
        now.value = DateTime.now();
      }
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    now.dispose();
    super.dispose();
  }

  void onTabPressed(int index) {
    setState(() {
      _tab = index;
      now.value = DateTime.now(); // it may have stopped on another tab
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.sessionService.currentSession;

    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          ValueListenableBuilder(
            valueListenable: now,
            builder: (context, now, child) => HomeScreen(
              goalService: widget.goalService,
              sessionService: widget.sessionService,
              analysisService: analysisService,
              now: now,
            ),
          ),
          ReportScreen(
            goalService: widget.goalService,
            sessionService: widget.sessionService,
            trendService: trendService,
            now: now.value, // only its date is shown
            onTrackPressed: () => onTabPressed(0),
          ),
          const SoundLibraryScreen(),
          SettingsScreen(
            goalService: widget.goalService,
            reminderService: widget.reminderService,
          ),
        ],
      ),
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (session != null && _tab != 0)
            ValueListenableBuilder(
              valueListenable: now,
              builder: (context, now, child) => SessionStatusBar(
                time: timerText(now.difference(session.startTime)),
                onTap: () => onTabPressed(0),
              ),
            ),
          NavigationBar(
            backgroundColor: AppColors.surface,
            indicatorColor: AppColors.accent,
            selectedIndex: _tab,
            onDestinationSelected: onTabPressed,
            destinations: const [
              NavigationDestination(icon: Icon(Icons.bedtime), label: 'Sleep'),
              NavigationDestination(
                icon: Icon(Icons.bar_chart),
                label: 'Report',
              ),
              NavigationDestination(
                icon: Icon(Icons.music_note),
                label: 'Sound',
              ),
              NavigationDestination(icon: Icon(Icons.tune), label: 'Setting'),
            ],
          ),
        ],
      ),
    );
  }
}
