// Import async library for TimeoutException and Future
import "dart:async";

// Import convert library for JSON encoding/decoding and base64
import "dart:convert";

// Import IO library for sockets and HTTPS certificate handling
import "dart:io";

// Import crypto package for SHA256 hashing
import "package:crypto/crypto.dart";

// Import HTTP package for API requests
import "package:http/http.dart" as http;

// Import app controller
import "../core/app_controller.dart";

// Import app models
import "../models/app_models.dart";

// Service responsible for all backend API communication
class BackendApi {

  // Constructor receives AppController
  BackendApi(this._controller);

  // Default trusted backend host
  static const String _defaultPinnedHost =
      "ethbat-backend.onrender.com";

  // Default pinned SHA256 certificate hash
  static const String _defaultPinnedSha256 =
      "TmAv+yqz1o9+FtfGu2I9YgyeFDi3E6apW0sE06hwSik=";

  // Reads pinned host from environment variables
  static const String _configuredPinnedHost = String.fromEnvironment(
    "ETHBAT_PINNED_HOST",
    defaultValue: _defaultPinnedHost,
  );

  // Reads allowed certificate hashes from environment variables
  static const String _configuredPinnedHashes = String.fromEnvironment(
    "ETHBAT_CERT_SHA256_PINS",
    defaultValue: _defaultPinnedSha256,
  );

  // App controller instance
  final AppController _controller;

  // HTTP client used for requests
  final http.Client _client = http.Client();

  // Parsed set of trusted certificate hashes
  final Set<String> _pinnedHashes =
      _parsePins(_configuredPinnedHashes);

  // Cache for successful TLS validation timestamps
  final Map<String, DateTime> _pinValidatedUntil =
      <String, DateTime>{};

  // Creates final API URI
  Uri _uri(
    String path,
    [Map<String, String?>? queryParameters],
  ) {

    // Parse base backend URL
    final base = Uri.parse(_controller.baseUrl);

    // Resolve endpoint path
    final resolved =
        base.resolve(path.startsWith("/") ? path : "/$path");

    // Remove null/empty query parameters
    final filtered = <String, String>{};

    queryParameters?.forEach((key, value) {
      if (value != null && value.isNotEmpty) {
        filtered[key] = value;
      }
    });

    // Return final URI
    return resolved.replace(
      queryParameters:
          filtered.isEmpty ? null : filtered,
    );
  }

  // Fetches recent login challenges
  Future<List<ChallengeActivity>> fetchRecentChallenges(
    String token, {
    int limit = 3,
  }) async {

    // Send GET request
    final json = await _request(
      method: "GET",
      path: "/challenges/recent",
      token: token,
      queryParameters: {
        "limit": "$limit",
      },
    );

    // Convert JSON items into ChallengeActivity objects
    final items =
        (json["items"] as List<dynamic>? ?? const [])
            .map(
              (entry) => ChallengeActivity.fromJson(
                entry as Map<String, dynamic>,
              ),
            )
            .toList();

    return items;
  }

  // Fetches paginated challenge history
  Future<ChallengePage> fetchChallengeHistory(
    String token, {
    int limit = 20,
    int? cursor,
    String? cursorId,
  }) async {

    // Send GET request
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

    // Convert JSON into challenge objects
    final items =
        (json["items"] as List<dynamic>? ?? const [])
            .map(
              (entry) => ChallengeActivity.fromJson(
                entry as Map<String, dynamic>,
              ),
            )
            .toList();

    // Return paginated result
    return ChallengePage(
      items: items,
      hasMore: json["has_more"] == true,
      nextCursor: _parseInt(json["next_cursor"]),
      nextCursorId:
          json["next_cursor_id"]?.toString(),
    );
  }

  // Sends approve/deny decision to backend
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

  // Completes website enrollment/linking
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
        if (sessionId != null)
          "session_id": sessionId,

