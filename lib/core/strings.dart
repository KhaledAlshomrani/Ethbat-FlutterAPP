// This class stores all text used in the app.
// It supports English and Arabic by choosing the correct text based on isArabic.
class Strings {
  const Strings({required this.isArabic});

  // Determines the current language.
  // true = Arabic, false = English
  final bool isArabic;

  // Returns Arabic text if isArabic is true, otherwise returns English text.
  String pick(String en, String ar) => isArabic ? ar : en;

  // App name
  String get appTitle => pick("Ethbat", "\u0625\u062b\u0628\u0627\u062a");

  // App short description
  String get tagline => pick(
        "Tap-to-approve authentication.",
        "\u0645\u0635\u0627\u062f\u0642\u0629 \u0628\u0627\u0644\u0636\u063a\u0637 \u0644\u0644\u0645\u0648\u0627\u0641\u0642\u0629 \u0639\u0644\u0649 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062f\u062e\u0648\u0644.",
      );

  // Login button/text
  String get login => pick("Login", "\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062f\u062e\u0648\u0644");

  // Register button/text
  String get register => pick("Register", "\u0625\u0646\u0634\u0627\u0621 \u062d\u0633\u0627\u0628");

  // Email field label
  String get email => pick("Email", "\u0627\u0644\u0628\u0631\u064a\u062f \u0627\u0644\u0625\u0644\u0643\u062a\u0631\u0648\u0646\u064a");

  // Password field label
  String get password => pick("Password", "\u0643\u0644\u0645\u0629 \u0627\u0644\u0645\u0631\u0648\u0631");

  // First name field label
  String get firstName => pick("First name", "\u0627\u0644\u0627\u0633\u0645 \u0627\u0644\u0623\u0648\u0644");

  // Last name field label
  String get lastName => pick("Last name", "\u0627\u0633\u0645 \u0627\u0644\u0639\u0627\u0626\u0644\u0629");

  // Create account button/text
  String get createAccount => pick("Create account", "\u0625\u0646\u0634\u0627\u0621 \u0627\u0644\u062d\u0633\u0627\u0628");

  // Bottom navigation: Home
  String get home => pick("Home", "\u0627\u0644\u0631\u0626\u064a\u0633\u064a\u0629");

  // Bottom navigation: Link
  String get link => pick("Link", "\u0627\u0644\u0631\u0628\u0637");

  // Bottom navigation: Settings
  String get settings => pick("Settings", "\u0627\u0644\u0625\u0639\u062f\u0627\u062f\u0627\u062a");

  // Account settings title
  String get accountSettings => pick("Account settings", "\u0625\u0639\u062f\u0627\u062f\u0627\u062a \u0627\u0644\u062d\u0633\u0627\u0628");

  // Recent activity section title
  String get recentActivity => pick("Recent activity", "\u0627\u0644\u0646\u0634\u0627\u0637 \u0627\u0644\u0623\u062e\u064a\u0631");

  // Message shown when a login challenge is waiting
  String get challengeWaiting => pick("Pending request", "\u0637\u0644\u0628 \u0645\u0639\u0644\u0642");

  // Approve button text
  String get approve => pick("Approve", "\u0645\u0648\u0627\u0641\u0642\u0629");

  // Deny button text
  String get deny => pick("Deny", "\u0631\u0641\u0636");

  // Message shown when biometric verification is needed
  String get biometricReason => pick(
        "Verify with biometrics to confirm this action.",
        "\u062a\u062d\u0642\u0642 \u0628\u0627\u0644\u0628\u0635\u0645\u0629 \u0623\u0648 \u0627\u0644\u0648\u062c\u0647 \u0644\u062a\u0623\u0643\u064a\u062f \u0627\u0644\u0639\u0645\u0644\u064a\u0629.",
      );

  // Title for biometric check dialog
  String get biometricCheckRequiredTitle => pick(
        "Biometric Check Required",
        "\u0645\u0637\u0644\u0648\u0628 \u0627\u0644\u062a\u062d\u0642\u0642 \u0627\u0644\u062d\u064a\u0648\u064a",
      );

