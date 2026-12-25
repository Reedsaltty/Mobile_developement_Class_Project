import '../model/sleep_sample.dart';

// Where the samples of a night come from. Now a mock, later a real sensor
abstract class SleepSampleRepository {
  Stream<SleepSample> samplesFor(DateTime start, DateTime end);
}
