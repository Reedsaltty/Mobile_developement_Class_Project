import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/main.dart' as app;
import 'package:app/service/reminder_service.dart';
import 'package:app/service/sleep_goal_service.dart';
import 'package:app/service/sleep_session_service.dart';
import 'package:app/service/sleep_trend_service.dart';
import 'package:app/ui/app_shell.dart';
import 'package:app/ui/screens/sleep_report/report_screen.dart';
import 'package:app/ui/theme/app_theme.dart';

void main() {
  late SleepGoalService goals;
  late ReminderService reminders;
  late SleepSessionService sessions;

  setUp(() {
    goals = SleepGoalService(); // 8 hours, wake at 07:00, so bed at 23:00
    reminders = ReminderService(goals);
    sessions = SleepSessionService(goals, SleepTrendService());
  });

  Future<void> openApp(WidgetTester tester) async {
    tester.view.physicalSize = const Size(390, 1200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme,
        home: AppShell(
          goalService: goals,
          reminderService: reminders,
          sessionService: sessions,
        ),
      ),
    );
  }

  // Not pumpAndSettle: the clock of the app never settles
  Future<void> tapText(WidgetTester tester, String text) async {
    await tester.tap(find.text(text));
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500));
  }

  Future<void> closeApp(WidgetTester tester) =>
      tester.pumpWidget(const SizedBox()); // stops the timer

  testWidgets('main starts the sleep tracker with its four tabs', (
    tester,
  ) async {
    app.main();
    await tester.pump();
    expect(find.text('Until bedtime'), findsOneWidget);
    for (final tab in ['Report', 'Sound', 'Setting']) {
      expect(find.text(tab), findsOneWidget);
    }
    await closeApp(tester);
  });

  group('Home', () {
    testWidgets('Start sleep starts a session', (tester) async {
      await openApp(tester);
      await tapText(tester, 'Start sleep');
      expect(sessions.currentSession, isNotNull);
      expect(find.text('End sleep'), findsOneWidget);
      await closeApp(tester);
    });

    testWidgets('A session under 30 minutes is not saved', (tester) async {
      sessions.startSession(
        DateTime.now().subtract(const Duration(minutes: 29)),
      );
      await openApp(tester);
      await tapText(tester, 'End sleep');
      expect(sessions.history, isEmpty);
      expect(find.textContaining('under 30 minutes'), findsOneWidget);
      await closeApp(tester);
    });

    testWidgets('The rating is saved after a night', (tester) async {
      sessions.startSession(DateTime.now().subtract(const Duration(hours: 8)));
      await openApp(tester);
      await tapText(tester, 'End sleep');
      await tapText(tester, '4');
      await tapText(tester, 'Submit rating');
      expect(sessions.history.single.perceivedQuality, 4);
      await closeApp(tester);
    });

    testWidgets('Screen readers hear which rating is selected', (tester) async {
      final handle = tester.ensureSemantics();
      sessions.startSession(DateTime.now().subtract(const Duration(hours: 8)));
      await openApp(tester);
      await tapText(tester, 'End sleep');
      await tapText(tester, '4');
      expect(
        tester.getSemantics(find.text('4')),
        isSemantics(label: '4', isButton: true, isSelected: true),
      );
      expect(
        tester.getSemantics(find.text('3')),
        isSemantics(label: '3', isButton: true, isSelected: false),
      );
      handle.dispose();
      await closeApp(tester);
    });
  });

  group('Reminder', () {
    testWidgets('A first reminder is 30 minutes before bedtime', (
      tester,
    ) async {
      await openApp(tester);
      await tapText(tester, 'Setting');
      await tapText(tester, 'Bedtime reminder');
      await tester.tap(find.byType(Switch));
      await tester.pump();
      expect(find.text('0h 30m'), findsOneWidget);

      await tapText(tester, 'Save reminder');
      expect(reminders.reminder!.time, const Duration(hours: 22, minutes: 30));
      expect(reminders.reminder!.enabled, true);
      expect(find.text('On, 22:30'), findsOneWidget);
      await closeApp(tester);
    });

    testWidgets('The time stops at 15 minutes and at 4 hours', (tester) async {
      await openApp(tester);
      await tapText(tester, 'Setting');
      await tapText(tester, 'Bedtime reminder');
      await tester.tap(find.byType(Switch));
      await tester.pump();
      for (int i = 0; i < 5; i++) {
        await tester.tap(find.byTooltip('Before bedtime, less'));
        await tester.pump();
      }
      expect(find.text('0h 15m'), findsOneWidget);
      for (int i = 0; i < 20; i++) {
        await tester.tap(find.byTooltip('Before bedtime, more'));
        await tester.pump();
      }
      expect(find.text('4h 00m'), findsOneWidget);
      await closeApp(tester);
    });
  });

  group('Goal', () {
    testWidgets('A new goal is saved and moves the reminder', (tester) async {
      reminders.setReminder(); // 22:30
      await openApp(tester);
      await tapText(tester, 'Setting');
      await tapText(tester, 'Sleep goal');
      await tester.tap(find.byTooltip('Sleep duration, more'));
      await tester.pump();
      await tapText(tester, 'Save goal');
      expect(
        goals.currentGoal.targetGoal,
        const Duration(hours: 8, minutes: 15),
      );
      expect(reminders.reminder!.time, const Duration(hours: 22, minutes: 15));
      await closeApp(tester);
    });

    testWidgets('A goal under 4 hours cannot be saved', (tester) async {
      goals.setGoal(
        targetGoal: const Duration(hours: 4),
        wakeTime: const Duration(hours: 7),
      );
      await openApp(tester);
      await tapText(tester, 'Setting');
      await tapText(tester, 'Sleep goal');
      await tester.tap(find.byTooltip('Sleep duration, less'));
      await tester.pump();
      expect(find.textContaining('Goal must be 4 to 12 hours'), findsOneWidget);
      final button = tester.widget<FilledButton>(find.byType(FilledButton));
      expect(button.onPressed, isNull);
      await closeApp(tester);
    });
  });

  testWidgets('The clock does not rebuild the report every second', (
    tester,
  ) async {
    await openApp(tester);
    await tapText(tester, 'Report');
    final before = tester.widget(find.byType(ReportScreen));
    await tester.pump(const Duration(seconds: 3));
    expect(tester.widget(find.byType(ReportScreen)), same(before));
    await closeApp(tester);
  });
}