  // Body text for biometric pre-check
  String get biometricPrecheckBody => pick(
        "Before continuing, we need to verify that biometric authentication is working on this device.",
        "\u0642\u0628\u0644 \u0627\u0644\u0645\u062a\u0627\u0628\u0639\u0629\u060c \u0646\u062d\u062a\u0627\u062c \u0625\u0644\u0649 \u0627\u0644\u062a\u0623\u0643\u062f \u0623\u0646 \u0627\u0644\u062a\u062d\u0642\u0642 \u0627\u0644\u062d\u064a\u0648\u064a \u064a\u0639\u0645\u0644 \u0639\u0644\u0649 \u0647\u0630\u0627 \u0627\u0644\u062c\u0647\u0627\u0632.",
      );

  // OK button text
  String get ok => pick("OK", "\u062d\u0633\u0646\u0627\u064b");

  // Help message when biometrics are not available
  String get biometricUnavailableHelp => pick(
        "Biometric authentication is unavailable on this device. Please enable fingerprint or face unlock in your phone settings.",
        "\u0627\u0644\u062a\u062d\u0642\u0642 \u0627\u0644\u062d\u064a\u0648\u064a \u063a\u064a\u0631 \u0645\u062a\u0627\u062d \u0639\u0644\u0649 \u0647\u0630\u0627 \u0627\u0644\u062c\u0647\u0627\u0632. \u064a\u0631\u062c\u0649 \u062a\u0641\u0639\u064a\u0644 \u0628\u0635\u0645\u0629 \u0627\u0644\u0625\u0635\u0628\u0639 \u0623\u0648 \u0641\u062a\u062d \u0627\u0644\u0648\u062c\u0647 \u0645\u0646 \u0625\u0639\u062f\u0627\u062f\u0627\u062a \u0627\u0644\u0647\u0627\u062a\u0641.",
      );

  // This text is shown when linking a website
  String get linkWebsite => pick("Link a website", "\u0631\u0628\u0637 \u0645\u0648\u0642\u0639");

  // Section title for linked websites/integrators
  String get linkedIntegrators => pick("Linked integrators", "\u0627\u0644\u0645\u0648\u0627\u0642\u0639 \u0627\u0644\u0645\u0631\u062a\u0628\u0637\u0629");

  // Empty state when no websites are linked
  String get noLinkedIntegrators => pick(
        "No linked integrators yet.",
        "\u0644\u0627 \u062a\u0648\u062c\u062f \u0645\u0648\u0627\u0642\u0639 \u0645\u0631\u062a\u0628\u0637\u0629 \u062d\u062a\u0649 \u0627\u0644\u0622\u0646.",
      );

  // Remove website link button
  String get unlink => pick("Remove link", "\u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u0631\u0628\u0637");

  // Add website link button
  String get addLink => pick("Add link", "\u0625\u0636\u0627\u0641\u0629 \u0631\u0628\u0637");

  // Confirmation dialog title before removing a linked website
  String get unlinkConfirmTitle => pick("Remove this integrator link?", "\u0647\u0644 \u062a\u0631\u064a\u062f \u0625\u0644\u063a\u0627\u0621 \u0647\u0630\u0627 \u0627\u0644\u0631\u0628\u0637\u061f");

  // Confirmation dialog body before removing a linked website
  String get unlinkConfirmBody => pick(
        "You can re-link it later from the plus button.",
        "\u064a\u0645\u0643\u0646\u0643 \u0625\u0639\u0627\u062f\u0629 \u0627\u0644\u0631\u0628\u0637 \u0644\u0627\u062d\u0642\u0627\u064b \u0645\u0646 \u0632\u0631 \u0627\u0644\u0625\u0636\u0627\u0641\u0629.",
      );

  // Cancel button
  String get cancel => pick("Cancel", "\u0625\u0644\u063a\u0627\u0621");

  // Confirm button
  String get confirm => pick("Confirm", "\u062a\u0623\u0643\u064a\u062f");

  // Success message after link removal
  String get unlinkSuccess => pick("Link removed.", "\u062a\u0645 \u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u0631\u0628\u0637.");

  // Error message if link removal fails
  String get unlinkFailed => pick("Could not remove link.", "\u062a\u0639\u0630\u0631 \u0625\u0644\u063a\u0627\u0621 \u0627\u0644\u0631\u0628\u0637.");

  // Error message if biometric verification fails
  String get biometricFailed => pick("Biometric verification failed.", "\u0641\u0634\u0644 \u0627\u0644\u062a\u062d\u0642\u0642 \u0627\u0644\u062d\u064a\u0648\u064a.");

