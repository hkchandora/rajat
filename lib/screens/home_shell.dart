import 'dart:async';

import 'package:flutter/material.dart';

import '../data/app_store.dart';
import '../theme/app_theme.dart';
import '../utils/layout.dart';
import '../widgets/common.dart';
import 'booking_form_screen.dart';
import 'bookings_screen.dart';
import 'rooms_screen.dart';
import 'settings_screen.dart';

/// Phone: app bar + bottom tabs + floating "+" button.
/// Computer/tablet: side rail + top bar with a "New booking" button.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends State<HomeShell> {
  int _index = 0;
  Timer? _ticker;

  static const _titles = ['Today', 'Bookings', 'Settings'];
  static const _tabs = [
    (Icons.grid_view_outlined, Icons.grid_view_rounded, 'Rooms'),
    (Icons.receipt_long_outlined, Icons.receipt_long, 'Bookings'),
    (Icons.settings_outlined, Icons.settings, 'Settings'),
  ];

  @override
  void initState() {
    super.initState();
    // Refresh every minute so pre-bookings turn into stays (and stays into
    // check-outs) on their own.
    _ticker = Timer.periodic(const Duration(minutes: 1), (_) {
      if (mounted) setState(() {});
    });
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }

  Widget _page() => switch (_index) {
        0 => const RoomsScreen(),
        1 => const BookingsScreen(),
        _ => const SettingsScreen(),
      };

  void _select(int i) => setState(() => _index = i);

  @override
  Widget build(BuildContext context) {
    final store = StoreScope.of(context);
    final c = HotelColors.of(context);
    final width = MediaQuery.sizeOf(context).width;
    final showNew = _index != 2;

    if (width < kWideBreakpoint) {
      return Scaffold(
        appBar: AppBar(
          toolbarHeight: 64,
          titleSpacing: 16,
          title: BrandTitle(name: store.settings.name),
        ),
        body: _page(),
        floatingActionButton: showNew
            ? FloatingActionButton(
                tooltip: 'New booking',
                onPressed: () => openBookingForm(context),
                child: const Icon(Icons.add, size: 28),
              )
            : null,
        bottomNavigationBar: NavigationBar(
          selectedIndex: _index,
          onDestinationSelected: _select,
          destinations: [
            for (final t in _tabs)
              NavigationDestination(
                icon: Icon(t.$1),
                selectedIcon: Icon(t.$2),
                label: t.$3,
              ),
          ],
        ),
      );
    }

    final extended = width >= 1100;
    return Scaffold(
      body: SafeArea(
        child: Row(
          children: [
            NavigationRail(
              extended: extended,
              minExtendedWidth: 230,
              selectedIndex: _index,
              onDestinationSelected: _select,
              labelType: extended ? null : NavigationRailLabelType.all,
              leading: Padding(
                padding: const EdgeInsets.fromLTRB(12, 12, 12, 20),
                child: extended
                    ? SizedBox(width: 200, child: BrandTitle(name: store.settings.name))
                    : BrandMark(name: store.settings.name),
              ),
              destinations: [
                for (final t in _tabs)
                  NavigationRailDestination(
                    icon: Icon(t.$1),
                    selectedIcon: Icon(t.$2),
                    label: Text(t.$3),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(
              child: Column(
                children: [
                  Container(
                    height: 68,
                    padding: const EdgeInsets.symmetric(horizontal: 24),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surface,
                      border: Border(bottom: BorderSide(color: c.line)),
                    ),
                    child: Row(
                      children: [
                        Text(
                          _titles[_index],
                          style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w700),
                        ),
                        const Spacer(),
                        if (showNew)
                          FilledButton.icon(
                            onPressed: () => openBookingForm(context),
                            icon: const Icon(Icons.add),
                            label: const Text('New booking'),
                          ),
                      ],
                    ),
                  ),
                  Expanded(child: _page()),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
