// Import Flutter material widgets
import "package:flutter/material.dart";

// Import QR scanner package
import "package:mobile_scanner/mobile_scanner.dart";

// Import Provider for dependency injection and state management
import "package:provider/provider.dart";

// App controller for localization and global app state
import "../core/app_controller.dart";

// Converts technical errors into readable messages
import "../core/error_mapper.dart";

// App models
import "../models/app_models.dart";

// Authentication service
import "../services/auth_service.dart";

// Backend API service
import "../services/backend_api.dart";

// Screen used for linking websites using QR or 6-digit code
class LinkingScreen extends StatefulWidget {
  const LinkingScreen({super.key});

  @override
  State<LinkingScreen> createState() =>
      _LinkingScreenState();
}

// State class for LinkingScreen
class _LinkingScreenState
    extends State<LinkingScreen> {

  // Controller for 6-digit code input
  final _codeController = TextEditingController();

  // QR scanner controller
  final _scannerController =
      MobileScannerController(

    // Only scan QR codes
    formats: const [BarcodeFormat.qrCode],

    // Prevent duplicate scans
    detectionSpeed:
        DetectionSpeed.noDuplicates,
  );

  // Tracks loading state
  bool _submitting = false;

  // Controls scanner visibility
  bool _scannerVisible = false;

  // Prevents multiple QR scans at same time
  bool _scannerLocked = false;

  // Stores successful enrollment result
  EnrollmentResult? _result;

  // Stores readable error message
  String? _error;

  @override
  void dispose() {

    // Dispose scanner controller
    _scannerController.dispose();

    // Dispose text controller
    _codeController.dispose();

    super.dispose();
  }

  // Submits QR session ID or 6-digit code to backend
  Future<void> _submit({
    String? sessionId,
    String? code6Digit,

    // Indicates whether request came from QR scanner
    bool fromScanner = false,
  }) async {

    // Get required services
    final authService =
        context.read<AuthService>();

    final backendApi =
        context.read<BackendApi>();

    // Start loading and clear previous data
    setState(() {
      _submitting = true;
      _error = null;
      _result = null;
    });

    try {

      // Get Firebase ID token
      final token =
          await authService.idToken();

      // Send enrollment request to backend
      final result =
          await backendApi.completeEnrollment(
        token: token,
        sessionId: sessionId,
        code6Digit: code6Digit,
      );

      if (!mounted) {
        return;
      }

      // Save successful result
      setState(() {
        _result = result;

        // Hide scanner after successful QR scan
        if (fromScanner) {
          _scannerVisible = false;
        }
      });

    } catch (error) {

      if (!mounted) {
        return;
      }

      // Get localized strings
      final strings =
          context.read<AppController>().strings;

      // Show readable error
      setState(() {
        _error =
            mapUserError(error, strings);

        // Unlock scanner after failure
        if (fromScanner) {
          _scannerLocked = false;
        }
      });

    } finally {

      if (mounted) {

        // Stop loading state
        setState(() {
          _submitting = false;

          // Unlock scanner for manual submissions
          if (!fromScanner) {
            _scannerLocked = false;
          }
        });
      }
    }
  }

  // Shows or hides QR scanner
  Future<void> _toggleScanner() async {

    // If scanner is currently visible
    if (_scannerVisible) {

      try {

        // Stop camera scanner
        await _scannerController.stop();

      } catch (_) {

        // Ignore scanner stop errors
      }

      if (!mounted) {
        return;
      }

      // Hide scanner UI
      setState(() {
        _scannerVisible = false;
      });

      return;
    }

    // Reset state before showing scanner
    setState(() {
      _error = null;
      _result = null;
      _scannerLocked = false;
      _scannerVisible = true;
    });
  }

  // Handles QR code capture
  void _handleCapture(
    BarcodeCapture capture,
  ) async {

    // Prevent duplicate processing
    if (_submitting || _scannerLocked) {
      return;
    }

    // Loop through detected barcodes
    for (final barcode in capture.barcodes) {

      // Raw QR value
      final rawValue = barcode.rawValue;

      // Ignore empty QR values
      if (rawValue == null ||
          rawValue.isEmpty) {
        continue;
      }

      // Try parsing QR content as URI
      final uri = Uri.tryParse(rawValue);

      // Check if QR uses Ethbat linking format
      if (uri?.scheme == "ethbat" &&
          uri?.host == "enroll") {

        // Extract session ID
        final sessionId =
            uri?.queryParameters["session"];

        // Ensure session exists
        if (sessionId != null &&
            sessionId.isNotEmpty) {

          // Lock scanner and hide UI
          setState(() {
            _scannerLocked = true;
            _scannerVisible = false;
          });

          try {

            // Stop scanner camera
            await _scannerController.stop();

          } catch (_) {

            // Ignore scanner stop errors
          }

          // Submit enrollment request
          await _submit(
            sessionId: sessionId,
            fromScanner: true,
          );

          break;
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {

    // Localized app strings
    final strings =
        context.watch<AppController>().strings;

    // Current theme
    final theme = Theme.of(context);

    return Scaffold(

      // Top app bar
      appBar: AppBar(
        title: Text(strings.linkWebsite),
      ),

      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [

            // QR linking section
            Card(
              child: Padding(
                padding:
                    const EdgeInsets.all(18),

                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [

                    // Section title
                    Text(
                      strings.scanQr,
                      style:
                          theme.textTheme.titleLarge,
                    ),

                    const SizedBox(height: 8),

                    // QR explanation text
                    Text(
                      strings.pick(
                        "Scan the website QR code. It should encode ethbat://enroll?session=...",
                        "امسح رمز الموقع. يجب أن يحتوي على ethbat://enroll?session=...",
                      ),
                    ),

                    const SizedBox(height: 14),

                    // Scanner toggle button
                    SizedBox(
                      width: double.infinity,

                      child:
                          ElevatedButton.icon(

                        onPressed:
                            _submitting
                                ? null
                                : _toggleScanner,

                        icon: const Icon(
                          Icons
                              .camera_alt_rounded,
                        ),

                        label: Text(
                          _scannerVisible
                              ? strings.pick(
                                  "Hide scanner",
                                  "إخفاء الماسح",
                                )
                              : strings.scanQr,
                        ),
                      ),
                    ),

                    // Scanner camera preview
                    if (_scannerVisible) ...[
                      const SizedBox(height: 16),

                      ClipRRect(
                        borderRadius:
                            BorderRadius.circular(
                          24,
                        ),

                        child: SizedBox(
                          height: 280,

                          child: MobileScanner(
                            controller:
                                _scannerController,

                            onDetect:
                                _handleCapture,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),

            const SizedBox(height: 16),

            // Manual 6-digit code section
            Card(
              child: Padding(
                padding:
                    const EdgeInsets.all(18),

                child: Column(
                  crossAxisAlignment:
                      CrossAxisAlignment.start,

                  children: [

                    // Section title
                    Text(
                      strings.use6DigitCode,
                      style:
                          theme.textTheme.titleLarge,
                    ),

                    const SizedBox(height: 8),

                    // 6-digit code input field
                    TextField(
                      controller:
                          _codeController,

                      keyboardType:
                          TextInputType.number,

                      maxLength: 6,

                      decoration:
                          InputDecoration(
                        labelText:
                            strings.code6Digit,

                        counterText: "",
                      ),
                    ),

                    const SizedBox(height: 12),

                    // Submit button
                    SizedBox(
                      width: double.infinity,

                      child: OutlinedButton(

                        onPressed:
                            _submitting
                                ? null
                                : () => _submit(
                                      code6Digit:
                                          _codeController
                                              .text
                                              .trim(),
                                    ),

                        child: Text(
                          _submitting
                              ? "..."
                              : strings.submit,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            // Success result section
            if (_result != null) ...[
              const SizedBox(height: 16),

              Card(
                child: Padding(
                  padding:
                      const EdgeInsets.all(18),

                  child: Column(
                    crossAxisAlignment:
                        CrossAxisAlignment.start,

                    children: [

                      // Success title
                      Text(
                        strings.pick(
                          "Website linked",
                          "تم ربط الموقع",
                        ),

                        style:
                            theme
                                .textTheme
                                .titleLarge,
                      ),

                      const SizedBox(height: 8),

                      // Success message from backend
                      Text(_result!.message),
                    ],
                  ),
                ),
              ),
            ],

            // Error section
            if (_error != null) ...[
              const SizedBox(height: 16),

              Card(
                child: Padding(
                  padding:
                      const EdgeInsets.all(18),

                  child: Text(_error!),
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}
