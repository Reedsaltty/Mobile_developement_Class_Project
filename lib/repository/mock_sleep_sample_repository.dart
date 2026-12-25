import 'dart:math';

import '../model/night_profile.dart';
import '../model/sleep_sample.dart';
import 'sleep_sample_repository.dart';

// Sends fake samples, because the app has no sensor
class MockSleepSampleRepository implements SleepSampleRepository {
  final NightProfile profile;

  MockSleepSampleRepository(this.profile);

  @override
  Stream<SleepSample> samplesFor(DateTime start, DateTime end) async* {
    final random = Random(1); // the same seed gives the same night
    DateTime time = start;

    while (time.isBefore(end)) {
      final int minute = time.difference(start).inMinutes;
      final double movement = _movementAt(minute) + random.nextDouble() * 0.05;
      yield SleepSample(time, 30, movement);
      time = time.add(SleepSample.epoch); // 30 seconds later
    }
  }

  // How much the sleeper moves: 0 is still, 1 is a lot
  double _movementAt(int minute) {
    final bool isRestless = profile == NightProfile.restless;
    final int minutesToFallAsleep = isRestless ? 40 : 15;
    if (minute < minutesToFallAsleep) return 0.7;

    // Sleep repeats in cycles of 90 minutes
    final int cycleMinute = (minute - minutesToFallAsleep) % 90;
    if (cycleMinute < 45) return 0.3; // light sleep
    if (isRestless && cycleMinute >= 80) return 0.7; // wakes up
    return 0.1; // deep or REM sleep
  }
}
