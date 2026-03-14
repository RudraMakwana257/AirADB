// ADB Service Implementation for AirADB MVP Version 1.0
//
// This service provides the core ADB interaction functionality,
// including command execution, device detection, IP address detection,
// and wireless connection management.

import 'dart:async';

import '../../core/constants/app_constants.dart';
import '../../core/errors/exceptions.dart';
import '../../core/errors/retry_handler.dart';
import '../../core/utils/command_executor.dart';
import '../../domain/entities/adb_status.dart';
import '../../domain/entities/device_info.dart';
import '../../domain/entities/connection_result.dart';

/// ADB Service class for executing ADB commands
///
/// This service handles all direct ADB command execution and provides
/// high-level methods for device operations.
class AdbService {
  /// The command executor instance
  final CommandExecutor _executor;

  /// Device polling timer
  Timer? _pollingTimer;

  /// Current device list
  DeviceList _currentDeviceList = DeviceList.empty();

  /// Stream controller for device changes
  final StreamController<DeviceList> _deviceStreamController =
      StreamController<DeviceList>.broadcast();

  /// Creates a new AdbService instance
  AdbService({CommandExecutor? executor})
      : _executor = executor ?? const CommandExecutor();

  /// Stream of device list changes
  Stream<DeviceList> get deviceStream => _deviceStreamController.stream;

  /// ========================================================================
  // ADB Installation Check
  // ========================================================================

  /// Checks if ADB is installed and accessible
  ///
  /// Returns an [AdbStatus] indicating whether ADB is installed
  Future<AdbStatus> checkAdbInstallation() async {
    try {
      final result = await _executor.run(
          AppConstants.adbExecutable,
          [
            AppConstants.cmdAdbVersion,
          ],
          timeout: AppConstants.adbVersionCheckTimeout);

      if (result.isSuccess && result.stdout.isNotEmpty) {
        // Parse version from output
        final version = _parseVersion(result.stdout);
        return AdbStatus.installed(
          version: version ?? 'Unknown',
          fullVersion: result.stdout.trim(),
        );
      } else {
        return AdbStatus.notFound(
          errorMessage:
              result.stderr.isNotEmpty ? result.stderr : 'ADB command failed',
        );
      }
    } catch (e) {
      return AdbStatus.notFound(errorMessage: e.toString());
    }
  }

  /// Parses the ADB version from version output
  String? _parseVersion(String output) {
    // Look for version pattern like "1.0.41" or "Version 1.0.41"
    final versionRegex = RegExp(r'(\d+\.\d+\.\d+)');
    final match = versionRegex.firstMatch(output);
    return match?.group(1);
  }

  // ========================================================================
  // Device Detection
  // ========================================================================

  /// Gets the list of all connected devices
  ///
  /// Returns a [DeviceList] containing USB and wireless devices
  Future<DeviceList> getConnectedDevices() async {
    final result = await _executor.run(
        AppConstants.adbExecutable,
        [
          AppConstants.cmdAdbDevices,
          '-l', // Use long output to get model/product info
        ],
        timeout: AppConstants.adbVersionCheckTimeout);

    if (result.isFailure) {
      _currentDeviceList = DeviceList.empty();
      return _currentDeviceList;
    }

    final output = result.stdout;
    _currentDeviceList = DeviceList(
      usbDevices: _parseDevices(output, isWireless: false),
      wirelessDevices: _parseDevices(output, isWireless: true),
      obtainedAt: DateTime.now(),
    );

    return _currentDeviceList;
  }

  /// Gets the list of USB-connected devices
  Future<List<DeviceInfo>> getUsbDevices() async {
    final devices = await getConnectedDevices();
    return devices.usbDevices;
  }

  /// Gets the list of wireless-connected devices
  Future<List<DeviceInfo>> getWirelessDevices() async {
    final devices = await getConnectedDevices();
    return devices.wirelessDevices;
  }

