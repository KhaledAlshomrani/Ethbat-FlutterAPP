// Imports async utilities like StreamSubscription and Future
import "dart:async";

// Imports Firebase authentication package
import "package:firebase_auth/firebase_auth.dart";

// Imports Flutter material widgets
import "package:flutter/material.dart";

// Imports Provider for dependency injection and state management
import "package:provider/provider.dart";

// App controller for localization and app-wide state
import "../core/app_controller.dart";

// Converts technical errors into readable messages
import "../core/error_mapper.dart";

// App models
import "../models/app_models.dart";

// Authentication service
import "../services/auth_service.dart";

// Backend API service
import "../services/backend_api.dart";

// Device registry service
import "../services/device_registry_service.dart";

// Local storage service
import "../services/local_store.dart";

// Push notification messaging service
import "../services/messaging_service.dart";

// Main application shell after login
import "app_shell.dart";

// Authentication flow screens
import "auth_flow.dart";

// RootGate decides whether to show auth screens or main app
class RootGate extends StatelessWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context) {

    // Watch Firebase user state
    final user = context.watch<User?>();

    // If user is not logged in
    if (user == null) {

      // Show welcome/authentication screen
      return const WelcomeScreen();
    }

    // If user is logged in
    // Continue app bootstrap process
    return _BootstrapGate(user: user);
  }
}

// Internal bootstrap widget responsible for preparing session/device
class _BootstrapGate extends StatefulWidget {
  const _BootstrapGate({required this.user});

  // Current authenticated Firebase user
  final User user;

  @override
  State<_BootstrapGate> createState() =>
      _BootstrapGateState();
}

