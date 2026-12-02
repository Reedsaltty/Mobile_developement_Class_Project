import '../model/SleepSound.dart';

class SleepAidService {
  static const List<SleepSound> _bundledSounds = [
    SleepSound('rain', 'Rain', 'assets/sounds/rain.mp3'),
    SleepSound('ocean', 'Ocean waves', 'assets/sounds/ocean.mp3'),
    SleepSound('forest', 'Forest', 'assets/sounds/forest.mp3'),
    SleepSound('white_noise', 'White noise', 'assets/sounds/white_noise.mp3'),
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