  /// Parses the output of 'adb devices -l' command
  List<DeviceInfo> _parseDevices(String output, {required bool isWireless}) {
    final devices = <DeviceInfo>[];
    final lines = output.split('\n');

    for (final line in lines) {
      final trimmedLine = line.trim();
      if (trimmedLine.isEmpty ||
          trimmedLine.toLowerCase().startsWith('list of')) {
        continue;
      }

      // Format: <serial> <status> product:<prod> model:<mod> device:<dev> transport_id:<id>
      final parts = trimmedLine.split(RegExp(r'\s+'));
      if (parts.length >= 2) {
        final serial = parts[0];
        final status = parts[1];

        String? product;
        String? model;
        String? device;
        String? transportId;

        // Parse extra info if available
        for (int i = 2; i < parts.length; i++) {
          final part = parts[i];
          if (part.startsWith('product:')) {
            product = part.substring(8);
          } else if (part.startsWith('model:')) {
            model = part.substring(6).replaceAll('_', ' ');
          } else if (part.startsWith('device:')) {
            device = part.substring(7);
          } else if (part.startsWith('transport_id:')) {
            transportId = part.substring(13);
          }
        }

        // Determine if this is a wireless device (contains IP:port)
        final isWirelessDevice = RegExp(
          r'^\d+\.\d+\.\d+\.\d+:\d+$',
        ).hasMatch(serial);

        if (isWireless == isWirelessDevice) {
          if (isWirelessDevice) {
            // Parse IP and port from serial
            final lastColonIndex = serial.lastIndexOf(':');
            final ip = serial.substring(0, lastColonIndex);
            final port = int.tryParse(serial.substring(lastColonIndex + 1)) ??
                AppConstants.adbTcpPort;

            devices.add(
              DeviceInfo(
                serial: serial,
                connectionType: DeviceConnectionType.wireless,
                ipAddress: ip,
                port: port,
                status: DeviceInfo.parseStatus(status),
                product: product,
                model: model,
                device: device,
                transportId: transportId,
                detectedAt: DateTime.now(),
              ),
            );
          } else {
            devices.add(
              DeviceInfo(
                serial: serial,
                connectionType: DeviceConnectionType.usb,
                status: DeviceInfo.parseStatus(status),
                product: product,
                model: model,
                device: device,
                transportId: transportId,
                detectedAt: DateTime.now(),
              ),
            );
          }
        }
      }
    }

    return devices;
  }

  /// Starts polling for device changes
  void startDevicePolling({
    required void Function(DeviceList devices) onDeviceChanged,
    Duration interval = const Duration(seconds: 2),
  }) {
    stopDevicePolling();

    // Initial poll
    _pollDevices(onDeviceChanged);

    // Set up periodic polling
    _pollingTimer = Timer.periodic(interval, (_) {
      _pollDevices(onDeviceChanged);
    });
  }

  /// Polls for device changes and notifies listener if changed
  Future<void> _pollDevices(
    void Function(DeviceList devices) onDeviceChanged,
  ) async {
    final newDeviceList = await getConnectedDevices();

    // Check if device list has changed
    if (_hasDeviceListChanged(_currentDeviceList, newDeviceList)) {
      _currentDeviceList = newDeviceList;
      _deviceStreamController.add(newDeviceList);
      onDeviceChanged(newDeviceList);
    }
  }

  /// Checks if the device list has changed
  bool _hasDeviceListChanged(DeviceList oldList, DeviceList newList) {
    if (oldList.usbDevices.length != newList.usbDevices.length) {
      return true;
    }
    if (oldList.wirelessDevices.length != newList.wirelessDevices.length) {
      return true;
    }

    // Check serials
    final oldSerials = oldList.allDevices.map((d) => d.serial).toSet();
    final newSerials = newList.allDevices.map((d) => d.serial).toSet();
    if (!oldSerials.containsAll(newSerials) ||
        !newSerials.containsAll(oldSerials)) {
      return true;
    }

    // Check if any device STATUS changed (e.g. unauthorized → device)
    final oldStatusMap = {
      for (final d in oldList.allDevices) d.serial: d.status,
    };
    for (final d in newList.allDevices) {
      if (oldStatusMap[d.serial] != d.status) return true;
    }

    return false;
  }

  /// Stops device polling
  void stopDevicePolling() {
    _pollingTimer?.cancel();
    _pollingTimer = null;
  }

  // ========================================================================
  // TCP/IP Mode
  // ========================================================================

  /// Enables TCP/IP mode on the specified device
  ///
  /// [deviceSerial] - The serial number of the USB device
  /// [port] - The port to use (defaults to 5555)
  ///
  /// Returns true if successful
  Future<bool> enableTcpIpMode(String deviceSerial, {int port = 5555}) async {
    final retryResult = await RetryHandler.executeBool(() async {
      final result = await _executor.run(
          AppConstants.adbExecutable,
          [
            '-s',
            deviceSerial,
            AppConstants.cmdAdbTcpip,
            port.toString(),
          ],
          timeout: AppConstants.tcpIpActivationTimeout);

      if (result.isSuccess) {
        // Check for success message
        final output = result.combinedOutput.toLowerCase();
        return output.contains('restarting in tcp mode') ||
            output.contains('tcp mode port: $port');
      }

      return false;
    }, config: RetryConfig.device);
    return retryResult.value ?? false;
  }

