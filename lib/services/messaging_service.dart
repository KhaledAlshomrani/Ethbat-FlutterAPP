import "package:firebase_messaging/firebase_messaging.dart";

class MessagingService {
  MessagingService(this._messaging);

  final FirebaseMessaging _messaging;

  Future<String?> requestPushToken() async {
    await _messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
      provisional: false,
    );
    return _messaging.getToken();
  }
}
