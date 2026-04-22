import "dart:async";

import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../core/app_controller.dart";
import "../models/app_models.dart";
import "../services/auth_service.dart";
import "../services/backend_api.dart";
import "../services/device_registry_service.dart";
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
    _future = _bootstrapAndRegister();
  }

  @override
  void didUpdateWidget(covariant _BootstrapGate oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.user.uid != widget.user.uid) {
      _tokenRefreshSubscription?.cancel();
      _bootstrap = null;
      _future = _bootstrapAndRegister();
    }
  }

  @override
  void dispose() {
    _tokenRefreshSubscription?.cancel();
    super.dispose();
  }

  Future<DeviceBootstrap> _bootstrapAndRegister() async {
    final registry = context.read<DeviceRegistryService>();
    final backendApi = context.read<BackendApi>();
    final authService = context.read<AuthService>();

    var bootstrap = await registry.ensureBootstrapped(widget.user);
    try {
      final token = await authService.idToken();
      await backendApi.registerDevice(
        token: token,
        userId: widget.user.uid,
        deviceId: bootstrap.deviceId,
        platform: bootstrap.platform,
        model: bootstrap.model,
        osVersion: bootstrap.osVersion,
        pushToken: bootstrap.pushToken,
        publicKey: bootstrap.publicKey,
      );
    } catch (error) {
      bootstrap = bootstrap.copyWith(
        notices: [
          ...bootstrap.notices,
          "Could not sync backend registration: $error",
        ],
      );
    }

    _bootstrap = bootstrap;
    _attachTokenRefreshListener();
    return bootstrap;
  }

  void _attachTokenRefreshListener() {
    _tokenRefreshSubscription?.cancel();
    _tokenRefreshSubscription = context
        .read<MessagingService>()
        .onTokenRefresh
        .listen(_handleTokenRefresh);
  }

  Future<void> _handleTokenRefresh(String token) async {
    final normalized = token.trim();
    if (normalized.isEmpty || !mounted || _syncingTokenRefresh) {
      return;
    }
    _syncingTokenRefresh = true;

    final registry = context.read<DeviceRegistryService>();
    final backendApi = context.read<BackendApi>();
    final authService = context.read<AuthService>();
    try {
      final bootstrap = await registry.syncPushToken(widget.user, normalized);
      final idToken = await authService.idToken();
      await backendApi.registerDevice(
        token: idToken,
        userId: widget.user.uid,
        deviceId: bootstrap.deviceId,
        platform: bootstrap.platform,
        model: bootstrap.model,
        osVersion: bootstrap.osVersion,
        pushToken: normalized,
        publicKey: bootstrap.publicKey,
      );
      if (!mounted) {
        return;
      }
      setState(() {
        _bootstrap = bootstrap;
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
                      snapshot.error.toString(),
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: 16),
                    ElevatedButton(
                      onPressed: () {
                        setState(() {
                          _bootstrap = null;
                          _future = _bootstrapAndRegister();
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
