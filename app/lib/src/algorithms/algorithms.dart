enum TypeOfMask(final int bits) {
  weekly(7),
  daily(24),
}

int toMask(
  Iterable<int> values, {
  required TypeOfMask aTypeOfMask,
  bool isOneIndexed = false,
}) {
  final offset = isOneIndexed ? 1 : 0;
  int mask = 0;

  for (final value in values) {
    final shift = (value - offset);
    if (shift >= 0 && shift <= aTypeOfMask.bits) {
      mask |= 1 << shift;
    }
  }

  return mask;
}
