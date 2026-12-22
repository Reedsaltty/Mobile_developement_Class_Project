import 'package:app/model/SleepGoal.dart';
import 'package:app/model/SleepSession.dart';
import 'package:app/model/SoundEvent.dart';
import 'package:app/model/TrendSummary.dart';
import 'package:app/model/phase_segment.dart';
import 'package:app/model/sleep_metrics.dart';
import 'package:app/model/sleep_sample.dart';
import 'package:flutter_test/flutter_test.dart';

// A valid night: 8 h in bed, 7 h asleep. Override one field per test.
SleepMetrics metrics({
  Duration timeInBed = const Duration(hours: 8),
  Duration latency = const Duration(minutes: 15),
  Duration totalSleep = const Duration(hours: 7),
  double efficiency = 87.5,
  int awakenings = 2,
  Map<SleepPhase, double> phaseShares = const {
    SleepPhase.light: 55,
    SleepPhase.deep: 20,
    SleepPhase.rem: 25,
  },
  int cycles = 5,
  Duration snoring = const Duration(minutes: 42),
  int noiseEvents = 3,
  int noiseAwakenings = 1,
  Duration sleepDebt = const Duration(hours: 1),
  int score = 78,
}) {
  return SleepMetrics(
    timeInBed: timeInBed,
    latency: latency,
    totalSleep: totalSleep,
    efficiency: efficiency,
    awakenings: awakenings,
    phaseShares: phaseShares,
    cycles: cycles,
    snoring: snoring,
    noiseEvents: noiseEvents,
    noiseAwakenings: noiseAwakenings,
    sleepDebt: sleepDebt,
    score: score,
  );
}

// A night from 23:00 to 07:00, finished and ready to analyse.
Sleepsession finishedNight({bool recordSound = true}) {
  final session = Sleepsession(
    DateTime(2026, 11, 16, 23, 0),
    SleepGoal(targetGoal: Duration(hours: 8), wakeTime: Duration(hours: 7)),
    recordSound,
  );
  session.finish(DateTime(2026, 11, 17, 7, 0));
  return session;
}

PhaseSegment segment(SleepPhase phase, int startHour, int endHour) {
  DateTime at(int h) =>
      h >= 23 ? DateTime(2026, 11, 16, h) : DateTime(2026, 11, 17, h);
  return PhaseSegment(phase, at(startHour), at(endHour));
}

