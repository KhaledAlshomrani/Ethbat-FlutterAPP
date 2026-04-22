import "dart:async";

import "package:firebase_messaging/firebase_messaging.dart";

class MessagingService {
  MessagingService(this._messaging);

  final FirebaseMessaging _messaging;

  Stream<String> get onTokenRefresh => _messaging.onTokenRefresh;

  Future<String?> requestPushToken({
    int retryCount = 4,
    Duration retryDelay = const Duration(milliseconds: 700),
  }) async {
    await _messaging.setAutoInitEnabled(true);
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    return _getTokenWithRetry(
      retryCount: retryCount,
      retryDelay: retryDelay,
    );
  }

  Future<String?> currentPushToken({
    int retryCount = 2,
    Duration retryDelay = const Duration(milliseconds: 500),
  }) async {
    await _messaging.setAutoInitEnabled(true);
    return _getTokenWithRetry(
      retryCount: retryCount,
      retryDelay: retryDelay,
    );
  }

  Future<String?> _getTokenWithRetry({
    required int retryCount,
    required Duration retryDelay,
  }) async {
    for (var attempt = 0; attempt <= retryCount; attempt++) {
      final token = await _messaging.getToken();
      if (token != null && token.isNotEmpty) {
        return token;
      }
      if (attempt < retryCount) {
        await Future<void>.delayed(retryDelay);
      }
    }
    return null;
  }
}
