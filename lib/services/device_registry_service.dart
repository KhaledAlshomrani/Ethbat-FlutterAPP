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

  Future<DeviceBootstrap> ensureBootstrapped(User user) async {
    final notices = <String>[];
    final deviceId = await _localStore.getOrCreateDeviceId(user.uid);
    final deviceMeta = await _readDeviceMeta();

    String? pushToken;
    try {
      pushToken = await _messagingService.requestPushToken();
    } catch (error) {
      notices.add("Push token unavailable: $error");
    }

    try {
      await _upsertUserDocuments(user, pushToken);
    } catch (error) {
      notices.add("Could not sync user profile: $error");
    }

    try {
      await _firestore.collection("devices").doc(deviceId).set(
        {
          "device_id": deviceId,
          "user_id": user.uid,
          "active": true,
          "platform": deviceMeta.platform,
          "model": deviceMeta.model,
          "os_version": deviceMeta.osVersion,
          "push_token": pushToken ?? "",
          "public_key": "pending_device_key_registration",
          "created_at": FieldValue.serverTimestamp(),
          "last_seen_at": FieldValue.serverTimestamp(),
        },
        SetOptions(merge: true),
      );
    } catch (error) {
      notices.add("Could not sync device record: $error");
    }

    return DeviceBootstrap(
      deviceId: deviceId,
      model: deviceMeta.model,
      platform: deviceMeta.platform,
      osVersion: deviceMeta.osVersion,
      pushToken: pushToken,
      notices: notices,
    );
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
        "Token": pushToken ?? "",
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
