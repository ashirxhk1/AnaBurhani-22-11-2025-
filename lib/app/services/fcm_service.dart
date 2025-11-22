import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/foundation.dart';

import 'user_service.dart';

class FcmService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final UserService _userService;

  FcmService(this._userService);

  /// Initialize FCM for a logged-in user
  Future<void> init(String uid) async {
    // Request permission (iOS + Android)
    if (!kIsWeb) {
      await _fcm.requestPermission(
        alert: true,
        badge: true,
        sound: true,
      );
    }

    // Fetch initial token
    final token = await _fcm.getToken();
    if (token != null) {
      await _userService.updateUserFcmToken(uid, token);
    }

    // Listen for token refresh
    _fcm.onTokenRefresh.listen((newToken) {
      _userService.updateUserFcmToken(uid, newToken);
    });
  }
}
