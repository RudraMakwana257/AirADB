// Unified Application Error Model for AirADB
//
// This file provides a comprehensive error handling system that encapsulates
// all error types including ADB errors, connection errors, and system errors
// with user-friendly messages for UI display.

import 'dart:async';
import 'dart:io';

import 'exceptions.dart';

/// Error severity levels
enum ErrorSeverity {
  /// Debug-level information
  debug,

  /// Informational message
  info,

  /// Warning that doesn't prevent operation
  warning,

  /// Error that prevents operation
  error,

  /// Critical error causing application failure
  critical,
}

/// Error categories for classification
enum ErrorCategory {
  /// ADB-related errors
  adb,

  /// Connection-related errors
  connection,

  /// Device-related errors
  device,

  /// System/IO errors
  system,

  /// Network-related errors
  network,

  /// Configuration errors
  configuration,

  /// Unknown/unclassified errors
  unknown,
}

/// Unified application error class
class AppError {
  /// Unique error code for identification
  final String code;

  /// User-friendly error message
  final String message;

  /// Technical details for debugging
  final String? technicalDetails;

  /// Error category
  final ErrorCategory category;

  /// Error severity
  final ErrorSeverity severity;

  /// Original exception if any
  final Object? originalError;

  /// Stack trace if available
  final String? stackTrace;

  /// Timestamp when error occurred
  final DateTime timestamp;

  /// Whether this error can be retried
  final bool retryable;

  const AppError({
    required this.code,
    required this.message,
    this.technicalDetails,
    required this.category,
    required this.severity,
    this.originalError,
    this.stackTrace,
    required this.timestamp,
    this.retryable = false,
  });

  /// Creates an error from an exception
  factory AppError.fromException(
    Object exception, {
    String? customMessage,
    ErrorCategory? category,
    ErrorSeverity? severity,
    String? stackTrace,
  }) {
    final error = exception;
    final timestamp = DateTime.now();

    // Determine category and severity based on exception type
    ErrorCategory determinedCategory = category ?? ErrorCategory.unknown;
    ErrorSeverity determinedSeverity = severity ?? ErrorSeverity.error;
    bool isRetryable = false;
    String errorCode = 'UNKNOWN';
    String errorMessage = customMessage ?? 'An unexpected error occurred';

    if (error is AdbException) {
      determinedCategory = ErrorCategory.adb;
      errorCode = _getAdbErrorCode(error);
      errorMessage = customMessage ?? error.message;
      isRetryable = _isAdbRetryable(error);
    } else if (error is CommandExecutionException) {
      determinedCategory = ErrorCategory.adb;
      errorCode = 'CMD_${error.exitCode}';
      errorMessage =
          customMessage ?? 'Command execution failed: ${error.command}';
      isRetryable = error.exitCode != 0 && error.exitCode != 1;
    } else if (error is TimeoutException) {
      determinedCategory = ErrorCategory.connection;
      errorCode = 'TIMEOUT';
      errorMessage = customMessage ?? 'Operation timed out. Please try again.';
      isRetryable = true;
    } else if (error is FileSystemException) {
      determinedCategory = ErrorCategory.system;
      errorCode = 'FS_ERROR';
      errorMessage = customMessage ?? 'File system error: ${error.message}';
    } else if (error is FormatException) {
      determinedCategory = ErrorCategory.configuration;
      errorCode = 'FORMAT_ERROR';
      errorMessage = customMessage ?? 'Invalid format: ${error.message}';
    }

    return AppError(
      code: errorCode,
      message: errorMessage,
      technicalDetails: _getTechnicalDetails(error, stackTrace),
      category: determinedCategory,
      severity: determinedSeverity,
      originalError: error,
      stackTrace: stackTrace,
      timestamp: timestamp,
      retryable: isRetryable,
    );
  }

