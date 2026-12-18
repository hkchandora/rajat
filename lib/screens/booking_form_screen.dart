import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../data/app_store.dart';
import '../models/booking.dart';
import '../models/hotel_settings.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/layout.dart';
import '../utils/validators.dart';
import '../widgets/common.dart';

/// Phone: full-screen page. Computer: large dialog.
Future<void> openBookingForm(
  BuildContext context, {
  Booking? booking,
  String? presetRoom,
}) async {
  final form = BookingFormScreen(booking: booking, presetRoom: presetRoom);
  if (!isWide(context)) {
    await Navigator.of(context).push<void>(
      MaterialPageRoute(fullscreenDialog: true, builder: (_) => form),
    );
    return;
  }
  final size = MediaQuery.sizeOf(context);
  await showDialog<void>(
    context: context,
    builder: (_) => Dialog(
      insetPadding: const EdgeInsets.all(24),
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: 760,
          maxHeight: math.min(size.height - 48, 900),
        ),
        child: form,
      ),
    ),
  );
}

class BookingFormScreen extends StatefulWidget {
  const BookingFormScreen({super.key, this.booking, this.presetRoom});

  /// null = new booking.
  final Booking? booking;
  final String? presetRoom;

  @override
  State<BookingFormScreen> createState() => _BookingFormScreenState();
}

