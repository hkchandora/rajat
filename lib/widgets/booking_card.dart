import 'package:flutter/material.dart';

import '../models/booking.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';
import 'common.dart';

class BookingCard extends StatelessWidget {
  const BookingCard({super.key, required this.booking, required this.onTap});

  final Booking booking;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final c = HotelColors.of(context);
    final b = booking;
    final status = b.statusAt(DateTime.now());
    final muted = TextStyle(color: c.muted, fontSize: 13.5);

    return Card(
      child: InkWell(
        borderRadius: BorderRadius.circular(12),
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 58,
                child: Text(
                  b.room,
                  style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w800),
                ),
              ),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      b.mainName,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w700),
                    ),
                    if (b.otherNames.isNotEmpty)
                      Text('with ${b.otherNames.join(', ')}',
                          maxLines: 1, overflow: TextOverflow.ellipsis, style: muted),
                    const SizedBox(height: 4),
                    Text(
                      '${formatDateTime(b.checkIn)} → ${formatDateTime(b.checkOut)}',
                      style: const TextStyle(fontSize: 14),
                    ),
                    Text('${b.mobile}   ${peopleLabel(b.people)}', style: muted),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              Column(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  StatusBadge(status: status),
                  const SizedBox(height: 10),
                  Text(
                    formatInr(b.price),
                    style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
