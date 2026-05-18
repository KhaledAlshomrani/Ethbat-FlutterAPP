// Import Flutter material widgets
import "package:flutter/material.dart";

// Import Provider for dependency injection and state management
import "package:provider/provider.dart";

// App controller for localization and app-wide state
import "../core/app_controller.dart";

// Converts technical errors into readable messages
import "../core/error_mapper.dart";

// Authentication service
import "../services/auth_service.dart";

// Backend API service
import "../services/backend_api.dart";

// Main settings screen
class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {

    // Localized strings
    final strings =
        context.watch<AppController>().strings;

    // App controller instance
    final controller =
        context.watch<AppController>();

    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),

          children: [

            // Screen title
            Text(
              strings.settings,
              style: Theme.of(context)
                  .textTheme
                  .headlineMedium,
            ),

            const SizedBox(height: 16),

            // Language settings card
            Card(
              child: Padding(
                padding:
                    const EdgeInsets.all(18),

                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [

                    // Language section title
                    Text(strings.language),

                    const SizedBox(height: 12),

                    // Language selection buttons
                    Wrap(
                      spacing: 10,

                      children: [

                        // English language option
                        ChoiceChip(
                          label: Text(
                            strings.english,
                          ),

                          selected:
                              !controller.isArabic,

                          onSelected: (_) =>
                              controller
                                  .setLocaleCode(
                            "en",
                          ),
                        ),

                        // Arabic language option
                        ChoiceChip(
                          label:
                              Text(strings.arabic),

                          selected:
                              controller.isArabic,

                          onSelected: (_) =>
                              controller
                                  .setLocaleCode(
                            "ar",
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Account settings and sign out card
            Card(
              child: Column(
                children: [

                  // Account settings tile
                  ListTile(

                    leading: const Icon(
                      Icons.shield_rounded,
                    ),

                    title: Text(
                      strings.accountSettings,
                    ),

                    subtitle: Text(
                      strings.devicePolicy,
                    ),

                    // Open account settings screen
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute<void>(
                          builder: (_) =>
                              const AccountSettingsScreen(),
                        ),
                      );
                    },
                  ),

                  const Divider(height: 1),

                  // Sign out tile
                  ListTile(

                    leading: const Icon(
                      Icons.logout_rounded,
                    ),

                    title:
                        Text(strings.signOut),

                    onTap: () async {

                      // Get auth service
                      final auth =
                          context.read<AuthService>();

                      // Snackbar messenger
                      final messenger =
                          ScaffoldMessenger.of(
                              context);

                      // Localized strings
                      final strings = context
                          .read<AppController>()
                          .strings;

                      try {

                        // Sign out current user
                        await auth.signOut();

                      } catch (error) {

                        // Show readable sign out error
                        messenger.showSnackBar(
                          SnackBar(
                            content: Text(
                              mapUserError(
                                error,
                                strings,

                                fallback: strings
                                    .signOutFailed,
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

// Account settings screen
class AccountSettingsScreen
    extends StatefulWidget {
  const AccountSettingsScreen({
    super.key,
  });

  @override
  State<AccountSettingsScreen>
      createState() =>
          _AccountSettingsScreenState();
}

// State class for account settings screen
class _AccountSettingsScreenState
    extends State<AccountSettingsScreen> {

  // Stores latest generated backup codes
  List<String>? _latestBackupCodes;

  // Stores latest generated recovery key
  String? _latestRecoveryKey;

  // Loading states
  bool _initializing = false;
  bool _regeneratingBackup = false;
  bool _regeneratingRecoveryKey = false;

  // Stores readable error message
  String? _error;

  // Initializes recovery secrets
  Future<void> _initRecovery() async {

    // Get services
    final authService =
        context.read<AuthService>();

    final backendApi =
        context.read<BackendApi>();

    // Start loading
    setState(() {
      _initializing = true;
      _error = null;
    });

    try {

      // Get Firebase ID token
      final token =
          await authService.idToken();

      // Request recovery bundle from backend
      final bundle =
          await backendApi.initRecovery(
        token,
      );

      if (!mounted) {
        return;
      }

      // Save generated secrets locally
      setState(() {
        _latestBackupCodes =
            bundle.backupCodes;

        _latestRecoveryKey =
            bundle.recoveryKey;
      });

      // Show secrets dialog
      await _showSecretsDialog(
        title: context
            .read<AppController>()
            .strings
            .savedNow,

        message: bundle.message,

        backupCodes: bundle.backupCodes,

        recoveryKey: bundle.recoveryKey,
      );

    } catch (error) {

      if (!mounted) {
        return;
      }

      final strings =
          context.read<AppController>().strings;

      // Special case if recovery already exists
      if (error is ApiException &&
          error.statusCode == 409) {

        await showDialog<void>(
          context: context,

          builder: (context) => AlertDialog(

            title: Text(
              strings
                  .recoveryAlreadyInitializedTitle,
            ),

            content: Text(
              strings
                  .recoveryAlreadyInitializedBody,
            ),

            actions: [

              FilledButton(
                onPressed: () =>
                    Navigator.of(context)
                        .pop(),

                child: Text(strings.ok),
              ),
            ],
          ),
        );

        return;
      }

      // Show readable error
      setState(() {
        _error =
            mapUserError(error, strings);
      });

    } finally {

      if (mounted) {

        // Stop loading
        setState(() {
          _initializing = false;
        });
      }
    }
  }

  // Shows confirmation dialog before security actions
  Future<bool>
      _confirmSecurityAction() async {

    final strings =
        context.read<AppController>().strings;

    // Confirmation dialog
    final confirmed =
        await showDialog<bool>(
              context: context,

              builder: (context) =>
                  AlertDialog(

                title: Text(
                  strings
                      .securityActionConfirm,
                ),

                content: Text(
                  strings
                      .securityActionWarning,
                ),

                actions: [

                  // Cancel button
                  TextButton(
                    onPressed: () =>
                        Navigator.of(context)
                            .pop(false),

                    child:
                        Text(strings.cancel),
                  ),

                  // Confirm button
                  FilledButton(
                    onPressed: () =>
                        Navigator.of(context)
                            .pop(true),

                    child:
                        Text(strings.confirm),
                  ),
                ],
              ),
            ) ??
            false;

    return confirmed;
  }

  // Regenerates backup codes
  Future<void>
      _regenerateBackupCodes() async {

    // Confirm security action first
    if (!await _confirmSecurityAction()) {
      return;
    }

    if (!mounted) {
      return;
    }

    // Get services
    final authService =
        context.read<AuthService>();

    final backendApi =
        context.read<BackendApi>();

    // Start loading
    setState(() {
      _regeneratingBackup = true;
      _error = null;
    });

    try {

      // Get Firebase token
      final token =
          await authService.idToken();

      // Request new backup codes
      final result =
          await backendApi
              .regenerateBackupCodes(
        token,
      );

      if (!mounted) {
        return;
      }

      // Save latest backup codes
      setState(() {
        _latestBackupCodes =
            result.backupCodes;
      });

      // Show generated backup codes
      await _showSecretsDialog(
        title: context
            .read<AppController>()
            .strings
            .regenerateBackupCodes,

        message: result.message,

        backupCodes: result.backupCodes,
      );

    } catch (error) {

      if (!mounted) {
        return;
      }

      // Show readable error
      final strings =
          context.read<AppController>().strings;

      setState(() {
        _error =
            mapUserError(error, strings);
      });

    } finally {

      if (mounted) {

        // Stop loading
        setState(() {
          _regeneratingBackup = false;
        });
      }
    }
  }

  // Regenerates recovery key
  Future<void>
      _regenerateRecoveryKey() async {

    // Confirm action first
    if (!await _confirmSecurityAction()) {
      return;
    }

    if (!mounted) {
      return;
    }

    // Get services
    final authService =
        context.read<AuthService>();

    final backendApi =
        context.read<BackendApi>();

    // Start loading
    setState(() {
      _regeneratingRecoveryKey = true;
      _error = null;
    });

    try {

      // Get Firebase token
      final token =
          await authService.idToken();

      // Request new recovery key
      final result =
          await backendApi
              .regenerateRecoveryKey(
        token,
      );

      if (!mounted) {
        return;
      }

      // Save latest recovery key
      setState(() {
        _latestRecoveryKey =
            result.recoveryKey;
      });

      // Show generated recovery key
      await _showSecretsDialog(
        title: context
            .read<AppController>()
            .strings
            .regenerateRecoveryKey,

        message: result.message,

        recoveryKey:
            result.recoveryKey,
      );

    } catch (error) {

      if (!mounted) {
        return;
      }

      // Show readable error
      final strings =
          context.read<AppController>().strings;

      setState(() {
        _error =
            mapUserError(error, strings);
      });

    } finally {

      if (mounted) {

        // Stop loading
        setState(() {
          _regeneratingRecoveryKey =
              false;
        });
      }
    }
  }
