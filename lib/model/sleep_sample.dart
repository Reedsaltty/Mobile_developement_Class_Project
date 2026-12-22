import 'SoundEvent.dart';

/// One 30-second epoch of the night, as the recorder (or the mock) emits it.
/// Samples are used during analysis only and are never stored.
class SleepSample {
  static const Duration epoch = Duration(seconds: 30);

  final DateTime _timestamp;
  final double _loudnessDb;
  final double _movement;
  final SoundType? _event;

  SleepSample(this._timestamp, this._loudnessDb, this._movement, [this._event]) {
    if (_movement < 0 || _movement > 1) {
      throw Exception("Movement must be between 0 and 1");
    }
    if (_loudnessDb < 0) {
      throw Exception("Loudness can't be negative");
    }
  }

  DateTime get timestamp => _timestamp;
  double get loudnessDb => _loudnessDb;
  double get movement => _movement;
  SoundType? get event => _event;
}
