// Retry Handler for AirADB
//
// This class provides retry mechanisms specifically for ADB connection attempts
// and device detection operations with configurable retry counts and delays.

import 'dart:async';

import 'app_error.dart';
import 'error_mapper.dart';

/// Configuration for retry operations
class RetryConfig {
  /// Maximum number of retry attempts
  final int maxRetries;

  /// Delay between retries in milliseconds
  final int retryDelayMs;

  /// Whether to use exponential backoff
  final bool exponentialBackoff;

  /// Multiplier for exponential backoff
  final double backoffMultiplier;

  /// Maximum delay between retries in milliseconds
  final int maxRetryDelayMs;

  const RetryConfig({
    this.maxRetries = 3,
    this.retryDelayMs = 1000,
    this.exponentialBackoff = true,
    this.backoffMultiplier = 2.0,
    this.maxRetryDelayMs = 10000,
  });

  /// Default retry config for quick operations
  static const RetryConfig quick = RetryConfig(
    maxRetries: 2,
    retryDelayMs: 500,
    exponentialBackoff: false,
  );

  /// Default retry config for device operations
  static const RetryConfig device = RetryConfig(
    maxRetries: 3,
    retryDelayMs: 1000,
    exponentialBackoff: true,
    backoffMultiplier: 2.0,
    maxRetryDelayMs: 5000,
  );

  /// Default retry config for connection operations
  static const RetryConfig connection = RetryConfig(
    maxRetries: 3,
    retryDelayMs: 1500,
    exponentialBackoff: true,
    backoffMultiplier: 2.0,
    maxRetryDelayMs: 10000,
  );

  /// Retry config for ADB detection
  static const RetryConfig adbDetection = RetryConfig(
    maxRetries: 2,
    retryDelayMs: 2000,
    exponentialBackoff: false,
  );
}

/// Result of a retry operation
class RetryResult<T> {
  /// Whether the operation succeeded
  final bool success;

  /// The result value if successful
  final T? value;

  /// The error if all retries failed
  final AppError? error;

  /// Number of attempts made
  final int attempts;

  /// Total time spent in milliseconds
  final int totalTimeMs;

  const RetryResult({
    required this.success,
    this.value,
    this.error,
    required this.attempts,
    required this.totalTimeMs,
  });

  factory RetryResult.success(T result, int attempts, int totalTimeMs) {
    return RetryResult(
      success: true,
      value: result,
      attempts: attempts,
      totalTimeMs: totalTimeMs,
    );
  }

  factory RetryResult.failure(AppError err, int attempts, int totalTimeMs) {
    return RetryResult(
      success: false,
      error: err,
      attempts: attempts,
      totalTimeMs: totalTimeMs,
    );
  }
}

/// Retry handler for async operations
class RetryHandler {
  RetryHandler._();

  /// Executes an async operation with retry logic
  ///
  /// [operation] - The async operation to execute
  /// [config] - Retry configuration
  /// [shouldRetry] - Optional predicate to determine if retry should be attempted
  /// [onRetry] - Optional callback called before each retry
  static Future<RetryResult<T>> execute<T>(
    Future<T> Function() operation, {
    RetryConfig config = const RetryConfig(),
    bool Function(T? result, AppError? error)? shouldRetry,
    void Function(int attempt, AppError error)? onRetry,
  }) async {
    final stopwatch = Stopwatch()..start();
    T? lastResult;
    AppError? lastError;
    int attempts = 0;

    while (attempts < config.maxRetries) {
      attempts++;

      try {
        lastResult = await operation();

        // Check if we should retry based on result
        if (shouldRetry != null && shouldRetry(lastResult, null)) {
          if (attempts < config.maxRetries) {
            await _delay(attempts, config);
            continue;
          }
        }

        // Success
        stopwatch.stop();
        return RetryResult.success(
          lastResult as T,
          attempts,
          stopwatch.elapsedMilliseconds,
        );
      } catch (e) {
        lastError = ErrorMapper.map(e);

        // Check if we should retry based on error
        if (shouldRetry != null && shouldRetry(null, lastError)) {
          // Continue to retry
        } else if (!lastError.canRetry) {
          // Don't retry non-retryable errors
          stopwatch.stop();
          return RetryResult.failure(
            lastError,
            attempts,
            stopwatch.elapsedMilliseconds,
          );
        }

        // Notify about retry
        onRetry?.call(attempts, lastError);

        if (attempts < config.maxRetries) {
          await _delay(attempts, config);
        }
      }
    }

    stopwatch.stop();
    if (lastError != null) {
      return RetryResult.failure(
        lastError,
        attempts,
        stopwatch.elapsedMilliseconds,
      );
    }
    // Should not reach here but return a generic error
    return RetryResult.failure(
      AppError.connectionFailed(),
      attempts,
      stopwatch.elapsedMilliseconds,
    );
  }

  /// Executes a retry operation that returns a boolean (success/failure)
  static Future<RetryResult<bool>> executeBool(
    Future<bool> Function() operation, {
    RetryConfig config = const RetryConfig(),
    void Function(int attempt)? onRetry,
  }) async {
    return execute<bool>(
      operation,
      config: config,
      shouldRetry: (result, error) {
        // Retry if result is false or there's an error
        if (result != null && result == false) return true;
        if (error != null && error.canRetry) return true;
        return false;
      },
      onRetry: onRetry != null ? (attempt, error) => onRetry(attempt) : null,
    );
  }

  /// Executes a retry operation for device detection
  static Future<RetryResult<T?>> executeDeviceOperation<T>(
    Future<T?> Function() operation, {
    RetryConfig config = RetryConfig.device,
    void Function(int attempt)? onRetry,
  }) async {
    return execute<T?>(
      operation,
      config: config,
      shouldRetry: (result, error) {
        // Retry if result is null or there's an error
        if (result == null) return true;
        if (error != null && error.canRetry) return true;
        return false;
      },
      onRetry: onRetry != null ? (attempt, error) => onRetry(attempt) : null,
    );
  }

  /// Calculates delay with optional exponential backoff
  static Future<void> _delay(int attempt, RetryConfig config) async {
    int delayMs;

    if (config.exponentialBackoff) {
      delayMs =
          (config.retryDelayMs * (config.backoffMultiplier * (attempt - 1)))
              .round();
      delayMs = delayMs.clamp(0, config.maxRetryDelayMs);
    } else {
      delayMs = config.retryDelayMs;
    }

    await Future.delayed(Duration(milliseconds: delayMs));
  }
}
