import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../core/app_controller.dart";
import "../models/app_models.dart";
import "../services/device_registry_service.dart";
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

  @override
  void initState() {
    super.initState();
    _future = _bootstrap();
  }

  Future<DeviceBootstrap> _bootstrap() {
    return context.read<DeviceRegistryService>().ensureBootstrapped(widget.user);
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
                  Text(strings.pick("Preparing your device...", "يتم تجهيز الجهاز...")),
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
                          _future = _bootstrap();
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

        return AppShell(bootstrap: snapshot.requireData);
      },
    );
  }
}