  // QR scan option
  String get scanQr => pick("Scan QR code", "\u0645\u0633\u062d \u0631\u0645\u0632 QR");

  // 6-digit code option
  String get use6DigitCode => pick("Use 6-digit code", "\u0627\u0633\u062a\u062e\u062f\u0627\u0645 \u0627\u0644\u0631\u0645\u0632 \u0627\u0644\u0645\u0643\u0648\u0646 \u0645\u0646 6 \u0623\u0631\u0642\u0627\u0645");

  // 6-digit code field label
  String get code6Digit => pick("6-digit code", "\u0631\u0645\u0632 6 \u0623\u0631\u0642\u0627\u0645");

  // Submit button text
  String get submit => pick("Submit", "\u0625\u0631\u0633\u0627\u0644");

  // Language settings label
  String get language => pick("Language", "\u0627\u0644\u0644\u063a\u0629");

  // English language option
  String get english => pick("English", "English");

  // Arabic language option
  String get arabic => pick("Arabic", "\u0627\u0644\u0639\u0631\u0628\u064a\u0629");

  // Welcome screen feature title: alerts
  String get welcomeAlertsTitle => pick("Instant challenge alerts", "\u062a\u0646\u0628\u064a\u0647\u0627\u062a \u0627\u0644\u062a\u062d\u062f\u064a \u0627\u0644\u0641\u0648\u0631\u064a\u0629");

  // Welcome screen feature subtitle: alerts
  String get welcomeAlertsSubtitle => pick(
        "Get notified as soon as a login request reaches your account.",
        "\u062a\u0635\u0644\u0643 \u0625\u0634\u0639\u0627\u0631\u0627\u062a \u0645\u0628\u0627\u0634\u0631\u0629 \u0639\u0646\u062f \u0648\u0635\u0648\u0644 \u0637\u0644\u0628 \u062a\u0633\u062c\u064a\u0644 \u062f\u062e\u0648\u0644 \u0625\u0644\u0649 \u062d\u0633\u0627\u0628\u0643.",
      );

  // Welcome screen feature title: biometrics
  String get welcomeBiometricTitle => pick("Biometric approval", "\u0627\u0644\u0645\u0648\u0627\u0641\u0642\u0629 \u0639\u0628\u0631 \u0627\u0644\u062a\u062d\u0642\u0642 \u0627\u0644\u062d\u064a\u0648\u064a");

  // Welcome screen feature subtitle: biometrics
  String get welcomeBiometricSubtitle => pick(
        "Every approve or deny action is gated through device biometrics.",
        "\u0643\u0644 \u0639\u0645\u0644\u064a\u0629 \u0645\u0648\u0627\u0641\u0642\u0629 \u0623\u0648 \u0631\u0641\u0636 \u062a\u062a\u0637\u0644\u0628 \u0627\u0644\u062a\u062d\u0642\u0642 \u0628\u0627\u0644\u0628\u0635\u0645\u0629 \u0623\u0648 \u0627\u0644\u0648\u062c\u0647.",
      );

  // Welcome screen feature title: QR/code linking
  String get welcomeQrTitle => pick("QR and code linking", "\u0627\u0644\u0631\u0628\u0637 \u0639\u0628\u0631 QR \u0623\u0648 \u0627\u0644\u0631\u0645\u0632");

  // Welcome screen feature subtitle: QR/code linking
  String get welcomeQrSubtitle => pick(
        "Connect a website by scanning or typing the 6-digit fallback code.",
        "\u0627\u0631\u0628\u0637 \u0627\u0644\u0645\u0648\u0642\u0639 \u0639\u0628\u0631 \u0645\u0633\u062d \u0631\u0645\u0632 QR \u0623\u0648 \u0625\u062f\u062e\u0627\u0644 \u0631\u0645\u0632 \u0627\u062d\u062a\u064a\u0627\u0637\u064a \u0645\u0646 6 \u0623\u0631\u0642\u0627\u0645.",
      );

  // Backend URL setting label
  String get backendBaseUrl => pick("Backend base URL", "\u0631\u0627\u0628\u0637 \u0627\u0644\u062e\u0627\u062f\u0645");

  // Sync device profile button/text
  String get syncDevice => pick("Sync device profile", "\u0645\u0632\u0627\u0645\u0646\u0629 \u0627\u0644\u062c\u0647\u0627\u0632");

