import 'package:flutter/material.dart';

import '../data/app_store.dart';
import '../models/booking.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import '../utils/layout.dart';
import '../widgets/common.dart';
import '../widgets/room_tile.dart';
import 'booking_detail.dart';
import 'booking_form_screen.dart';

class RoomsScreen extends StatelessWidget {
  const RoomsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final c = HotelColors.of(context);
    final wide = isWide(context);
    final now = DateTime.now();
    final weekAhead = now.add(const Duration(days: 7));
    final active = store.bookings.where((b) => !b.cancelled).toList();

    Booking? currentFor(String room) {
      for (final b in active) {
        if (b.room == room && b.statusAt(now) == BookingStatus.staying) return b;
      }
      return null;
    }

    Booking? nextFor(String room) {
      final upcoming = active
          .where((b) =>
              b.room == room &&
              b.statusAt(now) == BookingStatus.prebooked &&
              b.checkIn.isBefore(weekAhead))
          .toList()
        ..sort((a, b) => a.checkIn.compareTo(b.checkIn));
      return upcoming.isEmpty ? null : upcoming.first;
    }

    // Group rooms by floor: 101 → floor 1, 1201 → floor 12, 7 → ground.
    final floors = <String, List<String>>{};
    for (final r in store.settings.rooms) {
      final floor = r.length > 2 ? r.substring(0, r.length - 2) : '0';
      floors.putIfAbsent(floor, () => []).add(r);
    }
    final floorKeys = floors.keys.toList()
      ..sort((a, b) => (int.tryParse(a) ?? 0).compareTo(int.tryParse(b) ?? 0));

    var occupied = 0;
    final tiles = <String, Widget>{};
    for (final room in store.settings.rooms) {
      final current = currentFor(room);
      if (current != null) {
        occupied++;
        tiles[room] = RoomTile(
          room: room,
          kind: RoomKind.staying,
          booking: current,
          onTap: () => showBookingDetail(context, current.id),
        );
        continue;
      }
      final next = nextFor(room);
      if (next != null) {
        tiles[room] = RoomTile(
          room: room,
          kind: RoomKind.soon,
          booking: next,
          onTap: () => showBookingDetail(context, next.id),
        );
        continue;
      }
      tiles[room] = RoomTile(
        room: room,
        kind: RoomKind.free,
        onTap: () => openBookingForm(context, presetRoom: room),
      );
    }

    final arrivals = active.where((b) => isSameDay(b.checkIn, now)).toList()
      ..sort((a, b) => a.checkIn.compareTo(b.checkIn));
    final departures = active.where((b) => isSameDay(b.checkOut, now)).toList()
      ..sort((a, b) => a.checkOut.compareTo(b.checkOut));
    final total = store.settings.rooms.length;

    final arrivingPanel = _MovementPanel(
      title: 'Arriving today',
      bookings: arrivals,
      timeOf: (b) => b.checkIn,
      emptyText: 'No arrivals today.',
    );
    final leavingPanel = _MovementPanel(
      title: 'Leaving today',
      bookings: departures,
      timeOf: (b) => b.checkOut,
      emptyText: 'No check-outs today.',
    );

    return PageFrame(
      children: [
        ResponsiveGrid(
          minItemWidth: 150,
          maxColumns: 4,
          gap: 10,
          children: [
            _Stat(value: occupied, label: 'Rooms occupied'),
            _Stat(value: total - occupied, label: 'Rooms free now'),
            _Stat(value: arrivals.length, label: 'Arriving today'),
            _Stat(value: departures.length, label: 'Leaving today'),
          ],
        ),
        const SizedBox(height: 26),
        Wrap(
          spacing: 16,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            const Text(
              'Rooms right now',
              style: TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
            ),
            _LegendDot(color: c.accent, label: 'Guest staying'),
            _LegendDot(color: c.brass, label: 'Pre-booked (next 7 days)'),
            _LegendDot(color: c.line, label: 'Free'),
          ],
        ),
        const SizedBox(height: 14),
        for (final f in floorKeys) ...[
          Text(
            switch (f) {
              '0' || '1' => 'Ground floor',
              '2' => 'First floor',
              '3' => 'Second floor',
              _ => 'Floor $f',
            },
            style: TextStyle(color: c.muted, fontWeight: FontWeight.w600, fontSize: 14),
          ),
          const SizedBox(height: 10),
          ResponsiveGrid(
            minItemWidth: wide ? 150 : 115,
            children: [for (final r in floors[f]!) tiles[r]!],
          ),
          const SizedBox(height: 22),
        ],
        if (wide)
          IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Expanded(child: arrivingPanel),
                const SizedBox(width: 16),
                Expanded(child: leavingPanel),
              ],
            ),
          )
        else ...[
          arrivingPanel,
          const SizedBox(height: 12),
          leavingPanel,
        ],
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.value, required this.label});

  final int value;
  final String label;

  @override
  Widget build(BuildContext context) {
    final c = HotelColors.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('$value',
                style: const TextStyle(fontSize: 26, fontWeight: FontWeight.w700, height: 1.1)),
            Text(label, style: TextStyle(color: c.muted, fontSize: 14)),
          ],
        ),
      ),
    );
  }
}

class _LegendDot extends StatelessWidget {
  const _LegendDot({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: 6),
        Text(label, style: TextStyle(color: HotelColors.of(context).muted, fontSize: 13)),
      ],
    );
  }
}

class _MovementPanel extends StatelessWidget {
  const _MovementPanel({
    required this.title,
    required this.bookings,
    required this.timeOf,
    required this.emptyText,
  });

  final String title;
  final List<Booking> bookings;
  final DateTime Function(Booking) timeOf;
  final String emptyText;

  @override
  Widget build(BuildContext context) {
    final c = HotelColors.of(context);
    return Card(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(16, 14, 16, 8),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(title, style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700)),
            const SizedBox(height: 6),
            if (bookings.isEmpty)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 8),
                child: Text(emptyText, style: TextStyle(color: c.muted)),
              ),
            for (var i = 0; i < bookings.length; i++) ...[
              if (i > 0) const Divider(),
              InkWell(
                onTap: () => showBookingDetail(context, bookings[i].id),
                child: Padding(
                  padding: const EdgeInsets.symmetric(vertical: 11),
                  child: Row(
                    children: [
                      SizedBox(
                        width: 48,
                        child: Text(bookings[i].room,
                            style: const TextStyle(fontWeight: FontWeight.w700)),
                      ),
                      Expanded(
                        child: Text(bookings[i].mainName,
                            maxLines: 1, overflow: TextOverflow.ellipsis),
                      ),
                      Text(formatTime(timeOf(bookings[i])),
                          style: TextStyle(color: c.muted, fontSize: 14)),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
