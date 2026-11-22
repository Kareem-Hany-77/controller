import 'package:flutter/material.dart';

import '../widgets/bottom_nav.dart';
import 'home_screen.dart';
import 'profile_screen.dart';

/// Customer app: Home and Me.
class UserShell extends StatefulWidget {
  const UserShell({super.key});

  @override
  State<UserShell> createState() => _UserShellState();
}

class _UserShellState extends State<UserShell> {
  int _index = 0;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: IndexedStack(
        index: _index,
        children: const [HomeScreen(), ProfileScreen()],
      ),
      bottomNavigationBar: AppBottomNav(
        index: _index,
        onTap: (i) => setState(() => _index = i),
        items: const [
          NavItem(Icons.home_outlined, 'Home'),
          NavItem(Icons.person_outline, 'Me'),
        ],
      ),
    );
  }
}