        if (code6Digit != null)
          "code_6digit": code6Digit,
      },
    );

    return EnrollmentResult.fromJson(json);
  }

  // Fetches linked websites/accounts
  Future<List<UserIntegratorLink>> fetchUserLinks({
    required String token,
  }) async {

    final json = await _request(
      method: "GET",
      path: "/mobile/links",
      token: token,
    );

    return (json["items"] as List<dynamic>? ?? const [])
        .map(
          (item) => UserIntegratorLink.fromJson(
            item as Map<String, dynamic>,
          ),
        )
        .toList();
  }

  // Disables/removes a linked website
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

  // Registers device in backend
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

  // Initializes recovery system
  Future<RecoveryBundle> initRecovery(
    String token,
  ) async {

    final json = await _request(
      method: "POST",
      path: "/security/init-recovery",
      token: token,
      body: const {},
    );

    return RecoveryBundle.fromJson(json);
  }

  // Generates new backup codes
  Future<BackupCodesResult> regenerateBackupCodes(
    String token,
  ) async {

    final json = await _request(
      method: "POST",
      path: "/security/regenerate-backup-codes",
      token: token,
      body: const {},
    );

    return BackupCodesResult.fromJson(json);
  }

  // Generates new recovery key
  Future<RecoveryKeyResult> regenerateRecoveryKey(
    String token,
  ) async {

    final json = await _request(
      method: "POST",
      path: "/security/regenerate-recovery-key",
      token: token,
      body: const {},
    );

    return RecoveryKeyResult.fromJson(json);
  }

  // Verifies recovery key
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

  // Main request function used for all API calls
  Future<Map<String, dynamic>> _request({
    required String method,
    required String path,
    required String token,
    Map<String, dynamic>? body,
    Map<String, String?>? queryParameters,
  }) async {

    // Build final URI
    final uri = _uri(path, queryParameters);

    // Verify HTTPS and certificate security
    await _enforceTransportSecurity(uri);

    // Request headers
    final headers = {
      "Content-Type": "application/json",

      // JWT/Firebase auth token
      "Authorization": "Bearer $token",
    };

    late http.Response response;

    // GET request
    if (method == "GET") {

      response =
          await _client.get(uri, headers: headers);

    } else {

      // POST request
      response = await _client.post(
        uri,
        headers: headers,
        body: jsonEncode(body ?? const {}),
      );
    }

    // Decode JSON response
    final decoded = response.body.isEmpty
        ? <String, dynamic>{}
        : jsonDecode(response.body)
            as Map<String, dynamic>;

    // Success response
    if (response.statusCode >= 200 &&
        response.statusCode < 300) {
      return decoded;
    }

    // Throw API exception if request failed
    throw ApiException(
      decoded["error"]?.toString() ??
          decoded["message"]?.toString() ??
          "Request failed with status ${response.statusCode}",
      statusCode: response.statusCode,
    );
  }

  // Converts dynamic value into integer
  int? _parseInt(dynamic value) {

    if (value == null) {
      return null;
    }

    if (value is int) {
      return value;
    }

    return int.tryParse(value.toString());
  }

  // Converts comma-separated pins into a Set
  static Set<String> _parsePins(String raw) {

    return raw
        .split(",")
        .map((pin) => pin.trim())
        .where((pin) => pin.isNotEmpty)
        .toSet();
  }

  // Checks whether host is local
  bool _isLocalHost(String host) {

    final normalized =
        host.trim().toLowerCase();

    return normalized == "localhost" ||
        normalized == "127.0.0.1" ||
        normalized == "10.0.2.2";
  }

  // Verifies HTTPS and certificate pinning
  Future<void> _enforceTransportSecurity(
    Uri uri,
  ) async {

    final host = uri.host.trim().toLowerCase();

    // Allow localhost
    if (_isLocalHost(host)) {
      return;
    }

    // Block non-HTTPS requests
    if (uri.scheme.toLowerCase() != "https") {
      throw ApiException(
        "Insecure backend URL is blocked. Use HTTPS.",
      );
    }

    // Ensure host is trusted
    final expectedHost =
        _configuredPinnedHost.trim().toLowerCase();

    if (host != expectedHost) {
      throw ApiException(
        "Backend host is not trusted.",
      );
    }

    // Ensure certificate pinning exists
    if (_pinnedHashes.isEmpty) {
      throw ApiException(
        "TLS pinning is not configured.",
      );
    }

    // Check cached validation
    final validUntil =
        _pinValidatedUntil[host];

    final now = DateTime.now();

    if (validUntil != null &&
        now.isBefore(validUntil)) {
      return;
    }

    SecureSocket? socket;

    try {

      // Open secure socket connection
      socket = await SecureSocket.connect(
        host,
        uri.hasPort ? uri.port : 443,
        timeout: const Duration(seconds: 8),
      );

      // Read certificate
      final cert = socket.peerCertificate;

      if (cert == null) {
        throw ApiException(
          "TLS certificate is missing.",
        );
      }

      // Generate SHA256 hash from certificate
      final hash = base64Encode(
        sha256.convert(cert.der).bytes,
      );

      // Compare against trusted hashes
      if (!_pinnedHashes.contains(hash)) {
        throw ApiException(
          "TLS certificate pin mismatch.",
        );
      }

      // Cache successful validation for 10 minutes
      _pinValidatedUntil[host] =
          now.add(const Duration(minutes: 10));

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

      // Close socket
      socket?.destroy();
    }
  }
}

// Custom API exception class
class ApiException implements Exception {

  // Constructor
  ApiException(
    this.message, {
    this.statusCode,
  });

  // Error message
  final String message;

  // HTTP status code
  final int? statusCode;

  // Converts exception into readable string
  @override
  String toString() => message;
}
