enum VrstaMaske(final int steviloBitov) {
  tedenska(7),
  dnevna(24),
}

int toMask(
  Iterable<int> values, {
  required VrstaMaske vrstaMaske,
  bool stetjeOdEna = false,
}) {
  final offset = stetjeOdEna ? 1 : 0;
  int maska = 0;

  for (final value in values) {
    final shift = (value - offset);
    if (shift >= 0 && shift <= vrstaMaske.steviloBitov) {
      maska |= 1 << shift;
    }
  }

  return maska;
}
