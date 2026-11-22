import 'package:firebase_core/firebase_core.dart';

import '../firebase_options.dart';
import 'auth_service.dart';
import 'cafe_service.dart';

/// One place to reach the services from any screen:
///   Services.auth.current
///   Services.cafe.activeConsoles
class Services {
  static late AuthService auth;
  static late CafeService cafe;

  static Future<void> init() async {
    await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
    auth = AuthService();
    cafe = CafeService(auth);
    await auth.init();
  }
}
