import "package:flutter/material.dart";
import "package:mobile_scanner/mobile_scanner.dart";
import "package:provider/provider.dart";

import "../core/app_controller.dart";
import "../core/error_mapper.dart";
import "../models/app_models.dart";
import "../services/auth_service.dart";
import "../services/backend_api.dart";

class LinkingScreen extends StatefulWidget {
  const LinkingScreen({super.key});

  @override
  State<LinkingScreen> createState() => _LinkingScreenState();
}

class _LinkingScreenState extends State<LinkingScreen> {
  final _codeController = TextEditingController();
  final _scannerController = MobileScannerController(
    formats: const [BarcodeFormat.qrCode],
    detectionSpeed: DetectionSpeed.noDuplicates,
  );

  bool _submitting = false;
  bool _scannerVisible = false;
  bool _scannerLocked = false;
  EnrollmentResult? _result;
  String? _error;

  @override
  void dispose() {
    _scannerController.dispose();
    _codeController.dispose();
    super.dispose();
  }

  Future<void> _submit({
    String? sessionId,
    String? code6Digit,
    bool fromScanner = false,
  }) async {
    final authService = context.read<AuthService>();
    final backendApi = context.read<BackendApi>();

    setState(() {
      _submitting = true;
      _error = null;
      _result = null;
    });

    try {
      final token = await authService.idToken();
      final result = await backendApi.completeEnrollment(
        token: token,
        sessionId: sessionId,
        code6Digit: code6Digit,
      );

      if (!mounted) {
        return;
      }
      setState(() {
        _result = result;
        if (fromScanner) {
          _scannerVisible = false;
        }
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      final strings = context.read<AppController>().strings;
      setState(() {
        _error = mapUserError(error, strings);
        if (fromScanner) {
          _scannerLocked = false;
        }
      });
    } finally {
      if (mounted) {
        setState(() {
          _submitting = false;
          if (!fromScanner) {
            _scannerLocked = false;
          }
        });
      }
    }
  }

  Future<void> _toggleScanner() async {
    if (_scannerVisible) {
      try {
        await _scannerController.stop();
      } catch (_) {
        // Ignore scanner stop errors and just hide the widget.
      }
      if (!mounted) {
        return;
      }
      setState(() {
        _scannerVisible = false;
      });
      return;
    }

    setState(() {
      _error = null;
      _result = null;
      _scannerLocked = false;
      _scannerVisible = true;
    });
  }

  void _handleCapture(BarcodeCapture capture) async {
    if (_submitting || _scannerLocked) {
      return;
    }

    for (final barcode in capture.barcodes) {
      final rawValue = barcode.rawValue;
      if (rawValue == null || rawValue.isEmpty) {
        continue;
      }

      final uri = Uri.tryParse(rawValue);
      if (uri?.scheme == "ethbat" && uri?.host == "enroll") {
        final sessionId = uri?.queryParameters["session"];
        if (sessionId != null && sessionId.isNotEmpty) {
          setState(() {
            _scannerLocked = true;
            _scannerVisible = false;
          });
          try {
            await _scannerController.stop();
          } catch (_) {
            // Ignore scanner stop errors; submit can still continue.
          }
          await _submit(sessionId: sessionId, fromScanner: true);
          break;
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<AppController>().strings;
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: Text(strings.linkWebsite),
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(20),
          children: [
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(strings.scanQr, style: theme.textTheme.titleLarge),
                    const SizedBox(height: 8),
                    Text(
                      strings.pick(
                        "Scan the website QR code. It should encode ethbat://enroll?session=...",
                        "امسح رمز الموقع. يجب أن يحتوي على ethbat://enroll?session=...",
                      ),
                    ),
                    const SizedBox(height: 14),
                    SizedBox(
                      width: double.infinity,
                      child: ElevatedButton.icon(
                        onPressed: _submitting ? null : _toggleScanner,
                        icon: const Icon(Icons.camera_alt_rounded),
                        label: Text(
                          _scannerVisible
                              ? strings.pick("Hide scanner", "إخفاء الماسح")
                              : strings.scanQr,
                        ),
                      ),
                    ),
                    if (_scannerVisible) ...[
                      const SizedBox(height: 16),
                      ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: SizedBox(
                          height: 280,
                          child: MobileScanner(
                            controller: _scannerController,
                            onDetect: _handleCapture,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),
            Card(
              child: Padding(
                padding: const EdgeInsets.all(18),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      strings.use6DigitCode,
                      style: theme.textTheme.titleLarge,
                    ),
                    const SizedBox(height: 8),
                    TextField(
                      controller: _codeController,
                      keyboardType: TextInputType.number,
                      maxLength: 6,
                      decoration: InputDecoration(
                        labelText: strings.code6Digit,
                        counterText: "",
                      ),
                    ),
                    const SizedBox(height: 12),
                    SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: _submitting
                            ? null
                            : () => _submit(
                                  code6Digit: _codeController.text.trim(),
                                ),
                        child: Text(_submitting ? "..." : strings.submit),
                      ),
                    ),
                  ],
                ),
              ),
            ),
            if (_result != null) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.pick("Website linked", "تم ربط الموقع"),
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 8),
                      Text(_result!.message),
                      const SizedBox(height: 8),
                      SelectableText(_result!.linkId),
                    ],
                  ),
                ),
              ),
            ],
            if (_error != null) ...[
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(18),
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
