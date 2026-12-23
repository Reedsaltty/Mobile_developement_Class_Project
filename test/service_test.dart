import 'package:app/model/SleepReport.dart';
import 'package:app/model/SleepSession.dart';
import 'package:app/model/SoundEvent.dart';
import 'package:app/model/TrendSummary.dart';
import 'package:app/service/reminder_service.dart';
import 'package:app/service/sleep_aid_service.dart';
import 'package:app/service/sleep_goal_service.dart';
import 'package:app/service/sleep_session_service.dart';
import 'package:app/service/sleep_trend_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late SleepGoalService goalService;
  late SleepSessionService sessionService;
  late ReminderService reminderService;
  late SleepTrendService trendService;
  late SleepAidService aidService;

  setUp(() {
    goalService = SleepGoalService();
    trendService = SleepTrendService();
    sessionService = SleepSessionService(goalService, trendService);
    reminderService = ReminderService(goalService);
    aidService = SleepAidService();
  });

  group("SleepGoalService", () {
    test("The default goal is 8 hours, waking at 07:00", () {
      expect(goalService.currentGoal.targetGoal, Duration(hours: 8));
      expect(goalService.currentGoal.waketime, Duration(hours: 7));
    });

    test("setGoal saves a valid goal", () {
      goalService.setGoal(
        targetGoal: Duration(hours: 7, minutes: 30),
        wakeTime: Duration(hours: 6, minutes: 30),
      );
      expect(
        goalService.currentGoal.targetGoal,
        Duration(hours: 7, minutes: 30),
      );
    });

    test("3. setGoal rejects a 3-hour goal and keeps the old one", () {
      expect(
        () => goalService.setGoal(
          targetGoal: Duration(hours: 3),
          wakeTime: Duration(hours: 7),
        ),
        throwsException,
      );
      expect(goalService.currentGoal.targetGoal, Duration(hours: 8));
    });
  });

  group("SleepSessionService", () {
    test("startSession uses the current goal", () {
      final session = sessionService.startSession(
        DateTime(2026, 11, 16, 23, 0),
      );
      expect(session.goal, goalService.currentGoal);
      expect(sessionService.currentSession, isNotNull);
    });

    test("4. A second session cannot start while one is running", () {
      sessionService.startSession(DateTime(2026, 11, 16, 23, 0));
      expect(
        () => sessionService.startSession(DateTime(2026, 11, 16, 23, 30)),
        throwsException,
      );
    });

    test("stopSession with nothing running is rejected", () {
      expect(
        () => sessionService.stopSession(DateTime(2026, 11, 17, 7, 0)),
        throwsException,
      );
    });

    test("5. A 29-minute session is discarded", () {
      sessionService.startSession(DateTime(2026, 11, 16, 23, 0));
      final report = sessionService.stopSession(DateTime(2026, 11, 16, 23, 29));
      expect(report, isNull);
      expect(sessionService.history.isEmpty, true);
      expect(sessionService.currentSession, isNull);
    });

    test("6. A session of exactly 30 minutes is kept", () {
      sessionService.startSession(DateTime(2026, 11, 16, 23, 0));
      final report = sessionService.stopSession(DateTime(2026, 11, 16, 23, 30));
      expect(report, isNotNull);
      expect(sessionService.history.length, 1);
    });

    test("9. The morning report for 23:15 to 06:30", () {
      goalService.setGoal(
        targetGoal: Duration(hours: 8),
        wakeTime: Duration(hours: 6, minutes: 30),
      );
      sessionService.startSession(DateTime(2026, 11, 16, 23, 15));
      final report = sessionService.stopSession(DateTime(2026, 11, 17, 6, 30))!;
      expect(report.duration, Duration(hours: 7, minutes: 15));
      expect(report.rating, 91);
      expect(report.bedtimeGap, Duration(minutes: 45));
      expect(report.nightDebt, Duration(minutes: 45));
    });

    test("recordSoundEvent adds the event to the running session", () {
      final session = sessionService.startSession(
        DateTime(2026, 11, 16, 23, 0),
        recordSound: true,
      );
      sessionService.recordSoundEvent(
        Soundevent(
          SoundType.snoring,
          Duration(minutes: 2),
          DateTime(2026, 11, 17, 2, 0),
          0.9,
        ),
      );
      expect(session.events.length, 1);
    });

    test("recordSoundEvent with nothing running is rejected", () {
      expect(
        () => sessionService.recordSoundEvent(
          Soundevent(
            SoundType.snoring,
            Duration(minutes: 2),
            DateTime(2026, 11, 17, 2, 0),
            0.9,
          ),
        ),
        throwsException,
      );
    });

    test("12. With recording off the report has no sound summary", () {
      sessionService.startSession(DateTime(2026, 11, 16, 23, 0));
      final report = sessionService.stopSession(DateTime(2026, 11, 17, 7, 0))!;
      expect(report.soundSummary, isNull);
    });

    test("40 minutes of snoring gives a snoring tip", () {
      sessionService.startSession(
        DateTime(2026, 11, 16, 23, 0),
        recordSound: true,
      );
      sessionService.recordSoundEvent(
        Soundevent(
          SoundType.snoring,
          Duration(minutes: 40),
          DateTime(2026, 11, 17, 2, 0),
          0.9,
        ),
      );
      final report = sessionService.stopSession(DateTime(2026, 11, 17, 7, 0))!;
      expect(report.soundSummary!.snoring, Duration(minutes: 40));
      expect(report.tip, contains('snored'));
    });

    test("calculateRating returns the session rating", () {
      final session = sessionService.startSession(
        DateTime(2026, 11, 16, 23, 0),
      );
      sessionService.stopSession(
        DateTime(2026, 11, 17, 5, 0),
      ); // 6 h of an 8 h goal
      expect(sessionService.calculateRating(session), 75);
    });

    test("ratePerceivedQuality saves 1-5 and rejects 6", () {
      final session = sessionService.startSession(
        DateTime(2026, 11, 16, 23, 0),
      );
      sessionService.stopSession(DateTime(2026, 11, 17, 7, 0));
      sessionService.ratePerceivedQuality(session, 4);
      expect(session.perceivedQuality, 4);
      expect(
        () => sessionService.ratePerceivedQuality(session, 6),
        throwsException,
      );
    });

    Sleepreport night(DateTime start, Duration length) {
      sessionService.startSession(start);
      return sessionService.stopSession(start.add(length))!;
    }

    test("3 late nights in a row give a bedtime tip", () {
      expect(
        night(DateTime(2026, 11, 16, 23, 31), Duration(hours: 8)).tip,
        isNull,
      );
      expect(
        night(DateTime(2026, 11, 17, 23, 31), Duration(hours: 8)).tip,
        isNull,
      );
      expect(
        night(DateTime(2026, 11, 18, 23, 31), Duration(hours: 8)).tip,
        contains('3 nights in a row'),
      );
    });

    test("3 nights exactly 30 minutes late give no tip", () {
      night(DateTime(2026, 11, 16, 23, 30), Duration(hours: 8));
      night(DateTime(2026, 11, 17, 23, 30), Duration(hours: 8));
      expect(
        night(DateTime(2026, 11, 18, 23, 30), Duration(hours: 8)).tip,
        isNull,
      );
    });

    test("Over 5 hours of weekly debt gives a debt tip", () {
      night(DateTime(2026, 11, 16, 23, 0), Duration(hours: 5));
      expect(
        night(
          DateTime(2026, 11, 17, 23, 0),
          Duration(hours: 5, minutes: 59),
        ).tip,
        contains('5 hours short'),
      );
    });

    test("Exactly 5 hours of weekly debt gives no tip", () {
      night(DateTime(2026, 11, 16, 23, 0), Duration(hours: 5));
      expect(
        night(DateTime(2026, 11, 17, 23, 0), Duration(hours: 6)).tip,
        isNull,
      );
    });

    test("A split night has the debt of the whole night and no debt tip", () {
      night(DateTime(2026, 11, 16, 22, 0), Duration(hours: 4));
      night(DateTime(2026, 11, 17, 3, 0), Duration(hours: 3));
      for (final session in sessionService.history) {
        final report = sessionService.buildReport(session);
        expect(report.nightDebt, Duration(hours: 1));
        expect(report.tip, isNull);
      }
    });

    test("One late night in three parts is not 3 nights in a row", () {
      night(DateTime(2026, 11, 16, 23, 45), Duration(hours: 2));
      night(DateTime(2026, 11, 17, 2, 0), Duration(hours: 2));
      expect(
        night(DateTime(2026, 11, 17, 4, 30), Duration(hours: 4)).tip,
        isNull,
      );
    });

    test("Rebuilding an old report ignores later nights", () {
      night(DateTime(2026, 11, 16, 23, 0), Duration(hours: 8));
      final first = sessionService.history.first;
      for (int day = 17; day <= 19; day++) {
        night(DateTime(2026, 11, day, 23, 45), Duration(hours: 5));
      }
      expect(sessionService.buildReport(first).tip, isNull);
    });

    test("forgotToStop is false at 16 hours and true after", () {
      expect(
        night(DateTime(2026, 11, 16, 23, 0), Duration(hours: 16)).forgotToStop,
        false,
      );
      expect(
        night(
          DateTime(2026, 11, 17, 23, 0),
          Duration(hours: 16, minutes: 1),
        ).forgotToStop,
        true,
      );
    });

    test("The sound summary adds up snoring and counts the rest", () {
      sessionService.startSession(
        DateTime(2026, 11, 16, 23, 0),
        recordSound: true,
      );
      const types = [
        SoundType.snoring,
        SoundType.snoring,
        SoundType.cough,
        SoundType.talking,
        SoundType.talking,
        SoundType.noise,
        SoundType.noise,
        SoundType.noise,
      ];
      for (final type in types) {
        sessionService.recordSoundEvent(
          Soundevent(
            type,
            Duration(minutes: 2),
            DateTime(2026, 11, 17, 2, 0),
            0.9,
          ),
        );
      }
      final summary = sessionService
          .stopSession(DateTime(2026, 11, 17, 7, 0))!
          .soundSummary!;
      expect(summary.snoring, Duration(minutes: 4));
      expect(summary.cough, 1);
      expect(summary.talking, 2);
      expect(summary.noise, 3);
    });
  });

  group("ReminderService", () {
    test("8. With the default goal the reminder is at 22:30", () {
      expect(goalService.currentGoal.bedtime, Duration(hours: 23));
      expect(
        reminderService.suggestBedtime(),
        Duration(hours: 22, minutes: 30),
      );
    });

    test("setReminder without a time uses the suggested bedtime", () {
      final reminder = reminderService.setReminder();
      expect(reminder.time, Duration(hours: 22, minutes: 30));
      expect(reminder.firesOnce, true);
    });

    test("setReminder rejects day 8", () {
      expect(
        () => reminderService.setReminder(repeatDays: {8}),
        throwsException,
      );
    });

    test("The suggested time wraps past midnight", () {
      goalService.setGoal(
        targetGoal: Duration(hours: 8),
        wakeTime: Duration(hours: 8, minutes: 15),
      );
      expect(
        reminderService.suggestBedtime(),
        Duration(hours: 23, minutes: 45),
      );
    });

    test("A reminder can be 0 to 240 minutes before bedtime", () {
      reminderService.setReminder(time: Duration(hours: 23));
      expect(reminderService.minutesBefore, 0);
      reminderService.setReminder(time: Duration(hours: 19));
      expect(reminderService.minutesBefore, 240);
    });

    test("241 minutes before bedtime is rejected and changes nothing", () {
      reminderService.setReminder();
      expect(
        () =>
            reminderService.setReminder(time: Duration(hours: 18, minutes: 59)),
        throwsException,
      );
      expect(reminderService.minutesBefore, 30);
    });

    test("Changing the days afterwards does not change the reminder", () {
      final days = {1, 2};
      final reminder = reminderService.setReminder(repeatDays: days);
      days.add(8);
      expect(reminder.repeatDays, {1, 2});
    });
  });

  group("SleepTrendService", () {
    final now = DateTime(2026, 11, 30, 12, 0);

    Sleepsession sessionAt(DateTime start, int hours) {
      final session = Sleepsession(start, goalService.currentGoal, false);
      session.finish(start.add(Duration(hours: hours)));
      return session;
    }

    Sleepsession night(int daysAgo, int hours, {int? quality}) {
      final session = sessionAt(DateTime(2026, 11, 30 - daysAgo, 23, 0), hours);
      if (quality != null) {
        session.rateQuality(quality);
      }
      return session;
    }

    test("averageFor averages duration, rating and quality", () {
      final summary = trendService.averageFor(
        [night(1, 8, quality: 4), night(2, 6, quality: 3), night(3, 7)],
        TrendPeriod.week,
        now,
      );
      expect(summary.count, 3);
      expect(summary.averageDuration, Duration(hours: 7));
      expect(summary.averageRating, 88);
      expect(summary.averageQuality, 3.5);
      expect(summary.isPartial, true);
    });

    test("averageFor with no sessions has a count of 0", () {
      final summary = trendService.averageFor([], TrendPeriod.month, now);
      expect(summary.count, 0);
      expect(summary.averageDuration, isNull);
      expect(summary.averageRating, isNull);
      expect(summary.averageQuality, isNull);
    });

    test("The quality is null when no night was rated", () {
      final summary = trendService.weeklyStats([night(1, 8)], now);
      expect(summary.averageQuality, isNull);
    });

    test("A month includes a night that a week leaves out", () {
      final sessions = [night(1, 8), night(20, 8)];
      expect(
        trendService.averageFor(sessions, TrendPeriod.month, now).count,
        2,
      );
      expect(trendService.weeklyStats(sessions, now).count, 1);
    });

    test("weeklyStats is complete with 7 nights and skips future ones", () {
      final sessions = [for (int d = 0; d <= 7; d++) night(d, 8)];
      final summary = trendService.weeklyStats(sessions, now);
      expect(summary.count, 7);
      expect(summary.isPartial, false);
    });

    test("A night exactly 7 days ago is outside the week", () {
      final summary = trendService.weeklyStats([
        sessionAt(now.subtract(Duration(days: 7)), 8),
      ], now);
      expect(summary.count, 0);
    });

    test("7 sessions over 4 days are a partial week", () {
      final sessions = [
        for (int day = 26; day <= 28; day++) ...[
          sessionAt(DateTime(2026, 11, day, 14, 0), 1),
          sessionAt(DateTime(2026, 11, day, 23, 0), 8),
        ],
        night(1, 8),
      ];
      final summary = trendService.weeklyStats(sessions, now);
      expect(summary.count, 7);
      expect(summary.isPartial, true);
    });

    test("Two sessions of one night are added up", () {
      final sessions = [
        sessionAt(DateTime(2026, 11, 27, 22, 0), 4),
        sessionAt(DateTime(2026, 11, 28, 3, 0), 4), // still the 27th
        sessionAt(DateTime(2026, 11, 28, 23, 0), 1),
      ];
      final summary = trendService.weeklyStats(sessions, now);
      expect(summary.count, 3);
      expect(summary.averageDuration, Duration(hours: 4, minutes: 30));
      expect(summary.averageRating, 57); // 100 and 13
      expect(trendService.weeklyDebt(sessions, now), Duration(hours: 7));
    });

    test("weeklyDebt adds up this week only and is never negative", () {
      final sessions = [night(1, 6), night(2, 9), night(3, 7), night(10, 4)];
      expect(trendService.weeklyDebt(sessions, now), Duration(hours: 3));
    });
  });

  group("SleepAidService", () {
    final now = DateTime(2026, 11, 16, 22, 0);

    test("bundledSounds is a fixed, non-empty list", () {
      expect(aidService.bundledSounds, isNotEmpty);
      expect(() => aidService.bundledSounds.clear(), throwsUnsupportedError);
    });

    test("Nothing is playing at first", () {
      expect(aidService.playingAt(now), isNull);
    });

    test("playSound without a timer keeps playing", () {
      final sound = aidService.bundledSounds.first;
      aidService.playSound(sound, now);
      expect(aidService.playingAt(now.add(Duration(hours: 8))), sound);
    });

    test("playingAt returns null once the timer is reached", () {
      final sound = aidService.bundledSounds.first;
      aidService.playSound(sound, now, timer: Duration(minutes: 30));
      expect(aidService.playingAt(now.add(Duration(minutes: 29))), sound);
      expect(aidService.playingAt(now.add(Duration(minutes: 30))), isNull);
    });

    test("A zero or negative timer is rejected and changes nothing", () {
      final sounds = aidService.bundledSounds;
      aidService.playSound(sounds[0], now);
      for (final timer in [Duration.zero, Duration(minutes: -1)]) {
        expect(
          () => aidService.playSound(sounds[1], now, timer: timer),
          throwsException,
        );
      }
      expect(aidService.playingAt(now), sounds[0]);
    });

    test("A new sound replaces the old sound and its timer", () {
      final sounds = aidService.bundledSounds;
      aidService.playSound(sounds[0], now, timer: Duration(minutes: 30));
      aidService.playSound(sounds[1], now);
      expect(aidService.playingAt(now.add(Duration(hours: 1))), sounds[1]);
    });

    test("stop clears the sound", () {
      aidService.playSound(aidService.bundledSounds.first, now);
      aidService.stop();
      expect(aidService.playingAt(now), isNull);
    });
  });
}
