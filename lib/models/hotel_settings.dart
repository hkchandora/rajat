import 'package:flutter/material.dart' show TimeOfDay;

class HotelSettings {
  const HotelSettings({
    required this.name,
    required this.rooms,
    required this.checkoutTime,
  });

  final String name;
  final List<String> rooms;

  /// Used to fill the check-out time on new bookings.
  final TimeOfDay checkoutTime;

  static const defaults = HotelSettings(
    name: 'Hotel Rajat',
    rooms: ['101', '102', '103', '104', '105', '201', '202', '203', '204', '205'],
    checkoutTime: TimeOfDay(hour: 11, minute: 0),
  );

  Map<String, dynamic> toJson() => {
        'name': name,
        'rooms': rooms,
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
      checkoutTime: TimeOfDay(
        hour: (j['checkoutHour'] as num?)?.toInt() ?? 11,
        minute: (j['checkoutMinute'] as num?)?.toInt() ?? 0,
      ),
    );
  }
}
