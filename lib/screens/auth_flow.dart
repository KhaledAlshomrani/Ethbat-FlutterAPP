// Imports async tools like Future
import "dart:async";

// Imports Flutter UI widgets
import "package:flutter/material.dart";

// Imports Provider for accessing services/controllers
import "package:provider/provider.dart";

// App controller for language, strings, and app state
import "../core/app_controller.dart";

// Maps technical errors into user-friendly messages
import "../core/error_mapper.dart";

// App colors/theme constants
import "../core/app_theme.dart";

// App data models
import "../models/app_models.dart";

// Authentication service
import "../services/auth_service.dart";

// Backend API service
import "../services/backend_api.dart";

// Biometric authentication service
import "../services/biometric_service.dart";

// Device registry service
import "../services/device_registry_service.dart";

// Local storage service
import "../services/local_store.dart";

// Welcome screen shown before login/register
class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  // Opens login or register screen after biometric check
  Future<void> _openAuthFlow(
    BuildContext context,
    Widget page,
  ) async {
    final strings = context.read<AppController>().strings;

    // Shows confirmation dialog before biometric check
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (dialogContext) => AlertDialog(
            title: Text(
              strings.biometricCheckRequiredTitle,
            ),
            content: Text(
              strings.biometricPrecheckBody,
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(dialogContext).pop(false),
                child: Text(strings.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.of(dialogContext).pop(true),
                child: Text(strings.ok),
              ),
            ],
          ),
        ) ??
        false;

    // Stop if user cancels or screen is no longer active
    if (!confirmed || !context.mounted) {
      return;
    }

    // Run biometric authentication
    final biometric = context.read<BiometricService>();
    try {
      await biometric.authenticateOrThrow(strings.biometricReason);
    } on BiometricAuthException catch (error) {
      if (!context.mounted) {
        return;
      }

      // Choose error message based on failure type
      final message = error.failure == BiometricAuthFailure.unavailable
          ? strings.biometricUnavailableHelp
          : strings.biometricFailed;

      // Show error message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
      return;
    }

    if (!context.mounted) {
      return;
    }

    // Open login/register page
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    // Watch app controller so UI updates when language changes
    final controller = context.watch<AppController>();
    final strings = controller.strings;
    final theme = Theme.of(context);

    return Scaffold(
      body: Container(
        // Background gradient
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [
              Color(0xFFE9F4FF),
              Color(0xFFD9EFFF),
              Color(0xFFDCF8FA),
            ],
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              // Language label
              Text(strings.language, style: theme.textTheme.bodySmall),
              const SizedBox(height: 8),

              // Language selector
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
              const SizedBox(height: 16),

              // App title
              Text(
                strings.appTitle,
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontSize: 44,
                ),
              ),
              const SizedBox(height: 12),

              // App tagline
              Text(
                strings.tagline,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: AppTheme.brandBlue.withValues(alpha: 0.9),
                ),
              ),
              const SizedBox(height: 24),

              // Feature 1
              _FeatureStrip(
                icon: Icons.bolt_rounded,
                title: strings.welcomeAlertsTitle,
                subtitle: strings.welcomeAlertsSubtitle,
              ),
              const SizedBox(height: 14),

              // Feature 2
              _FeatureStrip(
                icon: Icons.fingerprint_rounded,
                title: strings.welcomeBiometricTitle,
                subtitle: strings.welcomeBiometricSubtitle,
              ),
              const SizedBox(height: 14),

              // Feature 3
              _FeatureStrip(
                icon: Icons.qr_code_scanner_rounded,
                title: strings.welcomeQrTitle,
                subtitle: strings.welcomeQrSubtitle,
              ),
              const SizedBox(height: 20),

              // Login button
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _openAuthFlow(context, const LoginScreen()),
                  child: Text(strings.login),
                ),
              ),
              const SizedBox(height: 12),

              // Register button
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () =>
                      _openAuthFlow(context, const RegisterScreen()),
                  child: Text(strings.register),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// Login screen
class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

// State for login screen
class _LoginScreenState extends State<LoginScreen> {
  // Form key for validation
  final _formKey = GlobalKey<FormState>();

  // Controllers for email and password fields
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // Tracks loading state
  bool _submitting = false;

  // Stores error message
  String? _error;

  // Simple email validation pattern
  final RegExp _emailPattern = RegExp(r"^[^@\s]+@[^@\s]+\.[^@\s]+$");

