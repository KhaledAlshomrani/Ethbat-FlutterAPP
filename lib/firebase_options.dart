// Import Firebase core package to use FirebaseOptions
import "package:firebase_core/firebase_core.dart";

// Import Flutter foundation package to detect platform type
import "package:flutter/foundation.dart";

// This class contains Firebase configuration for the app
class DefaultFirebaseOptions {

  // Returns the correct Firebase options based on the platform
  static FirebaseOptions get currentPlatform {

    // If the app runs on web, stop because web options are not configured
    if (kIsWeb) {
      throw UnsupportedError(
        "Web Firebase options are not configured for this repository.",
      );
    }

    // Check which platform the app is currently running on
    switch (defaultTargetPlatform) {

      // If platform is Android, return Android Firebase configuration
      case TargetPlatform.android:
        return android;

      // These platforms are not configured in this project
      case TargetPlatform.iOS:
      case TargetPlatform.macOS:
      case TargetPlatform.windows:
      case TargetPlatform.linux:
        throw UnsupportedError(
          "Only Android Firebase options are configured. "
          "Generate new options after creating the target platform.",
        );

      // Fuchsia is not supported
      case TargetPlatform.fuchsia:
        throw UnsupportedError("Fuchsia is not supported.");
    }
  }

  // Firebase configuration values for Android
  static const FirebaseOptions android = FirebaseOptions(

    // API key for Firebase project
    apiKey: "AIzaSyD5ZZCsWe0bp7srOoZ0yl5lohxPeSEKaIk",

    // Android app ID registered in Firebase
    appId: "1:1066911647127:android:57e5f29f979e9ce452b0d2",

    // Sender ID used for Firebase Cloud Messaging
    messagingSenderId: "1066911647127",

    // Firebase project ID
    projectId: "ethbat-authenticator-app",

    // Firebase Storage bucket for the project
    storageBucket: "ethbat-authenticator-app.firebasestorage.app",
  );
}