class _BookingFormScreenState extends State<BookingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final String _id;
  late final HotelSettings _settings;

  String? _room;
  late DateTime _bookingDate;
  late DateTime _checkIn;
  late DateTime _checkOut;
  IdType _idType = IdType.aadhaar;
  PaymentMode? _paymentMode;

  final _people = TextEditingController();
  final _price = TextEditingController();
  final _mobile = TextEditingController();
  final _email = TextEditingController();
  final _address = TextEditingController();
  final _car = TextEditingController();
  final _idNumber = TextEditingController();
  final List<TextEditingController> _guests = [];

  bool _peopleTouched = false;
  bool _submitted = false;
  bool _saving = false;

  bool get _isEdit => widget.booking != null;

  @override
  void initState() {
    super.initState();
    _settings = StoreScope.read(context).settings;
    final b = widget.booking;
    _id = b?.id ?? newBookingId();

    if (b != null) {
      _room = b.room;
      _bookingDate = b.bookingDate;
      _checkIn = b.checkIn;
      _checkOut = b.checkOut;
      _idType = b.idType;
      _paymentMode = b.paymentMode;
      _people.text = '${b.people}';
      _peopleTouched = true;
      _price.text = b.price == b.price.roundToDouble()
          ? b.price.toInt().toString()
          : b.price.toString();
      _mobile.text = b.mobile;
      _email.text = b.email ?? '';
      _address.text = b.address;
      _car.text = b.carNumber ?? '';
      _idNumber.text = b.idNumber;
      for (final n in (b.names.isEmpty ? const [''] : b.names)) {
        _guests.add(TextEditingController(text: n));
      }
    } else {
      final now = nowToMinute();
      _room = widget.presetRoom;
      _bookingDate = DateTime(now.year, now.month, now.day);
      _checkIn = _defaultCheckinFor(now);
      _checkOut = _defaultCheckoutAfter(_checkIn);
      _people.text = '1';
      _guests.add(TextEditingController());
    }
  }

  @override
  void dispose() {
    for (final c in [
      _people,
      _price,
      _mobile,
      _email,
      _address,
      _car,
      _idNumber,
      ..._guests,
    ]) {
      c.dispose();
    }
    super.dispose();
  }

  DateTime _defaultCheckinFor(DateTime date) {
    final t = _settings.checkInTime;
    return DateTime(date.year, date.month, date.day, t.hour, t.minute);
  }

  DateTime _defaultCheckoutAfter(DateTime checkIn) {
    final t = _settings.checkoutTime;
    return DateTime(
      checkIn.year,
      checkIn.month,
      checkIn.day + 1,
      t.hour,
      t.minute,
    );
  }

  int get _namedCount => _guests.where((c) => c.text.trim().isNotEmpty).length;

  void _addGuest() {
    setState(() => _guests.add(TextEditingController()));
    _syncPeople();
  }

  void _removeGuest(int i) {
    final c = _guests.removeAt(i);
    setState(() {});
    WidgetsBinding.instance.addPostFrameCallback((_) => c.dispose());
    _syncPeople();
  }

  /// Keeps "No of people" in step with the guest rows unless it was
  /// changed by hand (it never drops below the number of guest rows).
  void _syncPeople() {
    final count = math.max(1, _guests.length);
    final current = int.tryParse(_people.text) ?? 0;
    if ((!_peopleTouched || current < count) && current != count) {
      _people.text = '$count';
    }
  }

  Booking _draft() {
    final now = DateTime.now();
    final email = _email.text.trim();
    final car = _car.text.trim().toUpperCase();
    return Booking(
      id: _id,
      idType: _idType,
      idNumber: cleanId(_idNumber.text),
      names: _guests
          .map((c) => c.text.trim())
          .where((s) => s.isNotEmpty)
          .toList(),
      address: _address.text.trim(),
      room: _room ?? '',
      people: int.tryParse(_people.text) ?? 0,
      price: double.tryParse(_price.text) ?? 0,
      paymentMode: _paymentMode,
      checkIn: _checkIn,
      checkOut: _checkOut,
      mobile: cleanMobile(_mobile.text),
      email: email.isEmpty ? null : email,
      carNumber: car.isEmpty ? null : car,
      bookingDate: _bookingDate,
      cancelled: widget.booking?.cancelled ?? false,
      createdAt: widget.booking?.createdAt ?? now,
      updatedAt: now,
      bookingMadeBy: widget.booking?.bookingMadeBy,
      editHistory: widget.booking?.editHistory ?? const [],
    );
  }

  Future<DateTime?> _pickDateTime(DateTime initial) async {
    final date = await showDatePicker(
      context: context,
      initialDate: initial,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (date == null || !mounted) return null;
    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(initial),
    );
    if (time == null) return null;
    return DateTime(date.year, date.month, date.day, time.hour, time.minute);
  }

  Future<void> _pickBookingDate() async {
    final d = await showDatePicker(
      context: context,
      initialDate: _bookingDate,
      firstDate: DateTime(2020),
      lastDate: DateTime(2100),
    );
    if (d != null && mounted) setState(() => _bookingDate = d);
  }

  Future<void> _pickCheckIn() async {
    final v = await _pickDateTime(_checkIn);
    if (v == null || !mounted) return;
    setState(() {
      _checkIn = v;
      if (!_checkOut.isAfter(_checkIn)) {
        _checkOut = _defaultCheckoutAfter(_checkIn);
      }
    });
  }

  Future<void> _pickCheckOut() async {
    final v = await _pickDateTime(_checkOut);
    if (v != null && mounted) setState(() => _checkOut = v);
  }

  Future<void> _save() async {
    setState(() => _submitted = true);
    final formOk = _formKey.currentState!.validate();
    final datesOk = _checkOut.isAfter(_checkIn);
    final messenger = ScaffoldMessenger.of(context);
    if (!formOk || !datesOk) {
      showToast(messenger, 'Fix the highlighted fields to save.');
      return;
    }

    final store = StoreScope.read(context);
    final nav = Navigator.of(context);
    final draft = _draft();
    if (store.conflictsFor(draft, DateTime.now()).isNotEmpty) {
      final ok = await confirmAction(
        context,
        title: 'Room already booked',
        message:
            'Room ${draft.room} is already booked for part of this time. Save anyway?',
        confirmLabel: 'Save anyway',
      );
      if (!ok || !mounted) return;
    }

    setState(() => _saving = true);
    try {
      await store.saveBooking(draft);
      nav.pop();
      final prebook = draft.statusAt(DateTime.now()) == BookingStatus.prebooked;
      showToast(
        messenger,
        _isEdit
            ? 'Booking updated'
            : (prebook ? 'Pre-booking saved' : 'Booking saved'),
      );
    } catch (_) {
      if (mounted) setState(() => _saving = false);
      showToast(messenger, 'The booking wasn’t saved. Try again.');
    }
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final c = HotelColors.of(context);
    final now = DateTime.now();
    final draft = _draft();
    final datesValid = _checkOut.isAfter(_checkIn);
    final clashes = (_room != null && datesValid)
        ? store.conflictsFor(draft, now)
        : const <Booking>[];
    final isPrebook = _checkIn.isAfter(now.add(const Duration(minutes: 5)));
    final nights = nightsBetween(_checkIn, _checkOut);
    final price = double.tryParse(_price.text);
    final rooms = [
      ..._settings.rooms,
      if (_room != null && !_settings.rooms.contains(_room)) _room!,
    ];

    return Scaffold(
      appBar: AppBar(
        automaticallyImplyLeading: false,
        leading: IconButton(
          tooltip: 'Close',
          icon: const Icon(Icons.close),
          onPressed: () => Navigator.pop(context),
        ),
        title: Text(
          _isEdit
              ? 'Edit booking – Room ${widget.booking!.room}'
              : 'New booking',
        ),
      ),
      body: Form(
        key: _formKey,
        autovalidateMode: _submitted
            ? AutovalidateMode.onUserInteraction
            : AutovalidateMode.disabled,
        child: ListView(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 24),
          children: [
            _KindNote(isPrebook: isPrebook, checkIn: _checkIn),
            const SizedBox(height: 22),

            const _SectionTitle('Stay'),
            ResponsiveGrid(
              minItemWidth: 260,
              maxColumns: 2,
              gap: 14,
              children: [
                DropdownButtonFormField<String>(
                  initialValue: _room,
                  isExpanded: true,
                  decoration: const InputDecoration(labelText: 'Room no *'),
                  items: [
                    for (final r in rooms)
                      DropdownMenuItem(value: r, child: Text(r)),
                  ],
                  onChanged: (v) => setState(() => _room = v),
                  validator: (v) => v == null ? 'Choose a room.' : null,
                ),
                _PickerField(
                  label: 'Booking date *',
                  value: formatDate(_bookingDate),
                  icon: Icons.event_outlined,
                  onTap: _pickBookingDate,
                ),
                _PickerField(
                  label: 'Check-in time *',
                  value: formatDateTime(_checkIn),
                  icon: Icons.login,
                  onTap: _pickCheckIn,
                ),
                _PickerField(
                  label: 'Check-out time *',
                  value: formatDateTime(_checkOut),
                  icon: Icons.logout,
                  onTap: _pickCheckOut,
                  errorText: _submitted && !datesValid
                      ? 'Check-out must be after check-in.'
                      : null,
                ),
                TextFormField(
                  controller: _people,
                  keyboardType: TextInputType.number,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'No of people *',
                  ),
                  onChanged: (_) => _peopleTouched = true,
                  validator: (v) {
                    final n = int.tryParse(v ?? '') ?? 0;
                    if (n < 1) return 'Enter at least 1 person.';
                    if (n < _namedCount) {
                      return 'You’ve added $_namedCount names.';
                    }
                    return null;
                  },
                ),
                TextFormField(
                  controller: _price,
                  keyboardType: const TextInputType.numberWithOptions(
                    decimal: true,
                  ),
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(
                      RegExp(r'^\d*\.?\d{0,2}'),
                    ),
                  ],
                  decoration: InputDecoration(
                    labelText: 'Price (₹) *',
                    hintText: 'Total for the stay',
                    helperText: nights == 0
                        ? null
                        : '$nights night${nights > 1 ? 's' : ''}'
                              '${price != null && price > 0 ? ' · ${formatInr(price / nights)} per night' : ''}',
                  ),
                  onChanged: (_) => setState(() {}),
                  validator: (v) => double.tryParse(v ?? '') == null
                      ? 'Enter the price.'
                      : null,
                ),
                DropdownButtonFormField<PaymentMode>(
                  initialValue: _paymentMode,
                  isExpanded: true,
                  decoration: const InputDecoration(
                    labelText: 'Payment mode *',
                  ),
                  items: [
                    for (final mode in PaymentMode.values)
                      DropdownMenuItem(value: mode, child: Text(mode.label)),
                  ],
                  onChanged: (mode) => setState(() => _paymentMode = mode),
                  validator: (mode) =>
                      mode == null ? 'Choose a payment mode.' : null,
                ),
              ],
            ),
            if (clashes.isNotEmpty) ...[
              const SizedBox(height: 12),
              Container(
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: c.brassSoft,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(Icons.warning_amber_rounded, color: c.brass, size: 20),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'Room $_room is already booked for part of this time: '
                        '${clashes.map((b) => '${b.mainName} (${formatDateTime(b.checkIn)} → ${formatDateTime(b.checkOut)})').join('; ')}.',
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 26),

            const _SectionTitle('Guests'),
            for (var i = 0; i < _guests.length; i++)
              Padding(
                key: ObjectKey(_guests[i]),
                padding: const EdgeInsets.only(bottom: 10),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: TextFormField(
                        controller: _guests[i],
                        textCapitalization: TextCapitalization.words,
                        decoration: InputDecoration(
                          labelText: i == 0
                              ? 'Main guest name *'
                              : 'Guest ${i + 1} name',
                        ),
                        validator: i == 0
                            ? (_) => _namedCount == 0
                                  ? 'Enter at least the main guest’s name.'
                                  : null
                            : null,
                      ),
                    ),
                    if (i > 0)
                      Padding(
                        padding: const EdgeInsets.only(left: 4, top: 4),
                        child: IconButton(
                          tooltip: 'Remove guest',
                          onPressed: () => _removeGuest(i),
                          icon: const Icon(Icons.remove_circle_outline),
                        ),
                      ),
                  ],
                ),
              ),
            Align(
              alignment: Alignment.centerLeft,
              child: TextButton.icon(
                onPressed: _addGuest,
                icon: const Icon(Icons.person_add_alt_1_outlined),
                label: const Text('Add another guest'),
              ),
            ),
            const SizedBox(height: 10),
            ResponsiveGrid(
              minItemWidth: 260,
              maxColumns: 2,
              gap: 14,
              children: [
                TextFormField(
                  controller: _mobile,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9+\s-]')),
                    LengthLimitingTextInputFormatter(14),
                  ],
                  decoration: const InputDecoration(
                    labelText: 'Mobile no *',
                    hintText: '10-digit number',
                  ),
                  validator: validateMobile,
                ),
                TextFormField(
                  controller: _email,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    hintText: 'Optional',
                  ),
                  validator: validateEmail,
                ),
              ],
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _address,
              minLines: 2,
              maxLines: 4,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Address *',
                alignLabelWithHint: true,
              ),
              validator: (v) => requiredText(v, 'Enter the guest’s address.'),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _car,
              textCapitalization: TextCapitalization.characters,
              decoration: const InputDecoration(
                labelText: 'Car number',
                hintText: 'e.g. MH 01 AB 1234',
              ),
            ),
            const SizedBox(height: 26),

            const _SectionTitle('ID proof'),
            SegmentedButton<IdType>(
              showSelectedIcon: false,
              segments: [
                for (final t in IdType.values)
                  ButtonSegment(value: t, label: Text(t.label)),
              ],
              selected: {_idType},
              onSelectionChanged: (s) => setState(() => _idType = s.first),
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _idNumber,
              textCapitalization: TextCapitalization.characters,
              keyboardType: _idType == IdType.aadhaar
                  ? TextInputType.number
                  : TextInputType.text,
              decoration: InputDecoration(
                labelText: '${_idType.label} number *',
              ),
              validator: (v) => validateIdNumber(v, _idType),
            ),
          ],
        ),
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surface,
          border: Border(top: BorderSide(color: c.line)),
        ),
        child: SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: _saving ? null : () => Navigator.pop(context),
                    child: const Text('Cancel'),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  flex: 2,
                  child: FilledButton(
                    onPressed: _saving ? null : _save,
                    child: Text(_isEdit ? 'Save changes' : 'Save booking'),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _SectionTitle extends StatelessWidget {
  const _SectionTitle(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 12),
    child: Text(
      text,
      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
    ),
  );
}

