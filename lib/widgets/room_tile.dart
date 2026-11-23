import 'package:flutter/material.dart';

import '../models/booking.dart';
import '../theme/app_theme.dart';
import '../utils/formatters.dart';

enum RoomKind { staying, soon, free }

/// A room shown as a hotel key tag: rounded bottom with a key-ring hole.
class RoomTile extends StatelessWidget {
  const RoomTile({
    super.key,
    required this.room,
    required this.kind,
    required this.onTap,
    this.booking,
  });

  final String room;
  final RoomKind kind;
  final Booking? booking;
  final VoidCallback onTap;

  static const _shape = BorderRadius.only(
    topLeft: Radius.circular(14),
    topRight: Radius.circular(14),
    bottomLeft: Radius.circular(30),
    bottomRight: Radius.circular(30),
  );

  @override
  Widget build(BuildContext context) {
    final c = HotelColors.of(context);
    final scheme = Theme.of(context).colorScheme;

    late final Color bg, border, fg, stateColor, subColor;
    late final String stateLabel, when;
    String? who;

    switch (kind) {
      case RoomKind.staying:
        final b = booking!;
        bg = c.accent;
        border = c.accent;
        fg = scheme.onPrimary;
        stateColor = fg;
        subColor = fg.withValues(alpha: 0.8);
        stateLabel = 'Staying';
        who = b.mainName + (b.names.length > 1 ? ' +${b.names.length - 1}' : '');
        when = 'Leaves ${formatDateTime(b.checkOut)}';
      case RoomKind.soon:
        final b = booking!;
        bg = c.brassSoft;
        border = c.brassSoft;
        fg = scheme.onSurface;
        stateColor = c.brass;
        subColor = c.muted;
        stateLabel = 'Pre-booked';
        who = b.mainName;
        when = 'Arrives ${formatDateTime(b.checkIn)}';
      case RoomKind.free:
        bg = scheme.surface;
        border = c.line;
        fg = scheme.onSurface;
        stateColor = c.free;
        subColor = c.muted;
        stateLabel = 'Free';
        when = 'Tap to book';
    }

    return Semantics(
      button: true,
      label: 'Room $room, $stateLabel${who != null ? ', $who' : ''}',
      excludeSemantics: true,
      child: Material(
        color: bg,
        clipBehavior: Clip.antiAlias,
        shape: RoundedRectangleBorder(
          borderRadius: _shape,
          side: BorderSide(color: border),
        ),
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 132),
            child: Stack(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(14, 16, 14, 18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(
                        room,
                        style: TextStyle(
                          fontSize: 30,
                          fontWeight: FontWeight.w800,
                          height: 1,
                          letterSpacing: -0.5,
                          color: fg,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        stateLabel,
                        style: TextStyle(
                          fontSize: 13,
                          fontWeight: FontWeight.w600,
                          color: stateColor,
                        ),
                      ),
                      if (who != null)
                        Text(
                          who,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(fontSize: 14, color: fg),
                        ),
                      Text(
                        when,
                        maxLines: 2,
                        style: TextStyle(fontSize: 12.5, color: subColor),
                      ),
                    ],
                  ),
                ),
                // Key-ring hole
                Positioned(
                  top: 12,
                  right: 14,
                  child: Container(
                    width: 12,
                    height: 12,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: kind == RoomKind.staying ? Colors.transparent : c.page,
                      border: Border.all(
                        width: 2,
                        color: kind == RoomKind.staying
                            ? fg.withValues(alpha: 0.5)
                            : c.line,
                      ),
                    ),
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
