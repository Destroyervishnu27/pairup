import 'strings.dart';

/// Short, friendly times for the match list and chat.
abstract final class TimeFormat {
  static const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];
  static const _months = [
    'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec', //
  ];

  static DateTime _day(DateTime time) => DateTime(time.year, time.month, time.day);

  /// Whole days from [time]'s date to [now]'s date.
  static int _daysAgo(DateTime time, DateTime now) => _day(now).difference(_day(time)).inDays;

  /// Clock time, e.g. "6:24 PM".
  static String clock(DateTime time) {
    final hour = time.hour % 12 == 0 ? 12 : time.hour % 12;
    final minute = time.minute.toString().padLeft(2, '0');
    return '$hour:$minute ${time.hour < 12 ? 'AM' : 'PM'}';
  }

  /// Calendar day in words: "Today", "Yesterday", "Mon" or "9 Oct".
  static String day(DateTime time, {DateTime? now}) {
    final today = now ?? DateTime.now();
    final days = _daysAgo(time, today);
    if (days <= 0) return Strings.today;
    if (days == 1) return Strings.yesterday;
    if (days < 7) return _weekdays[time.weekday - 1];
    final date = '${time.day} ${_months[time.month - 1]}';
    return time.year == today.year ? date : '$date ${time.year}';
  }

  /// When a conversation was last active: the clock time today, otherwise the day.
  static String listTime(DateTime time, {DateTime? now}) {
    final today = now ?? DateTime.now();
    return _daysAgo(time, today) <= 0 ? clock(time) : day(time, now: today);
  }

  static bool isSameDay(DateTime a, DateTime b) => _day(a) == _day(b);
}