class _KindNote extends StatelessWidget {
  const _KindNote({required this.isPrebook, required this.checkIn});

  final bool isPrebook;
  final DateTime checkIn;

  @override
  Widget build(BuildContext context) {
    final c = HotelColors.of(context);
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: isPrebook ? c.brassSoft : c.accentSoft,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text.rich(
        TextSpan(
          children: [
            TextSpan(
              text: isPrebook ? 'Pre-booking. ' : 'Checking in now. ',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: isPrebook ? c.brass : c.accent,
              ),
            ),
            TextSpan(
              text: isPrebook
                  ? 'The room shows as reserved until the guest arrives on ${formatDateTime(checkIn)}.'
                  : 'To pre-book, set a future check-in time.',
            ),
          ],
        ),
      ),
    );
  }
}

/// A field that opens a date/time picker when tapped.
class _PickerField extends StatelessWidget {
  const _PickerField({
    required this.label,
    required this.value,
    required this.icon,
    required this.onTap,
    this.errorText,
  });

  final String label;
  final String value;
  final IconData icon;
  final VoidCallback onTap;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: InputDecorator(
        decoration: InputDecoration(
          labelText: label,
          errorText: errorText,
          suffixIcon: Icon(icon),
        ),
        child: Text(value, style: const TextStyle(fontSize: 16)),
      ),
    );
  }
}
