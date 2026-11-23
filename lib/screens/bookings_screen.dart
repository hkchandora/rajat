import 'package:flutter/material.dart';

import '../data/app_store.dart';
import '../models/booking.dart';
import '../theme/app_theme.dart';
import '../utils/layout.dart';
import '../widgets/booking_card.dart';
import '../widgets/common.dart';
import 'booking_detail.dart';

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  final _search = TextEditingController();
  String _query = '';
  BookingStatus? _filter; // null = all

  static const _order = {
    BookingStatus.staying: 0,
    BookingStatus.prebooked: 1,
    BookingStatus.completed: 2,
    BookingStatus.cancelled: 3,
  };

  static const _filters = <(BookingStatus?, String)>[
    (null, 'All'),
    (BookingStatus.staying, 'Staying'),
    (BookingStatus.prebooked, 'Pre-booked'),
    (BookingStatus.completed, 'Checked out'),
    (BookingStatus.cancelled, 'Cancelled'),
  ];

  @override
  void dispose() {
    _search.dispose();
    super.dispose();
  }

  /// Matches any guest name, or the mobile number when 3+ digits are typed.
  bool _matches(Booking b, String q) {
    if (q.isEmpty) return true;
    final digits = q.replaceAll(RegExp(r'\D'), '');
    if (digits.length >= 3 && b.mobile.contains(digits)) return true;
    final t = q.toLowerCase();
    return b.names.any((n) => n.toLowerCase().contains(t));
  }

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final c = HotelColors.of(context);
    final wide = isWide(context);
    final now = DateTime.now();
    final h = wide ? 24.0 : 16.0;

    final list = store.bookings
        .where((b) => _matches(b, _query.trim()))
        .where((b) => _filter == null || b.statusAt(now) == _filter)
        .toList()
      ..sort((a, b) {
        final sa = a.statusAt(now), sb = b.statusAt(now);
        if (sa != sb) return _order[sa]!.compareTo(_order[sb]!);
        // Upcoming arrivals soonest first; everything else newest first.
        if (sa == BookingStatus.prebooked) return a.checkIn.compareTo(b.checkIn);
        return b.checkIn.compareTo(a.checkIn);
      });

    Widget body;
    if (store.bookings.isEmpty) {
      body = EmptyState(
        title: 'No bookings yet',
        message: wide
            ? 'Add your first guest with “New booking”.'
            : 'Tap + to add your first guest.',
      );
    } else if (list.isEmpty) {
      body = const EmptyState(
        title: 'No bookings match',
        message: 'Try part of the guest’s name, or at least 3 digits of the mobile number.',
      );
    } else {
      body = ListView.separated(
        padding: EdgeInsets.fromLTRB(h, 4, h, wide ? 32 : 120),
        itemCount: list.length,
        separatorBuilder: (_, _) => const SizedBox(height: 10),
        itemBuilder: (_, i) => BookingCard(
          booking: list[i],
          onTap: () => showBookingDetail(context, list[i].id),
        ),
      );
    }

    return Align(
      alignment: Alignment.topCenter,
      child: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 1180),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Padding(
              padding: EdgeInsets.fromLTRB(h, 16, h, 8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TextField(
                    controller: _search,
                    textInputAction: TextInputAction.search,
                    onChanged: (v) => setState(() => _query = v),
                    decoration: InputDecoration(
                      hintText: 'Search by guest name or mobile number',
                      prefixIcon: const Icon(Icons.search),
                      suffixIcon: _query.isEmpty
                          ? null
                          : IconButton(
                              tooltip: 'Clear search',
                              icon: const Icon(Icons.close),
                              onPressed: () {
                                _search.clear();
                                setState(() => _query = '');
                              },
                            ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        for (final f in _filters)
                          Padding(
                            padding: const EdgeInsets.only(right: 8),
                            child: ChoiceChip(
                              label: Text(f.$2),
                              selected: _filter == f.$1,
                              showCheckmark: false,
                              labelStyle: TextStyle(
                                fontWeight: FontWeight.w600,
                                color: _filter == f.$1 ? c.accent : null,
                              ),
                              onSelected: (_) => setState(() => _filter = f.$1),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (store.bookings.isNotEmpty)
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Text(
                        '${list.length} of ${store.bookings.length} bookings',
                        style: TextStyle(color: c.muted, fontSize: 13.5),
                      ),
                    ),
                ],
              ),
            ),
            Expanded(child: body),
          ],
        ),
      ),
    );
  }
}