  static String _getAdbErrorCode(AdbException error) {
    if (error is AdbNotFoundException) return 'ADB_NOT_FOUND';
    if (error is AdbVersionCheckException) return 'ADB_VERSION';
    if (error is NoDeviceConnectedException) return 'NO_DEVICE';
    if (error is DeviceUnauthorizedException) return 'UNAUTHORIZED';
    if (error is DeviceOfflineException) return 'OFFLINE';
    if (error is MultipleDevicesConnectedException) return 'MULTIPLE_DEVICES';
    if (error is TcpIpActivationException) return 'TCPIP_FAILED';
    if (error is IpAddressDetectionException) return 'IP_DETECT_FAILED';
    if (error is WirelessConnectionException) return 'WIFI_CONNECT_FAILED';
    if (error is ConnectionVerificationException) return 'VERIFY_FAILED';
    if (error is InvalidIpAddressException) return 'INVALID_IP';
    if (error is DeviceNotInUsbModeException) return 'NOT_USB_MODE';
    return 'ADB_ERROR';
  }

  static bool _isAdbRetryable(AdbException error) {
    if (error is NoDeviceConnectedException) return true;
    if (error is DeviceOfflineException) return true;
    if (error is TcpIpActivationException) return true;
    if (error is IpAddressDetectionException) return true;
    if (error is WirelessConnectionException) return true;
    if (error is ConnectionVerificationException) return true;
    return false;
  }

  static String? _getTechnicalDetails(
    Object error,
    String? providedStackTrace,
  ) {
    final buffer = StringBuffer();

    if (error.toString().isNotEmpty) {
      buffer.writeln('Exception: $error');
    }

    if (error is CommandExecutionException) {
      buffer.writeln('Command: ${error.command}');
      buffer.writeln('Exit Code: ${error.exitCode}');
      if (error.stdout.isNotEmpty) buffer.writeln('STDOUT: ${error.stdout}');
      if (error.stderr.isNotEmpty) buffer.writeln('STDERR: ${error.stderr}');
    }

    if (providedStackTrace != null && providedStackTrace.isNotEmpty) {
      buffer.writeln('Stack Trace:');
      buffer.writeln(providedStackTrace);
    }

    return buffer.isEmpty ? null : buffer.toString();
  }

  /// Creates a custom error with specified parameters
  factory AppError.custom({
    required String code,
    required String message,
    String? technicalDetails,
    required ErrorCategory category,
    ErrorSeverity severity = ErrorSeverity.error,
    Object? originalError,
    String? stackTrace,
    bool retryable = false,
  }) {
    return AppError(
      code: code,
      message: message,
      technicalDetails: technicalDetails,
      category: category,
      severity: severity,
      originalError: originalError,
      stackTrace: stackTrace,
      timestamp: DateTime.now(),
      retryable: retryable,
    );
  }

  /// Creates an ADB not found error
  factory AppError.adbNotFound({String? details}) {
    return AppError.custom(
      code: 'ADB_NOT_FOUND',
      message: 'ADB not found. Please install Android SDK Platform Tools and '
          'ensure it is in your system PATH.',
      technicalDetails: details,
      category: ErrorCategory.adb,
      severity: ErrorSeverity.error,
      retryable: false,
    );
  }

  /// Creates a no device connected error
  factory AppError.noDevice({String? details}) {
    return AppError.custom(
      code: 'NO_DEVICE',
      message:
          'No USB device found. Please connect your Android device via USB '
          'and ensure USB Debugging is enabled in Developer Options.',
      technicalDetails: details,
      category: ErrorCategory.device,
      severity: ErrorSeverity.error,
      retryable: true,
    );
  }

  /// Creates a device unauthorized error
  factory AppError.deviceUnauthorized({String? details}) {
    return AppError.custom(
      code: 'UNAUTHORIZED',
      message:
          'Device found but not authorized. Please accept the USB debugging '
          'prompt on your phone.',
      technicalDetails: details,
      category: ErrorCategory.device,
      severity: ErrorSeverity.error,
      retryable: true,
    );
  }

  /// Creates a TCP/IP activation error
  factory AppError.tcpIpFailed({String? details}) {
    return AppError.custom(
      code: 'TCPIP_FAILED',
      message: 'Failed to enable TCP/IP mode. Please ensure your device is '
          'properly connected and try again.',
      technicalDetails: details,
      category: ErrorCategory.connection,
      severity: ErrorSeverity.error,
      retryable: true,
    );
  }

