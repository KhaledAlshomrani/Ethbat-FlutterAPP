import "dart:async";

import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../core/app_controller.dart";
import "../core/error_mapper.dart";
import "../core/app_theme.dart";
import "../models/app_models.dart";
import "../services/auth_service.dart";
import "../services/backend_api.dart";
import "../services/biometric_service.dart";
import "../services/device_registry_service.dart";
import "../services/local_store.dart";

class WelcomeScreen extends StatelessWidget {
  const WelcomeScreen({super.key});

  Future<void> _openAuthFlow(
    BuildContext context,
    Widget page,
  ) async {
    final strings = context.read<AppController>().strings;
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

    if (!confirmed || !context.mounted) {
      return;
    }

    final biometric = context.read<BiometricService>();
    try {
      await biometric.authenticateOrThrow(strings.biometricReason);
    } on BiometricAuthException catch (error) {
      if (!context.mounted) {
        return;
      }
      final message = error.failure == BiometricAuthFailure.unavailable
          ? strings.biometricUnavailableHelp
          : strings.biometricFailed;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );
      return;
    }

    if (!context.mounted) {
      return;
    }
    await Navigator.of(
      context,
    ).push(MaterialPageRoute<void>(builder: (_) => page));
  }

  @override
  Widget build(BuildContext context) {
    final controller = context.watch<AppController>();
    final strings = controller.strings;
    final theme = Theme.of(context);

    return Scaffold(
      body: Container(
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
              Text(strings.language, style: theme.textTheme.bodySmall),
              const SizedBox(height: 8),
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
              Text(
                strings.appTitle,
                style: theme.textTheme.headlineLarge?.copyWith(
                  fontSize: 44,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                strings.tagline,
                style: theme.textTheme.bodyLarge?.copyWith(
                  color: AppTheme.brandBlue.withValues(alpha: 0.9),
                ),
              ),
              const SizedBox(height: 24),
              _FeatureStrip(
                icon: Icons.bolt_rounded,
                title: strings.welcomeAlertsTitle,
                subtitle: strings.welcomeAlertsSubtitle,
              ),
              const SizedBox(height: 14),
              _FeatureStrip(
                icon: Icons.fingerprint_rounded,
                title: strings.welcomeBiometricTitle,
                subtitle: strings.welcomeBiometricSubtitle,
              ),
              const SizedBox(height: 14),
              _FeatureStrip(
                icon: Icons.qr_code_scanner_rounded,
                title: strings.welcomeQrTitle,
                subtitle: strings.welcomeQrSubtitle,
              ),
              const SizedBox(height: 20),
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => _openAuthFlow(context, const LoginScreen()),
                  child: Text(strings.login),
                ),
              ),
              const SizedBox(height: 12),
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

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _submitting = false;
  String? _error;
  final RegExp _emailPattern = RegExp(r"^[^@\s]+@[^@\s]+\.[^@\s]+$");

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final app = context.read<AppController>();
    final strings = app.strings;
    final registryService = context.read<DeviceRegistryService>();
    final localStore = context.read<LocalStore>();
    final backendApi = context.read<BackendApi>();
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });
    app.setChallengeActionsBlocked(true);

    final auth = context.read<AuthService>();
    try {
      final credential = await auth.signIn(
        email: _emailController.text,
        password: _passwordController.text,
      );
      if (credential.user != null) {
        await localStore.setRecoveryVerificationPending(credential.user!.uid, true);
        final bootstrap = await registryService.ensureBootstrapped(
          credential.user!,
        );
        final verified = await Navigator.of(context).push<bool>(
              MaterialPageRoute<bool>(
                builder: (_) => _RecoveryKeyVerifyScreen(
                  bootstrap: bootstrap,
                ),
              ),
            ) ??
            false;
        if (!verified) {
          if (mounted) {
            setState(() {
              _error = strings.recoveryKeyRequiredToContinue;
            });
          }
          await auth.signOut();
          return;
        }
        await localStore.setRecoveryVerificationPending(credential.user!.uid, false);
        final token = await auth.idToken();
        await backendApi.registerDevice(
          token: token,
          userId: credential.user!.uid,
          deviceId: bootstrap.deviceId,
          platform: bootstrap.platform,
          model: bootstrap.model,
          osVersion: bootstrap.osVersion,
          pushToken: bootstrap.pushToken,
        );
        await registryService.markPushTokenSynced(
          credential.user!,
          bootstrap.pushToken,
        );
      }
      if (!mounted) {
        return;
      }
      Navigator.of(context).pop();
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = mapUserError(error, strings);
      });
    } finally {
      app.setChallengeActionsBlocked(false);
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
            if (_error != null) ...[
              const SizedBox(height: 14),
              _InlineError(message: _error!),
            ],
            const SizedBox(height: 18),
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

class RegisterScreen extends StatefulWidget {
  const RegisterScreen({super.key});

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _submitting = false;
  String? _error;
  final RegExp _emailPattern = RegExp(r"^[^@\s]+@[^@\s]+\.[^@\s]+$");

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final strings = context.read<AppController>().strings;
    final registryService = context.read<DeviceRegistryService>();
    final backendApi = context.read<BackendApi>();
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      final auth = context.read<AuthService>();
      final credential = await auth.register(
        email: _emailController.text,
        password: _passwordController.text,
      );

      final fullName =
          "${_firstNameController.text.trim()} ${_lastNameController.text.trim()}"
              .trim();
      if (fullName.isNotEmpty) {
        await credential.user?.updateDisplayName(fullName);
      }

      DeviceBootstrap? bootstrap;
      if (credential.user != null) {
        bootstrap = await registryService.ensureBootstrapped(credential.user!);
      }

      final token = await auth.idToken();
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
        await registryService.markPushTokenSynced(
          credential.user!,
          bootstrap.pushToken,
        );
      }

      RecoveryBundle? bundle;
      try {
        bundle = await backendApi.initRecovery(token);
      } catch (_) {
        bundle = null;
      }

      if (!mounted) {
        return;
      }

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
      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (error) {
      if (!mounted) {
        return;
      }
      setState(() {
        _error = mapUserError(error, strings);
      });
    } finally {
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
            TextFormField(
              controller: _firstNameController,
              decoration: InputDecoration(labelText: strings.firstName),
              validator: (value) => (value == null || value.trim().isEmpty)
                  ? strings.requiredField
                  : null,
            ),
            const SizedBox(height: 14),
            TextFormField(
              controller: _lastNameController,
              decoration: InputDecoration(labelText: strings.lastName),
            ),
            const SizedBox(height: 14),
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
            if (_error != null) ...[
              const SizedBox(height: 14),
              _InlineError(message: _error!),
            ],
            const SizedBox(height: 18),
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
            Text(title, style: theme.textTheme.headlineMedium),
            const SizedBox(height: 18),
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
            Icon(icon, size: 28, color: AppTheme.brandNavy),
            const SizedBox(width: 14),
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
            Text(
              strings.pick(
                "These recovery secrets protect your account if your normal approve flow is unavailable.",
                "هذه أسرار الاسترداد تحمي حسابك إذا تعذر مسار الموافقة المعتاد.",
              ),
            ),
            const SizedBox(height: 12),
            Text(strings.copiedHint),
            const SizedBox(height: 16),
            Text(
              strings.backupCodes,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(strings.backupCodesHelp),
            const SizedBox(height: 8),
            ...bundle.backupCodes.map(
              (code) => Padding(
                padding: const EdgeInsets.only(bottom: 6),
                child: SelectableText(code),
              ),
            ),
            const SizedBox(height: 14),
            Text(
              strings.recoveryKey,
              style: Theme.of(context).textTheme.titleMedium,
            ),
            const SizedBox(height: 4),
            Text(strings.recoveryKeyHelp),
            const SizedBox(height: 8),
            SelectableText(bundle.recoveryKey),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: Text(strings.doneSaved),
        ),
      ],
    );
  }
}

