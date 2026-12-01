import 'package:backyard_barista_cloudrun/models/cafe_review.dart';

/// Default consecutive rate-limit/timeout failures before tripping the circuit breaker.
const int defaultCircuitFailureThreshold = 2;

/// Default open-circuit cooldown before allowing a half-open probe request.
const Duration defaultCircuitCooldown = Duration(seconds: 30);

/// Typed result of a single cloud judge attempt, replacing silent `null` returns so 429 storms,
/// timeouts, malformed schemas, guard rejections, and open-circuit skips stay observable.
sealed class JudgeAttemptResult {
  const JudgeAttemptResult();
}

/// Cloud judge returned a schema-valid and guard-approved [review].
final class JudgeAttemptSuccess extends JudgeAttemptResult {
  const JudgeAttemptSuccess({
    required this.review,
    this.latency,
  });

  final CafeReview review;
  final Duration? latency;
}

/// Cloud proxy or upstream Gemini returned HTTP 429 rate limiting.
final class JudgeAttemptRateLimited extends JudgeAttemptResult {
  const JudgeAttemptRateLimited({required this.statusCode});

  final int statusCode;
}

/// Cloud judge did not respond before [timeout].
final class JudgeAttemptTimedOut extends JudgeAttemptResult {
  const JudgeAttemptTimedOut({required this.timeout});

  final Duration timeout;
}

/// Cloud returned well-formed JSON whose stars or verdict disagreed with the deterministic tray rules.
final class JudgeAttemptGuardRejected extends JudgeAttemptResult {
  const JudgeAttemptGuardRejected({required this.reason});

  final String reason;
}

/// Cloud returned an HTTP 200 payload with missing fields, invalid types, or unknown enum values.
final class JudgeAttemptSchemaInvalid extends JudgeAttemptResult {
  const JudgeAttemptSchemaInvalid({required this.reason});

  final String reason;
}

/// Cloud call failed due to a transport error or non-429/422 HTTP error status.
final class JudgeAttemptTransportFailed extends JudgeAttemptResult {
  const JudgeAttemptTransportFailed({required this.reason});

  final String reason;
}

/// Request bypassed the cloud call in 0 ms because the circuit breaker is open.
final class JudgeAttemptCircuitOpen extends JudgeAttemptResult {
  const JudgeAttemptCircuitOpen({required this.retryAfter});

  final Duration retryAfter;
}

/// Operational state of [JudgeCircuitBreaker].
enum CircuitBreakerState { closed, open, halfOpen }

/// Client-side circuit breaker that skips redundant 8-second timeouts during hall 429 storms
/// and probes cloud recovery after [cooldown].
class JudgeCircuitBreaker {
  JudgeCircuitBreaker({
    required DateTime Function() clock,
    this.failureThreshold = defaultCircuitFailureThreshold,
    this.cooldown = defaultCircuitCooldown,
  }) : _clock = clock;

  final DateTime Function() _clock;
  final int failureThreshold;
  final Duration cooldown;

  int _consecutiveFailures = 0;
  DateTime? _openedAt;

  /// Current breaker state evaluated against the injected clock.
  CircuitBreakerState get state {
    final openedAt = _openedAt;
    if (openedAt == null) {
      return CircuitBreakerState.closed;
    }
    if (_clock().difference(openedAt) < cooldown) {
      return CircuitBreakerState.open;
    }
    return CircuitBreakerState.halfOpen;
  }

  /// Time remaining until a half-open probe is permitted, or [Duration.zero] when closed/half-open.
  Duration get remainingCooldown {
    final openedAt = _openedAt;
    if (openedAt == null) {
      return Duration.zero;
    }
    final elapsed = _clock().difference(openedAt);
    if (elapsed >= cooldown) {
      return Duration.zero;
    }
    return cooldown - elapsed;
  }

  /// Returns `true` when cloud calls should be skipped immediately.
  bool shouldShortCircuit() => state == CircuitBreakerState.open;

  /// Updates failure counters and open timestamp from an observed cloud [outcome].
  ///
  /// Only availability faults ([JudgeAttemptRateLimited], [JudgeAttemptTimedOut]) trip the breaker;
  /// deterministic model rejections ([JudgeAttemptGuardRejected], [JudgeAttemptSchemaInvalid]) do not.
  void recordOutcome(JudgeAttemptResult outcome) {
    switch (outcome) {
      case JudgeAttemptSuccess():
        _consecutiveFailures = 0;
        _openedAt = null;
      case JudgeAttemptRateLimited() || JudgeAttemptTimedOut():
        final wasHalfOpen = state == CircuitBreakerState.halfOpen;
        _consecutiveFailures++;
        if (wasHalfOpen || _consecutiveFailures >= failureThreshold) {
          _openedAt = _clock();
        }
      case JudgeAttemptGuardRejected() ||
            JudgeAttemptSchemaInvalid() ||
            JudgeAttemptTransportFailed() ||
            JudgeAttemptCircuitOpen():
        break;
    }
  }
}
