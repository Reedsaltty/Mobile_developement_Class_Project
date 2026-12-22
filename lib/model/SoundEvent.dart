// ignore: file_names
enum SoundType { snoring, talking, cough, noise }

class Soundevent {
  final SoundType _type;
  final Duration _duration;
  final DateTime _timeStamp;
  final double _confident;
  final double? _peakDb; // loudest point of the event, if known

  Soundevent(
    this._type,
    this._duration,
    this._timeStamp,
    this._confident, [
    this._peakDb,
  ]) {
    if (_duration.isNegative) {
      throw Exception("Duration can't be negative");
    }
    if (_confident < 0 || _confident > 1) {
      throw Exception("Confident shall be in the range of 0-1");
    }
    if (_peakDb != null && _peakDb < 0) {
      throw Exception("Peak loudness can't be negative");
    }
  }

  SoundType get type => _type;
  Duration get duration => _duration;
  DateTime get timeStamp => _timeStamp;
  double get confident => _confident;
  double? get peakDb => _peakDb;

  
}

///
