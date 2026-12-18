import 'dart:async';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/widgets.dart';

import '../models/booking.dart';
import '../models/hotel_settings.dart';

/// Holds all bookings and settings directly using Firebase Cloud Firestore.
class AppStore extends ChangeNotifier {
  FirebaseFirestore get _firestore => FirebaseFirestore.instance;

  final List<Booking> _bookings = [];
  HotelSettings _settings = HotelSettings.defaults;
  StreamSubscription? _bookingsSubscription;
  StreamSubscription? _settingsSubscription;

  List<Booking> get bookings => List.unmodifiable(_bookings);
  HotelSettings get settings => _settings;

  @override
  void dispose() {
    _bookingsSubscription?.cancel();
    _settingsSubscription?.cancel();
    super.dispose();
  }

  Future<void> load() async {
    try {
      // Listen to real-time updates for bookings collection from Firebase
      _bookingsSubscription?.cancel();
      _bookingsSubscription = _firestore
          .collection('bookings')
          .snapshots()
          .listen(
            (snapshot) {
              _bookings
                ..clear()
                ..addAll(
                  snapshot.docs.map(
                    (doc) =>
                        Booking.fromJson(Map<String, dynamic>.from(doc.data())),
                  ),
                );
              notifyListeners();
            },
            onError: (e) {
              debugPrint('Error listening to bookings: $e');
            },
          );

      // Listen to real-time updates for hotel settings from Firebase
      _settingsSubscription?.cancel();
      _settingsSubscription = _firestore
          .collection('settings')
          .doc('hotel')
          .snapshots()
          .listen(
            (doc) {
              if (doc.exists && doc.data() != null) {
                _settings = HotelSettings.fromJson(
                  Map<String, dynamic>.from(doc.data()!),
                );
                notifyListeners();
              }
            },
            onError: (e) {
              debugPrint('Error listening to settings: $e');
            },
          );

      // Initial fetch to populate data before UI initialization completes
      final bookingsSnapshot = await _firestore.collection('bookings').get();
      if (bookingsSnapshot.docs.isNotEmpty) {
        _bookings
          ..clear()
          ..addAll(
            bookingsSnapshot.docs.map(
              (doc) => Booking.fromJson(Map<String, dynamic>.from(doc.data())),
            ),
          );
      }

      final settingsDoc = await _firestore
          .collection('settings')
          .doc('hotel')
          .get();
      if (settingsDoc.exists && settingsDoc.data() != null) {
        _settings = HotelSettings.fromJson(
          Map<String, dynamic>.from(settingsDoc.data()!),
        );
      }
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading Firebase data: $e');
    }
  }

  Booking? byId(String id) {
    for (final b in _bookings) {
      if (b.id == id) return b;
    }
    return null;
  }

  String? get _currentUserEmail {
    try {
      final email = FirebaseAuth.instance.currentUser?.email?.trim();
      return email == null || email.isEmpty ? null : email;
    } catch (_) {
      return null;
    }
  }

  Future<void> saveBooking(Booking booking) async {
    final existingIndex = _bookings.indexWhere((b) => b.id == booking.id);
    final existing = existingIndex >= 0 ? _bookings[existingIndex] : null;
    final userEmail = _currentUserEmail;
    BookingEdit? newEdit;
    var bookingToSave = booking;

    if (existing == null) {
      if (booking.bookingMadeBy == null && userEmail != null) {
        bookingToSave = booking.copyWith(bookingMadeBy: userEmail);
      }
    } else {
      final editedAt = DateTime.now();
      if (userEmail != null) {
        newEdit = BookingEdit(editedBy: userEmail, editedAt: editedAt);
      }
      bookingToSave = booking.copyWith(
        bookingMadeBy: existing.bookingMadeBy,
        editHistory: [...existing.editHistory, ?newEdit],
        updatedAt: editedAt,
      );
    }

    if (existingIndex >= 0) {
      _bookings[existingIndex] = bookingToSave;
    } else {
      _bookings.add(bookingToSave);
    }
    notifyListeners();

    try {
      final data = bookingToSave.toJson();
      if (newEdit != null) {
        // Preserve audit entries if two staff members edit at the same time.
        data['editHistory'] = FieldValue.arrayUnion([newEdit.toJson()]);
      }
      final document = _firestore.collection('bookings').doc(bookingToSave.id);
      if (newEdit == null) {
        await document.set(data);
      } else {
        await document.set(data, SetOptions(merge: true));
      }
    } catch (e) {
      debugPrint('Error saving booking to Firebase: $e');
    }
  }

  Future<void> deleteBooking(String id) async {
    _bookings.removeWhere((b) => b.id == id);
    notifyListeners();

    try {
      await _firestore.collection('bookings').doc(id).delete();
    } catch (e) {
      debugPrint('Error deleting booking from Firebase: $e');
    }
  }

  Future<void> saveSettings(HotelSettings settings) async {
    _settings = settings;
    notifyListeners();

    try {
      await _firestore
          .collection('settings')
          .doc('hotel')
          .set(settings.toJson());
    } catch (e) {
      debugPrint('Error saving settings to Firebase: $e');
    }
  }

  /// Other active bookings for the same room whose times overlap.
  List<Booking> conflictsFor(Booking candidate, DateTime now) {
    return _bookings
        .where(
          (b) =>
              b.id != candidate.id &&
              !b.cancelled &&
              b.room == candidate.room &&
              b.statusAt(now) != BookingStatus.completed &&
              b.overlaps(candidate),
        )
        .toList();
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
