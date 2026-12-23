import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:app/model/SleepSession.dart';
import 'package:app/model/SoundEvent.dart';
import 'package:app/model/TrendSummary.dart';
import 'package:app/model/phase_segment.dart';
import 'package:app/model/sleep_metrics.dart';
import 'package:app/service/reminder_service.dart';
import 'package:app/service/sleep_goal_service.dart';
import 'package:app/service/sleep_session_service.dart';
import 'package:app/service/sleep_trend_service.dart';
import 'package:app/ui/app_shell.dart';
import 'package:app/ui/screens/sleep_report/phase_section.dart';
import 'package:app/ui/screens/sleep_report/report_screen.dart';
import 'package:app/ui/theme/app_theme.dart';

void main() {
  final now = DateTime(2026, 12, 24, 9); // a Thursday
  late SleepGoalService goals;
  late SleepTrendService trends;
  late SleepSessionService sessions;
  late int trackPresses;

  setUp(() {
    goals = SleepGoalService(); // 8 hours, wake at 07:00
    trends = SleepTrendService();
    sessions = SleepSessionService(goals, trends);
    trackPresses = 0;
  });

  Sleepsession addNight(
    DateTime start,
    Duration length, {
    int? score,
    double deep = 20,
    bool recordSound = false,
  }) {
    final session = sessions.startSession(start, recordSound: recordSound);
    if (recordSound) {
      sessions.recordSoundEvent(
        Soundevent(SoundType.snoring, const Duration(minutes: 12), start, 1),
      );
    }
    sessions.stopSession(start.add(length));
    if (score != null) {
      const latency = Duration(minutes: 20);
      session.attachAnalysis(
        [PhaseSegment(SleepPhase.light, start, start.add(length))],
        SleepMetrics(
          timeInBed: length,
          latency: latency,
          totalSleep: length - latency,
          efficiency: 95,
          awakenings: 2,
          phaseShares: {
            SleepPhase.light: 80 - deep,
            SleepPhase.deep: deep,
            SleepPhase.rem: 20,
          },
          cycles: 5,
          snoring: Duration.zero,
          noiseEvents: 1,
          noiseAwakenings: 1,
          sleepDebt: Duration.zero,
          score: score,
        ),
      );
    }
    return session;
  }

  Future<void> openReport(WidgetTester tester) async {
    // Tall enough to build the whole report at once
    tester.view.physicalSize = const Size(390, 2000);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme,
        home: ReportScreen(
          goalService: goals,
          sessionService: sessions,
          trendService: trends,
          now: now,
          onTrackPressed: () => trackPresses++,
        ),
      ),
    );
  }

  group('Day report', () {
    testWidgets('Without sessions it is empty and offers to track', (
      tester,
    ) async {
      await openReport(tester);

      expect(find.text('Last night, 23 Dec'), findsOneWidget);
      expect(find.text('No sleep saved here yet'), findsOneWidget);
      await tester.tap(find.text('Track tonight'));
      expect(trackPresses, 1);
    });

    testWidgets('Shows the score, phases and details of an analysed night', (
      tester,
    ) async {
      final session = addNight(
        DateTime(2026, 12, 23, 23, 20),
        const Duration(hours: 7, minutes: 20),
        score: 88,
        recordSound: true,
      );
      sessions.ratePerceivedQuality(session, 4);
      await openReport(tester);

      expect(find.text('Last night, 23 Dec'), findsOneWidget);
      expect(find.text('7h 20m'), findsOneWidget);
      expect(find.text('92% of your 8h 00m goal'), findsOneWidget);
      expect(find.text('88'), findsOneWidget);
      expect(find.text('Time in each phase'), findsOneWidget);
      expect(find.text('4h 12m'), findsOneWidget); // 60% of 7 hours
      expect(find.text('woke 2 times'), findsOneWidget);
      expect(find.text('2 (1 from noise)'), findsOneWidget);
      expect(find.text('40 min'), findsOneWidget); // sleep debt
      expect(find.text('20 min late'), findsOneWidget);
      expect(find.text('20 min early'), findsOneWidget);
      expect(find.text('4 of 5'), findsOneWidget);
      expect(find.text('Sounds in the night'), findsOneWidget);
      expect(find.text('12 min'), findsOneWidget);
    });

    testWidgets('A night without analysis or sound says so', (tester) async {
      addNight(DateTime(2026, 12, 23, 23), const Duration(hours: 8));
      await openReport(tester);

      expect(find.text('Sleep score'), findsNothing);
      expect(find.text('Time in each phase'), findsNothing);
      expect(find.textContaining('is not analysed'), findsOneWidget);
      expect(find.textContaining('Sound recording was off'), findsOneWidget);
      expect(find.text('On time'), findsNWidgets(2));
      expect(find.text('Not rated'), findsOneWidget);
    });

    testWidgets('Warns about a session of more than 16 hours', (tester) async {
      addNight(DateTime(2026, 12, 22, 23), const Duration(hours: 17));
      await openReport(tester);
      expect(find.textContaining('Did you forget to stop?'), findsOneWidget);
    });

    testWidgets('Earlier and later move between the nights', (tester) async {
      addNight(DateTime(2026, 12, 21, 23), const Duration(hours: 6));
      // After midnight, so it is still the night of 23 December
      addNight(DateTime(2026, 12, 24, 0, 30), const Duration(hours: 7));
      await openReport(tester);

      expect(find.text('Last night, 23 Dec'), findsOneWidget);
      await tester.tap(find.byTooltip('Later')); // disabled
      await tester.pump();
      expect(find.text('Last night, 23 Dec'), findsOneWidget);

      await tester.tap(find.byTooltip('Earlier'));
      await tester.pump();
      expect(find.text('Monday 21 Dec'), findsOneWidget);
      expect(find.text('6h 00m'), findsOneWidget);

      await tester.tap(find.byTooltip('Earlier'));
      await tester.pump();
      expect(find.text('Sunday 20 Dec'), findsOneWidget);
      expect(find.text('No sleep saved here yet'), findsOneWidget);
    });
  });

  testWidgets('Naps and morning sleep show no bedtime gap', (tester) async {
    addNight(DateTime(2026, 12, 22, 14), const Duration(hours: 1));
    addNight(DateTime(2026, 12, 24, 7, 30), const Duration(hours: 1));
    await openReport(tester);
    for (int i = 0; i < 2; i++) {
      expect(find.text('Sleep debt'), findsOneWidget);
      expect(find.text('Bedtime'), findsNothing);
      expect(find.text('Wake up'), findsNothing);
      await tester.tap(find.byTooltip('Earlier'));
      await tester.pump();
    }
  });

  testWidgets('A split night is one night in the day and the week', (
    tester,
  ) async {
    addNight(DateTime(2026, 12, 21, 23), const Duration(hours: 1));
    addNight(DateTime(2026, 12, 23, 22), const Duration(hours: 4));
    addNight(DateTime(2026, 12, 24, 3), const Duration(hours: 4));
    await openReport(tester);
    expect(find.text('8h 00m in 2 sessions'), findsOneWidget);
    expect(find.text('None'), findsOneWidget); // sleep debt

    await tester.tap(find.text('Week'));
    await tester.pump();
    expect(find.text('4h 30m'), findsOneWidget); // average
    expect(find.text('7h 00m'), findsOneWidget); // total debt
    expect(find.text('8h 00m'), findsOneWidget); // the row of the split night
    expect(find.text('Partial data: 2 of 7 nights.'), findsOneWidget);
  });

  testWidgets('A nap does not push the goal hours off the week chart', (
    tester,
  ) async {
    addNight(DateTime(2026, 12, 21, 14), const Duration(hours: 1));
    addNight(DateTime(2026, 12, 23, 23), const Duration(hours: 8));
    await openReport(tester);
    await tester.tap(find.text('Week'));
    await tester.pump();
    // The chart is between the weekday and the length of each row
    final left = tester.getTopRight(find.text('Mon')).dx;
    final right = tester.getTopLeft(find.text('8h 00m').last).dx;
    expect(tester.getCenter(find.text('23:00')).dx, greaterThan(left));
    expect(tester.getCenter(find.text('07:00')).dx, lessThan(right));
  });

  testWidgets('A new session brings the report back to the newest night', (
    tester,
  ) async {
    addNight(DateTime(2026, 12, 21, 23), const Duration(hours: 6));
    addNight(DateTime(2026, 12, 22, 23), const Duration(hours: 7));
    await openReport(tester);
    await tester.tap(find.byTooltip('Earlier'));
    await tester.pump();
    expect(find.text('Monday 21 Dec'), findsOneWidget);

    addNight(DateTime(2026, 12, 23, 23), const Duration(hours: 8));
    await openReport(tester); // the shell gives it a new widget
    expect(find.text('Last night, 23 Dec'), findsOneWidget);
  });

  testWidgets('The Report tab opens, and Track tonight goes back to Sleep', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: appTheme,
        home: AppShell(
          goalService: goals,
          reminderService: ReminderService(goals),
          sessionService: sessions,
        ),
      ),
    );
    await tester.tap(find.text('Report'));
    await tester.pump();
    expect(find.text('No sleep saved here yet'), findsOneWidget);

    await tester.tap(find.text('Track tonight'));
    await tester.pump();
    expect(find.text('Until bedtime'), findsOneWidget);
    await tester.pumpWidget(const SizedBox()); // stops the timer
  });

  group('Week and month report', () {
    setUp(() {
      addNight(DateTime(2026, 12, 10, 23), const Duration(hours: 5), score: 50);
      addNight(DateTime(2026, 12, 21, 23), const Duration(hours: 6), score: 70);
      addNight(DateTime(2026, 12, 23, 23), const Duration(hours: 8), score: 91);
    });

    testWidgets('The week shows averages of its own nights', (tester) async {
      await openReport(tester);
      await tester.tap(find.text('Week'));
      await tester.pump();

      expect(find.text('17 Dec to 23 Dec'), findsOneWidget);
      expect(find.text('7h 00m'), findsOneWidget);
      expect(find.text('81'), findsOneWidget); // 80.5 rounded
      expect(find.text('Partial data: 2 of 7 nights.'), findsOneWidget);
      expect(find.text('No data'), findsNWidgets(5));
      expect(find.text('Average sleep phases'), findsOneWidget);
      expect(find.text('2h 00m'), findsOneWidget); // debt
    });

    testWidgets('Tapping a night of the week opens its day', (tester) async {
      await openReport(tester);
      await tester.tap(find.text('Week'));
      await tester.pump();
      await tester.tap(find.text('Mon'));
      await tester.pump();
      expect(find.text('Monday 21 Dec'), findsOneWidget);
    });

    testWidgets('A week without nights is empty', (tester) async {
      await openReport(tester);
      await tester.tap(find.text('Week'));
      await tester.pump();
      await tester.tap(find.byTooltip('Earlier'));
      await tester.pump();
      expect(find.text('10 Dec to 16 Dec'), findsOneWidget);
      expect(find.text('No sleep saved here yet'), findsNothing);
      await tester.tap(find.byTooltip('Earlier'));
      await tester.pump();
      expect(find.text('No sleep saved here yet'), findsOneWidget);
    });

    testWidgets('The month has a calendar and its longest night', (
      tester,
    ) async {
      await openReport(tester);
      await tester.tap(find.text('Month'));
      await tester.pump();

      expect(find.text('24 Nov to 23 Dec'), findsOneWidget);
      expect(find.text('Partial data: 3 of 30 nights.'), findsOneWidget);
      expect(find.text('Wed 23 Dec'), findsOneWidget);
      await tester.tap(find.text('Shortest night'));
      await tester.pump();
      expect(find.text('Thursday 10 Dec'), findsOneWidget);
    });
  });

  test('Rounded phase shares still add up to 100', () {
    final shares = wholeShares({
      SleepPhase.rem: 24.6,
      SleepPhase.light: 52.8,
      SleepPhase.deep: 22.6,
    });
    expect(shares, {
      SleepPhase.rem: 25,
      SleepPhase.light: 53,
      SleepPhase.deep: 22,
    });
  });

  group('SleepTrendService for the report', () {
    test('Averages score and phases of analysed nights only', () {
      addNight(DateTime(2026, 12, 21, 23), const Duration(hours: 8));
      addNight(
        DateTime(2026, 12, 22, 23),
        const Duration(hours: 8),
        score: 70,
        deep: 10,
      );
      addNight(
        DateTime(2026, 12, 23, 23),
        const Duration(hours: 8),
        score: 80,
        deep: 30,
      );
      final summary = trends.weeklyStats(sessions.history, now);

      expect(summary.count, 3);
      expect(summary.averageScore, 75);
      expect(summary.averagePhaseShares[SleepPhase.deep], 20);
      expect(summary.averagePhaseShares[SleepPhase.light], 60);
    });

    test('Without analysed nights there is no score and no phases', () {
      addNight(DateTime(2026, 12, 23, 23), const Duration(hours: 8));
      final summary = trends.weeklyStats(sessions.history, now);
      expect(summary.averageScore, isNull);
      expect(summary.averagePhaseShares, isEmpty);
    });

    test(
      'A period goes from noon on its first night to noon after its last',
      () {
        const hour = Duration(hours: 1);
        addNight(DateTime(2026, 12, 17, 11, 59), hour); // night of the 16th
        addNight(DateTime(2026, 12, 17, 13), hour);
        addNight(DateTime(2026, 12, 24, 3), hour); // night of the 23rd
        addNight(DateTime(2026, 12, 24, 12), hour);
        final kept = trends.sessionsUntil(
          sessions.history,
          TrendPeriod.week,
          DateTime(2026, 12, 23),
        );
        expect(kept, sessions.history.sublist(1, 3));
      },
    );
  });
}
