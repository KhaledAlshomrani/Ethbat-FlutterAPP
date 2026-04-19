import "package:cloud_firestore/cloud_firestore.dart";
import "package:firebase_auth/firebase_auth.dart";
import "package:firebase_core/firebase_core.dart";
import "package:firebase_messaging/firebase_messaging.dart";
import "package:flutter/material.dart";
import "package:flutter_localizations/flutter_localizations.dart";
import "package:local_auth/local_auth.dart";
import "package:provider/provider.dart";
import "package:shared_preferences/shared_preferences.dart";

import "core/app_controller.dart";
import "core/app_theme.dart";
import "firebase_options.dart";
import "screens/root_gate.dart";
import "services/auth_service.dart";
import "services/backend_api.dart";
import "services/biometric_service.dart";
import "services/device_registry_service.dart";
import "services/local_store.dart";
import "services/messaging_service.dart";

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  final prefs = await SharedPreferences.getInstance();
  final controller = AppController(prefs);
  final localStore = LocalStore(prefs);
  final authService = AuthService(FirebaseAuth.instance);
  final messagingService = MessagingService(FirebaseMessaging.instance);
  final registryService = DeviceRegistryService(
    firestore: FirebaseFirestore.instance,
    localStore: localStore,
    messagingService: messagingService,
  );

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider<AppController>.value(value: controller),
        Provider<LocalStore>.value(value: localStore),
        Provider<AuthService>.value(value: authService),
        Provider<MessagingService>.value(value: messagingService),
        Provider<DeviceRegistryService>.value(value: registryService),
        Provider<BiometricService>(
          create: (_) => BiometricService(LocalAuthentication()),
        ),
        Provider<BackendApi>(
          create: (_) => BackendApi(controller),
        ),
        StreamProvider<User?>.value(
          value: authService.authStateChanges,
          initialData: FirebaseAuth.instance.currentUser,
        ),
      ],
      child: const EthbatApp(),
    ),
  );
}

class EthbatApp extends StatelessWidget {
  const EthbatApp({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();

    return MaterialApp(
      title: controller.strings.appTitle,
      locale: controller.locale,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.build(controller.isArabic),
      supportedLocales: const [
        Locale("en"),
        Locale("ar"),
      ],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        return Directionality(
          textDirection:
              controller.isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: child ?? const SizedBox.shrink(),
        );
      },
      home: const RootGate(),
    );
  }
}
