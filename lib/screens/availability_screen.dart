import 'package:flutter/material.dart';

import '../model/console.dart';
import '../service/app_services.dart';
import '../widgets/app_theme.dart';
import '../widgets/availability_grid.dart';
import '../widgets/booking_pickers.dart';
import '../widgets/pill_chip.dart';
import 'booking_screen.dart';

/// Check availability: pick a day, see which PS are free or busy in each
/// hour (filter PS4 / PS5 / VIP), tap a free hour to start a booking.
class AvailabilityScreen extends StatefulWidget {
  const AvailabilityScreen({super.key});

  @override
  State<AvailabilityScreen> createState() => _AvailabilityScreenState();
}

class _AvailabilityScreenState extends State<AvailabilityScreen> {
  static const _filters = ['All', 'PS5', 'PS4', 'VIP'];
  late final List<DateTime> _days;
  late DateTime _day;
  int _filter = 0;

  @override
  void initState() {
    super.initState();
    final t = DateTime.now();
    _days = [for (var i = 0; i < 7; i++) DateTime(t.year, t.month, t.day + i)];
    _day = _days.first;
  }

  List<Console> _filtered(List<Console> all) => switch (_filter) {
        1 => all.where((c) => c.type == ConsoleType.ps5).toList(),
        2 => all.where((c) => c.type == ConsoleType.ps4).toList(),
        3 => all.where((c) => c.isVip).toList(),
        _ => all,
      };

  @override
  Widget build(BuildContext context) {
    final cafe = Services.cafe;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: AppColors.ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: Text('Availability', style: AppText.heading(24)),
      ),
      body: SafeArea(
        child: ListenableBuilder(
          listenable: cafe,
          builder: (context, _) {
            final consoles = _filtered(cafe.activeConsoles);
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 20),
              children: [
                DayChips(
                  days: _days,
                  selected: _day,
                  onSelect: (d) => setState(() => _day = d),
                ),
                const SizedBox(height: 14),
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  child: Row(
                    children: [
                      for (var i = 0; i < _filters.length; i++) ...[
                        PillChip(
                          label: _filters[i],
                          selected: i == _filter,
                          onTap: () => setState(() => _filter = i),
                        ),
                        const SizedBox(width: 10),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                if (consoles.isEmpty)
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 24),
                    child: Center(
                      child: Text('No PlayStation here.', style: AppText.muted(14)),
                    ),
                  )
                else
                  AvailabilityGrid(
                    cafe: cafe,
                    consoles: consoles,
                    day: _day,
                    onPickFree: (c, hour) => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => BookingScreen(
                          console: c,
                          initialDay: _day,
                          initialHour: hour,
                        ),
                      ),
                    ),
                  ),
              ],
            );
          },
        ),
      ),
    );
  }
}
