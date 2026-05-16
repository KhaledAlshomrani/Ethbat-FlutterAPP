import "package:shared_preferences/shared_preferences.dart";
import "package:uuid/uuid.dart";

class LocalStore {
  LocalStore(this._prefs);

  final SharedPreferences _prefs;
  final Uuid _uuid = const Uuid();

  Future<String> getOrCreateDeviceId(String uid) async {
    final key = "device_id.$uid";
    final existing = _prefs.getString(key);
    if (existing != null && existing.isNotEmpty) {
      return existing;
    }

    final prefix = uid.length >= 8 ? uid.substring(0, 8) : uid;
    final value = "device_${prefix}_${_uuid.v4().substring(0, 8)}";
    await _prefs.setString(key, value);
    return value;
  }

  Future<void> clearLegacyDeviceKeys(String uid) async {
    await _prefs.remove("device_public_key.$uid");
    await _prefs.remove("device_private_key.$uid");
  }

  String? getLastSyncedPushToken(String uid) {
    return _prefs.getString("push_token_synced.$uid");
  }

  Future<void> setLastSyncedPushToken(String uid, String pushToken) async {
    await _prefs.setString("push_token_synced.$uid", pushToken);
  }

  bool isRecoveryVerificationPending(String uid) {
    return _prefs.getBool("recovery_pending.$uid") ?? false;
  }

  Future<void> setRecoveryVerificationPending(String uid, bool pending) async {
    await _prefs.setBool("recovery_pending.$uid", pending);
  }
}
