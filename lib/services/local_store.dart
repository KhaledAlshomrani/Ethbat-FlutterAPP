// Import SharedPreferences package for local storage
import "package:shared_preferences/shared_preferences.dart";

// Import UUID package to generate unique IDs
import "package:uuid/uuid.dart";

// LocalStore handles saving and retrieving local app data
class LocalStore {

  // Constructor receives SharedPreferences instance
  LocalStore(this._prefs);

  // SharedPreferences object used for local device storage
  final SharedPreferences _prefs;

  // UUID generator object
  final Uuid _uuid = const Uuid();

  // Gets an existing device ID or creates a new one
  Future<String> getOrCreateDeviceId(String uid) async {

    // Create storage key based on user ID
    final key = "device_id.$uid";

    // Try to get previously saved device ID
    final existing = _prefs.getString(key);

    // If device ID already exists, return it
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }

    // Take first 8 characters from user ID if possible
    final prefix = uid.length >= 8 ? uid.substring(0, 8) : uid;

    // Generate new device ID
    // Example:
    // device_abcd1234_xxxxxxxx
    final value = "device_${prefix}_${_uuid.v4().substring(0, 8)}";

    // Save generated device ID locally
    await _prefs.setString(key, value);

    // Return new device ID
    return value;
  }

  // Removes old stored device encryption keys
  Future<void> clearLegacyDeviceKeys(String uid) async {

    // Remove old public key
    await _prefs.remove("device_public_key.$uid");

    // Remove old private key
    await _prefs.remove("device_private_key.$uid");
  }

  // Gets the last push token that was synced with backend/database
  String? getLastSyncedPushToken(String uid) {

    // Return saved push token
    return _prefs.getString("push_token_synced.$uid");
  }

  // Saves the last synced push token locally
  Future<void> setLastSyncedPushToken(String uid, String pushToken) async {

    // Store push token in local storage
    await _prefs.setString("push_token_synced.$uid", pushToken);
  }

  // Checks whether recovery verification is still pending
  bool isRecoveryVerificationPending(String uid) {

    // Return stored value
    // If nothing exists, default to false
    return _prefs.getBool("recovery_pending.$uid") ?? false;
  }

  // Updates recovery verification pending state
  Future<void> setRecoveryVerificationPending(String uid, bool pending) async {

    // Save pending state locally
    await _prefs.setBool("recovery_pending.$uid", pending);
  }
}
