import 'package:cloud_firestore/cloud_firestore.dart' show Timestamp;
import 'package:timezone/data/latest_all.dart' as tz_data;
import 'package:timezone/timezone.dart' as tz;

late final tz.Location ljubljana;

/// Call once at startup (for example, in `main()`).
void initLjubljanaTime() {
  tz_data.initializeTimeZones();
  ljubljana = tz.getLocation('Europe/Ljubljana');
}

/// Parses `YYYY-MM-DD` as midnight (`00:00`) in `Europe/Ljubljana`.
tz.TZDateTime parseLjubljanaDatum(String datum) {
  final parts = datum.split('-');
  if (parts.length != 3) {
    throw FormatException('Expected YYYY-MM-DD, got: $datum');
  }

  final year = int.parse(parts[0]);
  final month = int.parse(parts[1]);
  final day = int.parse(parts[2]);

  return tz.TZDateTime(ljubljana, year, month, day);
}

/// Formats a `DateTime` or `TZDateTime` as `YYYY-MM-DD` in `Europe/Ljubljana`.
String formatLjubljanaDatum(DateTime dateTime) {
  final local = tz.TZDateTime.from(dateTime, ljubljana);
  final mm = local.month.toString().padLeft(2, '0');
  final dd = local.day.toString().padLeft(2, '0');
  return '${local.year}-$mm-$dd';
}

/// Extracts the local hour (`0..23`) in `Europe/Ljubljana`.
int ljubljanaUra(DateTime dateTime) {
  return tz.TZDateTime.from(dateTime, ljubljana).hour;
}

/// Builds a Firestore `Timestamp` from a `YYYY-MM-DD` `datum` and `0..23` `ura`.
Timestamp zacetekTimestamp({required String datum, required int ura}) {
  if (ura < 0 || ura > 23) {
    throw RangeError.range(ura, 0, 23, 'ura');
  }

  final startOfDay = parseLjubljanaDatum(datum);
  final slotStart = tz.TZDateTime(
    ljubljana,
    startOfDay.year,
    startOfDay.month,
    startOfDay.day,
    ura,
  );

  return Timestamp.fromDate(slotStart);
}
