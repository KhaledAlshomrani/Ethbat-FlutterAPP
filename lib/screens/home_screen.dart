// Imports async utilities like Timer and Future
import "dart:async";

// Imports Flutter material widgets
import "package:flutter/material.dart";

// Imports Provider package for state management
import "package:provider/provider.dart";

// App controller for localization and global app state
import "../core/app_controller.dart";

// Converts technical errors into user-friendly messages
import "../core/error_mapper.dart";

// Date/time formatting helpers
import "../core/formatters.dart";

// Localized app strings
import "../core/strings.dart";

// App models
import "../models/app_models.dart";

// Authentication service
import "../services/auth_service.dart";

// Backend API service
import "../services/backend_api.dart";

// Biometric authentication service
import "../services/biometric_service.dart";

// Home screen of the application
class HomeScreen extends StatefulWidget {
  const HomeScreen({
    super.key,

    // Current device ID
    required this.deviceId,

    // Callback to open linking screen
    required this.onOpenLinking,
  });

  final String deviceId;
  final VoidCallback onOpenLinking;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

// State class for HomeScreen
class _HomeScreenState extends State<HomeScreen>
    with WidgetsBindingObserver {

  // Base polling interval for refreshing challenges
  static const Duration _basePollInterval = Duration(seconds: 8);

  // Maximum polling interval when backoff happens
  static const Duration _maxPollInterval = Duration(minutes: 1);

  // Delay before re-showing dismissed challenge
  static const Duration _promptRetryDelay = Duration(seconds: 20);

  // Cooldown before showing same prompt again
  static const Duration _promptRepeatCooldown =
      Duration(seconds: 20);

  // Recent challenge requests
  List<ChallengeActivity> _recent = const [];

  // Full challenge history
  List<ChallengeActivity> _history = const [];

  // Loading states
  bool _loading = true;
  bool _loadingMore = false;

  // Pagination state
  bool _hasMore = false;
  int? _cursor;
  String? _cursorId;

  // Error message
  String? _error;

  // Tracks last prompted challenge
  String? _lastPromptedChallengeId;
  DateTime? _lastPromptedAt;

  // Tracks currently opened prompt
  String? _activePromptChallengeId;

  // Tracks dismissed challenge prompt
  String? _lastDismissedChallengeId;
  DateTime? _lastPromptDismissedAt;

  // Timer used for polling backend
  Timer? _poller;

  // Current polling interval
  Duration _nextPollInterval = _basePollInterval;

  // Prevents multiple polls at same time
  bool _polling = false;

  @override
  void initState() {
    super.initState();

    // Listen for app lifecycle changes
    WidgetsBinding.instance.addObserver(this);

    // Initial data refresh
    unawaited(_refresh(resetHistory: true));

    // Start polling system
    _scheduleNextPoll(_basePollInterval);
  }

  @override
  void dispose() {

    // Remove lifecycle observer
    WidgetsBinding.instance.removeObserver(this);

    // Stop polling timer
    _poller?.cancel();

    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {

    // Refresh data when app resumes
    if (state != AppLifecycleState.resumed || !mounted) {
      return;
    }

    // Reset polling interval
    _nextPollInterval = _basePollInterval;

    // Restart polling
    _scheduleNextPoll(_basePollInterval);

    // Refresh current data
    unawaited(_refresh(resetHistory: false));
  }

  // Schedules next polling request
  void _scheduleNextPoll(Duration delay) {

    // Cancel previous timer
    _poller?.cancel();

    // Start new timer
    _poller = Timer(delay, _pollTick);
  }

  // Creates exponential backoff delay
  Duration _nextBackoff(Duration current) {

    // Double current interval
    final doubledSeconds = current.inSeconds * 2;

    // Prevent exceeding max interval
    final cappedSeconds =
        doubledSeconds > _maxPollInterval.inSeconds
            ? _maxPollInterval.inSeconds
            : doubledSeconds;

    return Duration(seconds: cappedSeconds);
  }

  // Runs each polling cycle
  Future<void> _pollTick() async {
    if (!mounted) {
      return;
    }

    // Prevent duplicate polls
    if (_polling) {
      _scheduleNextPoll(_nextPollInterval);
      return;
    }

    _polling = true;

    // Refresh challenge data
    final success = await _refresh(resetHistory: false);

    _polling = false;

    if (!mounted) {
      return;
    }

    // Reset interval if success
    // Otherwise increase interval using backoff
    _nextPollInterval = success
        ? _basePollInterval
        : _nextBackoff(_nextPollInterval);

    // Schedule next poll
    _scheduleNextPoll(_nextPollInterval);
  }

  // Refreshes recent challenges and history
  Future<bool> _refresh({required bool resetHistory}) async {
    try {

      // Show loading state when resetting history
      if (resetHistory && mounted) {
        setState(() {
          _loading = true;
          _error = null;
        });
      }

      // Get services
      final auth = context.read<AuthService>();
      final api = context.read<BackendApi>();

      // Get Firebase ID token
      final token = await auth.idToken();

      // Fetch recent challenges
      final recent =
          await api.fetchRecentChallenges(token, limit: 3);

      ChallengePage? firstPage;

      // Fetch history if needed
      if (resetHistory) {
        firstPage =
            await api.fetchChallengeHistory(token, limit: 12);
      }

      if (!mounted) {
        return false;
      }

      // Update screen state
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

      // Reset polling interval after success
      _nextPollInterval = _basePollInterval;

      // Show pending challenge sheet if needed
      await _presentPendingIfNeeded(recent);

      return true;
    } catch (error) {

      if (!mounted) {
        return false;
      }

      // Convert error into readable message
      final strings =
          context.read<AppController>().strings;

      setState(() {
        _loading = false;
        _error = mapUserError(error, strings);
      });

      return false;
    }
  }

  // Loads additional challenge history pages
  Future<void> _loadMore() async {

    // Prevent duplicate loads
    if (_loadingMore || !_hasMore) {
      return;
    }

    setState(() {
      _loadingMore = true;
    });

    try {

      // Get services
      final auth = context.read<AuthService>();
      final api = context.read<BackendApi>();

      // Get auth token
      final token = await auth.idToken();

      // Fetch next page
      final page = await api.fetchChallengeHistory(
        token,
        limit: 12,
        cursor: _cursor,
        cursorId: _cursorId,
      );

      if (!mounted) {
        return;
      }

      // Append new history items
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

      // Show snackbar error
      final strings =
          context.read<AppController>().strings;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            mapUserError(error, strings),
          ),
        ),
      );
    } finally {

      // Stop loading state
      if (mounted) {
        setState(() {
          _loadingMore = false;
        });
      }
    }
  }

  // Opens challenge approval sheet if there is pending request
  Future<void> _presentPendingIfNeeded(
    List<ChallengeActivity> recent,
  ) async {

    // Stop if challenge actions are blocked
    if (context
        .read<AppController>()
        .challengeActionsBlocked) {
      return;
    }

    // Find first pending challenge
    final pending =
        recent.cast<ChallengeActivity?>().firstWhere(
              (item) => item?.isPending == true,
              orElse: () => null,
            );

    // Reset tracking if no pending challenge exists
    if (pending == null) {
      _lastPromptedChallengeId = null;
      _lastPromptedAt = null;
      return;
    }

    final challengeId = pending.challengeId;

    // Prevent showing same prompt multiple times
    if (_activePromptChallengeId == challengeId) {
      return;
    }

    // Cooldown for repeated prompts
    if (_lastPromptedChallengeId == challengeId &&
        _lastPromptedAt != null &&
        DateTime.now().difference(_lastPromptedAt!) <
            _promptRepeatCooldown) {
      return;
    }

    // Delay after dismissal
    if (_lastDismissedChallengeId == challengeId &&
        _lastPromptDismissedAt != null &&
        DateTime.now()
                .difference(_lastPromptDismissedAt!) <
            _promptRetryDelay) {
      return;
    }

    // Mark active prompt
    _activePromptChallengeId = challengeId;

    // Open bottom sheet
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

    // Clear active prompt
    _activePromptChallengeId = null;

    if (!mounted) {
      return;
    }

    // Refresh after successful action
    if (result == true && mounted) {
      _lastPromptedChallengeId = challengeId;
      _lastPromptedAt = DateTime.now();

      _lastDismissedChallengeId = null;
      _lastPromptDismissedAt = null;

      await _refresh(resetHistory: true);
      return;
    }

    // Save dismissed prompt info
    _lastDismissedChallengeId = challengeId;
    _lastPromptDismissedAt = DateTime.now();
  }