  // Sign out button/text
  String get signOut => pick("Sign out", "\u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c");

  // Recovery section title
  String get recoveryCenter => pick("Recovery and fallback", "\u0627\u0644\u0627\u0633\u062a\u0631\u062f\u0627\u062f \u0648\u062d\u0644\u0648\u0644 \u0627\u0644\u0637\u0648\u0627\u0631\u0626");

  // Backup codes label
  String get backupCodes => pick("Backup codes", "\u0631\u0645\u0648\u0632 \u0627\u0644\u0646\u0633\u062e \u0627\u0644\u0627\u062d\u062a\u064a\u0627\u0637\u064a");

  // Recovery key label
  String get recoveryKey => pick("Recovery key", "\u0645\u0641\u062a\u0627\u062d \u0627\u0644\u0627\u0633\u062a\u0631\u062f\u0627\u062f");

  // Explains how backup codes work
  String get backupCodesHelp => pick(
        "Use one backup code when you cannot approve from your phone. Each code works once.",
        "\u0627\u0633\u062a\u062e\u062f\u0645 \u0631\u0645\u0632 \u0646\u0633\u062e \u0627\u062d\u062a\u064a\u0627\u0637\u064a \u0639\u0646\u062f \u062a\u0639\u0630\u0631 \u0627\u0644\u0645\u0648\u0627\u0641\u0642\u0629 \u0645\u0646 \u0627\u0644\u0647\u0627\u062a\u0641. \u0643\u0644 \u0631\u0645\u0632 \u064a\u064f\u0633\u062a\u062e\u062f\u0645 \u0645\u0631\u0629 \u0648\u0627\u062d\u062f\u0629.",
      );

  // Explains how recovery key works
  String get recoveryKeyHelp => pick(
        "Use the recovery key to recover access on a new phone. Keep it private and offline.",
        "\u0627\u0633\u062a\u062e\u062f\u0645 \u0645\u0641\u062a\u0627\u062d \u0627\u0644\u0627\u0633\u062a\u0631\u062f\u0627\u062f \u0644\u0627\u0633\u062a\u0639\u0627\u062f\u0629 \u0627\u0644\u0648\u0635\u0648\u0644 \u0639\u0644\u0649 \u0647\u0627\u062a\u0641 \u062c\u062f\u064a\u062f. \u0627\u062d\u0641\u0638\u0647 \u0628\u0634\u0643\u0644 \u062e\u0627\u0635 \u0648\u062e\u0627\u0631\u062c \u0627\u0644\u062a\u0637\u0628\u064a\u0642.",
      );

  // Recovery key verification screen title
  String get recoveryKeyLoginTitle => pick(
        "Verify recovery key",
        "\u062a\u062d\u0642\u0642 \u0645\u0646 \u0645\u0641\u062a\u0627\u062d \u0627\u0644\u0627\u0633\u062a\u0631\u062f\u0627\u062f",
      );

  // Recovery key verification explanation
  String get recoveryKeyLoginBody => pick(
        "After email and password, enter your recovery key to finish login on this device.",
        "\u0628\u0639\u062f \u0627\u0644\u0628\u0631\u064a\u062f \u0648\u0643\u0644\u0645\u0629 \u0627\u0644\u0645\u0631\u0648\u0631\u060c \u0623\u062f\u062e\u0644 \u0645\u0641\u062a\u0627\u062d \u0627\u0644\u0627\u0633\u062a\u0631\u062f\u0627\u062f \u0644\u0625\u0643\u0645\u0627\u0644 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062f\u062e\u0648\u0644 \u0639\u0644\u0649 \u0647\u0630\u0627 \u0627\u0644\u062c\u0647\u0627\u0632.",
      );

  // Button text for verifying recovery key
  String get verifyRecoveryKeyAction => pick(
        "Verify key",
        "\u062a\u062d\u0642\u0642 \u0645\u0646 \u0627\u0644\u0645\u0641\u062a\u0627\u062d",
      );

  // Message shown when recovery key is required
  String get recoveryKeyRequiredToContinue => pick(
        "Recovery key verification is required to continue.",
        "\u064a\u062c\u0628 \u0627\u0644\u062a\u062d\u0642\u0642 \u0628\u0645\u0641\u062a\u0627\u062d \u0627\u0644\u0627\u0633\u062a\u0631\u062f\u0627\u062f \u0644\u0644\u0645\u062a\u0627\u0628\u0639\u0629.",
      );

