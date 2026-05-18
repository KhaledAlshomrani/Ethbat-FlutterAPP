// Import local_auth package for fingerprint and face authentication
import "package:local_auth/local_auth.dart";

// Service responsible for biometric authentication
class BiometricService {

  // Constructor receives LocalAuthentication instance
  BiometricService(this._localAuth);

  // Local authentication object
  final LocalAuthentication _localAuth;

  // Simple authentication function
  // Returns true if authentication succeeds
  // Returns false if authentication fails
  Future<bool> authenticate(String reason) async {
    try {

      // Calls authentication function that throws exceptions on failure
      await authenticateOrThrow(reason);

      // Authentication succeeded
      return true;

    } catch (_) {

      // Authentication failed
      return false;
    }
  }

  // Authentication function that throws custom exceptions
  Future<void> authenticateOrThrow(String reason) async {
    try {

      // Checks whether device supports biometrics
      final supported = await _localAuth.isDeviceSupported();

      // Checks whether biometrics can be used
      final canCheck = await _localAuth.canCheckBiometrics;

      // If biometrics are not supported at all
      if (!supported && !canCheck) {

        // Throw unavailable exception
        throw const BiometricAuthException(
          BiometricAuthFailure.unavailable,
        );
      }

      // Gets available biometric methods
      // Example: fingerprint or face unlock
      final available = await _localAuth.getAvailableBiometrics();

      // If no biometric methods exist on device
      if (available.isEmpty) {

        // Throw unavailable exception
        throw const BiometricAuthException(
          BiometricAuthFailure.unavailable,
        );
      }

      // Starts biometric authentication
      final authenticated = await _localAuth.authenticate(

        // Message shown to user during authentication
        localizedReason: reason,

        // Authentication settings
        options: const AuthenticationOptions(

          // Only allow biometrics (no PIN/password fallback)
          biometricOnly: true,

          // Keeps authentication active when app goes background briefly
          stickyAuth: true,
        ),
      );

      // If authentication failed or user canceled
      if (!authenticated) {

        // Throw failed exception
        throw const BiometricAuthException(
          BiometricAuthFailure.failed,
        );
      }

    } catch (error) {

      // If error is already a biometric exception
      if (error is BiometricAuthException) {

        // Re-throw same exception
        rethrow;
      }

      // Any unknown error becomes a generic biometric failure
      throw const BiometricAuthException(
        BiometricAuthFailure.failed,
      );
    }
  }
}

// Enum representing biometric authentication failure types
enum BiometricAuthFailure {

  // Device does not support biometrics
  unavailable,

  // Authentication failed
  failed,
}

// Custom biometric exception class
class BiometricAuthException implements Exception {

  // Constructor receives failure type
  const BiometricAuthException(this.failure);

  // Failure reason
  final BiometricAuthFailure failure;
}
