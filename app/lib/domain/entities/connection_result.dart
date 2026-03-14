// Connection Result Entity for AirADB MVP Version 1.0
//
// This entity represents the result of an ADB wireless connection attempt,
// including success status, device information, IP address, and any error details.

/// Represents the outcome of a connection attempt
enum ConnectionResultStatus {
  /// Connection was successful
  success,

  /// Connection failed
  failure,

  /// Connection is in progress
  inProgress,
}

/// Extension for ConnectionResultStatus
extension ConnectionResultStatusExtension on ConnectionResultStatus {
  bool get isSuccess => this == ConnectionResultStatus.success;
  bool get isFailure => this == ConnectionResultStatus.failure;
  bool get isInProgress => this == ConnectionResultStatus.inProgress;

  String get displayName {
    switch (this) {
      case ConnectionResultStatus.success:
        return 'Success';
      case ConnectionResultStatus.failure:
        return 'Failed';
      case ConnectionResultStatus.inProgress:
        return 'In Progress';
    }
  }
}

/// Entity representing the result of a wireless connection attempt
class ConnectionResult {
  /// The status of the connection attempt
  final ConnectionResultStatus status;

  /// The device information if connected (or was attempting to connect)
  final String? deviceSerial;

  /// The IP address used for connection
  final String? ipAddress;

  /// The port used for connection
  final int? port;

  /// Error message if connection failed
  final String? errorMessage;

  /// Error details for debugging
  final String? errorDetails;

  /// Timestamp when the connection attempt started
  final DateTime startedAt;

  /// Timestamp when the connection attempt completed
  final DateTime? completedAt;

  /// Duration of the connection attempt
  final Duration? duration;

  const ConnectionResult({
    required this.status,
    this.deviceSerial,
    this.ipAddress,
    this.port,
    this.errorMessage,
    this.errorDetails,
    required this.startedAt,
    this.completedAt,
    this.duration,
  });

  /// Creates a connection result for a successful connection
  factory ConnectionResult.success({
    required String deviceSerial,
    required String ipAddress,
    required int port,
    required DateTime startedAt,
    required DateTime completedAt,
  }) {
    return ConnectionResult(
      status: ConnectionResultStatus.success,
      deviceSerial: deviceSerial,
      ipAddress: ipAddress,
      port: port,
      startedAt: startedAt,
      completedAt: completedAt,
      duration: completedAt.difference(startedAt),
    );
  }

  /// Creates a connection result for a failed connection
  factory ConnectionResult.failure({
    String? deviceSerial,
    String? ipAddress,
    int? port,
    required String errorMessage,
    String? errorDetails,
    required DateTime startedAt,
    required DateTime completedAt,
  }) {
    return ConnectionResult(
      status: ConnectionResultStatus.failure,
      deviceSerial: deviceSerial,
      ipAddress: ipAddress,
      port: port,
      errorMessage: errorMessage,
      errorDetails: errorDetails,
      startedAt: startedAt,
      completedAt: completedAt,
      duration: completedAt.difference(startedAt),
    );
  }

  /// Creates a connection result for an in-progress connection
  factory ConnectionResult.inProgress({
    required String deviceSerial,
    String? ipAddress,
    int? port,
    required DateTime startedAt,
  }) {
    return ConnectionResult(
      status: ConnectionResultStatus.inProgress,
      deviceSerial: deviceSerial,
      ipAddress: ipAddress,
      port: port,
      startedAt: startedAt,
    );
  }

  /// Returns true if connection was successful
  bool get isSuccess => status == ConnectionResultStatus.success;

  /// Returns true if connection failed
  bool get isFailure => status == ConnectionResultStatus.failure;

  /// Returns true if connection is in progress
  bool get isInProgress => status == ConnectionResultStatus.inProgress;

  /// Returns the connection string (IP:port)
  String? get connectionString {
    if (ipAddress != null && port != null) {
      return '$ipAddress:$port';
    }
    return deviceSerial;
  }

  /// Returns a user-friendly status message
  String get userMessage {
    if (isSuccess) {
      return 'Connected to $ipAddress:$port successfully!';
    } else if (isFailure) {
      return errorMessage ?? 'Connection failed';
    } else {
      return 'Connecting...';
    }
  }

  /// Copy with method for immutable updates
  ConnectionResult copyWith({
    ConnectionResultStatus? status,
    String? deviceSerial,
    String? ipAddress,
    int? port,
    String? errorMessage,
    String? errorDetails,
    DateTime? startedAt,
    DateTime? completedAt,
    Duration? duration,
  }) {
    return ConnectionResult(
      status: status ?? this.status,
      deviceSerial: deviceSerial ?? this.deviceSerial,
      ipAddress: ipAddress ?? this.ipAddress,
      port: port ?? this.port,
      errorMessage: errorMessage ?? this.errorMessage,
      errorDetails: errorDetails ?? this.errorDetails,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      duration: duration ?? this.duration,
    );
  }

