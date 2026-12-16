import 'package:intl/intl.dart';

/// Formats timestamps as ISO-8601 **local time with NO timezone suffix**,
/// as strictly required by the Virtualsphere Inventory backend contract.
class LocalDateTimeUtils {
  LocalDateTimeUtils._();

  static final DateFormat _apiFormat = DateFormat("yyyy-MM-dd'T'HH:mm:ss");
  static final DateFormat _displayFormat = DateFormat('dd MMM yyyy, hh:mm a');
  static final DateFormat _dateOnlyFormat = DateFormat('dd MMM yyyy');
  static final DateFormat _timeOnlyFormat = DateFormat('hh:mm a');

  /// Returns e.g. `2026-12-09T14:30:00` (no `Z` or `+05:30`).
  static String toApiString(DateTime dateTime) {
    return _apiFormat.format(dateTime.toLocal());
  }

  static String nowApiString() => toApiString(DateTime.now());

  static DateTime? tryParse(String? raw) {
    if (raw == null || raw.trim().isEmpty) return null;
    return DateTime.tryParse(raw.trim());
  }

  static String formatDisplay(DateTime? dateTime) {
    if (dateTime == null) return '—';
    return _displayFormat.format(dateTime.toLocal());
  }

  static String formatDisplayFromString(String? raw) {
    return formatDisplay(tryParse(raw));
  }

  static String formatDateOnly(DateTime? dateTime) {
    if (dateTime == null) return '—';
    return _dateOnlyFormat.format(dateTime.toLocal());
  }

  static String formatTimeOnly(DateTime? dateTime) {
    if (dateTime == null) return '—';
    return _timeOnlyFormat.format(dateTime.toLocal());
  }

  static String formatDuration(int? seconds) {
    if (seconds == null || seconds < 0) return '—';
    final m = seconds ~/ 60;
    final s = seconds % 60;
    if (m == 0) return '${s}s';
    return '${m}m ${s.toString().padLeft(2, '0')}s';
  }
}
