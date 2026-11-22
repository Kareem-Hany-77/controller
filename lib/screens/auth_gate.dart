import 'package:flutter/material.dart';

import '../service/app_services.dart';
import '../widgets/app_theme.dart';
import 'admin_shell.dart';
import 'login_screen.dart';
import 'user_shell.dart';

/// Decides which screens the person gets, from their role.
/// A customer can never reach the admin screens: they live in a different
/// shell that is only built for an admin account.
class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: Services.auth,
      builder: (context, _) {
        if (!Services.auth.ready) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator(color: AppColors.cyan)),
          );
        }
        final me = Services.auth.current;
        if (me == null) return const LoginScreen();
        return me.isAdmin
            ? AdminShell(key: ValueKey(me.id))
            : UserShell(key: ValueKey(me.id));
      },
    );
  }
}
