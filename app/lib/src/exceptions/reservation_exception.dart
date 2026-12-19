final class ReservationException implements Exception {
  final String message;

  const ReservationException(this.message);

  @override
  String toString() => 'ReservationException: $message';
}