import 'dart:async';

import 'package:flutter/material.dart';

import '../service/reminder_service.dart';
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
  int _tab = 0;
  DateTime now = DateTime.now();
  Timer? timer;

  @override
  void initState() {
    super.initState();
    // Runs every second, so the clocks on the screen move
    timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        now = DateTime.now();
      });
    });
  }

  @override
  void dispose() {
    timer?.cancel();
    super.dispose();
  }

  void onTabPressed(int index) {
    setState(() {
      _tab = index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = widget.sessionService.currentSession;

    return Scaffold(
      body: IndexedStack(
        index: _tab,
        children: [
          HomeScreen(
            goalService: widget.goalService,
            sessionService: widget.sessionService,
            now: now,
          ),
          ReportScreen(
            goalService: widget.goalService,
            sessionService: widget.sessionService,
            trendService: trendService,
            now: now,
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
            SessionStatusBar(
              time: timerText(now.difference(session.startTime)),
              onTap: () => onTabPressed(0),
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
