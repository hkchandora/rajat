import 'dart:convert';

import 'package:flutter/widgets.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/booking.dart';
import '../models/hotel_settings.dart';

/// Holds all bookings and settings and saves them on the device.
///
/// Every screen goes through this class, so to sync between phone and
/// computer later you only need to change load() and the save methods
/// (for example to Firebase Firestore). The screens stay the same.
class AppStore extends ChangeNotifier {
  static const _kBookings = 'hotel_rajat.bookings';
  static const _kSettings = 'hotel_rajat.settings';

  SharedPreferences? _prefs;
  final List<Booking> _bookings = [];
  HotelSettings _settings = HotelSettings.defaults;

  List<Booking> get bookings => List.unmodifiable(_bookings);
  HotelSettings get settings => _settings;

  Future<void> load() async {
    _prefs = await SharedPreferences.getInstance();

    final rawBookings = _prefs!.getString(_kBookings);
    if (rawBookings != null) {
      try {
        final list = jsonDecode(rawBookings) as List;
        _bookings
          ..clear()
          ..addAll(list.map(
            (e) => Booking.fromJson(Map<String, dynamic>.from(e as Map)),
          ));
      } catch (_) {
        // Unreadable data: start with an empty list rather than crash.
      }
    }

    final rawSettings = _prefs!.getString(_kSettings);
    if (rawSettings != null) {
      try {
        _settings = HotelSettings.fromJson(
          Map<String, dynamic>.from(jsonDecode(rawSettings) as Map),
        );
      } catch (_) {}
    }
  }

  Booking? byId(String id) {
    for (final b in _bookings) {
      if (b.id == id) return b;
    }
    return null;
  }

  Future<void> saveBooking(Booking booking) async {
    final i = _bookings.indexWhere((b) => b.id == booking.id);
    if (i >= 0) {
      _bookings[i] = booking;
    } else {
      _bookings.add(booking);
    }
    notifyListeners();
    await _persistBookings();
  }

  Future<void> deleteBooking(String id) async {
    _bookings.removeWhere((b) => b.id == id);
    notifyListeners();
    await _persistBookings();
  }

  Future<void> saveSettings(HotelSettings settings) async {
    _settings = settings;
    notifyListeners();
    await _prefs?.setString(_kSettings, jsonEncode(settings.toJson()));
  }

  /// Other active bookings for the same room whose times overlap.
  List<Booking> conflictsFor(Booking candidate, DateTime now) {
    return _bookings
        .where((b) =>
            b.id != candidate.id &&
            !b.cancelled &&
            b.room == candidate.room &&
            b.statusAt(now) != BookingStatus.completed &&
            b.overlaps(candidate))
        .toList();
  }

  Future<void> _persistBookings() async {
    await _prefs?.setString(
      _kBookings,
      jsonEncode(_bookings.map((b) => b.toJson()).toList()),
    );
  }
}

/// Makes the store available to every widget below it.
class StoreScope extends InheritedNotifier<AppStore> {
  const StoreScope({super.key, required AppStore store, required super.child})
      : super(notifier: store);

  /// Use in build methods: the widget rebuilds when bookings change.
  static AppStore of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<StoreScope>()!.notifier!;

  /// Use in callbacks and initState: no rebuild subscription.
  static AppStore read(BuildContext context) =>
      context.getInheritedWidgetOfExactType<StoreScope>()!.notifier!;
}
