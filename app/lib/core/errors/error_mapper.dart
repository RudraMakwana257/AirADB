// Error Mapper for AirADB
//
// This class translates technical exceptions from ADB commands, process executions,
// and network operations into user-friendly messages that can be displayed in the UI
// without exposing technical details.

import 'dart:async';

import 'app_error.dart';
import '../constants/app_constants.dart';
import 'exceptions.dart';

/// Maps technical exceptions to user-friendly messages
class ErrorMapper {
  ErrorMapper._();

  /// Maps an exception to an AppError with user-friendly message
  static AppError map(Object exception, {String? context}) {
    // Already an AppError, return as-is
    if (exception is AppError) {
      return exception;
    }

    // Check for ADB-specific exceptions
    if (exception is AdbNotFoundException) {
      return AppError.adbNotFound(details: exception.details);
    }

    if (exception is NoDeviceConnectedException) {
      return AppError.noDevice(details: exception.details);
    }

    if (exception is DeviceUnauthorizedException) {
      return AppError.deviceUnauthorized(details: exception.details);
    }

    if (exception is DeviceOfflineException) {
      return _mapDeviceOffline(exception, context);
    }

    if (exception is TcpIpActivationException) {
      return AppError.tcpIpFailed(details: exception.details);
    }

    if (exception is IpAddressDetectionException) {
      return AppError.ipDetectionFailed(details: exception.details);
    }

    if (exception is WirelessConnectionException) {
      return AppError.wirelessConnectionFailed(details: exception.details);
    }

    if (exception is ConnectionVerificationException) {
      return AppError.verificationFailed(details: exception.details);
    }

    if (exception is CommandExecutionException) {
      return _mapCommandException(exception, context);
    }

    if (exception is TimeoutException) {
      return _mapTimeoutException(exception, context);
    }

    // Default unknown error
    return AppError.fromException(
      exception,
      customMessage: _getDefaultMessage(context),
    );
  }

  static AppError _mapDeviceOffline(
    DeviceOfflineException exception,
    String? context,
  ) {
    return AppError.custom(
      code: 'DEVICE_OFFLINE',
      message:
          'Device is offline. Please reconnect the USB cable and try again.',
      technicalDetails: exception.details,
      category: ErrorCategory.device,
      severity: ErrorSeverity.error,
      originalError: exception,
      retryable: true,
    );
  }

  static AppError _mapCommandException(
    CommandExecutionException exception,
    String? context,
  ) {
    final String userMessage;
    final String errorCode;
    final bool retryable;

    // Analyze the command and output to determine the appropriate message
    final output = exception.stderr + exception.stdout;
    final command = exception.command.toLowerCase();

    if (command.contains('devices')) {
      if (output.contains('unauthorized')) {
        return AppError.deviceUnauthorized(details: output);
      }
      if (output.contains('no devices')) {
        return AppError.noDevice(details: output);
      }
    }

    if (command.contains('tcpip')) {
      errorCode = 'TCPIP_FAILED';
      userMessage = AppConstants.errorTcpIpFailed;
      retryable = true;
    } else if (command.contains('connect')) {
      errorCode = 'CONNECT_FAILED';
      userMessage = AppConstants.errorWirelessConnectionFailed;
      retryable = true;
    } else if (command.contains('shell') && command.contains('ip addr')) {
      errorCode = 'IP_DETECT_FAILED';
      userMessage = AppConstants.errorIpDetectionFailed;
      retryable = true;
    } else {
      errorCode = 'CMD_ERROR';
      userMessage = _getDefaultMessage(context);
      retryable = exception.exitCode != 0;
    }

    return AppError.custom(
      code: errorCode,
      message: userMessage,
      technicalDetails: 'Command: ${exception.command}\n'
          'Exit Code: ${exception.exitCode}\n'
          'Output: $output',
      category: ErrorCategory.adb,
      severity: ErrorSeverity.error,
      originalError: exception,
      retryable: retryable,
    );
  }

  static AppError _mapTimeoutException(
    TimeoutException exception,
    String? context,
  ) {
    return AppError.custom(
      code: 'TIMEOUT',
      message:
          'The operation took too long and was cancelled. Please try again.',
      technicalDetails: exception.toString(),
      category: ErrorCategory.connection,
      severity: ErrorSeverity.error,
      originalError: exception,
      retryable: true,
    );
  }

  static String _getDefaultMessage(String? context) {
    if (context != null && context.isNotEmpty) {
      return 'An error occurred while $context. Please try again.';
    }
    return AppConstants.errorGenericConnection;
  }

  /// Gets a user-friendly message for display in UI
  /// This ensures no technical details are exposed to users
  static String getUserMessage(AppError error) {
    // Return the pre-formatted user message
    return error.message;
  }

  /// Gets a short summary for notifications/toasts
  static String getShortMessage(AppError error) {
    switch (error.code) {
      case 'ADB_NOT_FOUND':
        return 'ADB not found';
      case 'NO_DEVICE':
        return 'No device connected';
      case 'UNAUTHORIZED':
        return 'Device not authorized';
      case 'OFFLINE':
        return 'Device offline';
      case 'TCPIP_FAILED':
        return 'TCP/IP mode failed';
      case 'IP_DETECT_FAILED':
        return 'IP detection failed';
      case 'WIFI_CONNECT_FAILED':
        return 'Wireless connection failed';
      case 'VERIFY_FAILED':
        return 'Connection verification failed';
      case 'TIMEOUT':
        return 'Operation timed out';
      case 'CMD_ERROR':
        return 'Command execution failed';
      default:
        return 'An error occurred';
    }
  }

  /// Determines if an error should show a retry option
  static bool shouldShowRetry(AppError error) {
    return error.canRetry;
  }

  /// Determines if an error is fatal (app cannot continue)
  static bool isFatal(AppError error) {
    return error.severity == ErrorSeverity.critical ||
        error.code == 'ADB_NOT_FOUND' ||
        error.code == 'CRITICAL';
  }

  /// Gets suggested action based on error type
  static String getSuggestedAction(AppError error) {
    switch (error.code) {
      case 'ADB_NOT_FOUND':
        return AppConstants.helpAdbInstallation;
      case 'NO_DEVICE':
        return 'Connect your Android device via USB and enable USB Debugging';
      case 'UNAUTHORIZED':
        return 'Accept the USB debugging authorization prompt on your device';
      case 'OFFLINE':
        return 'Reconnect the USB cable and ensure it\'s properly attached';
      case 'TCPIP_FAILED':
        return 'Try reconnecting your device via USB and attempt again';
      case 'IP_DETECT_FAILED':
        return 'Ensure WiFi is enabled on your device and you\'re connected to a network';
      case 'WIFI_CONNECT_FAILED':
        return 'Make sure your computer and device are on the same network';
      case 'VERIFY_FAILED':
        return 'Check your network connection and try again';
      case 'TIMEOUT':
        return 'Check your network and try again';
      default:
        return 'Please try again or restart the application';
    }
  }
}
