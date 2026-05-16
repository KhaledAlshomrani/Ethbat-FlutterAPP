import "dart:async";

import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../core/app_controller.dart";
import "../core/error_mapper.dart";
import "../models/app_models.dart";
import "../services/auth_service.dart";
import "../services/backend_api.dart";
import "../services/device_registry_service.dart";
import "../services/local_store.dart";
import "../services/messaging_service.dart";
import "app_shell.dart";
import "auth_flow.dart";

class RootGate extends StatelessWidget {
  const RootGate({super.key});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<User?>();
    if (user == null) {
      return const WelcomeScreen();
    }
    return _BootstrapGate(user: user);
  }
}

class _BootstrapGate extends StatefulWidget {
  const _BootstrapGate({required this.user});

  final User user;

  @override
  State<_BootstrapGate> createState() => _BootstrapGateState();
}

class _BootstrapGateState extends State<_BootstrapGate> {
  late Future<DeviceBootstrap> _future;
  DeviceBootstrap? _bootstrap;
  StreamSubscription<String>? _tokenRefreshSubscription;
  bool _syncingTokenRefresh = false;

  @override
  void initState() {
    super.initState();
    _future = _bootstrapSession();
  }

  @override
  void didUpdateWidget(covariant _BootstrapGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user.uid != widget.user.uid) {
      _tokenRefreshSubscription?.cancel();
      _bootstrap = null;
      _future = _bootstrapSession();
    }
  }

  @override
  void dispose() {
    _tokenRefreshSubscription?.cancel();
    super.dispose();
  }

  Future<DeviceBootstrap> _bootstrapSession() async {
    final localStore = context.read<LocalStore>();
    final recoveryFlowActiveInUi =
        context.read<AppController>().challengeActionsBlocked;
    if (localStore.isRecoveryVerificationPending(widget.user.uid) &&
        !recoveryFlowActiveInUi) {
      await context.read<AuthService>().signOut();
      throw StateError("Recovery verification is required before session access.");
    }
    final registry = context.read<DeviceRegistryService>();
    final bootstrap = await registry.bootstrapForSession(widget.user);
    _bootstrap = bootstrap;
    _attachTokenRefreshListener();
    await _syncPushTokenIfNeeded(bootstrap);
    return bootstrap;
  }

  void _attachTokenRefreshListener() {
    _tokenRefreshSubscription?.cancel();
    _tokenRefreshSubscription = context
        .read<MessagingService>()
        .onTokenRefresh
        .listen(_handleTokenRefresh);
  }

  Future<void> _syncPushTokenIfNeeded(DeviceBootstrap bootstrap) async {
    final pushToken = bootstrap.pushToken?.trim();
    final registry = context.read<DeviceRegistryService>();
    final backendApi = context.read<BackendApi>();
    final authService = context.read<AuthService>();
    if (!await registry.shouldSyncPushToken(widget.user, pushToken)) {
      return;
    }

    try {
      final idToken = await authService.idToken();
      await backendApi.registerDevice(
        token: idToken,
        userId: widget.user.uid,
        deviceId: bootstrap.deviceId,
        platform: bootstrap.platform,
        model: bootstrap.model,
        osVersion: bootstrap.osVersion,
        pushToken: pushToken,
      );
      await registry.markPushTokenSynced(widget.user, pushToken);
      if (!mounted) {
        return;
      }
      setState(() {
        _bootstrap = bootstrap.copyWith(pushToken: pushToken);
      });
    } catch (_) {
      // App-open push sync is best-effort.
    }
  }

  Future<void> _handleTokenRefresh(String token) async {
    final normalized = token.trim();
    if (normalized.isEmpty || !mounted || _syncingTokenRefresh) {
      return;
    }
    _syncingTokenRefresh = true;

    final backendApi = context.read<BackendApi>();
    final authService = context.read<AuthService>();
    final registry = context.read<DeviceRegistryService>();
    final current =
        _bootstrap ?? await registry.bootstrapForSession(widget.user);
    try {
      final idToken = await authService.idToken();
      await backendApi.registerDevice(
        token: idToken,
        userId: widget.user.uid,
        deviceId: current.deviceId,
        platform: current.platform,
        model: current.model,
        osVersion: current.osVersion,
        pushToken: normalized,
      );
      await registry.markPushTokenSynced(widget.user, normalized);
      if (!mounted) {
        return;
      }
      setState(() {
        _bootstrap = current.copyWith(pushToken: normalized);
      });
    } catch (_) {
      // Token refresh sync is best-effort.
    } finally {
      _syncingTokenRefresh = false;
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<AppController>().strings;

    return FutureBuilder<DeviceBootstrap>(
      future: _future,
      builder: (context, snapshot) {
        if (snapshot.connectionState != ConnectionState.done) {
          return Scaffold(
            body: Center(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const CircularProgressIndicator(),
                  const SizedBox(height: 18),
                  Text(strings.pick(
                      "Preparing your device...", "يتم تجهيز الجهاز...")),
                ],
              ),
            ),
          );
        }

        if (snapshot.hasError) {
          return Scaffold(
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      strings.pick(
                        "Could not prepare the app for this user.",
                        "تعذر تجهيز التطبيق لهذا المستخدم.",
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 12),
                    Text(
                      mapUserError(
                        snapshot.error ??
                            Exception("could not prepare the app for this user"),
                        strings,
                      ),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _bootstrap = null;
                          _future = _bootstrapSession();
                        });
                      },
                      child: Text(strings.pick("Retry", "إعادة المحاولة")),
                    ),
                  ],
                ),
              ),
            ),
          );
        }

        final bootstrap = _bootstrap ?? snapshot.requireData;
        return AppShell(bootstrap: bootstrap);
      },
    );
  }
}