// State class for bootstrap logic
class _BootstrapGateState
    extends State<_BootstrapGate> {

  // Future containing bootstrap result
  late Future<DeviceBootstrap> _future;

  // Current bootstrap data
  DeviceBootstrap? _bootstrap;

  // Subscription for Firebase push token refresh events
  StreamSubscription<String>?
      _tokenRefreshSubscription;

  // Prevents duplicate push token sync requests
  bool _syncingTokenRefresh = false;

  @override
  void initState() {
    super.initState();

    // Start session bootstrap immediately
    _future = _bootstrapSession();
  }

  @override
  void didUpdateWidget(
    covariant _BootstrapGate oldWidget,
  ) {
    super.didUpdateWidget(oldWidget);

    // Detect user account changes
    if (oldWidget.user.uid !=
        widget.user.uid) {

      // Stop old token listener
      _tokenRefreshSubscription
          ?.cancel();

      // Reset bootstrap data
      _bootstrap = null;

      // Restart bootstrap for new user
      _future = _bootstrapSession();
    }
  }

  @override
  void dispose() {

    // Cancel push token listener
    _tokenRefreshSubscription
        ?.cancel();

    super.dispose();
  }

  // Prepares current user session/device
  Future<DeviceBootstrap>
      _bootstrapSession() async {

    // Get local storage service
    final localStore =
        context.read<LocalStore>();

    // Check if recovery verification UI is already active
    final recoveryFlowActiveInUi =
        context
            .read<AppController>()
            .challengeActionsBlocked;

    // If recovery verification is still pending
    if (localStore
            .isRecoveryVerificationPending(
                widget.user.uid) &&
        !recoveryFlowActiveInUi) {

      // Force sign out
      await context
          .read<AuthService>()
          .signOut();

      // Throw error
      throw StateError(
        "Recovery verification is required before session access.",
      );
    }

    // Get device registry service
    final registry =
        context.read<DeviceRegistryService>();

    // Prepare current device session
    final bootstrap =
        await registry.bootstrapForSession(
      widget.user,
    );

    // Save bootstrap data locally
    _bootstrap = bootstrap;

    // Start listening for push token refresh events
    _attachTokenRefreshListener();

    // Sync push token if needed
    await _syncPushTokenIfNeeded(
      bootstrap,
    );

    return bootstrap;
  }

  // Starts listening to Firebase push token refreshes
  void _attachTokenRefreshListener() {

    // Cancel previous listener
    _tokenRefreshSubscription
        ?.cancel();

    // Listen for token refresh stream
    _tokenRefreshSubscription =
        context
            .read<MessagingService>()
            .onTokenRefresh
            .listen(_handleTokenRefresh);
  }

  // Syncs push token with backend if changed
  Future<void> _syncPushTokenIfNeeded(
    DeviceBootstrap bootstrap,
  ) async {

    // Normalize token
    final pushToken =
        bootstrap.pushToken?.trim();

    // Get services
    final registry =
        context.read<DeviceRegistryService>();

    final backendApi =
        context.read<BackendApi>();

    final authService =
        context.read<AuthService>();

    // Skip if token is already synced
    if (!await registry
        .shouldSyncPushToken(
            widget.user, pushToken)) {
      return;
    }

    try {

      // Get Firebase ID token
      final idToken =
          await authService.idToken();

      // Register/update device in backend
      await backendApi.registerDevice(
        token: idToken,
        userId: widget.user.uid,
        deviceId: bootstrap.deviceId,
        platform: bootstrap.platform,
        model: bootstrap.model,
        osVersion: bootstrap.osVersion,
        pushToken: pushToken,
      );

      // Mark push token as synced locally
      await registry.markPushTokenSynced(
        widget.user,
        pushToken,
      );

      if (!mounted) {
        return;
      }

      // Update current bootstrap data
      setState(() {
        _bootstrap = bootstrap.copyWith(
          pushToken: pushToken,
        );
      });

    } catch (_) {

      // Ignore sync failures
      // Push sync is best-effort only
    }
  }

  // Handles Firebase push token refresh events
  Future<void> _handleTokenRefresh(
    String token,
  ) async {

    // Normalize token
    final normalized = token.trim();

    // Ignore invalid or duplicate syncs
    if (normalized.isEmpty ||
        !mounted ||
        _syncingTokenRefresh) {
      return;
    }

    // Prevent duplicate sync requests
    _syncingTokenRefresh = true;

    // Get services
    final backendApi =
        context.read<BackendApi>();

    final authService =
        context.read<AuthService>();

    final registry =
        context.read<DeviceRegistryService>();

    // Get current bootstrap data
    final current = _bootstrap ??
        await registry.bootstrapForSession(
          widget.user,
        );

    try {

      // Get Firebase ID token
      final idToken =
          await authService.idToken();

      // Register updated push token in backend
      await backendApi.registerDevice(
        token: idToken,
        userId: widget.user.uid,
        deviceId: current.deviceId,
        platform: current.platform,
        model: current.model,
        osVersion: current.osVersion,
        pushToken: normalized,
      );

      // Save synced token locally
      await registry.markPushTokenSynced(
        widget.user,
        normalized,
      );

      if (!mounted) {
        return;
      }

      // Update local bootstrap state
      setState(() {
        _bootstrap = current.copyWith(
          pushToken: normalized,
        );
      });

    } catch (_) {

      // Ignore token refresh sync failures
      // Best-effort only
    } finally {

      // Unlock token syncing
      _syncingTokenRefresh = false;
    }
  }

  @override
  Widget build(BuildContext context) {

    // Localized strings
    final strings =
        context.watch<AppController>().strings;

    return FutureBuilder<DeviceBootstrap>(

      // Current bootstrap future
      future: _future,

      builder: (context, snapshot) {

        // While bootstrap is loading
        if (snapshot.connectionState !=
            ConnectionState.done) {

          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize:
                    MainAxisSize.min,

                children: [

                  // Loading spinner
                  const CircularProgressIndicator(),

                  const SizedBox(height: 18),

                  // Loading message
                  Text(
                    strings.pick(
                      "Preparing your device...",
                      "يتم تجهيز الجهاز...",
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        // If bootstrap failed
        if (snapshot.hasError) {

          return Scaffold(
            body: Center(
              child: Padding(
                padding:
                    const EdgeInsets.all(24),

                child: Column(
                  mainAxisSize:
                      MainAxisSize.min,

                  children: [

                    // General bootstrap error
                    Text(
                      strings.pick(
                        "Could not prepare the app for this user.",
                        "تعذر تجهيز التطبيق لهذا المستخدم.",
                      ),

                      textAlign:
                          TextAlign.center,
                    ),

                    const SizedBox(height: 12),

                    // Detailed readable error
                    Text(
                      mapUserError(
                        snapshot.error ??
                            Exception(
                              "could not prepare the app for this user",
                            ),
                        strings,
                      ),

                      textAlign:
                          TextAlign.center,
                    ),

                    const SizedBox(height: 16),

                    // Retry button
                    ElevatedButton(

                      onPressed: () {

                        // Restart bootstrap process
                        setState(() {
                          _bootstrap = null;
                          _future =
                              _bootstrapSession();
                        });
                      },

                      child: Text(
                        strings.pick(
                          "Retry",
                          "إعادة المحاولة",
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        // Final bootstrap data
        final bootstrap =
            _bootstrap ??
                snapshot.requireData;

        // Open main application shell
        return AppShell(
          bootstrap: bootstrap,
        );
      },
    );
  }
}
