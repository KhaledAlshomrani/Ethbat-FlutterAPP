import "dart:io";

import "package:cloud_firestore/cloud_firestore.dart";
import "package:device_info_plus/device_info_plus.dart";
import "package:firebase_auth/firebase_auth.dart";

import "../models/app_models.dart";
import "local_store.dart";
import "messaging_service.dart";

class DeviceRegistryService {
  DeviceRegistryService({
    required FirebaseFirestore firestore,
    required LocalStore localStore,
    required MessagingService messagingService,
  })  : _firestore = firestore,
        _localStore = localStore,
        _messagingService = messagingService;

  final FirebaseFirestore _firestore;
  final LocalStore _localStore;
  final MessagingService _messagingService;
  final DeviceInfoPlugin _deviceInfo = DeviceInfoPlugin();

  Future<DeviceBootstrap> bootstrapForSession(User user) async {
    final notices = <String>[];
    final deviceId = await _localStore.getOrCreateDeviceId(user.uid);
    final keyPair = await _localStore.getOrCreateDeviceKeyPair(user.uid);
    final deviceMeta = await _readDeviceMeta();

    String? pushToken;
    try {
      pushToken = await _messagingService.currentPushToken();
    } catch (error) {
      notices.add("Push token unavailable: $error");
    }

    return DeviceBootstrap(
      deviceId: deviceId,
      model: deviceMeta.model,
      platform: deviceMeta.platform,
      osVersion: deviceMeta.osVersion,
      publicKey: keyPair.publicKey,
      pushToken: pushToken,
      notices: notices,
    );
  }

  Future<DeviceBootstrap> ensureBootstrapped(User user) async {
    final notices = <String>[];
    final deviceId = await _localStore.getOrCreateDeviceId(user.uid);
    final keyPair = await _localStore.getOrCreateDeviceKeyPair(user.uid);
    final deviceMeta = await _readDeviceMeta();

    String? pushToken;
    try {
      pushToken = await _messagingService.requestPushToken();
      if (pushToken == null || pushToken.isEmpty) {
        notices.add("Push token is still pending.");
      }
    } catch (error) {
      notices.add("Push token unavailable: $error");
    }

    await _syncUserAndDevice(
      user: user,
      deviceId: deviceId,
      deviceMeta: deviceMeta,
      publicKey: keyPair.publicKey,
      pushToken: pushToken,
      notices: notices,
    );

    return DeviceBootstrap(
      deviceId: deviceId,
      model: deviceMeta.model,
      platform: deviceMeta.platform,
      osVersion: deviceMeta.osVersion,
      publicKey: keyPair.publicKey,
      pushToken: pushToken,
      notices: notices,
    );
  }

  Future<bool> shouldSyncPushToken(User user, String? pushToken) async {
    final normalized = pushToken?.trim();
    if (normalized == null || normalized.isEmpty) {
      return false;
    }
    final previous = _localStore.getLastSyncedPushToken(user.uid);
    return previous != normalized;
  }

  Future<void> markPushTokenSynced(User user, String? pushToken) async {
    final normalized = pushToken?.trim();
    if (normalized == null || normalized.isEmpty) {
      return;
    }
    await _localStore.setLastSyncedPushToken(user.uid, normalized);
  }

  Future<void> _syncUserAndDevice({
    required User user,
    required String deviceId,
    required _DeviceMeta deviceMeta,
    required String publicKey,
    required String? pushToken,
    required List<String> notices,
  }) async {
    try {
      await _upsertUserDocuments(user, pushToken);
    } catch (error) {
      notices.add("Could not sync user profile: $error");
    }

    try {
      await _upsertDeviceDocument(
        user: user,
        deviceId: deviceId,
        deviceMeta: deviceMeta,
        publicKey: publicKey,
        pushToken: pushToken,
      );
    } catch (error) {
      notices.add("Could not sync device record: $error");
    }
  }

  Future<void> _upsertUserDocuments(User user, String? pushToken) async {
    final nameParts = (user.displayName ?? "").trim().split(RegExp(r"\s+"));
    final firstName = nameParts.isNotEmpty && nameParts.first.isNotEmpty
        ? nameParts.first
        : (user.email?.split("@").first ?? "Ethbat");
    final lastName = nameParts.length > 1 ? nameParts.sublist(1).join(" ") : "";

    final basePayload = {
      "uid": user.uid,
      "email": user.email,
      "Fname": firstName,
      "Lname": lastName,
      "created_at": FieldValue.serverTimestamp(),
    };

    await _firestore.collection("users").doc(user.uid).set(
      {
        ...basePayload,
        "home_country": "SA",
        "last_known_country": "SA",
      },
      SetOptions(merge: true),
    );

    await _firestore.collection("Rusers").doc(user.uid).set(
      {
        ...basePayload,
        "Location": const GeoPoint(0, 0),
        if (pushToken != null && pushToken.isNotEmpty) "Token": pushToken,
      },
      SetOptions(merge: true),
    );
  }

  Future<void> _upsertDeviceDocument({
    required User user,
    required String deviceId,
    required _DeviceMeta deviceMeta,
    required String publicKey,
    required String? pushToken,
  }) {
    return _firestore.collection("devices").doc(deviceId).set(
      {
        "device_id": deviceId,
        "user_id": user.uid,
        "active": true,
        "platform": deviceMeta.platform,
        "model": deviceMeta.model,
        "os_version": deviceMeta.osVersion,
        if (pushToken != null && pushToken.isNotEmpty) "push_token": pushToken,
        "public_key": publicKey,
        "created_at": FieldValue.serverTimestamp(),
        "last_seen_at": FieldValue.serverTimestamp(),
      },
      SetOptions(merge: true),
    );
  }

  Future<_DeviceMeta> _readDeviceMeta() async {
    if (Platform.isAndroid) {
      final info = await _deviceInfo.androidInfo;
      return _DeviceMeta(
        platform: "android",
        model: "${info.manufacturer} ${info.model}",
        osVersion: "Android ${info.version.release}",
      );
    }

    return const _DeviceMeta(
      platform: "unknown",
      model: "Unknown device",
      osVersion: "Unknown OS",
    );
  }
}

class _DeviceMeta {
  const _DeviceMeta({
    required this.platform,
    required this.model,
    required this.osVersion,
  });

  final String platform;
  final String model;
  final String osVersion;
}
