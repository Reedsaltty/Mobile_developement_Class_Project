import 'dart:math';

import '../model/SleepSession.dart';
import '../model/SoundSummary.dart';
import '../model/phase_segment.dart';
import '../model/sleep_metrics.dart';
import '../model/sleep_sample.dart';
import '../repository/sleep_sample_repository.dart';

class SleepAnalysisService {
  final SleepSampleRepository _samples;

  SleepAnalysisService(this._samples);

  static const int samplesPerBlock = 10; // 10 x 30 seconds = 5 minutes

  // Reads the samples of a finished session and saves the result in it
  Future<void> analyse(Sleepsession session) async {
    final List<PhaseSegment> segments = [];
    List<SleepSample> block = [];

    await for (final sample in _samples.samplesFor(
      session.startTime,
      session.endTime,
    )) {
      block.add(sample);
      if (block.length == samplesPerBlock) {
        _addBlock(segments, block, session);
        block = [];
      }
    }
    if (block.isNotEmpty) {
      _addBlock(segments, block, session); // the last, shorter block
    }

    session.attachAnalysis(segments, _metricsOf(session, segments));
  }

  // Turns one block into a phase, and joins it to the segment before it
  // when both have the same phase
  void _addBlock(
    List<PhaseSegment> segments,
    List<SleepSample> block,
    Sleepsession session,
  ) {
    double total = 0;
    for (final sample in block) {
      total += sample.movement;
    }

    DateTime start = block.first.timestamp;
    DateTime end = block.last.timestamp.add(SleepSample.epoch);
    if (end.isAfter(session.endTime)) end = session.endTime;

    final bool isFirstHalf =
        start.difference(session.startTime) < session.duration ~/ 2;
    final SleepPhase phase = _phaseOf(total / block.length, isFirstHalf);

    if (segments.isNotEmpty && segments.last.phase == phase) {
      start = segments.removeLast().start;
    }
    segments.add(PhaseSegment(phase, start, end));
  }

  SleepPhase _phaseOf(double movement, bool isFirstHalf) {
    if (movement >= 0.5) return SleepPhase.awake;
    if (movement >= 0.2) return SleepPhase.light;
    return isFirstHalf ? SleepPhase.deep : SleepPhase.rem;
  }

  SleepMetrics _metricsOf(Sleepsession session, List<PhaseSegment> segments) {
    final Map<SleepPhase, int> seconds = {
      SleepPhase.light: 0,
      SleepPhase.deep: 0,
      SleepPhase.rem: 0,
    };
    int totalSleep = 0; // seconds
    int awakenings = 0;
    int cycles = 0; // one for each time sleep becomes deep or REM
    bool wasRestful = false; // true: the segment before was deep or REM
    Duration? latency; // null until the first sleep

    for (final segment in segments) {
      if (segment.phase.isAsleep) {
        latency ??= segment.start.difference(session.startTime);
        totalSleep += segment.duration.inSeconds;
        seconds[segment.phase] =
            seconds[segment.phase]! + segment.duration.inSeconds;
      } else if (latency != null) {
        awakenings++; // awake again after falling asleep
      }

      final bool isRestful =
          segment.phase == SleepPhase.deep || segment.phase == SleepPhase.rem;
      if (isRestful && !wasRestful) cycles++;
      wasRestful = isRestful;
    }

    final Map<SleepPhase, double> shares = {
      for (final phase in seconds.keys)
        phase: totalSleep == 0 ? 0 : seconds[phase]! / totalSleep * 100,
    };
    final double efficiency = totalSleep / session.duration.inSeconds * 100;

    final sounds = Soundsummary.fromEvents(session.events);

    return SleepMetrics(
      timeInBed: session.duration,
      latency: latency ?? session.duration,
      totalSleep: Duration(seconds: totalSleep),
      efficiency: efficiency,
      awakenings: awakenings,
      phaseShares: shares,
      cycles: cycles,
      snoring: sounds.snoring,
      noiseEvents: sounds.noise,
      noiseAwakenings: 0, // not calculated yet
      sleepDebt: session.nightDebt(),
      score: _scoreOf(
        goalPart: totalSleep / session.goal.targetGoal.inSeconds,
        efficiency: efficiency,
        restfulShare: shares[SleepPhase.deep]! + shares[SleepPhase.rem]!,
        awakenings: awakenings,
      ),
    );
  }

  // 40 for duration, 30 for efficiency, 20 for deep and REM, 10 for not waking
  int _scoreOf({
    required double goalPart,
    required double efficiency,
    required double restfulShare,
    required int awakenings,
  }) {
    final double score =
        min(goalPart, 1) * 40 +
        efficiency / 100 * 30 +
        min(restfulShare / 40, 1) * 20 + // 40% or more is full marks
        max(10 - awakenings * 2, 0);
    return score.round();
  }
}
