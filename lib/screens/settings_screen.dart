import "package:firebase_auth/firebase_auth.dart";
import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../core/app_controller.dart";
import "../core/formatters.dart";
import "../models/app_models.dart";
import "../services/auth_service.dart";
import "../services/backend_api.dart";
import "../services/device_registry_service.dart";

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({
    super.key,
    required this.bootstrap,
    required this.onBootstrapChanged,
  });

  final DeviceBootstrap bootstrap;
  final ValueChanged<DeviceBootstrap> onBootstrapChanged;

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  late TextEditingController _baseUrlController;
  bool _syncing = false;

  @override
  void initState() {
    super.initState();
    _baseUrlController = TextEditingController(
      text: context.read<AppController>().baseUrl,
    );
  }

  @override
  void dispose() {
    _baseUrlController.dispose();
    super.dispose();
  }

  Future<void> _syncDevice() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) {
      return;
    }
    final registryService = context.read<DeviceRegistryService>();
    final authService = context.read<AuthService>();
    final backendApi = context.read<BackendApi>();
    final strings = context.read<AppController>().strings;

    setState(() {
      _syncing = true;
    });

    try {
      final bootstrap = await registryService.ensureBootstrapped(user);
      final token = await authService.idToken();
      await backendApi.registerDevice(
        token: token,
        userId: user.uid,
        deviceId: bootstrap.deviceId,
        platform: bootstrap.platform,
        model: bootstrap.model,
        osVersion: bootstrap.osVersion,
        pushToken: bootstrap.pushToken,
        publicKey: bootstrap.publicKey,
      );
      widget.onBootstrapChanged(bootstrap);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            strings.pick(
              "Device profile synced.",
              "تمت مزامنة ملف الجهاز.",
            ),
          ),
        ),
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error.toString())),
      );
    } finally {
      if (mounted) {
        setState(() {
          _syncing = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<AppController>().strings;
    final controller = context.watch<AppController>();
    final user = context.watch<User?>();
    final bootstrap = widget.bootstrap;

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(strings.settings,
                style: Theme.of(context).textTheme.headlineMedium),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(user?.email ?? "--"),
                    const SizedBox(height: 12),
                    Text("${strings.deviceId}: ${bootstrap.deviceId}"),
                    const SizedBox(height: 8),
                    Text("${strings.model}: ${bootstrap.model}"),
                    const SizedBox(height: 8),
                    Text(
                        "${strings.pushToken}: ${shortValue(bootstrap.pushToken)}"),
                    const SizedBox(height: 8),
                    Text("Public key: ${shortValue(bootstrap.publicKey)}"),
                    const SizedBox(height: 8),
                    Text("${bootstrap.platform} • ${bootstrap.osVersion}"),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(strings.language),
                    const SizedBox(height: 12),
                    Wrap(
                      spacing: 10,
                      children: [
                        ChoiceChip(
                          label: Text(strings.english),
                          selected: !controller.isArabic,
                          onSelected: (_) => controller.setLocaleCode("en"),
                        ),
                        ChoiceChip(
                          label: Text(strings.arabic),
                          selected: controller.isArabic,
                          onSelected: (_) => controller.setLocaleCode("ar"),
                        ),
                      ],
                    ),
                    const SizedBox(height: 18),
                    TextField(
                      controller: _baseUrlController,
                      decoration: InputDecoration(
                        labelText: strings.backendBaseUrl,
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        Expanded(
                          child: ElevatedButton(
                            onPressed: () => controller.setBaseUrl(
                              _baseUrlController.text,
                            ),
                            child: Text(strings.pick("Save URL", "حفظ الرابط")),
                          ),
                        ),
                        const SizedBox(width: 12),
                        Expanded(
                          child: OutlinedButton(
                            onPressed: _syncing ? null : _syncDevice,
                            child: Text(_syncing ? "..." : strings.syncDevice),
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            if (bootstrap.notices.isNotEmpty)
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(strings.notices),
                      const SizedBox(height: 10),
                      ...bootstrap.notices.map(
                        (notice) => Padding(
                          padding: const EdgeInsets.only(bottom: 8),
                          child: Text("• $notice"),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            const SizedBox(height: 16),
            Card(
              child: Column(
                children: [
                  ListTile(
                    leading: const Icon(Icons.shield_rounded),
                    title: Text(strings.accountSettings),
                    subtitle: Text(strings.devicePolicy),
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) => const AccountSettingsScreen(),
                        ),
                      );
                    },
                  ),
                  const Divider(height: 1),
                  ListTile(
                    leading: const Icon(Icons.logout_rounded),
                    title: Text(strings.signOut),
                    onTap: () => context.read<AuthService>().signOut(),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class AccountSettingsScreen extends StatefulWidget {
  const AccountSettingsScreen({super.key});

  @override
  State<AccountSettingsScreen> createState() => _AccountSettingsScreenState();
}

class _AccountSettingsScreenState extends State<AccountSettingsScreen> {
  RecoveryBundle? _bundle;
  bool _loading = false;
  String? _error;

  Future<void> _initRecovery() async {
    final authService = context.read<AuthService>();
    final backendApi = context.read<BackendApi>();

    setState(() {
      _loading = true;
      _error = null;
    });

    try {
      final token = await authService.idToken();
      final bundle = await backendApi.initRecovery(token);
      if (!mounted) {
        return;
      }
      setState(() {
        _bundle = bundle;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = error.toString();
      });
    } finally {
      if (mounted) {
        setState(() {
          _loading = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<AppController>().strings;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(strings.accountSettings)),
      body: ListView(
        padding: const EdgeInsets.all(20),
        children: [
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(strings.backupCodes, style: theme.textTheme.titleLarge),
                  const SizedBox(height: 8),
                  Text(strings.recoveryNotReady),
                  const SizedBox(height: 16),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _loading ? null : _initRecovery,
                      child: Text(_loading ? "..." : strings.initRecovery),
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 16),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(strings.pick("Upcoming flows", "المهام القادمة")),
                  const SizedBox(height: 12),
                  Text(
                      "• ${strings.backendTodo(strings.pick("Regenerate backup codes", "إعادة توليد الرموز"))}"),
                  const SizedBox(height: 8),
                  Text(
                      "• ${strings.backendTodo(strings.pick("Transfer to new phone", "نقل إلى هاتف جديد"))}"),
                ],
              ),
            ),
          ),
          if (_bundle != null) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(strings.savedNow),
                    const SizedBox(height: 12),
                    Text(strings.backupCodes),
                    const SizedBox(height: 8),
                    ..._bundle!.backupCodes.map(
                      (code) => Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: SelectableText(code),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Text(strings.recoveryKey),
                    const SizedBox(height: 8),
                    SelectableText(_bundle!.recoveryKey),
                  ],
                ),
              ),
            ),
          ],
          if (_error != null) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Text(_error!),
              ),
            ),
          ],
        ],
      ),
    );
  }
}
