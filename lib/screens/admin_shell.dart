import 'package:flutter/material.dart';

import '../widgets/bottom_nav.dart';
import 'admin_bookings_screen.dart';
import 'admin_consoles_screen.dart';
import 'admin_prices_screen.dart';
import 'scan_screen.dart';

/// Admin app: Bookings, Scan, Consoles, Prices.
class AdminShell extends StatefulWidget {
  const AdminShell({super.key});

  @override
  State<AdminShell> createState() => _AdminShellState();
}

class _AdminShellState extends State<AdminShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: [
          const AdminBookingsScreen(),
          // The camera only runs while the Scan tab is open.
          ScanScreen(active: _index == 1),
          const AdminConsolesScreen(),
          const AdminPricesScreen(),
        ],
      ),
      bottomNavigationBar: AppBottomNav(
        index: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          NavItem(Icons.menu, 'Bookings'),
          NavItem(Icons.qr_code_scanner, 'Scan'),
          NavItem(Icons.sports_esports_outlined, 'Consoles'),
          NavItem(Icons.sell_outlined, 'Prices'),
        ],
      ),
    );
  }
}
