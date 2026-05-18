// Import async library for Future and delayed operations
import "dart:async";

// Import Firebase Messaging package for push notifications
import "package:firebase_messaging/firebase_messaging.dart";

// Service responsible for handling Firebase Cloud Messaging (FCM)
class MessagingService {

  // Constructor receives FirebaseMessaging instance
  MessagingService(this._messaging);

  // Firebase Messaging object
  final FirebaseMessaging _messaging;

  // Stream that emits a new token whenever Firebase refreshes it
  Stream<String> get onTokenRefresh => _messaging.onTokenRefresh;

  // Requests notification permission from the user
  // Then tries to get the push notification token
  Future<String?> requestPushToken({

    // Number of retry attempts if token retrieval fails
    int retryCount = 4,

    // Delay between retries
    Duration retryDelay = const Duration(milliseconds: 700),
  }) async {

    // Enables Firebase Messaging automatic initialization
    await _messaging.setAutoInitEnabled(true);

    // Requests notification permissions from the user
    await _messaging.requestPermission(

      // Allow alert notifications
      alert: true,

      // Allow badge updates
      badge: true,

      // Allow notification sounds
      sound: true,

      // Do not request provisional permission
      provisional: false,
    );

    // Try to get token with retry mechanism
    return _getTokenWithRetry(
      retryCount: retryCount,
      retryDelay: retryDelay,
    );
  }

  // Gets the current push token without requesting permissions again
  Future<String?> currentPushToken({

    // Retry attempts
    int retryCount = 2,

    // Delay between retries
    Duration retryDelay = const Duration(milliseconds: 500),
  }) async {

    // Ensures Firebase Messaging auto initialization is enabled
    await _messaging.setAutoInitEnabled(true);

    // Try to get token with retry mechanism
    return _getTokenWithRetry(
      retryCount: retryCount,
      retryDelay: retryDelay,
    );
  }

  // Private function that retries token retrieval several times
  Future<String?> _getTokenWithRetry({
    required int retryCount,
    required Duration retryDelay,
  }) async {

    // Loop through retry attempts
    for (var attempt = 0; attempt <= retryCount; attempt++) {

      // Try to get Firebase push token
      final token = await _messaging.getToken();

      // If token exists and is not empty, return it
      if (token != null && token.isNotEmpty) {
        return token;
      }

      // If token retrieval failed and retries are still available
      if (attempt < retryCount) {

        // Wait before retrying
        await Future<void>.delayed(retryDelay);
      }
    }

    // Return null if all retries fail
    return null;
  }
}
