// ADB Status Entity for AirADB MVP Version 1.0
//
// This entity represents the current status of the ADB installation
// on the system, including whether it's installed, its version,
// and any error information.

/// Represents the installation status of ADB
enum AdbInstallationStatus {
  /// ADB is installed and working
  installed,

  /// ADB is not installed or not in PATH
  notInstalled,

  /// ADB is installed but not responding
  notResponding,

  /// Status is unknown
  unknown,
}

/// Extension for AdbInstallationStatus
extension AdbInstallationStatusExtension on AdbInstallationStatus {
  bool get isInstalled => this == AdbInstallationStatus.installed;
  bool get isNotInstalled => this == AdbInstallationStatus.notInstalled;
  bool get isNotResponding => this == AdbInstallationStatus.notResponding;

  String get displayName {
    switch (this) {
      case AdbInstallationStatus.installed:
        return 'Installed';
      case AdbInstallationStatus.notInstalled:
        return 'Not Installed';
      case AdbInstallationStatus.notResponding:
        return 'Not Responding';
      case AdbInstallationStatus.unknown:
        return 'Unknown';
    }
  }
}

/// Entity representing ADB status on the system
class AdbStatus {
  /// The installation status of ADB
  final AdbInstallationStatus installationStatus;

  /// The version string of ADB (e.g., "1.0.41")
  final String? version;

  /// The full version information from ADB
  final String? fullVersion;

  /// Error message if ADB check failed
  final String? errorMessage;

  /// Timestamp when status was checked
  final DateTime checkedAt;

  const AdbStatus({
    required this.installationStatus,
    this.version,
    this.fullVersion,
    this.errorMessage,
    required this.checkedAt,
  });

  /// Creates a default ADB status (not checked)
  factory AdbStatus.unknown() {
    return AdbStatus(
      installationStatus: AdbInstallationStatus.unknown,
      checkedAt: DateTime.now(),
    );
  }

  /// Creates a successful ADB status
  factory AdbStatus.installed({
    required String version,
    required String fullVersion,
  }) {
    return AdbStatus(
      installationStatus: AdbInstallationStatus.installed,
      version: version,
      fullVersion: fullVersion,
      checkedAt: DateTime.now(),
    );
  }

  /// Creates an ADB not found status
  factory AdbStatus.notFound({String? errorMessage}) {
    return AdbStatus(
      installationStatus: AdbInstallationStatus.notInstalled,
      errorMessage: errorMessage,
      checkedAt: DateTime.now(),
    );
  }

  /// Creates an ADB not responding status
  factory AdbStatus.notResponding({String? errorMessage}) {
    return AdbStatus(
      installationStatus: AdbInstallationStatus.notResponding,
      errorMessage: errorMessage,
      checkedAt: DateTime.now(),
    );
  }

  /// Returns true if ADB is installed and working
  bool get isReady => installationStatus == AdbInstallationStatus.installed;

  /// Returns true if ADB is not installed
  bool get isNotReady =>
      installationStatus == AdbInstallationStatus.notInstalled ||
      installationStatus == AdbInstallationStatus.notResponding;

  /// Copy with method for immutable updates
  AdbStatus copyWith({
    AdbInstallationStatus? installationStatus,
    String? version,
    String? fullVersion,
    String? errorMessage,
    DateTime? checkedAt,
  }) {
    return AdbStatus(
      installationStatus: installationStatus ?? this.installationStatus,
      version: version ?? this.version,
      fullVersion: fullVersion ?? this.fullVersion,
      errorMessage: errorMessage ?? this.errorMessage,
      checkedAt: checkedAt ?? this.checkedAt,
    );
  }

  @override
  String toString() =>
      'AdbStatus(status: $installationStatus, version: $version)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is AdbStatus &&
        other.installationStatus == installationStatus &&
        other.version == version &&
        other.fullVersion == fullVersion;
  }

  @override
  int get hashCode =>
      installationStatus.hashCode ^ version.hashCode ^ fullVersion.hashCode;
}
