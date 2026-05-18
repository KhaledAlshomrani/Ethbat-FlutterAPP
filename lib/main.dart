// Import Firestore database package
import "package:cloud_firestore/cloud_firestore.dart";

// Import Firebase Authentication package
import "package:firebase_auth/firebase_auth.dart";

// Import Firebase core package to initialize Firebase
import "package:firebase_core/firebase_core.dart";

// Import Firebase Messaging package for push notifications
import "package:firebase_messaging/firebase_messaging.dart";

// Import Flutter material package for app UI
import "package:flutter/material.dart";

// Import Flutter localization support
import "package:flutter_localizations/flutter_localizations.dart";

// Import local authentication package for biometrics
import "package:local_auth/local_auth.dart";

// Import Provider package for dependency injection and state management
import "package:provider/provider.dart";

// Import SharedPreferences for local device storage
import "package:shared_preferences/shared_preferences.dart";

// Import app controller for global app settings
import "core/app_controller.dart";

// Import app theme settings
import "core/app_theme.dart";

// Import Firebase configuration file
import "firebase_options.dart";

// Import the first screen/gate that decides where the user goes
import "screens/root_gate.dart";

// Import app services
import "services/auth_service.dart";
import "services/backend_api.dart";
import "services/biometric_service.dart";
import "services/device_registry_service.dart";
import "services/local_store.dart";
import "services/messaging_service.dart";

// Main function starts the Flutter app
Future<void> main() async {

  // Ensures Flutter is ready before running async initialization
  WidgetsFlutterBinding.ensureInitialized();

  // Initializes Firebase using platform-specific options
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Gets SharedPreferences instance for local storage
  final prefs = await SharedPreferences.getInstance();

  // Creates app controller for language and backend URL settings
  final controller = AppController(prefs);

  // Creates local storage service
  final localStore = LocalStore(prefs);

  // Creates authentication service using FirebaseAuth
  final authService = AuthService(FirebaseAuth.instance);

  // Creates messaging service using Firebase Cloud Messaging
  final messagingService = MessagingService(FirebaseMessaging.instance);

  // Creates device registry service to manage device info in Firestore
  final registryService = DeviceRegistryService(
    firestore: FirebaseFirestore.instance,
    localStore: localStore,
    messagingService: messagingService,
  );

  // Runs the app and provides services to all widgets below it
  runApp(
    MultiProvider(
      providers: [

        // Provides AppController and listens for changes
        ChangeNotifierProvider<AppController>.value(value: controller),

        // Provides LocalStore instance
        Provider<LocalStore>.value(value: localStore),

        // Provides AuthService instance
        Provider<AuthService>.value(value: authService),

        // Provides MessagingService instance
        Provider<MessagingService>.value(value: messagingService),

        // Provides DeviceRegistryService instance
        Provider<DeviceRegistryService>.value(value: registryService),

        // Provides BiometricService using LocalAuthentication
        Provider<BiometricService>(
          create: (_) => BiometricService(LocalAuthentication()),
        ),

        // Provides BackendApi using the app controller
        Provider<BackendApi>(
          create: (_) => BackendApi(controller),
        ),

        // Provides current Firebase user as a stream
        // This updates automatically when user logs in or logs out
        StreamProvider<User?>.value(
          value: authService.authStateChanges,
          initialData: FirebaseAuth.instance.currentUser,
        ),
      ],

      // Starts the main app widget
      child: const EthbatApp(),
    ),
  );
}

// Main application widget
class EthbatApp extends StatelessWidget {
  const EthbatApp({super.key});

  @override
  Widget build(BuildContext context) {

    // Watches AppController, so UI rebuilds when language/settings change
    final controller = context.watch<AppController>();

    // MaterialApp contains app-wide configuration
    return MaterialApp(

      // App title
      title: controller.strings.appTitle,

      // Current app language
      locale: controller.locale,

      // Removes debug banner from top-right corner
      debugShowCheckedModeBanner: false,

      // Applies custom app theme
      theme: AppTheme.build(controller.isArabic),

      // Supported app languages
      supportedLocales: const [
        Locale("en"),
        Locale("ar"),
      ],

      // Flutter localization delegates for Material, widgets, and Cupertino
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],

      // Controls text direction based on selected language
      builder: (context, child) {
        return Directionality(
          textDirection:
              controller.isArabic ? TextDirection.rtl : TextDirection.ltr,

          // If child is null, return an empty widget
          child: child ?? const SizedBox.shrink(),
        );
      },

      // First screen of the app
      // RootGate decides whether to show login, home, or setup screens
      home: const RootGate(),
    );
  }
}
