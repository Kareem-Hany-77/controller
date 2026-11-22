import 'package:flutter/material.dart';

import 'screens/splash_screen.dart';
import 'service/app_services.dart';
import 'widgets/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  try {
    await Services.init();
  } catch (e) {
    // Most likely Firebase is not set up (run `flutterfire configure`).
    runApp(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      home: Scaffold(
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(24),
            child: Text('Could not start.\n\n$e', textAlign: TextAlign.center),
          ),
        ),
      ),
    ));
    return;
  }
  runApp(const PsCafeApp());
}

class PsCafeApp extends StatelessWidget {
  const PsCafeApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Controller',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.dark(),
      // On a wide screen (website on a PC) keep the app at phone width,
      // centered. On a phone this changes nothing.
      builder: (context, child) => ColoredBox(
        color: AppColors.ink,
        child: Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 480),
            child: child,
          ),
        ),
      ),
      home: const SplashScreen(),
    );
  }
}