  @override
  String toString() =>
      'ConnectionResult(status: $status, ip: $ipAddress, port: $port)';
}

/// Represents the progress of a connection attempt through different stages
class ConnectionProgress {
  /// Current stage of the connection process
  final ConnectionStage stage;

  /// Progress percentage (0-100)
  final int progressPercent;

  /// Detailed message about current stage
  final String message;

  /// Optional sub-message with additional details
  final String? subMessage;

  /// Timestamp when this stage started
  final DateTime stageStartedAt;

  const ConnectionProgress({
    required this.stage,
    required this.progressPercent,
    required this.message,
    this.subMessage,
    required this.stageStartedAt,
  });

  /// Creates initial connection progress
  factory ConnectionProgress.initial() {
    return ConnectionProgress(
      stage: ConnectionStage.initializing,
      progressPercent: 0,
      message: 'Initializing connection...',
      stageStartedAt: DateTime.now(),
    );
  }

  /// Creates connection progress for a specific stage
  factory ConnectionProgress.forStage(ConnectionStage stage) {
    switch (stage) {
      case ConnectionStage.initializing:
        return ConnectionProgress(
          stage: stage,
          progressPercent: 5,
          message: 'Initializing connection...',
          stageStartedAt: DateTime.now(),
        );
      case ConnectionStage.checkingAdb:
        return ConnectionProgress(
          stage: stage,
          progressPercent: 10,
          message: 'Checking ADB installation...',
          stageStartedAt: DateTime.now(),
        );
      case ConnectionStage.detectingDevice:
        return ConnectionProgress(
          stage: stage,
          progressPercent: 25,
          message: 'Detecting USB device...',
          stageStartedAt: DateTime.now(),
        );
      case ConnectionStage.enablingTcpIp:
        return ConnectionProgress(
          stage: stage,
          progressPercent: 40,
          message: 'Enabling TCP/IP mode...',
          stageStartedAt: DateTime.now(),
        );
      case ConnectionStage.detectingIp:
        return ConnectionProgress(
          stage: stage,
          progressPercent: 55,
          message: 'Detecting device IP address...',
          stageStartedAt: DateTime.now(),
        );
      case ConnectionStage.connecting:
        return ConnectionProgress(
          stage: stage,
          progressPercent: 70,
          message: 'Connecting wirelessly...',
          stageStartedAt: DateTime.now(),
        );
      case ConnectionStage.verifying:
        return ConnectionProgress(
          stage: stage,
          progressPercent: 85,
          message: 'Verifying connection...',
          stageStartedAt: DateTime.now(),
        );
      case ConnectionStage.completed:
        return ConnectionProgress(
          stage: stage,
          progressPercent: 100,
          message: 'Connection successful!',
          stageStartedAt: DateTime.now(),
        );
      case ConnectionStage.failed:
        return ConnectionProgress(
          stage: stage,
          progressPercent: 100,
          message: 'Connection failed',
          stageStartedAt: DateTime.now(),
        );
    }
  }

  /// Returns true if this is a completion stage
  bool get isCompleted =>
      stage == ConnectionStage.completed || stage == ConnectionStage.failed;

  /// Returns true if this is a failure
  bool get isFailed => stage == ConnectionStage.failed;
}

/// Enum representing stages of the connection process
enum ConnectionStage {
  /// Initializing connection
  initializing,

  /// Checking ADB installation
  checkingAdb,

  /// Detecting USB device
  detectingDevice,

  /// Enabling TCP/IP mode
  enablingTcpIp,

  /// Detecting device IP address
  detectingIp,

  /// Connecting to device
  connecting,

  /// Verifying connection
  verifying,

  /// Connection completed successfully
  completed,

  /// Connection failed
  failed,
}

/// Extension for ConnectionStage
extension ConnectionStageExtension on ConnectionStage {
  String get displayName {
    switch (this) {
      case ConnectionStage.initializing:
        return 'Initializing';
      case ConnectionStage.checkingAdb:
        return 'Checking ADB';
      case ConnectionStage.detectingDevice:
        return 'Detecting Device';
      case ConnectionStage.enablingTcpIp:
        return 'Enabling TCP/IP';
      case ConnectionStage.detectingIp:
        return 'Detecting IP';
      case ConnectionStage.connecting:
        return 'Connecting';
      case ConnectionStage.verifying:
        return 'Verifying';
      case ConnectionStage.completed:
        return 'Completed';
      case ConnectionStage.failed:
        return 'Failed';
    }
  }

  int get progressPercent {
    switch (this) {
      case ConnectionStage.initializing:
        return 5;
      case ConnectionStage.checkingAdb:
        return 10;
      case ConnectionStage.detectingDevice:
        return 25;
      case ConnectionStage.enablingTcpIp:
        return 40;
      case ConnectionStage.detectingIp:
        return 55;
      case ConnectionStage.connecting:
        return 70;
      case ConnectionStage.verifying:
        return 85;
      case ConnectionStage.completed:
        return 100;
      case ConnectionStage.failed:
        return 100;
    }
  }
}