  @override
  void dispose() {
    // Dispose controllers to prevent memory leaks
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Handles login submission
  Future<void> _submit() async {
    final app = context.read<AppController>();
    final strings = app.strings;
    final registryService = context.read<DeviceRegistryService>();
    final localStore = context.read<LocalStore>();
    final backendApi = context.read<BackendApi>();

    // Validate form before continuing
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Start loading
    setState(() {
      _submitting = true;
      _error = null;
    });

    // Block challenge actions during login flow
    app.setChallengeActionsBlocked(true);

    final auth = context.read<AuthService>();

    try {
      // Sign in using Firebase Auth
      final credential = await auth.signIn(
        email: _emailController.text,
        password: _passwordController.text,
      );

      if (credential.user != null) {
        // Mark recovery verification as required
        await localStore.setRecoveryVerificationPending(
          credential.user!.uid,
          true,
        );

        // Prepare and sync device info
        final bootstrap = await registryService.ensureBootstrapped(
          credential.user!,
        );

        // Open recovery key verification screen
        final verified = await Navigator.of(context).push<bool>(
              MaterialPageRoute<bool>(
                builder: (_) => _RecoveryKeyVerifyScreen(
                  bootstrap: bootstrap,
                ),
              ),
            ) ??
            false;

        // If recovery key is not verified, sign out
        if (!verified) {
          if (mounted) {
            setState(() {
              _error = strings.recoveryKeyRequiredToContinue;
            });
          }
          await auth.signOut();
          return;
        }

        // Mark recovery verification as completed
        await localStore.setRecoveryVerificationPending(
          credential.user!.uid,
          false,
        );

        // Get Firebase ID token
        final token = await auth.idToken();

        // Register current device with backend
        await backendApi.registerDevice(
          token: token,
          userId: credential.user!.uid,
          deviceId: bootstrap.deviceId,
          platform: bootstrap.platform,
          model: bootstrap.model,
          osVersion: bootstrap.osVersion,
          pushToken: bootstrap.pushToken,
        );

        // Save synced push token locally
        await registryService.markPushTokenSynced(
          credential.user!,
          bootstrap.pushToken,
        );
      }

      if (!mounted) {
        return;
      }

      // Close login screen after success
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) {
        return;
      }

      // Show readable error message
      setState(() {
        _error = mapUserError(error, strings);
      });
    } finally {
      // Unblock challenge actions
      app.setChallengeActionsBlocked(false);

      // Stop loading
      if (mounted) {
        setState(() {
          _submitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<AppController>().strings;

    return _AuthFrame(
      title: strings.login,
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            // Email input
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(labelText: strings.email),
              validator: (value) {
                final normalized = value?.trim() ?? "";
                if (normalized.isEmpty) {
                  return strings.requiredField;
                }
                if (!_emailPattern.hasMatch(normalized)) {
                  return strings.invalidEmailAddress;
                }
                return null;
              },
            ),
            const SizedBox(height: 14),

            // Password input
            TextFormField(
              controller: _passwordController,
              obscureText: true,
              decoration: InputDecoration(labelText: strings.password),
              validator: (value) {
                if ((value ?? "").trim().isEmpty) {
                  return strings.requiredField;
                }
                return null;
              },
            ),

            // Error message
            if (_error != null) ...[
              const SizedBox(height: 14),
              _InlineError(message: _error!),
            ],
            const SizedBox(height: 18),

            // Login submit button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submitting ? null : _submit,
                child: Text(_submitting ? "..." : strings.login),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Register screen
class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

// State for register screen
class _RegisterScreenState extends State<RegisterScreen> {
  // Form key for validation
  final _formKey = GlobalKey<FormState>();

  // Input controllers
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  // Tracks loading state
  bool _submitting = false;

  // Stores error message
  String? _error;

  // Simple email validation pattern
  final RegExp _emailPattern = RegExp(r"^[^@\s]+@[^@\s]+\.[^@\s]+$");

  @override
  void dispose() {
    // Dispose controllers to prevent memory leaks
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  // Handles register submission
  Future<void> _submit() async {
    final strings = context.read<AppController>().strings;
    final registryService = context.read<DeviceRegistryService>();
    final backendApi = context.read<BackendApi>();

    // Validate form before continuing
    if (!_formKey.currentState!.validate()) {
      return;
    }

    // Start loading
    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      final auth = context.read<AuthService>();

      // Create Firebase account
      final credential = await auth.register(
        email: _emailController.text,
        password: _passwordController.text,
      );

      // Build full name from first and last name
      final fullName =
          "${_firstNameController.text.trim()} ${_lastNameController.text.trim()}"
              .trim();

      // Save display name in Firebase user profile
      if (fullName.isNotEmpty) {
        await credential.user?.updateDisplayName(fullName);
      }

      // Prepare device data
      DeviceBootstrap? bootstrap;
      if (credential.user != null) {
        bootstrap = await registryService.ensureBootstrapped(credential.user!);
      }

      // Get Firebase ID token
      final token = await auth.idToken();

      // Register device in backend
      if (credential.user != null && bootstrap != null) {
        await backendApi.registerDevice(
          token: token,
          userId: credential.user!.uid,
          deviceId: bootstrap.deviceId,
          platform: bootstrap.platform,
          model: bootstrap.model,
          osVersion: bootstrap.osVersion,
          pushToken: bootstrap.pushToken,
        );

        // Save synced push token locally
        await registryService.markPushTokenSynced(
          credential.user!,
          bootstrap.pushToken,
        );
      }

      // Generate recovery key and backup codes
      RecoveryBundle? bundle;
      try {
        bundle = await backendApi.initRecovery(token);
      } catch (_) {
        bundle = null;
      }

      if (!mounted) {
        return;
      }

      // Show recovery values to user if generated successfully
      if (bundle != null) {
        await showDialog<void>(
          context: context,
          barrierDismissible: false,
          builder: (_) => _RecoveryBundleDialog(bundle: bundle!),
        );
      }

      if (!mounted) {
        return;
      }

      // Return to first screen
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (error) {
      if (!mounted) {
        return;
      }

      // Show readable error message
      setState(() {
        _error = mapUserError(error, strings);
      });
    } finally {
      // Stop loading
      if (mounted) {
        setState(() {
          _submitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<AppController>().strings;

    return _AuthFrame(
      title: strings.createAccount,
      child: Form(
        key: _formKey,
        child: Column(
          children: [
            // First name input
            TextFormField(
              controller: _firstNameController,
              decoration: InputDecoration(labelText: strings.firstName),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? strings.requiredField
                  : null,
            ),
            const SizedBox(height: 14),

            // Last name input
            TextFormField(
              controller: _lastNameController,
              decoration: InputDecoration(labelText: strings.lastName),
            ),
            const SizedBox(height: 14),

            // Email input
            TextFormField(
              controller: _emailController,
              keyboardType: TextInputType.emailAddress,
              decoration: InputDecoration(labelText: strings.email),
              validator: (value) {
                final normalized = value?.trim() ?? "";
                if (normalized.isEmpty) {
                  return strings.requiredField;
                }
                if (!_emailPattern.hasMatch(normalized)) {
                  return strings.invalidEmailAddress;
                }
                return null;
              },
            ),
            const SizedBox(height: 14),

            // Password input
            TextFormField(
              controller: _passwordController,
              obscureText: true,
              decoration: InputDecoration(labelText: strings.password),
              validator: (value) {
                final normalized = value ?? "";
                if (normalized.trim().isEmpty) {
                  return strings.requiredField;
                }
                if (normalized.length < 8) {
                  return strings.passwordMinLength(8);
                }
                return null;
              },
            ),

            // Error message
            if (_error != null) ...[
              const SizedBox(height: 14),
              _InlineError(message: _error!),
            ],
            const SizedBox(height: 18),

            // Register submit button
            SizedBox(
              width: double.infinity,
              child: ElevatedButton(
                onPressed: _submitting ? null : _submit,
                child: Text(_submitting ? "..." : strings.createAccount),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Reusable frame for login/register/recovery screens
class _AuthFrame extends StatelessWidget {
  const _AuthFrame({
    required this.title,
    required this.child,
  });

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(24),
          children: [
            // Screen title
            Text(title, style: theme.textTheme.headlineMedium),
            const SizedBox(height: 18),

            // Card containing the form/content
            Card(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: child,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Reusable feature card used on welcome screen
class _FeatureStrip extends StatelessWidget {
  const _FeatureStrip({
    required this.icon,
    required this.title,
    required this.subtitle,
  });

  final IconData icon;
  final String title;
  final String subtitle;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.88),
        borderRadius: BorderRadius.circular(22),
        border: Border.all(
          color: AppTheme.brandBlue.withValues(alpha: 0.12),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Row(
          children: [
            // Feature icon
            Icon(icon, size: 28, color: AppTheme.brandNavy),
            const SizedBox(width: 14),

            // Feature title and subtitle
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: Theme.of(context).textTheme.titleLarge?.copyWith(
                          fontSize: 16,
                        ),
                  ),
                  const SizedBox(height: 4),
                  Text(subtitle),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// Reusable inline error box
class _InlineError extends StatelessWidget {
  const _InlineError({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    return DecoratedBox(
      decoration: BoxDecoration(
        color: const Color(0xFFFFE3DE),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(12),
        child: Text(message),
      ),
    );
  }
}

// Dialog that shows backup codes and recovery key after registration
class _RecoveryBundleDialog extends StatelessWidget {
  const _RecoveryBundleDialog({required this.bundle});

  final RecoveryBundle bundle;

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<AppController>().strings;

    return AlertDialog(
      title: Text(strings.savedNow),
      content: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            // Recovery explanation
            Text(
              strings.pick(
                "These recovery secrets protect your account if your normal approve flow is unavailable.",
                "هذه أسرار الاسترداد تحمي حسابك إذا تعذر مسار الموافقة المعتاد.",
              ),
            ),
            const SizedBox(height: 12),

            // Reminder to save secrets outside the app
            Text(strings.copiedHint),
            const SizedBox(height: 16),

            // Backup codes section
            Text(
              strings.backupCodes,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(strings.backupCodesHelp),
            const SizedBox(height: 8),

            // Display each backup code
            ...bundle.backupCodes.map(
              (code) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: SelectableText(code),
              ),
            ),
            const SizedBox(height: 14),

            // Recovery key section
            Text(
              strings.recoveryKey,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(strings.recoveryKeyHelp),
            const SizedBox(height: 8),

            // Display recovery key
            SelectableText(bundle.recoveryKey),
          ],
        ),
      ),
      actions: [
        // Close dialog after user confirms saving values
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(strings.doneSaved),
        ),
      ],
    );
  }
}

// Screen used to verify recovery key after login
class _RecoveryKeyVerifyScreen extends StatefulWidget {
  const _RecoveryKeyVerifyScreen({required this.bootstrap});

  final DeviceBootstrap bootstrap;

  @override
  State<_RecoveryKeyVerifyScreen> createState() =>
      _RecoveryKeyVerifyScreenState();
}

// State for recovery key verification screen
class _RecoveryKeyVerifyScreenState extends State<_RecoveryKeyVerifyScreen> {
  // Controller for recovery key input
  final _controller = TextEditingController();

  // Tracks loading state
  bool _submitting = false;

  // Stores error message
  String? _error;

  @override
  void initState() {
    super.initState();

    // Block challenge actions while recovery key verification is required
    context.read<AppController>().setChallengeActionsBlocked(true);
  }

  @override
  void dispose() {
    // Dispose controller to prevent memory leaks
    _controller.dispose();
    super.dispose();
  }

  // Submits recovery key to backend for verification
  Future<void> _submit() async {
    final strings = context.read<AppController>().strings;

    // Normalize recovery key input
    final value = _controller.text.trim().toUpperCase();

    // Validate empty input
    if (value.isEmpty) {
      setState(() {
        _error = strings.requiredField;
      });
      return;
    }

    // Start loading
    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      final auth = context.read<AuthService>();

      // Get Firebase ID token
      final token = await auth.idToken();

      // Verify recovery key with backend
      await context.read<BackendApi>().verifyRecoveryKey(
            token: token,
            recoveryKey: value,
            deviceId: widget.bootstrap.deviceId,
            platform: widget.bootstrap.platform,
            model: widget.bootstrap.model,
            osVersion: widget.bootstrap.osVersion,
            pushToken: widget.bootstrap.pushToken,
          );

      if (!mounted) {
        return;
      }

      // Return true to login screen if verification succeeds
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) {
        return;
      }

      // Convert error to user-friendly message
      String mapped = mapUserError(error, strings);

      // Show detailed server error for 500+ errors
      if (error is ApiException &&
          (error.statusCode ?? 0) >= 500 &&
          error.message.trim().isNotEmpty) {
        mapped = strings.pick(
          "Server error: ${error.message}",
          "خطأ من الخادم: ${error.message}",
        );
      }

      // Show error
      setState(() {
        _error = mapped;
      });
    } finally {
      // Stop loading
      if (mounted) {
        setState(() {
          _submitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<AppController>().strings;

    return _AuthFrame(
      title: strings.recoveryKeyLoginTitle,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Explanation text
          Text(strings.recoveryKeyLoginBody),
          const SizedBox(height: 12),

          // Recovery key input
          TextField(
            controller: _controller,
            textCapitalization: TextCapitalization.characters,
            autocorrect: false,
            enableSuggestions: false,
            decoration: InputDecoration(labelText: strings.recoveryKey),
          ),

          // Error message
          if (_error != null) ...[
            const SizedBox(height: 14),
            _InlineError(message: _error!),
          ],
          const SizedBox(height: 18),

          // Cancel and verify buttons
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _submitting
                      ? null
                      : () => Navigator.of(context).pop(false),
                  child: Text(strings.cancel),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: ElevatedButton(
                  onPressed: _submitting ? null : _submit,
                  child: Text(
                    _submitting ? "..." : strings.verifyRecoveryKeyAction,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