  // Button to generate recovery and backup codes
  String get initRecovery => pick("Generate backup and recovery codes", "\u0625\u0646\u0634\u0627\u0621 \u0631\u0645\u0648\u0632 \u0627\u0644\u0646\u0633\u062e \u0627\u0644\u0627\u062d\u062a\u064a\u0627\u0637\u064a \u0648\u0645\u0641\u062a\u0627\u062d \u0627\u0644\u0627\u0633\u062a\u0631\u062f\u0627\u062f");

  // Button to create new backup codes
  String get regenerateBackupCodes => pick("Regenerate backup codes", "\u0625\u0639\u0627\u062f\u0629 \u062a\u0648\u0644\u064a\u062f \u0631\u0645\u0648\u0632 \u0627\u0644\u0646\u0633\u062e \u0627\u0644\u0627\u062d\u062a\u064a\u0627\u0637\u064a");

  // Button to create a new recovery key
  String get regenerateRecoveryKey => pick("Regenerate recovery key", "\u0625\u0639\u0627\u062f\u0629 \u062a\u0648\u0644\u064a\u062f \u0645\u0641\u062a\u0627\u062d \u0627\u0644\u0627\u0633\u062a\u0631\u062f\u0627\u062f");

  // Confirmation title for security-related action
  String get securityActionConfirm => pick("Confirm security action", "\u062a\u0623\u0643\u064a\u062f \u0625\u062c\u0631\u0627\u0621 \u0623\u0645\u0646\u064a");

  // Warning that old secrets will no longer work
  String get securityActionWarning => pick("Old secrets will stop working after regeneration.", "\u0627\u0644\u0623\u0633\u0631\u0627\u0631 \u0627\u0644\u0642\u062f\u064a\u0645\u0629 \u0633\u062a\u062a\u0648\u0642\u0641 \u0639\u0646 \u0627\u0644\u0639\u0645\u0644 \u0628\u0639\u062f \u0625\u0639\u0627\u062f\u0629 \u0627\u0644\u062a\u0648\u0644\u064a\u062f.");

  // Message used for unfinished backend-supported features
  String get recoveryNotReady => pick("Regeneration and phone transfer still need backend support.", "\u0625\u0639\u0627\u062f\u0629 \u0627\u0644\u062a\u0648\u0644\u064a\u062f \u0648\u0646\u0642\u0644 \u0627\u0644\u0647\u0627\u062a\u0641 \u0645\u0627 \u0632\u0627\u0644\u0627 \u064a\u062d\u062a\u0627\u062c\u0627\u0646 \u062f\u0639\u0645\u0627\u064b \u0645\u0646 \u0627\u0644\u062e\u0627\u062f\u0645.");

  // Title shown when recovery is already initialized
  String get recoveryAlreadyInitializedTitle => pick("Recovery already set up", "\u062a\u0645 \u0625\u0639\u062f\u0627\u062f \u0627\u0644\u0627\u0633\u062a\u0631\u062f\u0627\u062f \u0645\u0633\u0628\u0642\u0627\u064b");

  // Body shown when backup codes and recovery key already exist
  String get recoveryAlreadyInitializedBody => pick(
        "Backup codes and a recovery key already exist for this account. Use the regenerate buttons below if you need new ones.",
        "\u0631\u0645\u0648\u0632 \u0627\u0644\u0646\u0633\u062e \u0627\u0644\u0627\u062d\u062a\u064a\u0627\u0637\u064a \u0648\u0645\u0641\u062a\u0627\u062d \u0627\u0644\u0627\u0633\u062a\u0631\u062f\u0627\u062f \u0645\u0648\u062c\u0648\u062f\u0627\u0646 \u0645\u0633\u0628\u0642\u0627\u064b \u0644\u0647\u0630\u0627 \u0627\u0644\u062d\u0633\u0627\u0628. \u0627\u0633\u062a\u062e\u062f\u0645 \u0623\u0632\u0631\u0627\u0631 \u0625\u0639\u0627\u062f\u0629 \u0627\u0644\u062a\u0648\u0644\u064a\u062f \u0628\u0627\u0644\u0623\u0633\u0641\u0644 \u0625\u0630\u0627 \u0627\u062d\u062a\u062c\u062a \u0642\u064a\u0645\u0627\u064b \u062c\u062f\u064a\u062f\u0629.",
      );

