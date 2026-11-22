import 'package:flutter/material.dart';

import '../model/console.dart';
import '../service/app_services.dart';
import '../widgets/app_theme.dart';
import '../widgets/console_card.dart';
import '../widgets/pill_chip.dart';
import '../widgets/tag_chip.dart';
import 'availability_screen.dart';
import 'booking_screen.dart';

/// Customer home: greeting, total hours, filters and the list of PS.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const _filters = ['All', 'PS5', 'PS4', 'VIP'];
  int _filter = 0;

  String _greeting() {
    final h = DateTime.now().hour;
    if (h < 12) return 'Good morning';
    if (h < 18) return 'Good afternoon';
    return 'Good evening';
  }

  List<Console> _filtered(List<Console> all) => switch (_filter) {
        1 => all.where((c) => c.type == ConsoleType.ps5).toList(),
        2 => all.where((c) => c.type == ConsoleType.ps4).toList(),
        3 => all.where((c) => c.isVip).toList(),
        _ => all,
      };

  @override
  Widget build(BuildContext context) {
    final auth = Services.auth;
    final cafe = Services.cafe;
    return ListenableBuilder(
      listenable: Listenable.merge([auth, cafe]),
      builder: (context, _) {
        final me = auth.current;
        if (me == null) return const SizedBox.shrink();
        final consoles = _filtered(cafe.activeConsoles);
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(_greeting(), style: AppText.muted(13)),
                          Text(
                            me.name.split(' ').first,
                            overflow: TextOverflow.ellipsis,
                            style: AppText.heading(28),
                          ),
                        ],
                      ),
                    ),
                    IconButton(
                      tooltip: 'Check availability',
                      icon: const Icon(Icons.calendar_month_outlined,
                          color: AppColors.cyan),
                      onPressed: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const AvailabilityScreen(),
                        ),
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.only(top: 10),
                      child: Tag('${cafe.hoursPlayed(me.id)} h played'),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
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
                const SizedBox(height: 16),
                Expanded(
                  child: cafe.loading
                      ? const Center(
                          child: CircularProgressIndicator(color: AppColors.cyan),
                        )
                      : consoles.isEmpty
                      ? Center(
                          child: Text('No PlayStation available yet.',
                              style: AppText.muted(14)),
                        )
                      : ListView.separated(
                          padding: const EdgeInsets.only(bottom: 16),
                          itemCount: consoles.length,
                          separatorBuilder: (context, index) => const SizedBox(height: 12),
                          itemBuilder: (context, i) {
                            final c = consoles[i];
                            return ConsoleCard(
                              console: c,
                              highlight: i == 0,
                              rate: cafe.prices.hourlyRate(c.type, vip: c.isVip),
                              busyUntil: cafe.busyUntil(c),
                              onBook: () => Navigator.push(
                                context,
                                MaterialPageRoute(
                                  builder: (_) => BookingScreen(console: c),
                                ),
                              ),
                            );
                          },
                        ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
