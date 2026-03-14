// Custom exceptions for AirADB MVP Version 1.0
//
// This file contains all custom exception classes used throughout the
// application to handle ADB-related errors and provide user-friendly
// error messages.

/// Base exception class for all ADB-related errors
abstract class AdbException implements Exception {
  /// The error message to display to the user
  final String message;

  /// Optional details about the error for debugging
  final String? details;

  const AdbException(this.message, [this.details]);

  @override
  String toString() => message;
}

/// Exception thrown when ADB is not installed or not in PATH
class AdbNotFoundException extends AdbException {
  const AdbNotFoundException([String? details])
      : super(
          'ADB not found. Please install Android SDK Platform Tools and '
          'ensure it is in your system PATH.',
          details,
        );
}

/// Exception thrown when ADB version check fails
class AdbVersionCheckException extends AdbException {
  const AdbVersionCheckException([String? details])
      : super(
          'Unable to verify ADB version. Please ensure ADB is properly '
          'installed.',
          details,
        );
}

/// Exception thrown when no USB device is connected
class NoDeviceConnectedException extends AdbException {
  const NoDeviceConnectedException([String? details])
      : super(
          'No USB device found. Please connect your Android device via USB '
          'and ensure USB Debugging is enabled in Developer Options.',
          details,
        );
}

/// Exception thrown when device is connected but not authorized
class DeviceUnauthorizedException extends AdbException {
  const DeviceUnauthorizedException([String? details])
      : super(
          'Device found but not authorized. Please accept the USB debugging '
          'prompt on your phone.',
          details,
        );
}

/// Exception thrown when device is offline
class DeviceOfflineException extends AdbException {
  const DeviceOfflineException([String? details])
      : super(
          'Device is offline. Please reconnect the USB cable and try again.',
          details,
        );
}

/// Exception thrown when multiple devices are connected
class MultipleDevicesConnectedException extends AdbException {
  const MultipleDevicesConnectedException([String? details])
      : super(
          'Multiple devices detected. Please disconnect all but one device '
          'and try again.',
          details,
        );
}

/// Exception thrown when TCP/IP mode activation fails
class TcpIpActivationException extends AdbException {
  const TcpIpActivationException([String? details])
      : super(
          'Failed to enable TCP/IP mode. Please ensure your device is '
          'properly connected and try again.',
          details,
        );
}

/// Exception thrown when device IP address cannot be detected
class IpAddressDetectionException extends AdbException {
  const IpAddressDetectionException([String? details])
      : super(
          'Could not determine device IP address. Please ensure WiFi is '
          'enabled on your phone and you are connected to a network.',
          details,
        );
}

/// Exception thrown when wireless connection fails
class WirelessConnectionException extends AdbException {
  const WirelessConnectionException([String? details])
      : super(
          'Could not establish wireless connection. Please ensure both '
          'your computer and phone are on the same network.',
          details,
        );
}

/// Exception thrown when connection verification fails
class ConnectionVerificationException extends AdbException {
  const ConnectionVerificationException([String? details])
      : super(
          'Connection could not be verified. Please try again or check '
          'your network connection.',
          details,
        );
}

/// Exception thrown when a command execution fails
class CommandExecutionException extends AdbException {
  /// The command that was executed
  final String command;

  /// The exit code returned by the command
  final int exitCode;

  /// The standard output from the command
  final String stdout;

  /// The standard error from the command
  final String stderr;

  const CommandExecutionException({
    required this.command,
    required this.exitCode,
    required this.stdout,
    required this.stderr,
    String? message,
  }) : super(message ?? 'Command execution failed');

  @override
  String toString() => 'CommandExecutionException: $command\n'
      'Exit code: $exitCode\n'
      'STDOUT: $stdout\n'
      'STDERR: $stderr';
}

/// Exception thrown when command execution times out
class CommandTimeoutException extends AdbException {
  /// The command that timed out
  final String command;

  /// Timeout duration in milliseconds
  final int timeoutMs;

  const CommandTimeoutException({
    required this.command,
    required this.timeoutMs,
    String? message,
  }) : super(message ?? 'Command timed out after ${timeoutMs}ms');

  @override
  String toString() =>
      'CommandTimeoutException: $command timed out after ${timeoutMs}ms';
}

/// Exception thrown for invalid IP address format
class InvalidIpAddressException extends AdbException {
  const InvalidIpAddressException([String? details])
      : super(
          'The detected IP address is invalid. Please check your network '
          'connection and try again.',
          details,
        );
}

/// Exception thrown when device is not in USB mode
class DeviceNotInUsbModeException extends AdbException {
  const DeviceNotInUsbModeException([String? details])
      : super(
          'Device is not in USB debugging mode. Please reconnect via USB '
          'and try again.',
          details,
        );
}

/// Enum for connection states used throughout the application
enum AdbConnectionState {
  /// Initial idle state
  idle,

  /// Checking ADB installation
  checkingAdb,

  /// Detecting USB device
  detectingDevice,

  /// Enabling TCP/IP mode
  activatingTcpIp,

  /// Detecting device IP address
  detectingIp,

  /// Establishing wireless connection
  connecting,

  /// Verifying connection
  verifying,

  /// Successfully connected
  connected,

  /// Error state
  error,
}

/// Extension to get user-friendly display name for connection states
extension ConnectionStateExtension on AdbConnectionState {
  String get displayName {
    switch (this) {
      case AdbConnectionState.idle:
        return 'Ready';
      case AdbConnectionState.checkingAdb:
        return 'Checking ADB';
      case AdbConnectionState.detectingDevice:
        return 'Detecting Device';
      case AdbConnectionState.activatingTcpIp:
        return 'Activating TCP/IP';
      case AdbConnectionState.detectingIp:
        return 'Detecting IP';
      case AdbConnectionState.connecting:
        return 'Connecting';
      case AdbConnectionState.verifying:
        return 'Verifying';
      case AdbConnectionState.connected:
        return 'Connected';
      case AdbConnectionState.error:
        return 'Error';
    }
  }

  bool get isInProgress {
    return this == AdbConnectionState.checkingAdb ||
        this == AdbConnectionState.detectingDevice ||
        this == AdbConnectionState.activatingTcpIp ||
        this == AdbConnectionState.detectingIp ||
        this == AdbConnectionState.connecting ||
        this == AdbConnectionState.verifying;
  }

  bool get isSuccess => this == AdbConnectionState.connected;
}

/// Enum for device connection types
enum DeviceConnectionType {
  /// Device connected via USB
  usb,

  /// Device connected via wireless (TCP/IP)
  wireless,
}

/// Extension for device connection type
extension DeviceConnectionTypeExtension on DeviceConnectionType {
  String get displayName {
    switch (this) {
      case DeviceConnectionType.usb:
        return 'USB';
      case DeviceConnectionType.wireless:
        return 'Wireless';
    }
  }
}

/// Enum for device status
enum DeviceStatus {
  /// Device is connected and authorized
  device,

  /// Device is offline
  offline,

  /// Device is connected but not authorized
  unauthorized,

  /// Device is in boot loader mode
  bootLoader,

  /// Device status is unknown
  unknown,
}

/// Extension for device status
extension DeviceStatusExtension on DeviceStatus {
  String get displayName {
    switch (this) {
      case DeviceStatus.device:
        return 'Connected';
      case DeviceStatus.offline:
        return 'Offline';
      case DeviceStatus.unauthorized:
        return 'Unauthorized';
      case DeviceStatus.bootLoader:
        return 'Boot Loader';
      case DeviceStatus.unknown:
        return 'Unknown';
    }
  }
}
