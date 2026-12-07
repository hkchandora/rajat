import 'package:flutter/material.dart';

import '../data/app_store.dart';
import '../models/booking.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/layout.dart';
import '../widgets/booking_card.dart';
import '../widgets/common.dart';
import 'booking_detail.dart';

enum BookingSortOption {
  status('Status (Default)'),
  checkInNewest('Check-in (Newest)'),
  checkInOldest('Check-in (Oldest)'),
  priceHighToLow('Amount (High → Low)'),
  priceLowToHigh('Amount (Low → High)'),
  nameAZ('Guest Name (A → Z)');

  const BookingSortOption(this.label);
  final String label;
}

class BookingsScreen extends StatefulWidget {
  const BookingsScreen({super.key});

  @override
  State<BookingsScreen> createState() => _BookingsScreenState();
}

class _BookingsScreenState extends State<BookingsScreen> {
  final _search = TextEditingController();
  String _query = '';
  BookingStatus? _filter; // null = all
  DateTimeRange? _dateRange;
  BookingSortOption _sortOption = BookingSortOption.status;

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

  bool _matchesDateRange(Booking b) {
    if (_dateRange == null) return true;
    final start = DateTime(
      _dateRange!.start.year,
      _dateRange!.start.month,
      _dateRange!.start.day,
    );
    final end = DateTime(
      _dateRange!.end.year,
      _dateRange!.end.month,
      _dateRange!.end.day,
      23,
      59,
      59,
    );
    return !b.checkIn.isAfter(end) && !b.checkOut.isBefore(start);
  }

  bool get _hasActiveFilters =>
      _query.isNotEmpty ||
      _filter != null ||
      _dateRange != null ||
      _sortOption != BookingSortOption.status;

  void _resetFilters() {
    _search.clear();
    setState(() {
      _query = '';
      _filter = null;
      _dateRange = null;
      _sortOption = BookingSortOption.status;
    });
  }

  Future<void> _pickDateRange() async {
    final now = DateTime.now();
    final picked = await showDateRangePicker(
      context: context,
      initialDateRange: _dateRange,
      firstDate: DateTime(2020),
      lastDate: DateTime(now.year + 5),
      helpText: 'Select stay date range',
      builder: (context, child) {
        final c = HotelColors.of(context);
        return Theme(
          data: Theme.of(context).copyWith(
            colorScheme: Theme.of(context).colorScheme.copyWith(
                  primary: c.accent,
                  onPrimary: Colors.white,
                ),
          ),
          child: child!,
        );
      },
    );
    if (picked != null) {
      setState(() => _dateRange = picked);
    }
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
        .where(_matchesDateRange)
        .toList();

    switch (_sortOption) {
      case BookingSortOption.status:
        list.sort((a, b) {
          final sa = a.statusAt(now), sb = b.statusAt(now);
          if (sa != sb) return _order[sa]!.compareTo(_order[sb]!);
          if (sa == BookingStatus.prebooked) return a.checkIn.compareTo(b.checkIn);
          return b.checkIn.compareTo(a.checkIn);
        });
        break;
      case BookingSortOption.checkInNewest:
        list.sort((a, b) => b.checkIn.compareTo(a.checkIn));
        break;
      case BookingSortOption.checkInOldest:
        list.sort((a, b) => a.checkIn.compareTo(b.checkIn));
        break;
      case BookingSortOption.priceHighToLow:
        list.sort((a, b) => b.price.compareTo(a.price));
        break;
      case BookingSortOption.priceLowToHigh:
        list.sort((a, b) => a.price.compareTo(b.price));
        break;
      case BookingSortOption.nameAZ:
        list.sort(
            (a, b) => a.mainName.toLowerCase().compareTo(b.mainName.toLowerCase()));
        break;
    }

    final totalRevenue = list
        .where((b) => !b.cancelled)
        .fold(0.0, (sum, b) => sum + b.price);

    Widget body;
    if (store.bookings.isEmpty) {
      body = EmptyState(
        title: 'No bookings yet',
        message: wide
            ? 'Add your first guest with “New booking”.'
            : 'Tap + to add your first guest.',
      );
    } else if (list.isEmpty) {
      body = EmptyState(
        title: 'No bookings match',
        message: _hasActiveFilters
            ? 'Try adjusting your search query, date range, or status filter.'
            : 'Try part of the guest’s name, or at least 3 digits of the mobile number.',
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
                  const SizedBox(height: 10),
                  Wrap(
                    spacing: 8,
                    runSpacing: 8,
                    crossAxisAlignment: WrapCrossAlignment.center,
                    children: [
                      ActionChip(
                        avatar: Icon(
                          Icons.calendar_month_outlined,
                          size: 18,
                          color: _dateRange != null ? c.accent : c.muted,
                        ),
                        label: Text(
                          _dateRange == null
                              ? 'Date Range'
                              : '${formatDate(_dateRange!.start)} – ${formatDate(_dateRange!.end)}',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                            color: _dateRange != null ? c.accent : null,
                          ),
                        ),
                        backgroundColor:
                            _dateRange != null ? c.accentSoft : null,
                        onPressed: _pickDateRange,
                      ),
                      if (_dateRange != null)
                        IconButton(
                          tooltip: 'Clear date range filter',
                          icon: const Icon(Icons.close, size: 18),
                          visualDensity: VisualDensity.compact,
                          onPressed: () => setState(() => _dateRange = null),
                        ),
                      PopupMenuButton<BookingSortOption>(
                        initialValue: _sortOption,
                        onSelected: (opt) => setState(() => _sortOption = opt),
                        itemBuilder: (context) => [
                          for (final opt in BookingSortOption.values)
                            PopupMenuItem(
                              value: opt,
                              child: Row(
                                children: [
                                  if (opt == _sortOption)
                                    Icon(Icons.check, size: 18, color: c.accent)
                                  else
                                    const SizedBox(width: 18),
                                  const SizedBox(width: 8),
                                  Text(opt.label),
                                ],
                              ),
                            ),
                        ],
                        child: Chip(
                          avatar: Icon(Icons.sort, size: 18, color: c.accent),
                          label: Text(
                            'Sort: ${_sortOption.label}',
                            style: const TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        ),
                      ),
                      if (_hasActiveFilters)
                        TextButton.icon(
                          onPressed: _resetFilters,
                          icon: const Icon(Icons.restart_alt, size: 18),
                          label: const Text('Reset filters'),
                          style: TextButton.styleFrom(
                            foregroundColor: c.danger,
                            textStyle: const TextStyle(
                                fontSize: 13, fontWeight: FontWeight.w600),
                          ),
                        ),
                    ],
                  ),
                  if (store.bookings.isNotEmpty) ...[
                    const SizedBox(height: 12),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 14, vertical: 10),
                      decoration: BoxDecoration(
                        color: c.accentSoft,
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(color: c.line),
                      ),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Flexible(
                            child: Text(
                              '${list.length} of ${store.bookings.length} bookings',
                              style: TextStyle(
                                color: c.accent,
                                fontWeight: FontWeight.w600,
                                fontSize: 13.5,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                'Total Revenue: ',
                                style: TextStyle(
                                  color: c.muted,
                                  fontWeight: FontWeight.w500,
                                  fontSize: 13,
                                ),
                              ),
                              Text(
                                formatInr(totalRevenue),
                                style: TextStyle(
                                  color: c.accent,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 15,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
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