  // ========================================================================
  // IP Address Detection
  // ========================================================================

  /// Gets the IP address of the device
  ///
  /// [deviceSerial] - The serial number of the device
  ///
  /// Returns the IP address or null if not found
  Future<String?> getDeviceIpAddress(String deviceSerial) async {
    final retryResult = await RetryHandler.executeDeviceOperation<String>(
      () async {
        for (final interface in AppConstants.ipDetectionInterfaces) {
          final ip = await _tryGetIpAddress(deviceSerial, interface);
          if (ip != null) return ip;
        }
        return null;
      },
      config: RetryConfig.device,
    );
    return retryResult.value;
  }

  /// Attempts to get IP address from a specific interface
  Future<String?> _tryGetIpAddress(
    String deviceSerial,
    String interface,
  ) async {
    // Try 'ip addr show' command first (primary method)
    var ip = await _getIpFromCommand(deviceSerial, 'ip addr show $interface');

    if (ip != null) return ip;

    // Try 'ifconfig' as fallback
    ip = await _getIpFromCommand(deviceSerial, 'ifconfig $interface');

    return ip;
  }

  /// Gets IP address from a shell command output
  Future<String?> _getIpFromCommand(String deviceSerial, String command) async {
    final result = await _executor.run(
        AppConstants.adbExecutable,
        [
          '-s',
          deviceSerial,
          'shell',
          command,
        ],
        timeout: AppConstants.ipDetectionTimeout);

    if (result.isSuccess && result.stdout.isNotEmpty) {
      return _extractIpAddress(result.stdout);
    }

    return null;
  }

  /// Extracts IPv4 address from command output using regex
  String? _extractIpAddress(String output) {
    // Match IPv4 address pattern
    final regex = RegExp(AppConstants.ipv4RegexPattern);
    final matches = regex.allMatches(output);

    for (final match in matches) {
      final ip = match.group(1);
      // Validate it's not a localhost address
      if (ip != null && !ip.startsWith('127.')) {
        return ip;
      }
    }

    return null;
  }

  // ========================================================================
  // Wireless Connection
  // ========================================================================

  /// Connects to device wirelessly
  ///
  /// [ipAddress] - The IP address of the device
  /// [port] - The port to connect to (defaults to 5555)
  ///
  /// Returns true if connection was successful
  Future<bool> connectWireless(String ipAddress, {int port = 5555}) async {
    final result = await _executor.run(
        AppConstants.adbExecutable,
        [
          AppConstants.cmdAdbConnect,
          '$ipAddress:$port',
        ],
        timeout: AppConstants.wirelessConnectionTimeout);

    if (result.isSuccess) {
      final output = result.combinedOutput.toLowerCase();
      return output.contains('connected to') ||
          output.contains('already connected');
    }

    return false;
  }

  /// Verifies wireless connection is active
  ///
  /// [ipAddress] - The IP address to verify
  /// [port] - The port to verify (defaults to 5555)
  ///
  /// Returns true if connected
  Future<bool> verifyWirelessConnection(
    String ipAddress, {
    int port = 5555,
  }) async {
    final deviceList = await getConnectedDevices();

    final connectionString = '$ipAddress:$port';
    return deviceList.wirelessDevices.any(
      (device) =>
          device.serial == connectionString &&
          device.status == DeviceStatus.device,
    );
  }

  /// Disconnects a wireless connection
  ///
  /// [ipAddress] - The IP address to disconnect
  /// [port] - The port to disconnect (defaults to 5555)
  ///
  /// Returns true if disconnection was successful
  Future<bool> disconnectWireless(String ipAddress, {int port = 5555}) async {
    final result = await _executor.run(
        AppConstants.adbExecutable,
        [
          'disconnect',
          '$ipAddress:$port',
        ],
        timeout: AppConstants.wirelessConnectionTimeout);

    return result.isSuccess;
  }

  // ========================================================================
  // Complete Connection Flow
  // ========================================================================

