import "dart:convert";

import "package:cryptography/cryptography.dart";
import "package:shared_preferences/shared_preferences.dart";
import "package:uuid/uuid.dart";

class LocalStore {
  LocalStore(this._prefs);

  final SharedPreferences _prefs;
  final Uuid _uuid = const Uuid();
  final Ed25519 _ed25519 = Ed25519();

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

  Future<DeviceKeyPair> getOrCreateDeviceKeyPair(String uid) async {
    final publicKeyRef = "device_public_key.$uid";
    final privateKeyRef = "device_private_key.$uid";
    final existingPublic = _prefs.getString(publicKeyRef);
    final existingPrivate = _prefs.getString(privateKeyRef);
    if (_isNonEmpty(existingPublic) && _isNonEmpty(existingPrivate)) {
      return DeviceKeyPair(
        publicKey: existingPublic!,
        privateKey: existingPrivate!,
      );
    }

    final keyPair = await _ed25519.newKeyPair();
    final publicKey = await keyPair.extractPublicKey();
    final privateKeyBytes = await keyPair.extractPrivateKeyBytes();
    final encodedPublic = base64Encode(publicKey.bytes);
    final encodedPrivate = base64Encode(privateKeyBytes);
    await _prefs.setString(publicKeyRef, encodedPublic);
    await _prefs.setString(privateKeyRef, encodedPrivate);
    return DeviceKeyPair(
      publicKey: encodedPublic,
      privateKey: encodedPrivate,
    );
  }

  String? getLastSyncedPushToken(String uid) {
    return _prefs.getString("push_token_synced.$uid");
  }

  Future<void> setLastSyncedPushToken(String uid, String pushToken) async {
    await _prefs.setString("push_token_synced.$uid", pushToken);
  }

  bool _isNonEmpty(String? value) {
    return value != null && value.isNotEmpty;
  }
}

class DeviceKeyPair {
  const DeviceKeyPair({
    required this.publicKey,
    required this.privateKey,
  });

  final String publicKey;
  final String privateKey;
}
