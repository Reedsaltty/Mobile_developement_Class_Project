/// 5: "05", 12: "12"
String twoDigits(int number) {
  if (number < 10) {
    return '0$number';
  }
  return '$number';
}

/// 7 hours 5 minutes: "07:05"
String clockText(Duration time) {
  final int hours = time.inHours;
  final int minutes = time.inMinutes % 60;
  return '${twoDigits(hours)}:${twoDigits(minutes)}';
}

/// 7 hours 5 minutes: "7h 05m"
String lengthText(Duration length) {
  final int hours = length.inHours;
  final int minutes = length.inMinutes % 60;
  return '${hours}h ${twoDigits(minutes)}m';
}

/// Bedtime 23:00 and 30 minutes before: 22:30
Duration reminderTime(Duration bedtime, int minutesBefore) {
  return Duration(minutes: (bedtime.inMinutes - minutesBefore) % 1440);
}

/// 7 hours 5 minutes 9 seconds: "07:05:09"
String timerText(Duration time) {
  final int seconds = time.inSeconds % 60;
  return '${clockText(time)}:${twoDigits(seconds)}';
}

///22 December at 23:15: 23 hours 15 minutes
Duration timeOfDay(DateTime date) {
  return Duration(hours: date.hour, minutes: date.minute, seconds: date.second);
}

/// 45 minutes: "45 min", 7 hours 5 minutes: "7h 05m"
String shortLengthText(Duration length) {
  if (length.inMinutes < 60) {
    return '${length.inMinutes} min';
  }
  return lengthText(length);
}

/// 20 minutes: "20 min late", -20 minutes: "20 min early"
String gapText(Duration gap) {
  if (gap.inMinutes == 0) {
    return 'On time';
  }
  final String length = shortLengthText(gap.abs());
  return gap.isNegative ? '$length early' : '$length late';
}

const List<String> _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

const List<String> _weekdays = [
  'Monday',
  'Tuesday',
  'Wednesday',
  'Thursday',
  'Friday',
  'Saturday',
  'Sunday',
];

/// "22 Dec"
String dayText(DateTime date) => '${date.day} ${_months[date.month - 1]}';

/// "Tuesday"
String weekdayText(DateTime date) => _weekdays[date.weekday - 1];

/// "Tuesday 22 Dec"
String longDayText(DateTime date) => '${weekdayText(date)} ${dayText(date)}';
