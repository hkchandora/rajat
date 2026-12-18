import 'package:flutter_test/flutter_test.dart';
import 'package:hotel_rajat/models/booking.dart';

void main() {
  final createdAt = DateTime(2026, 3, 10, 9);
  final updatedAt = DateTime(2026, 3, 11, 10, 30);

  Booking booking({
    PaymentMode? paymentMode,
    String? bookingMadeBy,
    List<BookingEdit> editHistory = const [],
  }) {
    return Booking(
      id: 'booking-1',
      idType: IdType.aadhaar,
      idNumber: '123456789012',
      names: const ['Guest Name'],
      address: 'Hotel Road',
      room: '101',
      people: 1,
      price: 2500,
      paymentMode: paymentMode,
      checkIn: DateTime(2026, 3, 12, 12),
      checkOut: DateTime(2026, 3, 13, 11),
      mobile: '9876543210',
      bookingDate: DateTime(2026, 3, 10),
      createdAt: createdAt,
      updatedAt: updatedAt,
      bookingMadeBy: bookingMadeBy,
      editHistory: editHistory,
    );
  }

  test('booking audit and payment fields survive JSON round trip', () {
    final original = booking(
      paymentMode: PaymentMode.cashAndOnline,
      bookingMadeBy: 'creator@example.com',
      editHistory: [
        BookingEdit(editedBy: 'editor@example.com', editedAt: updatedAt),
      ],
    );

    final json = original.toJson();
    final decoded = Booking.fromJson(json);

    expect(json['paymentMode'], 'cash + online');
    expect(decoded.paymentMode, PaymentMode.cashAndOnline);
    expect(decoded.bookingMadeBy, 'creator@example.com');
    expect(decoded.editHistory, hasLength(1));
    expect(decoded.editHistory.single.editedBy, 'editor@example.com');
    expect(decoded.editHistory.single.editedAt, updatedAt);
  });

  test('legacy booking JSON remains readable without new fields', () {
    final json = booking().toJson()
      ..remove('paymentMode')
      ..remove('bookingMadeBy')
      ..remove('editHistory');

    final decoded = Booking.fromJson(json);

    expect(decoded.paymentMode, isNull);
    expect(decoded.bookingMadeBy, isNull);
    expect(decoded.editHistory, isEmpty);
  });

  test('copyWith keeps payment and audit metadata', () {
    final original = booking(
      paymentMode: PaymentMode.online,
      bookingMadeBy: 'creator@example.com',
      editHistory: [
        BookingEdit(editedBy: 'editor@example.com', editedAt: updatedAt),
      ],
    );

    final updated = original.copyWith(cancelled: true);

    expect(updated.paymentMode, PaymentMode.online);
    expect(updated.bookingMadeBy, 'creator@example.com');
    expect(updated.editHistory, same(original.editHistory));
  });

  test('malformed edit history entries are ignored', () {
    final json = booking().toJson()
      ..['editHistory'] = [
        {'editedBy': '', 'editedAt': updatedAt.toIso8601String()},
        {'editedBy': 'editor@example.com', 'editedAt': 'not-a-date'},
        'invalid',
      ];

    final decoded = Booking.fromJson(json);

    expect(decoded.editHistory, isEmpty);
  });
}
