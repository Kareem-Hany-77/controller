/// Small date/time helpers (no extra packages needed).
class Fmt {
  static const _days = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun',
    'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
  ];

  /// Sat 7 Nov
  static String day(DateTime d) =>
      '${_days[d.weekday - 1]} ${d.day} ${_months[d.month - 1]}';

  /// Sat 7
  static String dayShort(DateTime d) => '${_days[d.weekday - 1]} ${d.day}';

  /// 6 PM
  static String hour(int h) {
    final h12 = h % 12 == 0 ? 12 : h % 12;
    final am = h < 12 || h == 24;
    return '$h12 ${am ? 'AM' : 'PM'}';
  }

  /// 6:00 PM
  static String time(DateTime d) {
    final h12 = d.hour % 12 == 0 ? 12 : d.hour % 12;
    final mm = d.minute.toString().padLeft(2, '0');
    return '$h12:$mm ${d.hour < 12 ? 'AM' : 'PM'}';
  }

  /// 6 PM to 8 PM
  static String range(DateTime start, int hours) =>
      '${hour(start.hour)} to ${hour(start.hour + hours)}';

  static bool sameDay(DateTime a, DateTime b) =>
      a.year == b.year && a.month == b.month && a.day == b.day;

  static DateTime dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
}
