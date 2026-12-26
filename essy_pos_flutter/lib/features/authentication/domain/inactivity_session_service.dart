import 'dart:async';

import 'package:essy_pos_flutter/core/formatting/colombo_time.dart';

/// Offline inactivity manager for counter auto-locking.
///
/// Uses a single resettable one-shot [Timer] (no periodic polling) and throttles
/// SQLite `last_activity_epoch_ms` updates so rush-hour taps do not cause flash
/// write amplification on low-end Android phones.
class InactivitySessionService {
  InactivitySessionService({
    required TimeProvider timeProvider,
    this.persistThrottleMs = defaultPersistThrottleMs,
  }) : _timeProvider = timeProvider;

  /// Default minimum interval between SQLite `last_activity_epoch_ms` writes (15s).
  static const int defaultPersistThrottleMs = 15 * 1000;

  final TimeProvider _timeProvider;
  final int persistThrottleMs;

  Timer? _lockTimer;
  bool _isTracking = false;
  int _inactivityLockSeconds = 0;
  int _lastActivityEpochMs = 0;
  int _lastPersistedActivityEpochMs = 0;
  Future<void> Function()? _onLockRequired;
  Future<void> Function()? _onPersistActivity;

  bool get isTracking => _isTracking;
  int get lastActivityEpochMs => _lastActivityEpochMs;
  int get lastPersistedActivityEpochMs => _lastPersistedActivityEpochMs;
  int get inactivityLockSeconds => _inactivityLockSeconds;

  /// Begins tracking inactivity for an active authenticated session.
  ///
  /// If the session is already past [inactivityLockSeconds], triggers
  /// [onLockRequired] immediately. If [inactivityLockSeconds] <= 0, auto-lock
  /// is disabled (dedicated kiosk mode).
  Future<void> startTracking({
    required int inactivityLockSeconds,
    required int lastActivityEpochMs,
    required Future<void> Function() onLockRequired,
    required Future<void> Function() onPersistActivity,
  }) async {
    stopTracking();

    _inactivityLockSeconds = inactivityLockSeconds;
    _lastActivityEpochMs = lastActivityEpochMs;
    _lastPersistedActivityEpochMs = lastActivityEpochMs;
    _onLockRequired = onLockRequired;
    _onPersistActivity = onPersistActivity;
    _isTracking = true;

    if (inactivityLockSeconds <= 0) {
      return;
    }

    final now = _timeProvider.nowEpochMs();
    final timeoutMs = inactivityLockSeconds * 1000;
    final elapsedMs = now - lastActivityEpochMs;
    if (elapsedMs >= timeoutMs) {
      await _triggerLock();
      return;
    }

    _scheduleTimer(timeoutMs - elapsedMs);
  }

  /// Records a user interaction and resets the inactivity deadline.
  ///
  /// Returns `true` if `onPersistActivity` was invoked to update SQLite, or
  /// `false` if throttled, not tracking, or already expired (in which case
  /// the session is locked immediately).
  Future<bool> recordActivity() async {
    if (!_isTracking) {
      return false;
    }

    final now = _timeProvider.nowEpochMs();
    if (_inactivityLockSeconds > 0) {
      final timeoutMs = _inactivityLockSeconds * 1000;
      if (now - _lastActivityEpochMs >= timeoutMs) {
        await _triggerLock();
        return false;
      }
      _lastActivityEpochMs = now;
      _scheduleTimer(timeoutMs);
    } else {
      _lastActivityEpochMs = now;
    }

    if (now - _lastPersistedActivityEpochMs >= persistThrottleMs) {
      _lastPersistedActivityEpochMs = now;
      final persist = _onPersistActivity;
      if (persist != null) {
        await persist();
      }
      return true;
    }
    return false;
  }

  /// Immediately persists activity to SQLite (bypassing throttle) when the app
  /// transitions to background (`AppLifecycleState.paused`) so OS kills retain
  /// the exact last-active timestamp.
  Future<bool> flushActivityNow() async {
    if (!_isTracking) {
      return false;
    }
    final now = _timeProvider.nowEpochMs();
    if (_inactivityLockSeconds > 0 &&
        now - _lastActivityEpochMs >= _inactivityLockSeconds * 1000) {
      await _triggerLock();
      return false;
    }
    _lastActivityEpochMs = now;
    _lastPersistedActivityEpochMs = now;
    final persist = _onPersistActivity;
    if (persist != null) {
      await persist();
    }
    return true;
  }

  /// Immediately checks elapsed idle time (e.g., on app resume or manual check).
  ///
  /// Returns `true` if the session exceeded [inactivityLockSeconds] and was locked.
  Future<bool> checkInactivityNow() async {
    if (!_isTracking || _inactivityLockSeconds <= 0) {
      return false;
    }
    final now = _timeProvider.nowEpochMs();
    final timeoutMs = _inactivityLockSeconds * 1000;
    if (now - _lastActivityEpochMs >= timeoutMs) {
      await _triggerLock();
      return true;
    }
    _scheduleTimer(timeoutMs - (now - _lastActivityEpochMs));
    return false;
  }

  void stopTracking() {
    _lockTimer?.cancel();
    _lockTimer = null;
    _isTracking = false;
    _onLockRequired = null;
    _onPersistActivity = null;
  }

  void dispose() {
    stopTracking();
  }

  void _scheduleTimer(int delayMs) {
    _lockTimer?.cancel();
    final safeDelayMs = delayMs < 1 ? 1 : delayMs;
    _lockTimer = Timer(Duration(milliseconds: safeDelayMs), () {
      unawaited(checkInactivityNow());
    });
  }

  Future<void> _triggerLock() async {
    final callback = _onLockRequired;
    stopTracking();
    if (callback != null) {
      await callback();
    }
  }
}