void main() {
  final night = DateTime(2026, 11, 17, 2, 0);

  group("Normal test case", () {
    test("A sleep sample keeps its values and the epoch is 30 seconds", () {
      final sample = SleepSample(night, 32.5, 0.4, SoundType.snoring);

      expect(sample.timestamp, night);
      expect(sample.loudnessDb, 32.5);
      expect(sample.movement, 0.4);
      expect(sample.event, SoundType.snoring);
      expect(SleepSample.epoch, Duration(seconds: 30));
    });

    test("A sleep sample without a sound has no event", () {
      expect(SleepSample(night, 30, 0.1).event, isNull);
    });

    test("Only awake is not asleep", () {
      expect(SleepPhase.awake.isAsleep, false);
      expect(SleepPhase.light.isAsleep, true);
      expect(SleepPhase.deep.isAsleep, true);
      expect(SleepPhase.rem.isAsleep, true);
    });

    test("A phase segment from 01:00 to 02:30 lasts 90 minutes", () {
      final s = PhaseSegment(
        SleepPhase.deep,
        DateTime(2026, 11, 17, 1, 0),
        DateTime(2026, 11, 17, 2, 30),
      );
      expect(s.duration, Duration(minutes: 90));
    });

    test("Sleep metrics keep their values", () {
      final m = metrics();

      expect(m.totalSleep, Duration(hours: 7));
      expect(m.efficiency, 87.5);
      expect(m.phaseShare(SleepPhase.deep), 20);
      expect(m.cycles, 5);
      expect(m.score, 78);
      expect(m.forgotToStop, false);
    });

    test("Snoring share is snoring time as a percent of total sleep", () {
      expect(metrics().snoringShare, 10); // 42 min of 420 min
    });

    test("A sound event can carry its peak loudness", () {
      final e = Soundevent(SoundType.noise, Duration(seconds: 30), night, 0.9, 61);
      expect(e.peakDb, 61);
    });

    test("A sound event without peak loudness still works", () {
      final e = Soundevent(SoundType.noise, Duration(seconds: 30), night, 0.9);
      expect(e.peakDb, isNull);
    });

    test("A trend summary keeps its score and phase shares", () {
      final t = TrendSummary(
        5,
        Duration(hours: 7),
        88,
        4.0,
        true,
        76,
        {SleepPhase.deep: 18},
      );
      expect(t.averageScore, 76);
      expect(t.averagePhaseShares[SleepPhase.deep], 18);
    });

    test("A trend summary made the old way has no score and no shares", () {
      final t = TrendSummary(0, null, null, null, true);
      expect(t.averageScore, isNull);
      expect(t.averagePhaseShares, isEmpty);
    });

    test("Attaching the analysis stores segments, events and metrics", () {
      final session = finishedNight();
      final event = Soundevent(SoundType.snoring, Duration(minutes: 5), night, 0.8);

      session.attachAnalysis(
        [
          segment(SleepPhase.awake, 23, 0),
          segment(SleepPhase.light, 0, 3),
          segment(SleepPhase.deep, 3, 7),
        ],
        metrics(),
        [event],
      );

      expect(session.isAnalysed, true);
      expect(session.segments.length, 3);
      expect(session.events, [event]);
      expect(session.metrics!.score, 78);
    });
  });

  group("Invalid test case", () {
    test("Movement outside 0 to 1 is rejected", () {
      expect(() => SleepSample(night, 30, 1.1), throwsException);
      expect(() => SleepSample(night, 30, -0.1), throwsException);
    });

    test("Negative loudness is rejected", () {
      expect(() => SleepSample(night, -1, 0.2), throwsException);
    });

    test("A segment that ends before or when it starts is rejected", () {
      final t = DateTime(2026, 11, 17, 2, 0);
      expect(
        () => PhaseSegment(SleepPhase.light, t, t.subtract(Duration(minutes: 1))),
        throwsException,
      );
      expect(() => PhaseSegment(SleepPhase.light, t, t), throwsException);
    });

    test("A score or efficiency outside 0 to 100 is rejected", () {
      expect(() => metrics(score: 101), throwsException);
      expect(() => metrics(score: -1), throwsException);
      expect(() => metrics(efficiency: 100.5), throwsException);
      expect(() => metrics(efficiency: -1), throwsException);
    });

    test("Total sleep longer than time in bed is rejected", () {
      expect(() => metrics(totalSleep: Duration(hours: 9)), throwsException);
    });

    test("A negative duration is rejected", () {
      expect(() => metrics(latency: Duration(minutes: -5)), throwsException);
    });

    test("More noise awakenings than awakenings is rejected", () {
      expect(
        () => metrics(awakenings: 1, noiseAwakenings: 2),
        throwsException,
      );
    });

    test("Phase shares with awake, or above 100, are rejected", () {
      expect(
        () => metrics(phaseShares: {SleepPhase.awake: 10}),
        throwsException,
      );
      expect(
        () => metrics(phaseShares: {SleepPhase.deep: 120}),
        throwsException,
      );
    });

    test("A negative peak loudness is rejected", () {
      expect(
        () => Soundevent(SoundType.noise, Duration(seconds: 30), night, 0.9, -3),
        throwsException,
      );
    });

    test("Analysing a session that is still running is rejected", () {
      final session = Sleepsession(
        DateTime(2026, 11, 16, 23, 0),
        SleepGoal(targetGoal: Duration(hours: 8), wakeTime: Duration(hours: 7)),
        true,
      );
      expect(
        () => session.attachAnalysis([segment(SleepPhase.light, 23, 0)], metrics()),
        throwsException,
      );
    });

    test("Analysing a session twice is rejected", () {
      final session = finishedNight();
      session.attachAnalysis([segment(SleepPhase.light, 23, 7)], metrics());

      expect(
        () => session.attachAnalysis([segment(SleepPhase.deep, 23, 7)], metrics()),
        throwsException,
      );
    });

    test("An analysis with no segments is rejected", () {
      expect(() => finishedNight().attachAnalysis([], metrics()), throwsException);
    });

    test("Overlapping or out-of-order segments are rejected", () {
      expect(
        () => finishedNight().attachAnalysis([
          segment(SleepPhase.light, 23, 2),
          segment(SleepPhase.deep, 1, 3),
        ], metrics()),
        throwsException,
      );
    });

    test("A segment outside the session is rejected", () {
      final late = PhaseSegment(
        SleepPhase.light,
        DateTime(2026, 11, 17, 6, 0),
        DateTime(2026, 11, 17, 7, 30),
      );
      expect(() => finishedNight().attachAnalysis([late], metrics()), throwsException);
    });

    test("Events with recording off are rejected", () {
      final event = Soundevent(SoundType.talking, Duration(seconds: 30), night, 0.7);
      expect(
        () => finishedNight(recordSound: false).attachAnalysis(
          [segment(SleepPhase.light, 23, 7)],
          metrics(),
          [event],
        ),
        throwsException,
      );
    });
  });

  group("Boundary test case", () {
    test("Movement of exactly 0 and exactly 1 is valid", () {
      expect(SleepSample(night, 30, 0).movement, 0);
      expect(SleepSample(night, 30, 1).movement, 1);
    });

    test("Scores of exactly 0 and exactly 100 are valid", () {
      expect(metrics(score: 0).score, 0);
      expect(metrics(score: 100).score, 100);
    });

    test("forgotToStop is false at 16 hours and true after", () {
      final sixteen = metrics(timeInBed: Duration(hours: 16));
      final over = metrics(timeInBed: Duration(hours: 16, minutes: 1));
      expect(sixteen.forgotToStop, false);
      expect(over.forgotToStop, true);
    });

    test("Segments may start and end exactly at the session edges", () {
      final session = finishedNight();
      session.attachAnalysis([
        segment(SleepPhase.light, 23, 3),
        segment(SleepPhase.deep, 3, 7),
      ], metrics());
      expect(session.segments.first.start, session.startTime);
      expect(session.segments.last.end, session.endTime);
    });
  });

  group("Special test case", () {
    test("A missing phase share reads as 0", () {
      expect(metrics(phaseShares: {}).phaseShare(SleepPhase.rem), 0);
    });

    test("Snoring share is 0 when there was no sleep", () {
      final m = metrics(
        totalSleep: Duration.zero,
        snoring: Duration.zero,
        efficiency: 0,
      );
      expect(m.snoringShare, 0);
    });

    test("Phase shares and segments can't be changed from outside", () {
      final session = finishedNight();
      session.attachAnalysis([segment(SleepPhase.light, 23, 7)], metrics());

      expect(
        () => session.metrics!.phaseShares[SleepPhase.deep] = 50,
        throwsUnsupportedError,
      );
      expect(
        () => session.segments.add(segment(SleepPhase.deep, 23, 7)),
        throwsUnsupportedError,
      );
    });

    test("A failed analysis stores nothing", () {
      final session = finishedNight();
      expect(
        () => session.attachAnalysis([
          segment(SleepPhase.light, 23, 2),
          segment(SleepPhase.deep, 1, 3),
        ], metrics()),
        throwsException,
      );
      expect(session.isAnalysed, false);
      expect(session.segments, isEmpty);
    });

    test("A session is not analysed until its analysis is attached", () {
      final session = finishedNight();
      expect(session.isAnalysed, false);
      expect(session.metrics, isNull);
    });
  });
}
