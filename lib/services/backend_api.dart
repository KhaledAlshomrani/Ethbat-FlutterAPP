import "dart:async";
import "dart:convert";
import "dart:io";

import "package:crypto/crypto.dart";
import "package:http/http.dart" as http;

import "../core/app_controller.dart";
import "../models/app_models.dart";

class BackendApi {
  BackendApi(this._controller);

  static const String _defaultPinnedHost = "ethbat-backend.onrender.com";
  static const String _defaultPinnedSha256 =
      "TmAv+yqz1o9+FtfGu2I9YgyeFDi3E6apW0sE06hwSik=";
  static const String _configuredPinnedHost = String.fromEnvironment(
    "ETHBAT_PINNED_HOST",
    defaultValue: _defaultPinnedHost,
  );
  static const String _configuredPinnedHashes = String.fromEnvironment(
    "ETHBAT_CERT_SHA256_PINS",
    defaultValue: _defaultPinnedSha256,
  );

  final AppController _controller;
  final http.Client _client = http.Client();
  final Set<String> _pinnedHashes = _parsePins(_configuredPinnedHashes);
  final Map<String, DateTime> _pinValidatedUntil = <String, DateTime>{};

  Uri _uri(String path, [Map<String, String?>? queryParameters]) {
    final base = Uri.parse(_controller.baseUrl);
    final resolved = base.resolve(path.startsWith("/") ? path : "/$path");
    final filtered = <String, String>{};
    queryParameters?.forEach((key, value) {
      if (value != null && value.isNotEmpty) {
        filtered[key] = value;
      }
    });
    return resolved.replace(
        queryParameters: filtered.isEmpty ? null : filtered);
  }

  Future<List<ChallengeActivity>> fetchRecentChallenges(
    String token, {
    int limit = 3,
  }) async {
    final json = await _request(
      method: "GET",
      path: "/challenges/recent",
      token: token,
      queryParameters: {
        "limit": "$limit",
      },
    );

    final items = (json["items"] as List<dynamic>? ?? const [])
        .map((entry) =>
            ChallengeActivity.fromJson(entry as Map<String, dynamic>))
        .toList();
    return items;
  }

  Future<ChallengePage> fetchChallengeHistory(
    String token, {
    int limit = 20,
    int? cursor,
    String? cursorId,
  }) async {
    final json = await _request(
      method: "GET",
      path: "/challenges",
      token: token,
      queryParameters: {
        "limit": "$limit",
        "cursor": cursor?.toString(),
        "cursor_id": cursorId,
      },
    );

    final items = (json["items"] as List<dynamic>? ?? const [])
        .map((entry) =>
            ChallengeActivity.fromJson(entry as Map<String, dynamic>))
        .toList();

    return ChallengePage(
      items: items,
      hasMore: json["has_more"] == true,
      nextCursor: _parseInt(json["next_cursor"]),
      nextCursorId: json["next_cursor_id"]?.toString(),
    );
  }

  Future<void> submitDecision({
    required String token,
    required String challengeId,
    required String deviceId,
    required String decision,
  }) async {
    await _request(
      method: "POST",
      path: "/submitDecision",
      token: token,
      body: {
        "challenge_id": challengeId,
        "device_id": deviceId,
        "decision": decision,
      },
    );
  }

  Future<EnrollmentResult> completeEnrollment({
    required String token,
    String? sessionId,
    String? code6Digit,
  }) async {
    final json = await _request(
      method: "POST",
      path: "/mobile/enroll/complete",
      token: token,
      body: {
        if (sessionId != null) "session_id": sessionId,
        if (code6Digit != null) "code_6digit": code6Digit,
      },
    );
    return EnrollmentResult.fromJson(json);
  }

