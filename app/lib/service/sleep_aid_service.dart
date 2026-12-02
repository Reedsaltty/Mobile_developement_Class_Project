import '../model/SleepSound.dart';

class SleepAidService {
  static const List<SleepSound> _bundledSounds = [
    SleepSound('rain', 'Rain'),
    SleepSound('ocean', 'Ocean waves'),
    SleepSound('forest', 'Forest'),
    SleepSound('white_noise', 'White noise'),
  ];

  SleepSound? _sound;
  DateTime? _stopAt;

  List<SleepSound> get bundledSounds => _bundledSounds;

  void playSound(SleepSound sound, DateTime now, {Duration? timer}) {
    if (timer != null && timer <= Duration.zero) {
      throw Exception('Timer must be longer than zero');
    }
    _sound = sound;
    _stopAt = timer == null ? null : now.add(timer);
  }

  void stop() {
    _sound = null;
    _stopAt = null;
  }

  SleepSound? playingAt(DateTime now) {
    final stopAt = _stopAt;
    if (stopAt != null && !now.isBefore(stopAt)) {
      return null;
    }
    return _sound;
  }
}
