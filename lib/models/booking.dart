import '../utils/formatters.dart';

enum IdType {
  aadhaar('Aadhaar'),
  licence('Licence'),
  passport('Passport');

  const IdType(this.label);
  final String label;
}

enum BookingStatus {
  staying('Staying'),
  prebooked('Pre-booked'),
  completed('Checked out'),
  cancelled('Cancelled');

  const BookingStatus(this.label);
  final String label;
}

class Booking {
  const Booking({
    required this.id,
    required this.idType,
    required this.idNumber,
    required this.names,
    required this.address,
    required this.room,
    required this.people,
    required this.price,
    required this.checkIn,
    required this.checkOut,
    required this.mobile,
    required this.bookingDate,
    required this.createdAt,
    required this.updatedAt,
    this.email,
    this.carNumber,
    this.cancelled = false,
  });

  final String id;
  final IdType idType;
  final String idNumber;

  /// Everyone staying in the room. The first name is the main guest.
  final List<String> names;
  final String address;
  final String room;
  final int people;

  /// Total price for the stay, in rupees.
  final double price;
  final DateTime checkIn;
  final DateTime checkOut;
  final String mobile;
  final String? email;
  final String? carNumber;
  final DateTime bookingDate;
  final bool cancelled;
  final DateTime createdAt;
  final DateTime updatedAt;

  String get mainName => names.isNotEmpty ? names.first : 'Guest';
  List<String> get otherNames => names.length > 1 ? names.sublist(1) : const [];
  int get nights => nightsBetween(checkIn, checkOut);

  /// Status is worked out from the times, so a pre-booking turns into
  /// "Staying" on its own once the check-in time arrives.
  BookingStatus statusAt(DateTime now) {
    if (cancelled) return BookingStatus.cancelled;
    if (!now.isBefore(checkOut)) return BookingStatus.completed;
    if (!now.isBefore(checkIn)) return BookingStatus.staying;
    return BookingStatus.prebooked;
  }

  bool overlaps(Booking other) =>
      checkIn.isBefore(other.checkOut) && other.checkIn.isBefore(checkOut);

  Booking copyWith({
    DateTime? checkIn,
    DateTime? checkOut,
    bool? cancelled,
    DateTime? updatedAt,
  }) {
    return Booking(
      id: id,
      idType: idType,
      idNumber: idNumber,
      names: names,
      address: address,
      room: room,
      people: people,
      price: price,
      checkIn: checkIn ?? this.checkIn,
      checkOut: checkOut ?? this.checkOut,
      mobile: mobile,
      email: email,
      carNumber: carNumber,
      bookingDate: bookingDate,
      cancelled: cancelled ?? this.cancelled,
      createdAt: createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'idType': idType.name,
        'idNumber': idNumber,
        'names': names,
        'address': address,
        'room': room,
        'people': people,
        'price': price,
        'checkIn': checkIn.toIso8601String(),
        'checkOut': checkOut.toIso8601String(),
        'mobile': mobile,
        'email': email,
        'carNumber': carNumber,
        'bookingDate': bookingDate.toIso8601String(),
        'cancelled': cancelled,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory Booking.fromJson(Map<String, dynamic> j) {
    DateTime date(String key) =>
        DateTime.tryParse((j[key] ?? '').toString()) ?? DateTime.now();
    return Booking(
      id: j['id'].toString(),
      idType: IdType.values.firstWhere(
        (t) => t.name == j['idType'],
        orElse: () => IdType.aadhaar,
      ),
      idNumber: (j['idNumber'] ?? '').toString(),
      names: ((j['names'] as List?) ?? const [])
          .map((e) => e.toString())
          .toList(),
      address: (j['address'] ?? '').toString(),
      room: (j['room'] ?? '').toString(),
      people: (j['people'] as num?)?.toInt() ?? 1,
      price: (j['price'] as num?)?.toDouble() ?? 0,
      checkIn: date('checkIn'),
      checkOut: date('checkOut'),
      mobile: (j['mobile'] ?? '').toString(),
      email: j['email'] as String?,
      carNumber: j['carNumber'] as String?,
      bookingDate: date('bookingDate'),
      cancelled: (j['cancelled'] as bool?) ?? false,
      createdAt: date('createdAt'),
      updatedAt: date('updatedAt'),
    );
  }
}
