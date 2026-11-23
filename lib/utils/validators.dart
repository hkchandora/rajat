import '../models/booking.dart';

/// Removes spaces, dashes and a leading +91 or 0.
String cleanMobile(String v) => v
    .replaceAll(RegExp(r'[\s-]'), '')
    .replaceFirst(RegExp(r'^(\+91|0)'), '');

String cleanId(String v) => v.replaceAll(RegExp(r'[\s-]'), '').toUpperCase();

String? requiredText(String? v, String message) =>
    (v == null || v.trim().isEmpty) ? message : null;

String? validateMobile(String? v) {
  final m = cleanMobile(v ?? '');
  if (m.isEmpty) return 'Enter a mobile number.';
  if (!RegExp(r'^\d{10}$').hasMatch(m)) return 'Enter a 10-digit mobile number.';
  return null;
}

String? validateEmail(String? v) {
  final e = (v ?? '').trim();
  if (e.isEmpty) return null; // Email is optional.
  return RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]+$').hasMatch(e)
      ? null
      : 'Check the email address.';
}

String? validateIdNumber(String? v, IdType type) {
  final id = cleanId(v ?? '');
  if (id.isEmpty) return 'Enter the ID number.';
  switch (type) {
    case IdType.aadhaar:
      if (!RegExp(r'^\d{12}$').hasMatch(id)) {
        return 'Aadhaar numbers have 12 digits.';
      }
    case IdType.passport:
      if (!RegExp(r'^[A-Z][0-9]{7}$').hasMatch(id)) {
        return 'Indian passports look like A1234567.';
      }
    case IdType.licence:
      if (id.length < 8) return 'Check the licence number.';
  }
  return null;
}

/// Shows Aadhaar as 1234 5678 9012 for easier reading.
String formatIdNumber(Booking b) {
  final id = b.idNumber;
  if (b.idType == IdType.aadhaar && id.length == 12) {
    return '${id.substring(0, 4)} ${id.substring(4, 8)} ${id.substring(8)}';
  }
  return id;
}
