import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../data/app_store.dart';
import '../models/booking.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/layout.dart';
import '../utils/validators.dart';
import '../widgets/common.dart';
import 'booking_form_screen.dart';

/// Phone: bottom sheet. Computer: centred dialog.
Future<void> showBookingDetail(BuildContext context, String bookingId) async {
  if (isWide(context)) {
    await showDialog<void>(
      context: context,
      builder: (_) => Dialog(
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        child: ConstrainedBox(
          constraints: const BoxConstraints(maxWidth: 560),
          child: BookingDetail(
            bookingId: bookingId,
            hostContext: context,
            inDialog: true,
          ),
        ),
      ),
    );
  } else {
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (_) => BookingDetail(bookingId: bookingId, hostContext: context),
    );
  }
}

class BookingDetail extends StatelessWidget {
  const BookingDetail({
    super.key,
    required this.bookingId,
    required this.hostContext,
    this.inDialog = false,
  });

  final String bookingId;

  /// The screen that opened this sheet; used to open the edit form after
  /// the sheet closes.
  final BuildContext hostContext;
  final bool inDialog;

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final b = store.byId(bookingId);
    if (b == null) {
      return const SizedBox(
        height: 140,
        child: Center(child: Text('This booking was deleted.')),
      );
    }

    final c = HotelColors.of(context);
    final wide = isWide(context);
    final status = b.statusAt(DateTime.now());
    final nav = Navigator.of(context);
    final messenger = ScaffoldMessenger.of(context);

    Future<void> update(Booking updated, String message) async {
      nav.pop();
      await store.saveBooking(updated);
      showToast(messenger, message);
    }

    Widget row(String label, Widget value) {
      final labelText = Text(
        label,
        style: TextStyle(color: c.muted, fontSize: 14),
      );
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 7),
        child: wide
            ? Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(width: 140, child: labelText),
                  Expanded(child: value),
                ],
              )
            : Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [labelText, const SizedBox(height: 2), value],
              ),
      );
    }

    Text val(String s) => Text(
      s,
      style: const TextStyle(fontSize: 15, fontWeight: FontWeight.w500),
    );

    Widget editHistory() {
      if (b.editHistory.isEmpty) return val('No edits recorded');

      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (final edit in b.editHistory.reversed)
            Padding(
              padding: const EdgeInsets.only(bottom: 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  val(edit.editedBy),
                  const SizedBox(height: 2),
                  Text(
                    '${formatDate(edit.editedAt)}, ${formatTime(edit.editedAt)}',
                    style: TextStyle(color: c.muted, fontSize: 13),
                  ),
                ],
              ),
            ),
        ],
      );
    }

    final nights = b.nights;
    final rows = <Widget>[
      row('Guests', val(b.names.join('\n'))),
      row('No of people', val('${b.people}')),
      row('Check-in', val(formatDateTime(b.checkIn))),
      row('Check-out', val(formatDateTime(b.checkOut))),
      row(
        'Price',
        val(
          '${formatInr(b.price)}${nights > 0 ? '  for $nights night${nights > 1 ? 's' : ''}' : ''}',
        ),
      ),
      row('Payment mode', val(b.paymentMode?.label ?? 'Not recorded')),
      row('Booking date', val(formatDate(b.bookingDate))),
      row(
        'Mobile',
        InkWell(
          onTap: () async {
            try {
              await launchUrl(Uri(scheme: 'tel', path: b.mobile));
            } catch (_) {}
          },
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Icon(Icons.call_outlined, size: 18, color: c.accent),
              const SizedBox(width: 6),
              Text(
                b.mobile,
                style: TextStyle(
                  fontSize: 15,
                  fontWeight: FontWeight.w600,
                  color: c.accent,
                ),
              ),
            ],
          ),
        ),
      ),
      if (b.email != null && b.email!.isNotEmpty) row('Email', val(b.email!)),
      row('Address', val(b.address)),
      if (b.carNumber != null && b.carNumber!.isNotEmpty)
        row('Car number', val(b.carNumber!)),
      row('ID proof', val('${b.idType.label}: ${formatIdNumber(b)}')),
      row('Booking made by', val(b.bookingMadeBy ?? 'Not recorded')),
      row('Edit history', editHistory()),
    ];

    final actions = <Widget>[
      OutlinedButton(
        style: OutlinedButton.styleFrom(
          foregroundColor: c.danger,
          side: BorderSide(color: c.dangerSoft),
        ),
        onPressed: () async {
          final ok = await confirmAction(
            context,
            title: 'Delete booking?',
            message:
                'This removes ${b.mainName}’s booking for room ${b.room}. It can’t be undone.',
            confirmLabel: 'Delete',
            destructive: true,
          );
          if (!ok) return;
          nav.pop();
          await store.deleteBooking(b.id);
          showToast(messenger, 'Booking deleted');
        },
        child: const Text('Delete'),
      ),
      if (status == BookingStatus.prebooked)
        OutlinedButton(
          onPressed: () async {
            final ok = await confirmAction(
              context,
              title: 'Cancel this pre-booking?',
              message: 'Room ${b.room} will show as free for these dates.',
              confirmLabel: 'Cancel booking',
            );
            if (!ok) return;
            await update(
              b.copyWith(cancelled: true, updatedAt: DateTime.now()),
              'Booking cancelled',
            );
          },
          child: const Text('Cancel booking'),
        ),
      if (status == BookingStatus.cancelled)
        OutlinedButton(
          onPressed: () => update(
            b.copyWith(cancelled: false, updatedAt: DateTime.now()),
            'Booking restored',
          ),
          child: const Text('Restore'),
        ),
      if (status == BookingStatus.prebooked)
        OutlinedButton(
          onPressed: () => update(
            b.copyWith(checkIn: nowToMinute(), updatedAt: DateTime.now()),
            'Guest checked in',
          ),
          child: const Text('Check in now'),
        ),
      if (status == BookingStatus.staying)
        OutlinedButton(
          onPressed: () => update(
            b.copyWith(checkOut: nowToMinute(), updatedAt: DateTime.now()),
            'Guest checked out',
          ),
          child: const Text('Check out now'),
        ),
      FilledButton(
        onPressed: () {
          nav.pop();
          openBookingForm(hostContext, booking: b);
        },
        child: const Text('Edit'),
      ),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(
            20,
            inDialog ? 18 : 0,
            inDialog ? 8 : 20,
            12,
          ),
          child: Row(
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text('Room', style: TextStyle(color: c.muted, fontSize: 13)),
                  Text(
                    b.room,
                    style: const TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.w800,
                      height: 1,
                      letterSpacing: -0.5,
                    ),
                  ),
                ],
              ),
              const SizedBox(width: 18),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      b.mainName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                    const SizedBox(height: 6),
                    StatusBadge(status: status),
                  ],
                ),
              ),
              if (inDialog)
                IconButton(
                  tooltip: 'Close',
                  onPressed: () => nav.pop(),
                  icon: const Icon(Icons.close),
                ),
            ],
          ),
        ),
        const Divider(),
        Flexible(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 8, 20, 12),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: rows,
            ),
          ),
        ),
        const Divider(),
        SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(16, 12, 16, 12),
            child: Wrap(
              spacing: 8,
              runSpacing: 8,
              alignment: WrapAlignment.end,
              children: actions,
            ),
          ),
        ),
      ],
    );
  }
}
