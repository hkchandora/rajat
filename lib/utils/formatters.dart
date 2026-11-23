import 'dart:math' as math;

import 'package:intl/intl.dart';

final NumberFormat _inr =
    NumberFormat.currency(locale: 'en_IN', symbol: '₹', decimalDigits: 0);

/// ₹1,25,000 style (Indian grouping).
String formatInr(num value) => _inr.format(value);

String formatDateTime(DateTime d) => DateFormat('d MMM, h:mm a').format(d);
String formatDate(DateTime d) => DateFormat('d MMM yyyy').format(d);
String formatTime(DateTime d) => DateFormat('h:mm a').format(d);
String formatLongDate(DateTime d) => DateFormat('EEEE, d MMMM').format(d);

bool isSameDay(DateTime a, DateTime b) =>
    a.year == b.year && a.month == b.month && a.day == b.day;

/// Any part of a day counts as a night, with a minimum of one.
int nightsBetween(DateTime checkIn, DateTime checkOut) {
  final minutes = checkOut.difference(checkIn).inMinutes;
  if (minutes <= 0) return 0;
  return math.max(1, (minutes / (24 * 60)).ceil());
}

DateTime nowToMinute() {
  final n = DateTime.now();
  return DateTime(n.year, n.month, n.day, n.hour, n.minute);
}

String newBookingId() {
  final rand = math.Random().nextInt(0x7fffffff).toRadixString(36);
  return '${DateTime.now().microsecondsSinceEpoch.toRadixString(36)}$rand';
}

/// "Hotel Rajat" → "R".
String hotelInitial(String name) {
  final s = name
      .replaceFirst(RegExp(r'^\s*hotel\s+', caseSensitive: false), '')
      .trim();
  return s.isEmpty ? 'R' : s[0].toUpperCase();
}

String peopleLabel(int n) => n == 1 ? '1 person' : '$n people';
