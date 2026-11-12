import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';

import 'api.dart';

/// Notifications push (FCM). Tout est tolérant aux erreurs : sans Firebase
/// ou sans réseau, l'app continue de fonctionner avec la cloche interne.
class Push {
  static bool _ready = false;

  static Future<void> init() async {
    try {
      await Firebase.initializeApp();
      _ready = true;
    } catch (_) {
      _ready = false;
    }
  }

  /// À appeler une fois connecté (parents uniquement).
  static Future<void> register() async {
    if (!_ready || Api.role != 'PARENT') return;
    try {
      final fm = FirebaseMessaging.instance;
      await fm.requestPermission();
      final token = await fm.getToken();
      if (token != null) await _send(token);
      fm.onTokenRefresh.listen(_send);
    } catch (_) {}
  }

  static Future<void> _send(String token) async {
    try {
      await Api.post('/api/parent/appareils/',
          body: {'token': token, 'plateforme': 'android'});
    } catch (_) {}
  }
}
