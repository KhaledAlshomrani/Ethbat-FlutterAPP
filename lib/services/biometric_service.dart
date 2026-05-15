import "package:local_auth/local_auth.dart";

class BiometricService {
  BiometricService(this._localAuth);

  final LocalAuthentication _localAuth;

  Future<bool> authenticate(String reason) async {
    try {
      await authenticateOrThrow(reason);
      return true;
    } catch (_) {
      return false;
    }
  }

  Future<void> authenticateOrThrow(String reason) async {
    try {
      final supported = await _localAuth.isDeviceSupported();
      final canCheck = await _localAuth.canCheckBiometrics;
      if (!supported && !canCheck) {
        throw const BiometricAuthException(BiometricAuthFailure.unavailable);
      }

      final available = await _localAuth.getAvailableBiometrics();
      if (available.isEmpty) {
        throw const BiometricAuthException(BiometricAuthFailure.unavailable);
      }

      final authenticated = await _localAuth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );

      if (!authenticated) {
        throw const BiometricAuthException(BiometricAuthFailure.failed);
      }
    } catch (error) {
      if (error is BiometricAuthException) {
        rethrow;
      }
      throw const BiometricAuthException(BiometricAuthFailure.failed);
    }
  }
}

enum BiometricAuthFailure {
  unavailable,
  failed,
}

class BiometricAuthException implements Exception {
  const BiometricAuthException(this.failure);

  final BiometricAuthFailure failure;
}