  /// Performs the complete wireless connection flow
  ///
  /// This is a convenience method that combines all the steps needed
  /// to establish a wireless ADB connection.
  ///
  /// [port] - The port to use for TCP/IP
  /// [onProgress] - Optional callback for progress updates
  ///
  /// Returns a [ConnectionResult] with the outcome
  Future<ConnectionResult> establishWirelessConnection({
    int port = 5555,
    void Function(ConnectionProgress)? onProgress,
  }) async {
    final startTime = DateTime.now();

    // Stage 1: Check ADB installation
    _emitProgress(onProgress, ConnectionStage.checkingAdb);

    final adbStatus = await checkAdbInstallation();
    if (!adbStatus.isReady) {
      return ConnectionResult.failure(
        errorMessage: AppConstants.errorAdbNotFound,
        errorDetails: adbStatus.errorMessage,
        startedAt: startTime,
        completedAt: DateTime.now(),
      );
    }

    // Stage 2: Detect USB device
    _emitProgress(onProgress, ConnectionStage.detectingDevice);

    final deviceList = await getConnectedDevices();
    final usbDevice = deviceList.firstAuthorizedUsbDevice;

    if (usbDevice == null) {
      // Check if there are unauthorized devices
      final unauthorized = deviceList.usbDevices.any(
        (d) => d.status == DeviceStatus.unauthorized,
      );
      if (unauthorized) {
        return ConnectionResult.failure(
          errorMessage: AppConstants.errorDeviceUnauthorized,
          startedAt: startTime,
          completedAt: DateTime.now(),
        );
      }

      return ConnectionResult.failure(
        errorMessage: AppConstants.errorNoUsbDevice,
        startedAt: startTime,
        completedAt: DateTime.now(),
      );
    }

    // Stage 3: Enable TCP/IP mode
    _emitProgress(onProgress, ConnectionStage.enablingTcpIp);

    final tcpIpSuccess = await enableTcpIpMode(usbDevice.serial, port: port);
    if (!tcpIpSuccess) {
      return ConnectionResult.failure(
        deviceSerial: usbDevice.serial,
        errorMessage: AppConstants.errorTcpIpFailed,
        startedAt: startTime,
        completedAt: DateTime.now(),
      );
    }

    // Wait a moment for the device to switch to TCP/IP mode
    await Future.delayed(const Duration(milliseconds: 500));

    // Stage 4: Detect IP address
    _emitProgress(onProgress, ConnectionStage.detectingIp);

    String? ipAddress = await getDeviceIpAddress(usbDevice.serial);

    // If we can't get the IP from the device, try to use a common approach
    // Sometimes after tcpip mode, the device needs a moment
    if (ipAddress == null) {
      await Future.delayed(const Duration(seconds: 1));
      ipAddress = await getDeviceIpAddress(usbDevice.serial);
    }

    // Try alternative: use the last known IP pattern for USB devices
    // This is a fallback for when the device IP can't be detected
    if (ipAddress == null) {
      // Get any wireless devices that might exist
      final wirelessDevices = await getWirelessDevices();
      if (wirelessDevices.isNotEmpty) {
        ipAddress = wirelessDevices.first.ipAddress;
      }
    }

    if (ipAddress == null) {
      return ConnectionResult.failure(
        deviceSerial: usbDevice.serial,
        errorMessage: AppConstants.errorIpDetectionFailed,
        startedAt: startTime,
        completedAt: DateTime.now(),
      );
    }

    // Stage 5: Connect wirelessly
    _emitProgress(onProgress, ConnectionStage.connecting);

    final connectSuccess = await connectWireless(ipAddress, port: port);
    if (!connectSuccess) {
      return ConnectionResult.failure(
        deviceSerial: usbDevice.serial,
        ipAddress: ipAddress,
        port: port,
        errorMessage: AppConstants.errorWirelessConnectionFailed,
        startedAt: startTime,
        completedAt: DateTime.now(),
      );
    }

    // Wait a moment for connection to establish
    await Future.delayed(const Duration(milliseconds: 500));

    // Stage 6: Verify connection
    _emitProgress(onProgress, ConnectionStage.verifying);

    final verified = await verifyWirelessConnection(ipAddress, port: port);
    if (!verified) {
      return ConnectionResult.failure(
        deviceSerial: usbDevice.serial,
        ipAddress: ipAddress,
        port: port,
        errorMessage: AppConstants.errorVerificationFailed,
        startedAt: startTime,
        completedAt: DateTime.now(),
      );
    }

    // Stage 7: Success!
    _emitProgress(onProgress, ConnectionStage.completed);

    return ConnectionResult.success(
      deviceSerial: usbDevice.serial,
      ipAddress: ipAddress,
      port: port,
      startedAt: startTime,
      completedAt: DateTime.now(),
    );
  }

  /// Emits progress update
  void _emitProgress(
    void Function(ConnectionProgress)? callback,
    ConnectionStage stage,
  ) {
    if (callback != null) {
      callback(ConnectionProgress.forStage(stage));
    }
  }

  /// Disposes of resources
  void dispose() {
    stopDevicePolling();
    _deviceStreamController.close();
  }
}
