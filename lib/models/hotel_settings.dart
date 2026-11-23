import 'package:flutter/material.dart' show TimeOfDay;

class HotelSettings {
  const HotelSettings({
    required this.name,
    required this.rooms,
    required this.checkInTime,
    required this.checkoutTime,
  });

  final String name;
  final List<String> rooms;

  /// Used to fill the check-in time on new bookings.
  final TimeOfDay checkInTime;

  /// Used to fill the check-out time on new bookings.
  final TimeOfDay checkoutTime;

  static const defaults = HotelSettings(
    name: 'Hotel Rajat',
    rooms: [
      // Ground floor
      '111', '112', '114', '115',
      // First floor
      '211', '212', '214', '215', '216', '217', '218', '219', '220',
      // Second floor
      '311', '312', '314', '315', '316', '317', '318', '319', '320',
    ],
    checkInTime: TimeOfDay(hour: 11, minute: 0),
    checkoutTime: TimeOfDay(hour: 10, minute: 0),
  );

  Map<String, dynamic> toJson() => {
        'name': name,
        'rooms': rooms,
        'checkInHour': checkInTime.hour,
        'checkInMinute': checkInTime.minute,
        'checkoutHour': checkoutTime.hour,
        'checkoutMinute': checkoutTime.minute,
      };

  factory HotelSettings.fromJson(Map<String, dynamic> j) {
    final rooms = ((j['rooms'] as List?) ?? const [])
        .map((e) => e.toString().trim())
        .where((s) => s.isNotEmpty)
        .toList();
    final name = (j['name'] ?? '').toString().trim();
    return HotelSettings(
      name: name.isEmpty ? defaults.name : name,
      rooms: rooms.isEmpty ? defaults.rooms : rooms,
      checkInTime: TimeOfDay(
        hour: (j['checkInHour'] as num?)?.toInt() ?? 11,
        minute: (j['checkInMinute'] as num?)?.toInt() ?? 0,
      ),
      checkoutTime: TimeOfDay(
        hour: (j['checkoutHour'] as num?)?.toInt() ?? 10,
        minute: (j['checkoutMinute'] as num?)?.toInt() ?? 0,
      ),
    );
  }
}