  /// Creates an IP detection error
  factory AppError.ipDetectionFailed({String? details}) {
    return AppError.custom(
      code: 'IP_DETECT_FAILED',
      message: 'Could not determine device IP address. Please ensure WiFi is '
          'enabled on your phone and you are connected to a network.',
      technicalDetails: details,
      category: ErrorCategory.connection,
      severity: ErrorSeverity.error,
      retryable: true,
    );
  }

  /// Creates a wireless connection error
  factory AppError.wirelessConnectionFailed({String? details}) {
    return AppError.custom(
      code: 'WIFI_CONNECT_FAILED',
      message: 'Could not establish wireless connection. Please ensure both '
          'your computer and phone are on the same network.',
      technicalDetails: details,
      category: ErrorCategory.connection,
      severity: ErrorSeverity.error,
      retryable: true,
    );
  }

  /// Creates a connection verification error
  factory AppError.verificationFailed({String? details}) {
    return AppError.custom(
      code: 'VERIFY_FAILED',
      message: 'Connection could not be verified. Please try again or check '
          'your network connection.',
      technicalDetails: details,
      category: ErrorCategory.connection,
      severity: ErrorSeverity.error,
      retryable: true,
    );
  }

  /// Creates a generic connection error
  factory AppError.connectionFailed({String? details}) {
    return AppError.custom(
      code: 'CONNECTION_FAILED',
      message:
          'An error occurred during the connection process. Please try again.',
      technicalDetails: details,
      category: ErrorCategory.connection,
      severity: ErrorSeverity.error,
      retryable: true,
    );
  }

  /// Creates a system error
  factory AppError.systemError({required String message, String? details}) {
    return AppError.custom(
      code: 'SYSTEM_ERROR',
      message: message,
      technicalDetails: details,
      category: ErrorCategory.system,
      severity: ErrorSeverity.error,
    );
  }

  /// Creates a configuration error
  factory AppError.configurationError({
    required String message,
    String? details,
  }) {
    return AppError.custom(
      code: 'CONFIG_ERROR',
      message: message,
      technicalDetails: details,
      category: ErrorCategory.configuration,
      severity: ErrorSeverity.error,
    );
  }

  /// Creates a critical error
  factory AppError.critical({
    required String message,
    String? details,
    Object? originalError,
    String? stackTrace,
  }) {
    return AppError.custom(
      code: 'CRITICAL',
      message: message,
      technicalDetails: details,
      category: ErrorCategory.system,
      severity: ErrorSeverity.critical,
      originalError: originalError,
      stackTrace: stackTrace,
      retryable: false,
    );
  }

  /// Whether this is a critical error
  bool get isCritical => severity == ErrorSeverity.critical;

  /// Whether this is a retryable error
  bool get canRetry => retryable;

  @override
  String toString() => 'AppError($code): $message';
}

/// Extension for ErrorSeverity to get display properties
extension ErrorSeverityExtension on ErrorSeverity {
  String get displayName {
    switch (this) {
      case ErrorSeverity.debug:
        return 'Debug';
      case ErrorSeverity.info:
        return 'Info';
      case ErrorSeverity.warning:
        return 'Warning';
      case ErrorSeverity.error:
        return 'Error';
      case ErrorSeverity.critical:
        return 'Critical';
    }
  }

  int get priority {
    switch (this) {
      case ErrorSeverity.debug:
        return 0;
      case ErrorSeverity.info:
        return 1;
      case ErrorSeverity.warning:
        return 2;
      case ErrorSeverity.error:
        return 3;
      case ErrorSeverity.critical:
        return 4;
    }
  }
}

/// Extension for ErrorCategory to get display properties
extension ErrorCategoryExtension on ErrorCategory {
  String get displayName {
    switch (this) {
      case ErrorCategory.adb:
        return 'ADB';
      case ErrorCategory.connection:
        return 'Connection';
      case ErrorCategory.device:
        return 'Device';
      case ErrorCategory.system:
        return 'System';
      case ErrorCategory.network:
        return 'Network';
      case ErrorCategory.configuration:
        return 'Configuration';
      case ErrorCategory.unknown:
        return 'Unknown';
    }
  }
}