  Future<List<UserIntegratorLink>> fetchUserLinks({
    required String token,
  }) async {
    final json = await _request(
      method: "GET",
      path: "/mobile/links",
      token: token,
    );

    return (json["items"] as List<dynamic>? ?? const [])
        .map((item) => UserIntegratorLink.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<void> disableUserLink({
    required String token,
    required String linkId,
  }) async {
    await _request(
      method: "POST",
      path: "/mobile/links/disable",
      token: token,
      body: {
        "link_id": linkId,
      },
    );
  }

  Future<void> registerDevice({
    required String token,
    required String userId,
    required String deviceId,
    required String platform,
    required String model,
    required String osVersion,
    String? pushToken,
    bool active = true,
  }) async {
    await _request(
      method: "POST",
      path: "/registerDevice",
      token: token,
      body: {
        "user_id": userId,
        "device_id": deviceId,
        "push_token": pushToken ?? "",
        "platform": platform,
        "model": model,
        "os_version": osVersion,
        "active": active,
      },
    );
  }

  Future<RecoveryBundle> initRecovery(String token) async {
    final json = await _request(
      method: "POST",
      path: "/security/init-recovery",
      token: token,
      body: const {},
    );
    return RecoveryBundle.fromJson(json);
  }

  Future<BackupCodesResult> regenerateBackupCodes(String token) async {
    final json = await _request(
      method: "POST",
      path: "/security/regenerate-backup-codes",
      token: token,
      body: const {},
    );
    return BackupCodesResult.fromJson(json);
  }

  Future<RecoveryKeyResult> regenerateRecoveryKey(String token) async {
    final json = await _request(
      method: "POST",
      path: "/security/regenerate-recovery-key",
      token: token,
      body: const {},
    );
    return RecoveryKeyResult.fromJson(json);
  }

  Future<void> verifyRecoveryKey({
    required String token,
    required String recoveryKey,
    required String deviceId,
    required String platform,
    required String model,
    required String osVersion,
    String? pushToken,
  }) async {
    await _request(
      method: "POST",
      path: "/security/verify-recovery-key",
      token: token,
      body: {
        "recovery_key": recoveryKey,
        "device_id": deviceId,
        "platform": platform,
        "model": model,
        "os_version": osVersion,
        "push_token": pushToken ?? "",
      },
    );
  }

  Future<Map<String, dynamic>> _request({
    required String method,
    required String path,
    required String token,
    Map<String, dynamic>? body,
    Map<String, String?>? queryParameters,
  }) async {
    final uri = _uri(path, queryParameters);
    await _enforceTransportSecurity(uri);
    final headers = {
      "Content-Type": "application/json",
      "Authorization": "Bearer $token",
    };

    late http.Response response;
    if (method == "GET") {
      response = await _client.get(uri, headers: headers);
    } else {
      response = await _client.post(
        uri,
        headers: headers,
        body: jsonEncode(body ?? const {}),
      );
    }

    final decoded = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body) as Map<String, dynamic>;

    if (response.statusCode >= 200 && response.statusCode < 300) {
      return decoded;
    }

    throw ApiException(
      decoded["error"]?.toString() ??
          decoded["message"]?.toString() ??
          "Request failed with status ${response.statusCode}",
      statusCode: response.statusCode,
    );
  }

  int? _parseInt(dynamic value) {
    if (value == null) {
      return null;
    }
    if (value is int) {
      return value;
    }
    return int.tryParse(value.toString());
  }

  static Set<String> _parsePins(String raw) {
    return raw
        .split(",")
        .map((pin) => pin.trim())
        .where((pin) => pin.isNotEmpty)
        .toSet();
  }

  bool _isLocalHost(String host) {
    final normalized = host.trim().toLowerCase();
    return normalized == "localhost" ||
        normalized == "127.0.0.1" ||
        normalized == "10.0.2.2";
  }

  Future<void> _enforceTransportSecurity(Uri uri) async {
    final host = uri.host.trim().toLowerCase();
    if (_isLocalHost(host)) {
      return;
    }

    if (uri.scheme.toLowerCase() != "https") {
      throw ApiException(
        "Insecure backend URL is blocked. Use HTTPS.",
      );
    }

    final expectedHost = _configuredPinnedHost.trim().toLowerCase();
    if (host != expectedHost) {
      throw ApiException(
        "Backend host is not trusted.",
      );
    }

    if (_pinnedHashes.isEmpty) {
      throw ApiException(
        "TLS pinning is not configured.",
      );
    }

    final validUntil = _pinValidatedUntil[host];
    final now = DateTime.now();
    if (validUntil != null && now.isBefore(validUntil)) {
      return;
    }

    SecureSocket? socket;
    try {
      socket = await SecureSocket.connect(
        host,
        uri.hasPort ? uri.port : 443,
        timeout: const Duration(seconds: 8),
      );
      final cert = socket.peerCertificate;
      if (cert == null) {
        throw ApiException("TLS certificate is missing.");
      }

      final hash = base64Encode(sha256.convert(cert.der).bytes);
      if (!_pinnedHashes.contains(hash)) {
        throw ApiException("TLS certificate pin mismatch.");
      }

      _pinValidatedUntil[host] = now.add(const Duration(minutes: 10));
    } on SocketException catch (_) {
      throw ApiException(
        "Secure connection could not be established.",
      );
    } on HandshakeException catch (_) {
      throw ApiException(
        "Secure connection handshake failed.",
      );
    } on TimeoutException catch (_) {
      throw ApiException(
        "Secure connection timed out.",
      );
    } finally {
      socket?.destroy();
    }
  }
}

class ApiException implements Exception {
  ApiException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;

  @override
  String toString() => message;
}
