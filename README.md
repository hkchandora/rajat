# Hotel Rajat – Front Desk (Flutter)

One codebase for Android, iOS and Web. On a phone it shows bottom tabs, a
floating + button and full-screen forms; on a computer or tablet (760 px and
wider) it shows a side menu, a "New booking" button and dialog forms.

## Setup

Needs Flutter 3.35 or newer (`flutter --version`).

```bash
flutter create hotel_rajat
cd hotel_rajat
```

Then copy these into the new project, replacing what's there:

- `pubspec.yaml`
- the whole `lib/` folder
- `test/widget_test.dart`

```bash
flutter pub get
flutter run            # phone or emulator
flutter run -d chrome  # web
```

Build for release:

```bash
flutter build apk --release      # Android
flutter build web --release      # Web (upload build/web to any host)
flutter build ipa                # iOS (needs a Mac)
```

## Folder structure

```
lib/
  main.dart                     App start, theme, store
  models/
    booking.dart                Booking fields, status (Staying / Pre-booked / ...)
    hotel_settings.dart         Hotel name, room numbers, default check-out time
  data/
    app_store.dart              Loads/saves bookings (only file to change for cloud sync)
  screens/
    home_shell.dart             Responsive layout: bottom tabs (phone) or side rail (web)
    rooms_screen.dart           Room key-tags, today's stats, arrivals and departures
    bookings_screen.dart        Search by name or mobile, status filters
    booking_form_screen.dart    New / edit booking with all fields and checks
    booking_detail.dart         Booking details, check in/out, cancel, delete, call guest
    settings_screen.dart        Hotel name, rooms, default check-out time
  theme/app_theme.dart          Colours for light and dark mode
  utils/                        Formatting (₹, dates), validation, layout breakpoint
  widgets/                      Room tile, booking card, shared widgets
```

## Where data is saved

Bookings are saved on the device with `shared_preferences` (browser storage
on web). Data on the phone and data in the browser are separate.

To share the same bookings between your phone, the web app and staff, move
storage to a cloud database such as Firebase Firestore. Only
`lib/data/app_store.dart` needs to change; the screens stay the same.
