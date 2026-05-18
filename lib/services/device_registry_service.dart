// Import dart:io to detect platform information like Android
import "dart:io";

// Import Firestore database package
import "package:cloud_firestore/cloud_firestore.dart";

// Import device information package
import "package:device_info_plus/device_info_plus.dart";

// Import Firebase Authentication package
import "package:firebase_auth/firebase_auth.dart";

// Import app models
import "../models/app_models.dart";

// Import local storage service
import "local_store.dart";

// Import push notification messaging service
import "messaging_service.dart";

// Service responsible for registering and syncing device information
class DeviceRegistryService {

  // Constructor receives required services
  DeviceRegistryService({
    required FirebaseFirestore firestore,
    required LocalStore localStore,
    required MessagingService messagingService,
  })  : _firestore = firestore,
        _localStore = localStore,
        _messagingService = messagingService;

  // Firestore database instance
  final FirebaseFirestore _firestore;

  // Local storage service
  final LocalStore _localStore;

  // Firebase Messaging service
  final MessagingService _messagingService;

  // Device info plugin used to read device details
  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();

  // Prepares device information for current session
  Future<DeviceBootstrap> bootstrapForSession(User user) async {

    // List of notices/errors collected during setup
    final notices = <String>[];

    // Get or generate local device ID
    final deviceId = await _localStore.getOrCreateDeviceId(user.uid);

    // Remove old unused device keys
    await _localStore.clearLegacyDeviceKeys(user.uid);

    // Read device information
    final deviceMeta = await _readDeviceMeta();

    // Push notification token
    String? pushToken;

    try {

      // Get current push token
      pushToken = await _messagingService.currentPushToken();

    } catch (error) {

      // Save notice if token retrieval fails
      notices.add("Push token unavailable: $error");
    }

    // Return collected device/session information
    return DeviceBootstrap(
      deviceId: deviceId,
      model: deviceMeta.model,
      platform: deviceMeta.platform,
      osVersion: deviceMeta.osVersion,
      pushToken: pushToken,
      notices: notices,
    );
  }

  // Ensures device is fully registered and synced with Firestore
  Future<DeviceBootstrap> ensureBootstrapped(User user) async {

    // List of notices/errors
    final notices = <String>[];

    // Get or generate device ID
    final deviceId = await _localStore.getOrCreateDeviceId(user.uid);

    // Remove old legacy keys
    await _localStore.clearLegacyDeviceKeys(user.uid);

    // Read device details
    final deviceMeta = await _readDeviceMeta();

    // Push token variable
    String? pushToken;

    try {

      // Request push token from Firebase Messaging
      pushToken = await _messagingService.requestPushToken();

      // If token is still unavailable
      if (pushToken == null || pushToken.isEmpty) {
        notices.add("Push token is still pending.");
      }

    } catch (error) {

      // Save error notice
      notices.add("Push token unavailable: $error");
    }

    // Sync user and device data to Firestore
    await _syncUserAndDevice(
      user: user,
      deviceId: deviceId,
      deviceMeta: deviceMeta,
      pushToken: pushToken,
      notices: notices,
    );

    // Return device bootstrap object
    return DeviceBootstrap(
      deviceId: deviceId,
      model: deviceMeta.model,
      platform: deviceMeta.platform,
      osVersion: deviceMeta.osVersion,
      pushToken: pushToken,
      notices: notices,
    );
  }

  // Checks whether push token changed and needs syncing
  Future<bool> shouldSyncPushToken(User user, String? pushToken) async {

    // Remove spaces from token
    final normalized = pushToken?.trim();

    // If token is empty, no need to sync
    if (normalized == null || normalized.isEmpty) {
      return false;
    }

    // Get previously synced token
    final previous = _localStore.getLastSyncedPushToken(user.uid);

    // Return true if token changed
    return previous != normalized;
  }

