import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:hotel_rajat/data/app_store.dart';
import 'package:hotel_rajat/main.dart';

void main() {
  testWidgets('App opens on login screen and redirects to home on sign in',
      (tester) async {
    tester.view.physicalSize = const Size(1170, 2532); // iPhone-sized
    tester.view.devicePixelRatio = 3.0;
    addTearDown(tester.view.reset);

    SharedPreferences.setMockInitialValues({});
    final store = AppStore();
    await store.load();

    await tester.pumpWidget(HotelRajatApp(store: store));
    await tester.pumpAndSettle();

    // Verify initial LoginScreen elements
    expect(find.text('Welcome back'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);

    // Tap Sign in button
    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    // Verify home screen is shown
    expect(find.text('Hotel Rajat'), findsOneWidget);
    expect(find.text('Rooms right now'), findsOneWidget);
    expect(find.text('101'), findsOneWidget);

    // Dispose the tree so the one-minute refresh timer is cancelled.
    await tester.pumpWidget(const SizedBox());
  });
}
