import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../core/app_controller.dart";
import "../models/app_models.dart";
import "../services/auth_service.dart";
import "../services/backend_api.dart";

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<AppController>().strings;
    final controller = context.watch<AppController>();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Text(
              strings.settings,
              style: Theme.of(context).textTheme.headlineMedium,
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
                    "• ${strings.backendTodo(strings.pick("Regenerate backup codes", "إعادة توليد الرموز"))}",
                  ),
                  const SizedBox(height: 8),
                  Text(
                    "• ${strings.backendTodo(strings.pick("Transfer to new phone", "نقل إلى هاتف جديد"))}",
                  ),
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
