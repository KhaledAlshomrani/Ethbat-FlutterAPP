import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../core/app_controller.dart";
import "../core/error_mapper.dart";
import "../models/app_models.dart";
import "../services/auth_service.dart";
import "../services/backend_api.dart";
import "../services/biometric_service.dart";
import "linking_screen.dart";

class IntegratorsScreen extends StatefulWidget {
  const IntegratorsScreen({super.key});

  @override
  State<IntegratorsScreen> createState() => _IntegratorsScreenState();
}

class _IntegratorsScreenState extends State<IntegratorsScreen> {
  late Future<List<UserIntegratorLink>> _future;
  String? _error;
  String? _busyLinkId;

  @override
  void initState() {
    super.initState();
    _future = _loadLinks();
  }

  Future<List<UserIntegratorLink>> _loadLinks() async {
    try {
      final auth = context.read<AuthService>();
      final api = context.read<BackendApi>();
      final token = await auth.idToken();
      final items = await api.fetchUserLinks(token: token);
      if (mounted) {
        setState(() {
          _error = null;
        });
      }
      return items;
    } catch (error) {
      if (mounted) {
        final strings = context.read<AppController>().strings;
        setState(() {
          _error = mapUserError(error, strings);
        });
      }
      rethrow;
    }
  }

  Future<void> _refresh() async {
    setState(() {
      _future = _loadLinks();
    });
    await _future;
  }

  Future<void> _openLinkingScreen() async {
    await Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => const LinkingScreen(),
      ),
    );
    if (!mounted) {
      return;
    }
    await _refresh();
  }

  Future<void> _confirmAndUnlink(UserIntegratorLink link) async {
    final strings = context.read<AppController>().strings;
    final confirmed = await showDialog<bool>(
          context: context,
          builder: (context) => AlertDialog(
            title: Text(strings.unlinkConfirmTitle),
            content: Text(strings.unlinkConfirmBody),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(false),
                child: Text(strings.cancel),
              ),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(true),
                child: Text(strings.confirm),
              ),
            ],
          ),
        ) ??
        false;

    if (!confirmed || !mounted) {
      return;
    }

    final biometric = context.read<BiometricService>();
    try {
      await biometric.authenticateOrThrow(strings.biometricReason);
    } on BiometricAuthException catch (error) {
      if (!mounted) {
        return;
      }
      final message = error.failure == BiometricAuthFailure.unavailable
          ? strings.biometricUnavailableHelp
          : strings.biometricFailed;
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(message)));
      return;
    }

    setState(() {
      _busyLinkId = link.linkId;
    });

    try {
      final auth = context.read<AuthService>();
      final api = context.read<BackendApi>();
      final token = await auth.idToken();
      await api.disableUserLink(token: token, linkId: link.linkId);
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(SnackBar(content: Text(strings.unlinkSuccess)));
      await _refresh();
    } catch (error) {
      if (!mounted) {
        return;
      }
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            "${strings.unlinkFailed} ${mapUserError(error, strings)}",
          ),
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          _busyLinkId = null;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<AppController>().strings;
    final theme = Theme.of(context);

    return Scaffold(
      body: SafeArea(
        child: FutureBuilder<List<UserIntegratorLink>>(
          future: _future,
          builder: (context, snapshot) {
            final items = snapshot.data ?? const <UserIntegratorLink>[];
            final loading = snapshot.connectionState != ConnectionState.done &&
                snapshot.data == null;

            if (loading) {
              return const Center(child: CircularProgressIndicator());
            }

            if (snapshot.hasError && items.isEmpty) {
              return ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(strings.linkedIntegrators,
                      style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 16),
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(16),
                      child: Text(
                        _error ??
                            mapUserError(
                              snapshot.error ??
                                  Exception("failed to load integrators"),
                              strings,
                            ),
                      ),
                    ),
                  ),
                ],
              );
            }

            return RefreshIndicator(
              onRefresh: _refresh,
              child: ListView(
                padding: const EdgeInsets.all(20),
                children: [
                  Text(strings.linkedIntegrators,
                      style: theme.textTheme.headlineMedium),
                  const SizedBox(height: 16),
                  if (items.isEmpty)
                    Card(
                      child: Padding(
                        padding: const EdgeInsets.all(16),
                        child: Text(strings.noLinkedIntegrators),
                      ),
                    )
                  else
                    ...items.map(
                      (item) => Padding(
                        padding: const EdgeInsets.only(bottom: 12),
                        child: Card(
                          child: ListTile(
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 8,
                            ),
                            title: Text(
                              item.integratorName ??
                                  item.integratorId ??
                                  item.linkId,
                            ),
                            subtitle: Text(
                              "ID: ${item.linkId}",
                              style: theme.textTheme.bodySmall,
                            ),
                            trailing: _busyLinkId == item.linkId
                                ? const SizedBox(
                                    width: 20,
                                    height: 20,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                    ),
                                  )
                                : IconButton(
                                    icon: const Icon(Icons.link_off_rounded),
                                    tooltip: strings.unlink,
                                    onPressed: () => _confirmAndUnlink(item),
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
      floatingActionButton: FloatingActionButton(
        onPressed: _openLinkingScreen,
        child: const Icon(Icons.add_rounded),
      ),
    );
  }
}
