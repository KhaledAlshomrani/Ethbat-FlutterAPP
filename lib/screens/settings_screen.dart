import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../core/app_controller.dart";
import "../core/error_mapper.dart";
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
                    onTap: () async {
                      final auth = context.read<AuthService>();
                      final messenger = ScaffoldMessenger.of(context);
                      final strings = context.read<AppController>().strings;
                      try {
                        await auth.signOut();
                      } catch (error) {
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(
                              mapUserError(
                                error,
                                strings,
                                fallback: strings.signOutFailed,
                              ),
                            ),
                          ),
                        );
                      }
                    },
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
  List<String>? _latestBackupCodes;
  String? _latestRecoveryKey;

  bool _initializing = false;
  bool _regeneratingBackup = false;
  bool _regeneratingRecoveryKey = false;
  String? _error;

  Future<void> _initRecovery() async {
    final authService = context.read<AuthService>();
    final backendApi = context.read<BackendApi>();

    setState(() {
      _initializing = true;
      _error = null;
    });

    try {
      final token = await authService.idToken();
      final bundle = await backendApi.initRecovery(token);
      if (!mounted) {
        return;
      }
      setState(() {
        _latestBackupCodes = bundle.backupCodes;
        _latestRecoveryKey = bundle.recoveryKey;
      });
      await _showSecretsDialog(
        title: context.read<AppController>().strings.savedNow,
        message: bundle.message,
        backupCodes: bundle.backupCodes,
        recoveryKey: bundle.recoveryKey,
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      final strings = context.read<AppController>().strings;
      if (error is ApiException && error.statusCode == 409) {
        await showDialog<void>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(strings.recoveryAlreadyInitializedTitle),
            content: Text(strings.recoveryAlreadyInitializedBody),
            actions: [
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: Text(strings.ok),
              ),
            ],
          ),
        );
        return;
      }
      setState(() {
        _error = mapUserError(error, strings);
      });
    } finally {
      if (mounted) {
        setState(() {
          _initializing = false;
        });
      }
    }
  }

  Future<bool> _confirmSecurityAction() async {
    final strings = context.read<AppController>().strings;
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(strings.securityActionConfirm),
        content: Text(strings.securityActionWarning),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(strings.cancel),
          ),
          FilledButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(strings.confirm),
          ),
        ],
      ),
    );
    return confirmed ?? false;
  }

  Future<void> _regenerateBackupCodes() async {
    if (!await _confirmSecurityAction()) {
      return;
    }
    if (!mounted) {
      return;
    }

    final authService = context.read<AuthService>();
    final backendApi = context.read<BackendApi>();
    setState(() {
      _regeneratingBackup = true;
      _error = null;
    });

    try {
      final token = await authService.idToken();
      final result = await backendApi.regenerateBackupCodes(token);
      if (!mounted) {
        return;
      }
      setState(() {
        _latestBackupCodes = result.backupCodes;
      });
      await _showSecretsDialog(
        title: context.read<AppController>().strings.regenerateBackupCodes,
        message: result.message,
        backupCodes: result.backupCodes,
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      final strings = context.read<AppController>().strings;
      setState(() {
        _error = mapUserError(error, strings);
      });
    } finally {
      if (mounted) {
        setState(() {
          _regeneratingBackup = false;
        });
      }
    }
  }

  Future<void> _regenerateRecoveryKey() async {
    if (!await _confirmSecurityAction()) {
      return;
    }
    if (!mounted) {
      return;
    }

    final authService = context.read<AuthService>();
    final backendApi = context.read<BackendApi>();
    setState(() {
      _regeneratingRecoveryKey = true;
      _error = null;
    });

    try {
      final token = await authService.idToken();
      final result = await backendApi.regenerateRecoveryKey(token);
      if (!mounted) {
        return;
      }
      setState(() {
        _latestRecoveryKey = result.recoveryKey;
      });
      await _showSecretsDialog(
        title: context.read<AppController>().strings.regenerateRecoveryKey,
        message: result.message,
        recoveryKey: result.recoveryKey,
      );
    } catch (error) {
      if (!mounted) {
        return;
      }
      final strings = context.read<AppController>().strings;
      setState(() {
        _error = mapUserError(error, strings);
      });
    } finally {
      if (mounted) {
        setState(() {
          _regeneratingRecoveryKey = false;
        });
      }
    }
  }

  Future<void> _showSecretsDialog({
    required String title,
    String? message,
    List<String>? backupCodes,
    String? recoveryKey,
  }) async {
    final strings = context.read<AppController>().strings;
    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Text(title),
        content: SingleChildScrollView(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              if (message != null && message.trim().isNotEmpty) ...[
                Text(message.trim()),
                const SizedBox(height: 12),
              ],
              Text(strings.copiedHint),
              const SizedBox(height: 16),
              if (backupCodes != null && backupCodes.isNotEmpty) ...[
                Text(strings.backupCodes, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(strings.backupCodesHelp),
                const SizedBox(height: 8),
                ...backupCodes.map(
                  (code) => Padding(
                    padding: const EdgeInsets.only(bottom: 6),
                    child: SelectableText(code),
                  ),
                ),
                const SizedBox(height: 14),
              ],
              if (recoveryKey != null && recoveryKey.trim().isNotEmpty) ...[
                Text(strings.recoveryKey, style: Theme.of(context).textTheme.titleMedium),
                const SizedBox(height: 4),
                Text(strings.recoveryKeyHelp),
                const SizedBox(height: 8),
                SelectableText(recoveryKey.trim()),
              ],
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(strings.doneSaved),
          ),
        ],
      ),
    );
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
                  Text(strings.recoveryCenter, style: theme.textTheme.titleLarge),
                  const SizedBox(height: 10),
                  Text(
                    strings.pick(
                      "These secrets are your fallback access if your main approval flow is unavailable.",
                      "هذه الأسرار هي وسيلة الطوارئ إذا تعذر مسار الموافقة الأساسي.",
                    ),
                  ),
                  const SizedBox(height: 14),
                  _SecretInfoTile(
                    icon: Icons.password_rounded,
                    title: strings.backupCodes,
                    description: strings.backupCodesHelp,
                  ),
                  const SizedBox(height: 10),
                  _SecretInfoTile(
                    icon: Icons.vpn_key_rounded,
                    title: strings.recoveryKey,
                    description: strings.recoveryKeyHelp,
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
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton.icon(
                      onPressed: _regeneratingBackup ? null : _regenerateBackupCodes,
                      icon: const Icon(Icons.refresh_rounded),
                      label: Text(
                        _regeneratingBackup ? "..." : strings.regenerateBackupCodes,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: OutlinedButton.icon(
                      onPressed:
                          _regeneratingRecoveryKey ? null : _regenerateRecoveryKey,
                      icon: const Icon(Icons.restart_alt_rounded),
                      label: Text(
                        _regeneratingRecoveryKey
                            ? "..."
                            : strings.regenerateRecoveryKey,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          if (_latestBackupCodes != null || _latestRecoveryKey != null) ...[
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.pick(
                        "Latest generated in this session",
                        "آخر قيم مولدة في هذه الجلسة",
                      ),
                      style: theme.textTheme.titleMedium,
                    ),
                    const SizedBox(height: 10),
                    if (_latestBackupCodes != null) ...[
                      Text(strings.backupCodes),
                      const SizedBox(height: 6),
                      ..._latestBackupCodes!.map(
                        (code) => Padding(
                          padding: const EdgeInsets.only(bottom: 6),
                          child: SelectableText(code),
                        ),
                      ),
                      const SizedBox(height: 10),
                    ],
                    if (_latestRecoveryKey != null) ...[
                      Text(strings.recoveryKey),
                      const SizedBox(height: 6),
                      SelectableText(_latestRecoveryKey!),
                    ],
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

class _SecretInfoTile extends StatelessWidget {
  const _SecretInfoTile({
    required this.icon,
    required this.title,
    required this.description,
  });

  final IconData icon;
  final String title;
  final String description;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceContainerHighest.withValues(
              alpha: 0.55,
            ),
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(top: 2),
              child: Icon(icon, size: 22),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleSmall,
                  ),
                  const SizedBox(height: 2),
                  Text(description),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
