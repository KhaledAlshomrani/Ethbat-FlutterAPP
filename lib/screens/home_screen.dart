import "dart:async";

import "package:flutter/material.dart";
import "package:provider/provider.dart";

import "../core/app_controller.dart";
import "../core/error_mapper.dart";
import "../core/formatters.dart";
import "../core/strings.dart";
import "../models/app_models.dart";
import "../services/auth_service.dart";
import "../services/backend_api.dart";
import "../services/biometric_service.dart";

class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,
    required this.deviceId,
    required this.onOpenLinking,
  });

  final String deviceId;
  final VoidCallback onOpenLinking;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> with WidgetsBindingObserver {
  static const Duration _basePollInterval = Duration(seconds: 8);
  static const Duration _maxPollInterval = Duration(minutes: 1);
  static const Duration _promptRetryDelay = Duration(seconds: 20);
  static const Duration _promptRepeatCooldown = Duration(seconds: 20);

  List<ChallengeActivity> _recent = const [];
  List<ChallengeActivity> _history = const [];
  bool _loading = true;
  bool _loadingMore = false;
  bool _hasMore = false;
  int? _cursor;
  String? _cursorId;
  String? _error;
  String? _lastPromptedChallengeId;
  DateTime? _lastPromptedAt;
  String? _activePromptChallengeId;
  String? _lastDismissedChallengeId;
  DateTime? _lastPromptDismissedAt;
  Timer? _poller;
  Duration _nextPollInterval = _basePollInterval;
  bool _polling = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    unawaited(_refresh(resetHistory: true));
    _scheduleNextPoll(_basePollInterval);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _poller?.cancel();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state != AppLifecycleState.resumed || !mounted) {
      return;
    }
    _nextPollInterval = _basePollInterval;
    _scheduleNextPoll(_basePollInterval);
    unawaited(_refresh(resetHistory: false));
  }

  void _scheduleNextPoll(Duration delay) {
    _poller?.cancel();
    _poller = Timer(delay, _pollTick);
  }

  Duration _nextBackoff(Duration current) {
    final doubledSeconds = current.inSeconds * 2;
    final cappedSeconds = doubledSeconds > _maxPollInterval.inSeconds
        ? _maxPollInterval.inSeconds
        : doubledSeconds;
    return Duration(seconds: cappedSeconds);
  }

  Future<void> _pollTick() async {
    if (!mounted) {
      return;
    }
    if (_polling) {
      _scheduleNextPoll(_nextPollInterval);
      return;
    }

    _polling = true;
    final success = await _refresh(resetHistory: false);
    _polling = false;

    if (!mounted) {
      return;
    }

    _nextPollInterval = success
        ? _basePollInterval
        : _nextBackoff(_nextPollInterval);
    _scheduleNextPoll(_nextPollInterval);
  }

  Future<bool> _refresh({required bool resetHistory}) async {
    try {
      if (resetHistory && mounted) {
        setState(() {
          _loading = true;
          _error = null;
        });
      }

      final auth = context.read<AuthService>();
      final api = context.read<BackendApi>();
      final token = await auth.idToken();
      final recent = await api.fetchRecentChallenges(token, limit: 3);

      ChallengePage? firstPage;
      if (resetHistory) {
        firstPage = await api.fetchChallengeHistory(token, limit: 12);
      }

      if (!mounted) {
        return false;
      }

      setState(() {
        _recent = recent;
        _error = null;
        if (firstPage != null) {
          _history = firstPage.items;
          _hasMore = firstPage.hasMore;
          _cursor = firstPage.nextCursor;
          _cursorId = firstPage.nextCursorId;
        }
        _loading = false;
      });
      _nextPollInterval = _basePollInterval;

      await _presentPendingIfNeeded(recent);
      return true;
    } catch (error) {
      if (!mounted) {
        return false;
      }
      final strings = context.read<AppController>().strings;
      setState(() {
        _loading = false;
        _error = mapUserError(error, strings);
      });
      return false;
    }
  }

  Future<void> _loadMore() async {
    if (_loadingMore || !_hasMore) {
      return;
    }

    setState(() {
      _loadingMore = true;
    });

    try {
      final auth = context.read<AuthService>();
      final api = context.read<BackendApi>();
      final token = await auth.idToken();
      final page = await api.fetchChallengeHistory(
        token,
        limit: 12,
        cursor: _cursor,
        cursorId: _cursorId,
      );

      if (!mounted) {
        return;
      }

      setState(() {
        _history = [..._history, ...page.items];
        _hasMore = page.hasMore;
        _cursor = page.nextCursor;
        _cursorId = page.nextCursorId;
      });
    } catch (error) {
      if (!mounted) {
        return;
      }
      final strings = context.read<AppController>().strings;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(mapUserError(error, strings))),
      );
    } finally {
      if (mounted) {
        setState(() {
          _loadingMore = false;
        });
      }
    }
  }

  Future<void> _presentPendingIfNeeded(List<ChallengeActivity> recent) async {
    if (context.read<AppController>().challengeActionsBlocked) {
      return;
    }
    final pending = recent.cast<ChallengeActivity?>().firstWhere(
          (item) => item?.isPending == true,
          orElse: () => null,
        );

    if (pending == null) {
      _lastPromptedChallengeId = null;
      _lastPromptedAt = null;
      return;
    }

    final challengeId = pending.challengeId;
    if (_activePromptChallengeId == challengeId) {
      return;
    }
    if (_lastPromptedChallengeId == challengeId &&
        _lastPromptedAt != null &&
        DateTime.now().difference(_lastPromptedAt!) < _promptRepeatCooldown) {
      return;
    }

    if (_lastDismissedChallengeId == challengeId &&
        _lastPromptDismissedAt != null &&
        DateTime.now().difference(_lastPromptDismissedAt!) < _promptRetryDelay) {
      return;
    }

    _activePromptChallengeId = challengeId;

    final result = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      backgroundColor: Theme.of(context).cardColor,
      builder: (_) => ChallengeDecisionSheet(
        challenge: pending,
        deviceId: widget.deviceId,
      ),
    );

    _activePromptChallengeId = null;
    if (!mounted) {
      return;
    }

    if (result == true && mounted) {
      _lastPromptedChallengeId = challengeId;
      _lastPromptedAt = DateTime.now();
      _lastDismissedChallengeId = null;
      _lastPromptDismissedAt = null;
      await _refresh(resetHistory: true);
      return;
    }

    _lastDismissedChallengeId = challengeId;
    _lastPromptDismissedAt = DateTime.now();
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<AppController>().strings;
    final challengeActionsBlocked =
        context.watch<AppController>().challengeActionsBlocked;
    final theme = Theme.of(context);
    final pending = _recent.cast<ChallengeActivity?>().firstWhere(
          (item) => item?.isPending == true,
          orElse: () => null,
        );

    return Scaffold(
      body: SafeArea(
        child: RefreshIndicator(
          onRefresh: () async {
            await _refresh(resetHistory: true);
          },
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              Text(strings.home, style: theme.textTheme.headlineMedium),
              const SizedBox(height: 16),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        strings.challengeWaiting,
                        style: theme.textTheme.titleLarge,
                      ),
                      const SizedBox(height: 10),
                      Text(
                        pending == null
                            ? strings.noPendingChallenge
                            : strings.challengeFrom(
                                pending.integratorName ??
                                    pending.integratorId ??
                                    "Unknown integrator",
                              ),
                      ),
                      const SizedBox(height: 12),
                      Wrap(
                        spacing: 8,
                        runSpacing: 8,
                        children: [
                          Chip(
                            label: Text(
                              pending == null
                                  ? strings.statusExpired
                                  : _statusLabel(strings, pending.status),
                            ),
                          ),
                          if (pending?.originCountry != null)
                            Chip(
                              label: Text(
                                strings.originCountry(pending!.originCountry!),
                              ),
                            ),
                        ],
                      ),
                      if (pending?.hasCountryUnknownRisk == true) ...[
                        const SizedBox(height: 10),
                        Text(
                          strings.differentCountryWarning,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.colorScheme.error,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ],
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: pending == null
                                  || challengeActionsBlocked
                                  ? null
                                  : () async {
                                      final result =
                                          await showModalBottomSheet<bool>(
                                        context: context,
                                        isScrollControlled: true,
                                        useSafeArea: true,
                                        backgroundColor: theme.cardColor,
                                        builder: (_) => ChallengeDecisionSheet(
                                          challenge: pending,
                                          deviceId: widget.deviceId,
                                        ),
                                      );
                                      if (result == true && mounted) {
                                        await _refresh(resetHistory: true);
                                      }
                                    },
                              icon: const Icon(Icons.verified_user_rounded),
                              label: Text(strings.reviewRequest),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: OutlinedButton.icon(
                              onPressed: widget.onOpenLinking,
                              icon: const Icon(Icons.qr_code_scanner_rounded),
                              label: Text(strings.linkWebsite),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 20),
              Text(strings.recentActivity, style: theme.textTheme.titleLarge),
              const SizedBox(height: 12),
              if (_loading)
                const Center(
                  child: Padding(
                    padding: EdgeInsets.all(40),
                    child: CircularProgressIndicator(),
                  ),
                )
              else ...[
                if (_error != null)
                  Card(
                    color: theme.colorScheme.errorContainer.withValues(alpha: 0.35),
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Text(
                        _history.isEmpty
                            ? strings.activityRefreshFailed
                            : strings.activityRefreshStale,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: theme.colorScheme.error,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ),
                if (_history.isEmpty && _error == null)
                  Card(
                    child: Padding(
                      padding: const EdgeInsets.all(18),
                      child: Text(strings.noActivity),
                    ),
                  )
                else
                  ..._history.map(
                    (item) => Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: _ActivityCard(item: item),
                    ),
                  ),
              ],
              if (_hasMore)
                Padding(
                  padding: const EdgeInsets.only(top: 8),
                  child: OutlinedButton(
                    onPressed: _loadingMore ? null : _loadMore,
                    child: Text(_loadingMore ? "..." : strings.loadMore),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }

  String _statusLabel(Strings strings, String status) {
    switch (status) {
      case "approved":
        return strings.statusApproved;
      case "denied":
        return strings.statusDenied;
      case "pending":
        return strings.statusPending;
      case "expired":
        return strings.statusExpired;
      default:
        return status;
    }
  }
}

class _ActivityCard extends StatelessWidget {
  const _ActivityCard({required this.item});

  final ChallengeActivity item;

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<AppController>().strings;
    final theme = Theme.of(context);

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    item.integratorName ?? item.integratorId ?? "Unknown integrator",
                    style: theme.textTheme.titleLarge?.copyWith(fontSize: 17),
                  ),
                ),
                Chip(label: Text(_statusLabel(strings, item.status))),
              ],
            ),
            const SizedBox(height: 8),
            Text(formatTimestamp(item.createdAt)),
            if (item.originCountry != null) ...[
              const SizedBox(height: 4),
              Text(strings.originCountry(item.originCountry!)),
            ],
            if (item.hasCountryUnknownRisk) ...[
              const SizedBox(height: 8),
              Text(
                strings.differentCountryWarning,
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.error,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  String _statusLabel(Strings strings, String status) {
    switch (status) {
      case "approved":
        return strings.statusApproved;
      case "denied":
        return strings.statusDenied;
      case "pending":
        return strings.statusPending;
      case "expired":
        return strings.statusExpired;
      default:
        return status;
    }
  }
}

class ChallengeDecisionSheet extends StatefulWidget {
  const ChallengeDecisionSheet({
    super.key,
    required this.challenge,
    required this.deviceId,
  });

  final ChallengeActivity challenge;
  final String deviceId;

  @override
  State<ChallengeDecisionSheet> createState() => _ChallengeDecisionSheetState();
}

class _ChallengeDecisionSheetState extends State<ChallengeDecisionSheet> {
  bool _submitting = false;
  String? _error;

  Future<void> _submit(String decision) async {
    final strings = context.read<AppController>().strings;
    if (context.read<AppController>().challengeActionsBlocked) {
      setState(() {
        _error = strings.recoveryKeyRequiredToContinue;
      });
      return;
    }
    final biometricService = context.read<BiometricService>();
    final authService = context.read<AuthService>();
    final backendApi = context.read<BackendApi>();

    setState(() {
      _submitting = true;
      _error = null;
    });

    try {
      try {
        await biometricService.authenticateOrThrow(strings.biometricReason);
      } on BiometricAuthException catch (error) {
        if (error.failure == BiometricAuthFailure.unavailable) {
          throw Exception(
            strings.biometricUnavailableHelp,
          );
        }
        throw Exception(strings.biometricFailed);
      }

      final token = await authService.idToken();
      await backendApi.submitDecision(
            token: token,
            challengeId: widget.challenge.challengeId,
            deviceId: widget.deviceId,
            decision: decision,
          );

      if (!mounted) {
        return;
      }
      Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) {
        return;
      }
      final strings = context.read<AppController>().strings;
      setState(() {
        _error = mapUserError(error, strings);
      });
    } finally {
      if (mounted) {
        setState(() {
          _submitting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final strings = context.watch<AppController>().strings;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            strings.challengeFrom(
              widget.challenge.integratorName ??
                  widget.challenge.integratorId ??
                  "Unknown integrator",
            ),
            style: theme.textTheme.headlineMedium?.copyWith(fontSize: 26),
          ),
          const SizedBox(height: 12),
          if (widget.challenge.originCountry != null)
            Text(strings.originCountry(widget.challenge.originCountry!)),
          if (widget.challenge.hasCountryUnknownRisk) ...[
            const SizedBox(height: 6),
            Text(
              strings.differentCountryWarning,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.error,
                fontWeight: FontWeight.w700,
              ),
            ),
          ],
          const SizedBox(height: 18),
          if (_error != null)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Text(_error!),
            ),
          Row(
            children: [
              Expanded(
                child: OutlinedButton(
                  onPressed: _submitting ? null : () => _submit("deny"),
                  child: Text(strings.deny),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton(
                  onPressed: _submitting ? null : () => _submit("approve"),
                  child: Text(_submitting ? "..." : strings.approve),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
        ],
      ),
    );
  }
}



