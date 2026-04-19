import "package:firebase_core/firebase_core.dart";
import "package:flutter/foundation.dart";

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        "Web Firebase options are not configured for this repository.",
      );
    }

    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        throw UnsupportedError(
          "Only Android Firebase options are configured. "
          "Generate new options after creating the target platform.",
        );
      case TargetPlatform.fuchsia:
        throw UnsupportedError("Fuchsia is not supported.");
    }
  }

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: "AIzaSyD5ZZCsWe0bp7srOoZ0yl5lohxPeSEKaIk",
    appId: "1:1066911647127:android:57e5f29f979e9ce452b0d2",
    messagingSenderId: "1066911647127",
    projectId: "ethbat-authenticator-app",
    storageBucket: "ethbat-authenticator-app.firebasestorage.app",
  );
}
