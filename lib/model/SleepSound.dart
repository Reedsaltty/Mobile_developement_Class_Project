class SleepSound {
  final String _id;
  final String _name;
  final String _assetPath;

  const SleepSound(this._id, this._name, this._assetPath);

  String get id => _id;
  String get name => _name;
  String get assetPath => _assetPath;
}