// Device System Information Entities
//
// This file contains entity classes for device system information
// including battery, memory, storage, and device details.

import 'device_info.dart';

/// Complete system information for a device
class DeviceSystemInfo {
  /// Battery information
  final BatteryInfo? battery;

  /// Memory (RAM) information
  final MemoryInfo? memory;

  /// Storage information
  final StorageInfo? storage;

  /// Android version
  final String? androidVersion;

  /// Device model
  final String? deviceModel;

  /// When this information was obtained
  final DateTime? obtainedAt;

  const DeviceSystemInfo({
    this.battery,
    this.memory,
    this.storage,
    this.androidVersion,
    this.deviceModel,
    this.obtainedAt,
  });

  /// Creates an empty instance
  factory DeviceSystemInfo.empty() => const DeviceSystemInfo();
}

/// Battery information
class BatteryInfo {
  /// Battery level (0-100)
  final int level;

  /// Battery status (Charging, Discharging, Full, Not Charging, Unknown)
  final String status;

  /// Whether the device is charging
  final bool isCharging;

  const BatteryInfo({
    required this.level,
    required this.status,
    required this.isCharging,
  });

  /// Creates an empty instance
  factory BatteryInfo.empty() =>
      const BatteryInfo(level: 0, status: 'Unknown', isCharging: false);

  /// Gets the battery percentage as a string
  String get percentage => '$level%';

  /// Gets a human-readable status
  String get statusText {
    switch (status) {
      case 'Charging':
        return 'Charging';
      case 'Discharging':
        return 'Discharging';
      case 'Full':
        return 'Fully Charged';
      case 'Not Charging':
        return 'Not Charging';
      default:
        return 'Unknown';
    }
  }
}

/// Memory (RAM) information
class MemoryInfo {
  /// Total RAM in MB
  final int totalRam;

  /// Available RAM in MB
  final int availableRam;

  /// Used RAM in MB
  final int usedRam;

  const MemoryInfo({
    required this.totalRam,
    required this.availableRam,
    required this.usedRam,
  });

  /// Creates an empty instance
  factory MemoryInfo.empty() =>
      const MemoryInfo(totalRam: 0, availableRam: 0, usedRam: 0);

  /// Gets the usage percentage
  int get usagePercentage {
    if (totalRam == 0) return 0;
    return ((usedRam / totalRam) * 100).round();
  }

  /// Gets total RAM as string
  String get totalText => '${totalRam}MB';

  /// Gets available RAM as string
  String get availableText => '${availableRam}MB';

  /// Gets used RAM as string
  String get usedText => '${usedRam}MB';
}

/// Storage information
class StorageInfo {
  /// Total storage in MB
  final int totalStorage;

  /// Available storage in MB
  final int availableStorage;

  /// Used storage in MB
  final int usedStorage;

  const StorageInfo({
    required this.totalStorage,
    required this.availableStorage,
    required this.usedStorage,
  });

  /// Creates an empty instance
  factory StorageInfo.empty() =>
      const StorageInfo(totalStorage: 0, availableStorage: 0, usedStorage: 0);

  /// Gets the usage percentage
  int get usagePercentage {
    if (totalStorage == 0) return 0;
    return ((usedStorage / totalStorage) * 100).round();
  }

  /// Gets total storage as string (converts to GB if > 1024MB)
  String get totalText {
    if (totalStorage >= 1024) {
      return '${(totalStorage / 1024).toStringAsFixed(1)}GB';
    }
    return '${totalStorage}MB';
  }

  /// Gets available storage as string
  String get availableText {
    if (availableStorage >= 1024) {
      return '${(availableStorage / 1024).toStringAsFixed(1)}GB';
    }
    return '${availableStorage}MB';
  }

  /// Gets used storage as string
  String get usedText {
    if (usedStorage >= 1024) {
      return '${(usedStorage / 1024).toStringAsFixed(1)}GB';
    }
    return '${usedStorage}MB';
  }
}

/// Device information with system details
class DetailedDeviceInfo {
  /// Basic device info
  final DeviceInfo deviceInfo;

  /// System information
  final DeviceSystemInfo? systemInfo;

  const DetailedDeviceInfo({required this.deviceInfo, this.systemInfo});
}
