import '../models/models.dart';

int effectiveKicks(Iterable<DateTime> taps) {
  DateTime? anchor;
  int n = 0;
  for (final time in taps) {
    if (anchor == null ||
        time.difference(anchor) >= const Duration(minutes: 5)) {
      anchor = time;
      n++;
    }
  }
  return n;
}

/// A descriptive flag for the recorded times, never a diagnosis.
/// Work backwards from the latest completed event, stopping at any gap.
bool matches511(Iterable<ContractionLog> logs, DateTime now) {
  final rows = logs.toList()
    ..sort((a, b) => b.startTime.compareTo(a.startTime));
  if (rows.isEmpty ||
      rows.first.endTime.isAfter(now) ||
      now.difference(rows.first.endTime) > const Duration(minutes: 5)) {
    return false;
  }
  DateTime? later;
  for (final row in rows) {
    if (row.durationSec < 60 ||
        row.endTime.difference(row.startTime) < const Duration(minutes: 1)) {
      return false;
    }
    if (later != null &&
        (row.endTime.isAfter(later) ||
            later.difference(row.startTime) > const Duration(minutes: 5))) {
      return false;
    }
    if (rows.first.startTime.difference(row.startTime) >=
        const Duration(hours: 1)) {
      return true;
    }
    later = row.startTime;
  }
  return false;
}
