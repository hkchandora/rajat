import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../data/app_store.dart';
import '../models/hotel_settings.dart';
import '../theme/app_theme.dart';
import '../widgets/common.dart';
import 'login_screen.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  final _name = TextEditingController();
  final _rooms = TextEditingController();
  TimeOfDay _checkin = HotelSettings.defaults.checkInTime;
  TimeOfDay _checkout = HotelSettings.defaults.checkoutTime;
  String? _roomsError;
  bool _ready = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_ready) return;
    final s = StoreScope.read(context).settings;
    _name.text = s.name;
    _rooms.text = s.rooms.join(', ');
    _checkin = s.checkInTime;
    _checkout = s.checkoutTime;
    _ready = true;
  }

  @override
  void dispose() {
    _name.dispose();
    _rooms.dispose();
    super.dispose();
  }

  Future<void> _pickCheckin() async {
    final t = await showTimePicker(context: context, initialTime: _checkin);
    if (t != null && mounted) setState(() => _checkin = t);
  }

  Future<void> _pickCheckout() async {
    final t = await showTimePicker(context: context, initialTime: _checkout);
    if (t != null && mounted) setState(() => _checkout = t);
  }

  Future<void> _save() async {
    final rooms = _rooms.text
        .split(RegExp(r'[,\n]'))
        .map((s) => s.trim())
        .where((s) => s.isNotEmpty)
        .toSet() // removes duplicates, keeps order
        .toList();
    if (rooms.isEmpty) {
      setState(() => _roomsError = 'Add at least one room number.');
      return;
    }
    setState(() => _roomsError = null);
    final messenger = ScaffoldMessenger.of(context);
    FocusScope.of(context).unfocus();
    final name = _name.text.trim();
    await StoreScope.read(context).saveSettings(HotelSettings(
      name: name.isEmpty ? HotelSettings.defaults.name : name,
      rooms: rooms,
      checkInTime: _checkin,
      checkoutTime: _checkout,
    ));
    showToast(messenger, 'Settings saved');
  }

  @override
  Widget build(BuildContext context) {
    final c = HotelColors.of(context);
    final hint = TextStyle(color: c.muted, fontSize: 14);

    Widget section(String title, String help, Widget child) => Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
                const SizedBox(height: 4),
                Text(help, style: hint),
                const SizedBox(height: 12),
                child,
              ],
            ),
          ),
        );

    return PageFrame(
      maxWidth: 680,
      children: [
        section(
          'Hotel name',
          'Shown at the top of the app.',
          TextField(controller: _name, maxLength: 60, textCapitalization: TextCapitalization.words),
        ),
        const SizedBox(height: 14),
        section(
          'Room numbers',
          'Separate with commas. Rooms are grouped by floor using the first digit (101, 102 → floor 1).',
          TextField(
            controller: _rooms,
            minLines: 2,
            maxLines: 5,
            keyboardType: TextInputType.multiline,
            decoration: InputDecoration(errorText: _roomsError),
          ),
        ),
        const SizedBox(height: 14),
        section(
          'Default check-in time',
          'Used to fill the check-in time on new bookings.',
          OutlinedButton.icon(
            onPressed: _pickCheckin,
            icon: const Icon(Icons.schedule),
            label: Text(_checkin.format(context)),
          ),
        ),
        const SizedBox(height: 14),
        section(
          'Default check-out time',
          'Used to fill the check-out time on new bookings.',
          OutlinedButton.icon(
            onPressed: _pickCheckout,
            icon: const Icon(Icons.schedule),
            label: Text(_checkout.format(context)),
          ),
        ),
        const SizedBox(height: 14),
        Text(
          'Bookings are saved in Cloud Firestore.',
          style: hint,
        ),
        const SizedBox(height: 18),
        FilledButton(onPressed: _save, child: const Text('Save settings')),
        const SizedBox(height: 14),
        OutlinedButton.icon(
          onPressed: () async {
            try {
              await FirebaseAuth.instance.signOut();
            } catch (_) {}
            if (context.mounted) {
              Navigator.of(context).pushAndRemoveUntil(
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            }
          },
          icon: const Icon(Icons.logout),
          label: const Text('Sign out'),
        ),
      ],
    );
  }
}
