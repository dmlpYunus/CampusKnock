import 'package:intl/intl.dart';
import '../constants/app_constants.dart';

class AppDateUtils {
  static final DateFormat _dateFormatter =
      DateFormat(AppConstants.dateFormat);
  static final DateFormat _timeFormatter =
      DateFormat(AppConstants.timeFormat);
  static final DateFormat _dateTimeFormatter =
      DateFormat(AppConstants.dateTimeFormat);

  static String formatDate(DateTime date) => _dateFormatter.format(date);
  static String formatTime(DateTime time) => _timeFormatter.format(time);
  static String formatDateTime(DateTime dt) => _dateTimeFormatter.format(dt);

  static DateTime? parseDate(String date) {
    try {
      return _dateFormatter.parse(date);
    } on Exception catch (_) {
      return null;
    }
  }

  static DateTime? parseTime(String time) {
    // Enforce strict HH:mm — intl parses leniently and would accept '9:30 AM'
    if (!RegExp(r'^\d{2}:\d{2}$').hasMatch(time)) return null;
    try {
      return _timeFormatter.parse(time);
    } on Exception catch (_) {
      return null;
    }
  }

  /// Returns list of 30-min slot start times between [start] and [end]
  /// e.g. start="09:00", end="17:00" → ["09:00","09:30","10:00",...]
  static List<String> generateSlots(String start, String end) {
    final startTime = parseTime(start);
    final endTime = parseTime(end);
    if (startTime == null || endTime == null) return [];

    final slots = <String>[];
    var current = startTime;
    while (current.isBefore(endTime)) {
      slots.add(formatTime(current));
      current =
          current.add(const Duration(minutes: AppConstants.slotDurationMinutes));
    }
    return slots;
  }

  /// Checks if a date string (DD.MM.YYYY) is in the past
  static bool isDateInPast(String dateStr) {
    final date = parseDate(dateStr);
    if (date == null) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    return date.isBefore(today);
  }

  /// Checks if appointment datetime is past
  static bool isAppointmentPast(String dateStr, String startTime) {
    final date = parseDate(dateStr);
    final time = parseTime(startTime);
    if (date == null || time == null) return false;
    final dt = DateTime(date.year, date.month, date.day, time.hour, time.minute);
    return dt.isBefore(DateTime.now());
  }
}
