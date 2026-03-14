// Device Info Entity for AirADB MVP Version 1.0
//
// This entity represents an Android device connected via ADB,
// including its serial number, status, connection type, and IP address.

import '../../core/errors/exceptions.dart';

/// Entity representing an Android device connected via ADB
class DeviceInfo {
  /// The unique serial number of the device
  final String serial;

  /// The connection type (USB or Wireless)
  final DeviceConnectionType connectionType;

  /// The IP address for wireless connections (null for USB)
  final String? ipAddress;

  /// The port for wireless connections (default 5555)
  final int? port;

  /// The device status
  final DeviceStatus status;

  /// The product name (if available)
  final String? product;

  /// The model name (if available)
  final String? model;

  /// The device name (if available)
  final String? device;

  /// The transport ID (internal ADB ID)
  final String? transportId;

  /// Timestamp when device was last detected
  final DateTime detectedAt;

  const DeviceInfo({
    required this.serial,
    required this.connectionType,
    this.ipAddress,
    this.port,
    required this.status,
    this.product,
    this.model,
    this.device,
    this.transportId,
    required this.detectedAt,
  });

  /// Creates a DeviceInfo from USB device string
  ///
  /// [serial] - The device serial number
  /// [statusStr] - The status string from 'adb devices' output
  factory DeviceInfo.fromUsbDevice(String serial, String statusStr) {
    return DeviceInfo(
      serial: serial,
      connectionType: DeviceConnectionType.usb,
      status: parseStatus(statusStr),
      detectedAt: DateTime.now(),
    );
  }

  /// Creates a DeviceInfo from wireless device string
  ///
  /// [ipAddress] - The device IP address
  /// [port] - The port number
  /// [statusStr] - The status string from 'adb devices' output
  factory DeviceInfo.fromWirelessDevice(
    String ipAddress,
    int port,
    String statusStr,
  ) {
    return DeviceInfo(
      serial: '$ipAddress:$port',
      connectionType: DeviceConnectionType.wireless,
      ipAddress: ipAddress,
      port: port,
      status: parseStatus(statusStr),
      detectedAt: DateTime.now(),
    );
  }

  /// Parses the status string from 'adb devices' output
  static DeviceStatus parseStatus(String statusStr) {
    final status = statusStr.trim().toLowerCase();

    if (status.contains('device')) {
      return DeviceStatus.device;
    } else if (status.contains('offline')) {
      return DeviceStatus.offline;
    } else if (status.contains('unauthorized')) {
      return DeviceStatus.unauthorized;
    } else if (status.contains('bootloader')) {
      return DeviceStatus.bootLoader;
    }

    return DeviceStatus.unknown;
  }

  /// Returns true if device is connected and authorized
  bool get isAuthorized => status == DeviceStatus.device;

  /// Returns true if device is connected via USB
  bool get isUsb => connectionType == DeviceConnectionType.usb;

  /// Returns true if device is connected via wireless
  bool get isWireless => connectionType == DeviceConnectionType.wireless;

  /// Returns the display name for the device
  String get displayName {
    if (model != null && model!.isNotEmpty) {
      return model!;
    }
    if (device != null && device!.isNotEmpty) {
      return device!;
    }
    if (ipAddress != null) {
      return '$ipAddress:$port';
    }
    return serial;
  }

  /// Returns the full connection string
  String get connectionString {
    if (isWireless && ipAddress != null && port != null) {
      return '$ipAddress:$port';
    }
    return serial;
  }

  /// Copy with method for immutable updates
  DeviceInfo copyWith({
    String? serial,
    DeviceConnectionType? connectionType,
    String? ipAddress,
    int? port,
    DeviceStatus? status,
    String? product,
    String? model,
    String? device,
    String? transportId,
    DateTime? detectedAt,
  }) {
    return DeviceInfo(
      serial: serial ?? this.serial,
      connectionType: connectionType ?? this.connectionType,
      ipAddress: ipAddress ?? this.ipAddress,
      port: port ?? this.port,
      status: status ?? this.status,
      product: product ?? this.product,
      model: model ?? this.model,
      device: device ?? this.device,
      transportId: transportId ?? this.transportId,
      detectedAt: detectedAt ?? this.detectedAt,
    );
  }

  @override
  String toString() =>
      'DeviceInfo(serial: $serial, type: $connectionType, status: $status)';

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is DeviceInfo && other.serial == serial;
  }

  @override
  int get hashCode => serial.hashCode;
}

/// Represents a list of connected devices
class DeviceList {
  /// List of USB-connected devices
  final List<DeviceInfo> usbDevices;

  /// List of wireless-connected devices
  final List<DeviceInfo> wirelessDevices;

  /// Timestamp when the list was obtained
  final DateTime obtainedAt;

  const DeviceList({
    required this.usbDevices,
    required this.wirelessDevices,
    required this.obtainedAt,
  });

  /// Creates an empty device list
  factory DeviceList.empty() {
    return DeviceList(
      usbDevices: const [],
      wirelessDevices: const [],
      obtainedAt: DateTime.now(),
    );
  }

  /// Returns all devices (USB + Wireless)
  List<DeviceInfo> get allDevices => [...usbDevices, ...wirelessDevices];

  /// Returns true if no devices are connected
  bool get isEmpty => usbDevices.isEmpty && wirelessDevices.isEmpty;

  /// Returns true if any devices are connected
  bool get isNotEmpty => !isEmpty;

  /// Returns the count of all connected devices
  int get totalCount => allDevices.length;

  /// Returns the count of authorized devices
  int get authorizedCount =>
      allDevices.where((d) => d.status == DeviceStatus.device).length;

  /// Returns the first authorized USB device, if any
  DeviceInfo? get firstAuthorizedUsbDevice {
    try {
      return usbDevices.firstWhere((d) => d.isAuthorized);
    } catch (_) {
      return null;
    }
  }

  /// Returns the first authorized wireless device, if any
  DeviceInfo? get firstAuthorizedWirelessDevice {
    try {
      return wirelessDevices.firstWhere((d) => d.isAuthorized);
    } catch (_) {
      return null;
    }
  }
}
