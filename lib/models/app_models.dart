class ChallengeActivity {
  ChallengeActivity({
    required this.challengeId,
    required this.status,
    this.createdAt,
    this.decisionAt,
    this.originCountry,
    this.riskLevel,
    this.riskReason,
    this.integratorId,
    this.integratorName,
    this.docId,
  });

  final String challengeId;
  final String status;
  final DateTime? createdAt;
  final DateTime? decisionAt;
  final String? originCountry;
  final int? riskLevel;
  final String? riskReason;
  final String? integratorId;
  final String? integratorName;
  final String? docId;

  bool get isPending => status == "pending";
  bool get hasCountryUnknownRisk {
    final reason = (riskReason ?? "").trim().toLowerCase();
    return (riskLevel ?? 0) >= 3 && reason == "country_unknown";
  }

  bool get isRisky => hasCountryUnknownRisk;

  factory ChallengeActivity.fromJson(Map<String, dynamic> json) {
    return ChallengeActivity(
      challengeId: (json["challenge_id"] ?? json["id"] ?? "").toString(),
      status: (json["status"] ?? "unknown").toString(),
      createdAt: _parseDateTime(json["created_at"]),
      decisionAt: _parseDateTime(json["decision_at"]),
      originCountry: json["origin_country"]?.toString(),
      riskLevel: _parseInt(json["risk_level"]),
      riskReason: json["risk_reason"]?.toString(),
      integratorId: json["integrator_id"]?.toString(),
      integratorName: json["integrator_name"]?.toString(),
      docId: json["doc_id"]?.toString(),
    );
  }

  static int? _parseInt(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is int) {
      return value;
    }
    return int.tryParse(value.toString());
  }

  static DateTime? _parseDateTime(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is int) {
      return DateTime.fromMillisecondsSinceEpoch(value);
    }

    final text = value.toString().trim();
    if (text.isEmpty) {
      return null;
    }

    final intValue = int.tryParse(text);
    if (intValue != null) {
      return DateTime.fromMillisecondsSinceEpoch(intValue);
    }

    final normalized = text.contains("T") ? text : text.replaceFirst(" ", "T");
    return DateTime.tryParse(normalized);
  }
}

class ChallengePage {
  ChallengePage({
    required this.items,
    required this.hasMore,
    this.nextCursor,
    this.nextCursorId,
  });

  final List<ChallengeActivity> items;
  final bool hasMore;
  final int? nextCursor;
  final String? nextCursorId;
}

class EnrollmentResult {
  EnrollmentResult({
    required this.linkId,
    required this.message,
  });

  final String linkId;
  final String message;

  factory EnrollmentResult.fromJson(Map<String, dynamic> json) {
    return EnrollmentResult(
      linkId: (json["link_id"] ?? "").toString(),
      message: (json["message"] ?? "").toString(),
    );
  }
}

class UserIntegratorLink {
  UserIntegratorLink({
    required this.linkId,
    this.integratorId,
    this.integratorName,
    this.isActive = true,
    this.createdAt,
    this.reactivatedAt,
  });

  final String linkId;
  final String? integratorId;
  final String? integratorName;
  final bool isActive;
  final DateTime? createdAt;
  final DateTime? reactivatedAt;

  factory UserIntegratorLink.fromJson(Map<String, dynamic> json) {
    return UserIntegratorLink(
      linkId: (json["link_id"] ?? "").toString(),
      integratorId: json["integrator_id"]?.toString(),
      integratorName: json["integrator_name"]?.toString(),
      isActive: json["is_active"] == true,
      createdAt: ChallengeActivity._parseDateTime(json["created_at"]),
      reactivatedAt: ChallengeActivity._parseDateTime(json["reactivated_at"]),
    );
  }
}

class RecoveryBundle {
  RecoveryBundle({
    required this.backupCodes,
    required this.recoveryKey,
    required this.message,
  });

  final List<String> backupCodes;
  final String recoveryKey;
  final String message;

  factory RecoveryBundle.fromJson(Map<String, dynamic> json) {
    final codes = (json["backup_codes"] as List<dynamic>? ?? const [])
        .map((item) => item.toString())
        .toList();

    return RecoveryBundle(
      backupCodes: codes,
      recoveryKey: (json["recovery_key"] ?? "").toString(),
      message: (json["message"] ?? "").toString(),
    );
  }
}

class BackupCodesResult {
  BackupCodesResult({
    required this.backupCodes,
    required this.message,
  });

  final List<String> backupCodes;
  final String message;

  factory BackupCodesResult.fromJson(Map<String, dynamic> json) {
    final codes = (json["backup_codes"] as List<dynamic>? ?? const [])
        .map((item) => item.toString())
        .toList();

    return BackupCodesResult(
      backupCodes: codes,
      message: (json["message"] ?? "").toString(),
    );
  }
}

class RecoveryKeyResult {
  RecoveryKeyResult({
    required this.recoveryKey,
    required this.message,
  });

  final String recoveryKey;
  final String message;

  factory RecoveryKeyResult.fromJson(Map<String, dynamic> json) {
    return RecoveryKeyResult(
      recoveryKey: (json["recovery_key"] ?? "").toString(),
      message: (json["message"] ?? "").toString(),
    );
  }
}

class DeviceBootstrap {
  DeviceBootstrap({
    required this.deviceId,
    required this.model,
    required this.platform,
    required this.osVersion,
    required this.publicKey,
    required this.notices,
    this.pushToken,
  });

  final String deviceId;
  final String model;
  final String platform;
  final String osVersion;
  final String publicKey;
  final String? pushToken;
  final List<String> notices;

  DeviceBootstrap copyWith({
    String? deviceId,
    String? model,
    String? platform,
    String? osVersion,
    String? publicKey,
    String? pushToken,
    List<String>? notices,
  }) {
    return DeviceBootstrap(
      deviceId: deviceId ?? this.deviceId,
      model: model ?? this.model,
      platform: platform ?? this.platform,
      osVersion: osVersion ?? this.osVersion,
      publicKey: publicKey ?? this.publicKey,
      pushToken: pushToken ?? this.pushToken,
      notices: notices ?? this.notices,
    );
  }
}
