// Import Flutter material widgets
import "package:flutter/material.dart";

// Import Provider for dependency injection and state management
import "package:provider/provider.dart";

// App controller for localization and app-wide state
import "../core/app_controller.dart";

// Converts technical errors into user-friendly messages
import "../core/error_mapper.dart";

// App models
import "../models/app_models.dart";

// Authentication service
import "../services/auth_service.dart";

// Backend API service
import "../services/backend_api.dart";

// Biometric authentication service
import "../services/biometric_service.dart";

// Screen used for linking new websites/integrators
import "linking_screen.dart";

// Screen that shows all linked websites/integrators
class IntegratorsScreen extends StatefulWidget {
  const IntegratorsScreen({super.key});

  @override
  State<IntegratorsScreen> createState() =>
      _IntegratorsScreenState();
}

// State class for IntegratorsScreen
class _IntegratorsScreenState
    extends State<IntegratorsScreen> {

  // Future containing linked integrators
  late Future<List<UserIntegratorLink>> _future;

  // Stores readable error message
  String? _error;

  // Stores currently processing link ID
  String? _busyLinkId;

  @override
  void initState() {
    super.initState();

    // Load integrators when screen starts
    _future = _loadLinks();
  }

  // Loads linked integrators from backend
  Future<List<UserIntegratorLink>> _loadLinks() async {
    try {

      // Get required services
      final auth = context.read<AuthService>();
      final api = context.read<BackendApi>();

      // Get Firebase ID token
      final token = await auth.idToken();

      // Fetch linked integrators
      final items =
          await api.fetchUserLinks(token: token);

      // Clear previous errors
      if (mounted) {
        setState(() {
          _error = null;
        });
      }

      return items;

    } catch (error) {

      // Convert error into readable message
      if (mounted) {
        final strings =
            context.read<AppController>().strings;

        setState(() {
          _error = mapUserError(error, strings);
        });
      }

      // Re-throw error for FutureBuilder
      rethrow;
    }
  }

  // Refreshes linked integrators list
  Future<void> _refresh() async {

    // Reload future
    setState(() {
      _future = _loadLinks();
    });

    // Wait for loading to finish
    await _future;
  }

  // Opens linking screen
  Future<void> _openLinkingScreen() async {

    // Navigate to linking screen
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const LinkingScreen(),
      ),
    );

    // Stop if screen is removed
    if (!mounted) {
      return;
    }

    // Refresh list after returning
    await _refresh();
  }

  // Confirms and removes linked website
  Future<void> _confirmAndUnlink(
    UserIntegratorLink link,
  ) async {

    final strings =
        context.read<AppController>().strings;

    // Confirmation dialog
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(

            // Dialog title
            title: Text(strings.unlinkConfirmTitle),

            // Dialog body
            content: Text(strings.unlinkConfirmBody),

            // Dialog buttons
            actions: [

              // Cancel button
              TextButton(
                onPressed: () =>
                    Navigator.of(context).pop(false),
                child: Text(strings.cancel),
              ),

              // Confirm button
              FilledButton(
                onPressed: () =>
                    Navigator.of(context).pop(true),
                child: Text(strings.confirm),
              ),
            ],
          ),
        ) ??
        false;

    // Stop if user cancels
    if (!confirmed || !mounted) {
      return;
    }

    // Run biometric authentication before unlinking
    final biometric =
        context.read<BiometricService>();

    try {

      // Authenticate user
      await biometric.authenticateOrThrow(
        strings.biometricReason,
      );

    } on BiometricAuthException catch (error) {

      if (!mounted) {
        return;
      }

      // Select proper biometric error message
      final message =
          error.failure ==
                  BiometricAuthFailure.unavailable
              ? strings.biometricUnavailableHelp
              : strings.biometricFailed;

      // Show biometric error
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(message)),
      );

      return;
    }

    // Mark this link as busy/loading
    setState(() {
      _busyLinkId = link.linkId;
    });

    try {

      // Get services
      final auth = context.read<AuthService>();
      final api = context.read<BackendApi>();

      // Get Firebase ID token
      final token = await auth.idToken();

      // Disable linked integrator
      await api.disableUserLink(
        token: token,
        linkId: link.linkId,
      );

      if (!mounted) {
        return;
      }

      // Show success message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(strings.unlinkSuccess),
        ),
      );

      // Refresh integrators list
      await _refresh();

    } catch (error) {

      if (!mounted) {
        return;
      }

      // Show failure message
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "${strings.unlinkFailed} ${mapUserError(error, strings)}",
          ),
        ),
      );

    } finally {

      // Clear busy/loading state
      if (mounted) {
        setState(() {
          _busyLinkId = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {

    // Localized strings
    final strings =
        context.watch<AppController>().strings;

    // Current app theme
    final theme = Theme.of(context);

    return Scaffold(

      // Main screen body
      body: SafeArea(
        child: FutureBuilder<List<UserIntegratorLink>>(

          // Future to load linked websites
          future: _future,

          builder: (context, snapshot) {

            // Loaded items
            final items =
                snapshot.data ??
                    const <UserIntegratorLink>[];

            // Detect loading state
            final loading =
                snapshot.connectionState !=
                        ConnectionState.done &&
                    snapshot.data == null;

            // Show loading spinner
            if (loading) {
              return const Center(
                child: CircularProgressIndicator(),
              );
            }

            // Show full error screen if loading failed
            if (snapshot.hasError &&
                items.isEmpty) {

              return ListView(
                padding: const EdgeInsets.all(20),
                children: [

                  // Screen title
                  Text(
                    strings.linkedIntegrators,
                    style:
                        theme.textTheme.headlineMedium,
                  ),

                  const SizedBox(height: 16),

                  // Error card
                  Card(
                    child: Padding(
                      padding:
                          const EdgeInsets.all(16),

                      child: Text(
                        _error ??
                            mapUserError(
                              snapshot.error ??
                                  Exception(
                                    "failed to load integrators",
                                  ),
                              strings,
                            ),
                      ),
                    ),
                  ),
                ],
              );
            }

            // Main list with pull-to-refresh
            return RefreshIndicator(

              // Pull refresh callback
              onRefresh: _refresh,

              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [

                  // Screen title
                  Text(
                    strings.linkedIntegrators,
                    style:
                        theme.textTheme.headlineMedium,
                  ),

                  const SizedBox(height: 16),

                  // Empty state
                  if (items.isEmpty)

                    Card(
                      child: Padding(
                        padding:
                            const EdgeInsets.all(16),

                        child: Text(
                          strings.noLinkedIntegrators,
                        ),
                      ),
                    )

                  // List all linked websites
                  else
                    ...items.map(

                      (item) => Padding(
                        padding:
                            const EdgeInsets.only(
                          bottom: 12,
                        ),

                        child: Card(
                          child: ListTile(

                            // Tile padding
                            contentPadding:
                                const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),

                            // Website name
                            title: Text(
                              item.integratorName ??
                                  item.integratorId ??
                                  strings.pick(
                                    "Linked website",
                                    "\u0645\u0648\u0642\u0639 \u0645\u0631\u062a\u0628\u0637",
                                  ),
                            ),

                            // Remove/unlink button
                            trailing:
                                _busyLinkId ==
                                        item.linkId

                                    // Loading spinner while unlinking
                                    ? const SizedBox(
                                        width: 20,
                                        height: 20,
                                        child:
                                            CircularProgressIndicator(
                                          strokeWidth: 2,
                                        ),
                                      )

                                    // Unlink button
                                    : IconButton(
                                        icon: const Icon(
                                          Icons
                                              .link_off_rounded,
                                        ),

                                        tooltip:
                                            strings.unlink,

                                        onPressed: () =>
                                            _confirmAndUnlink(
                                          item,
                                        ),
                                      ),
                          ),
                        ),
                      ),
                    ),
                ],
              ),
            );
          },
        ),
      ),

      // Floating button to add/link new website
      floatingActionButton:
          FloatingActionButton(

        onPressed: _openLinkingScreen,

        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}
