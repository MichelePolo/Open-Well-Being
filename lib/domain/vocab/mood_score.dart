enum MoodScore {
  bad(1),
  no(2),
  neutral(3),
  good(4),
  amazing(5);

  const MoodScore(this.value);
  final int value;

  static MoodScore fromValue(int value) {
    for (final m in MoodScore.values) {
      if (m.value == value) return m;
    }
    throw ArgumentError('MoodScore non valido: $value');
  }
}