  // Saves the latest synced push token locally
  Future<void> markPushTokenSynced(User user, String? pushToken) async {

    // Remove spaces
    final normalized = pushToken?.trim();

    // Ignore empty token
    if (normalized == null || normalized.isEmpty) {
      return;
    }

    // Save token locally
    await _localStore.setLastSyncedPushToken(user.uid, normalized);
  }

  // Syncs user profile and device information to Firestore
  Future<void> _syncUserAndDevice({
    required User user,
    required String deviceId,
    required _DeviceMeta deviceMeta,
    required String? pushToken,
    required List<String> notices,
  }) async {

    try {

      // Create/update user documents
      await _upsertUserDocuments(user, pushToken);

    } catch (error) {

      // Save notice if user sync fails
      notices.add("Could not sync user profile: $error");
    }

    try {

      // Create/update device document
      await _upsertDeviceDocument(
        user: user,
        deviceId: deviceId,
        deviceMeta: deviceMeta,
        pushToken: pushToken,
      );

    } catch (error) {

      // Save notice if device sync fails
      notices.add("Could not sync device record: $error");
    }
  }

  // Creates or updates Firestore user documents
  Future<void> _upsertUserDocuments(User user, String? pushToken) async {

    // Split display name into parts
    final nameParts = (user.displayName ?? "").trim().split(RegExp(r"\s+"));

    // Extract first name
    final firstName = nameParts.isNotEmpty && nameParts.first.isNotEmpty
        ? nameParts.first
        : (user.email?.split("@").first ?? "Ethbat");

    // Extract last name
    final lastName = nameParts.length > 1 ? nameParts.sublist(1).join(" ") : "";

    // Common user data payload
    final basePayload = {
      "uid": user.uid,
      "email": user.email,
      "Fname": firstName,
      "Lname": lastName,
      "created_at": FieldValue.serverTimestamp(),
    };

    // Save/update document in "users" collection
    await _firestore.collection("users").doc(user.uid).set(
      {
        ...basePayload,

        // Default country values
        "home_country": "SA",
        "last_known_country": "SA",
      },
      SetOptions(merge: true),
    );

    // Save/update document in "Rusers" collection
    await _firestore.collection("Rusers").doc(user.uid).set(
      {
        ...basePayload,

        // Placeholder location
        "Location": const GeoPoint(0, 0),

        // Save push token if available
        if (pushToken != null && pushToken.isNotEmpty) "Token": pushToken,
      },
      SetOptions(merge: true),
    );
  }

  // Creates or updates Firestore device document
  Future<void> _upsertDeviceDocument({
    required User user,
    required String deviceId,
    required _DeviceMeta deviceMeta,
    required String? pushToken,
  }) {

    return _firestore.collection("devices").doc(deviceId).set(
      {
        "device_id": deviceId,
        "user_id": user.uid,

        // Device is active
        "active": true,

        // Device details
        "platform": deviceMeta.platform,
        "model": deviceMeta.model,
        "os_version": deviceMeta.osVersion,

        // Push token if available
        if (pushToken != null && pushToken.isNotEmpty)
          "push_token": pushToken,

        // Timestamps
        "created_at": FieldValue.serverTimestamp(),
        "last_seen_at": FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  // Reads current device information
  Future<_DeviceMeta> _readDeviceMeta() async {

    // If running on Android
    if (Platform.isAndroid) {

      // Get Android device info
      final info = await _deviceInfo.androidInfo;

      // Return Android device metadata
      return _DeviceMeta(
        platform: "android",

        // Example: Samsung S24
        model: "${info.manufacturer} ${info.model}",

        // Example: Android 14
        osVersion: "Android ${info.version.release}",
      );
    }

    // Fallback for unsupported platforms
    return const _DeviceMeta(
      platform: "unknown",
      model: "Unknown device",
      osVersion: "Unknown OS",
    );
  }
}

// Private model class used to store device metadata
class _DeviceMeta {

  // Constructor
  const _DeviceMeta({
    required this.platform,
    required this.model,
    required this.osVersion,
  });

  // Device platform
  final String platform;

  // Device model
  final String model;

  // Device operating system version
  final String osVersion;
}