  // Explains device policy
  String get devicePolicy => pick("One active device per account", "\u062c\u0647\u0627\u0632 \u0646\u0634\u0637 \u0648\u0627\u062d\u062f \u0644\u0643\u0644 \u062d\u0633\u0627\u0628");

  // Pull-to-refresh hint
  String get pullToRefresh => pick("Pull to refresh challenge state.", "\u0627\u0633\u062d\u0628 \u0644\u0644\u062a\u062d\u062f\u064a\u062b.");

  // Empty activity message
  String get noActivity => pick("No challenge history yet.", "\u0644\u0627 \u064a\u0648\u062c\u062f \u0633\u062c\u0644 \u0645\u062d\u0627\u0648\u0644\u0627\u062a \u0628\u0639\u062f.");

  // Message when refresh fails but old data is shown
  String get activityRefreshStale => pick("Could not refresh activity. Showing last known data.", "\u062a\u0639\u0630\u0631 \u062a\u062d\u062f\u064a\u062b \u0627\u0644\u0646\u0634\u0627\u0637. \u064a\u062a\u0645 \u0639\u0631\u0636 \u0622\u062e\u0631 \u0628\u064a\u0627\u0646\u0627\u062a \u0645\u0639\u0631\u0648\u0641\u0629.");

  // Message when activity cannot load
  String get activityRefreshFailed => pick("Could not load activity right now. Check your connection and pull to refresh.", "\u062a\u0639\u0630\u0631 \u062a\u062d\u0645\u064a\u0644 \u0627\u0644\u0646\u0634\u0627\u0637 \u062d\u0627\u0644\u064a\u0627\u064b. \u062a\u062d\u0642\u0642 \u0645\u0646 \u0627\u0644\u0627\u062a\u0635\u0627\u0644 \u0648\u0627\u0633\u062d\u0628 \u0644\u0644\u062a\u062d\u062f\u064a\u062b.");

  // Warning when login comes from a different country
  String get differentCountryWarning => pick("Warning: Login request appears from a different country than your usual country.", "\u062a\u062d\u0630\u064a\u0631: \u0637\u0644\u0628 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062f\u062e\u0648\u0644 \u064a\u0628\u062f\u0648 \u0645\u0646 \u062f\u0648\u0644\u0629 \u0645\u062e\u062a\u0644\u0641\u0629 \u0639\u0646 \u062f\u0648\u0644\u062a\u0643 \u0627\u0644\u0645\u0639\u062a\u0627\u062f\u0629.");

  // Message when there is no pending login request
  String get noPendingChallenge => pick("No live request right now.", "\u0644\u0627 \u064a\u0648\u062c\u062f \u0637\u0644\u0628 \u0645\u0628\u0627\u0634\u0631 \u062d\u0627\u0644\u064a\u0627\u064b.");

  // Button/text to review a request
  String get reviewRequest => pick("Review request", "\u0631\u0627\u062c\u0639 \u0627\u0644\u0637\u0644\u0628");

  // Load more button
  String get loadMore => pick("Load more", "\u0639\u0631\u0636 \u0627\u0644\u0645\u0632\u064a\u062f");

  // Warning to save secrets immediately
  String get savedNow => pick("Save these now. They will not be shown again.", "\u0627\u062d\u0641\u0638 \u0647\u0630\u0647 \u0627\u0644\u0642\u064a\u0645 \u0627\u0644\u0622\u0646\u060c \u0644\u0646 \u062a\u0638\u0647\u0631 \u0645\u0631\u0629 \u0623\u062e\u0631\u0649.");

  // Approved status text
  String get statusApproved => pick("Approved", "\u062a\u0645\u062a \u0627\u0644\u0645\u0648\u0627\u0641\u0642\u0629");

  // Denied status text
  String get statusDenied => pick("Denied", "\u062a\u0645 \u0627\u0644\u0631\u0641\u0636");

  // Pending status text
  String get statusPending => pick("Pending", "\u0645\u0639\u0644\u0642");

  // Expired status text
  String get statusExpired => pick("Expired", "\u0645\u0646\u062a\u0647\u064a");