class _RecoveryKeyVerifyScreen extends StatefulWidget {
  const _RecoveryKeyVerifyScreen({required this.bootstrap});

  final DeviceBootstrap bootstrap;

  @override
  State<_RecoveryKeyVerifyScreen> createState() => _RecoveryKeyVerifyScreenState();
}

class _RecoveryKeyVerifyScreenState extends State<_RecoveryKeyVerifyScreen> {
  final _controller = TextEditingController();
  bool _submitting = false;
  String? _error;

  @override
  void initState() {
    super.initState();
    context.read<AppController>().setChallengeActionsBlocked(true);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    final strings = context.read<AppController>().strings;
    final value = _controller.text.trim().toUpperCase();
    if (value.isEmpty) {
      setState(() {
        _error = strings.requiredField;
      });
      return;
    }

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      final auth = context.read<AuthService>();
      final token = await auth.idToken();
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
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) {
        return;
      }
      String mapped = mapUserError(error, strings);
      if (error is ApiException &&
          (error.statusCode ?? 0) >= 500 &&
          error.message.trim().isNotEmpty) {
        mapped = strings.pick(
          "Server error: ${error.message}",
          "خطأ من الخادم: ${error.message}",
        );
      }
      setState(() {
        _error = mapped;
      });
    } finally {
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
          Text(strings.recoveryKeyLoginBody),
          const SizedBox(height: 12),
          TextField(
            controller: _controller,
            textCapitalization: TextCapitalization.characters,
            autocorrect: false,
            enableSuggestions: false,
            decoration: InputDecoration(labelText: strings.recoveryKey),
          ),
          if (_error != null) ...[
            const SizedBox(height: 14),
            _InlineError(message: _error!),
          ],
          const SizedBox(height: 18),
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