  // Device model label
  String get model => pick("Model", "\u0627\u0644\u0637\u0631\u0627\u0632");

  // Device ID label
  String get deviceId => pick("Device ID", "\u0645\u0639\u0631\u0641 \u0627\u0644\u062c\u0647\u0627\u0632");

  // Push notification token label
  String get pushToken => pick("Push token", "\u0631\u0645\u0632 \u0627\u0644\u0625\u0634\u0639\u0627\u0631\u0627\u062a");

  // Bootstrap notices label
  String get notices => pick("Bootstrap notices", "\u0645\u0644\u0627\u062d\u0638\u0627\u062a \u0627\u0644\u062a\u0647\u064a\u0626\u0629");

  // Upcoming feature label
  String get upcoming => pick("Upcoming", "\u0642\u0631\u064a\u0628\u0627\u064b");

  // Validation message for empty required fields
  String get requiredField => pick("This field is required.", "\u0647\u0630\u0627 \u0627\u0644\u062d\u0642\u0644 \u0645\u0637\u0644\u0648\u0628.");

  // Validation message for invalid email
  String get invalidEmailAddress => pick("Please enter a valid email address.", "\u064a\u0631\u062c\u0649 \u0625\u062f\u062e\u0627\u0644 \u0628\u0631\u064a\u062f \u0625\u0644\u0643\u062a\u0631\u0648\u0646\u064a \u0635\u062d\u064a\u062d.");

  // Validation message for password minimum length
  String passwordMinLength(int length) => pick("Password must be at least $length characters.", "\u064a\u062c\u0628 \u0623\u0646 \u062a\u0643\u0648\u0646 \u0643\u0644\u0645\u0629 \u0627\u0644\u0645\u0631\u0648\u0631 $length \u0623\u062d\u0631\u0641 \u0639\u0644\u0649 \u0627\u0644\u0623\u0642\u0644.");

  // Validation message for incomplete form
  String get invalidForm => pick("Please complete the required fields.", "\u0623\u0643\u0645\u0644 \u0627\u0644\u062d\u0642\u0648\u0644 \u0627\u0644\u0645\u0637\u0644\u0648\u0628\u0629.");

  // Error message if sign out fails
  String get signOutFailed => pick("Could not sign out right now. Please try again.", "\u062a\u0639\u0630\u0631 \u062a\u0633\u062c\u064a\u0644 \u0627\u0644\u062e\u0631\u0648\u062c \u062d\u0627\u0644\u064a\u0627\u064b. \u064a\u0631\u062c\u0649 \u0627\u0644\u0645\u062d\u0627\u0648\u0644\u0629 \u0645\u0631\u0629 \u0623\u062e\u0631\u0649.");

  // Hint telling user to store secret values safely
  String get copiedHint => pick("Store these secrets outside the app.", "\u0627\u062d\u0641\u0638 \u0647\u0630\u0647 \u0627\u0644\u0642\u064a\u0645 \u062e\u0627\u0631\u062c \u0627\u0644\u062a\u0637\u0628\u064a\u0642.");

  // Button confirming user saved secret values
  String get doneSaved => pick("I saved them", "\u062a\u0645 \u0627\u0644\u062d\u0641\u0638");

  // Dynamic message showing which website/device sent login request
  String challengeFrom(String name) => pick("Sign-in request from $name", "\u0637\u0644\u0628 \u062f\u062e\u0648\u0644 \u0645\u0646 $name");

  // Dynamic message showing request country
  String originCountry(String country) => pick("Origin country: $country", "\u0628\u0644\u062f \u0627\u0644\u0645\u062d\u0627\u0648\u0644\u0629: $country");

  // Dynamic message showing risk level
  String riskLevel(int level) => pick("Risk level $level", "\u0645\u0633\u062a\u0648\u0649 \u0627\u0644\u062e\u0637\u0648\u0631\u0629 $level");

  // Message used when a feature is blocked because backend endpoint is missing
  String backendTodo(String label) => pick("$label is blocked until the backend endpoint exists.", "$label \u0645\u062a\u0648\u0642\u0641 \u062d\u062a\u0649 \u064a\u062a\u0648\u0641\u0631 \u0627\u0644\u0645\u0633\u0627\u0631 \u0641\u064a \u0627\u0644\u062e\u0627\u062f\u0645.");
}
