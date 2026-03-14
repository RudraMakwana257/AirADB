// Device Repository Interface for AirADB MVP Version 1.0
//
// This interface defines the contract for device-related operations
// in the application. It follows Clean Architecture principles by
// defining the abstraction layer between the domain and data layers.

import '../entities/adb_status.dart';
import '../entities/device_info.dart';
import '../entities/connection_result.dart';

/// Abstract repository interface for device operations
///
/// This interface defines all the operations that can be performed
/// on Android devices through ADB. Implementations of this interface
/// handle the actual ADB command execution.
abstract class DeviceRepository {
  /// Checks if ADB is installed and accessible on the system
  ///
  /// Returns an [AdbStatus] indicating the installation status
  Future<AdbStatus> checkAdbInstallation();

  /// Gets the list of all connected devices (USB and wireless)
  ///
  /// Returns a [DeviceList] containing all connected devices
  Future<DeviceList> getConnectedDevices();

  /// Gets the list of USB-connected devices only
  ///
  /// Returns a list of [DeviceInfo] for USB devices
  Future<List<DeviceInfo>> getUsbDevices();

  /// Gets the list of wireless-connected devices only
  ///
  /// Returns a list of [DeviceInfo] for wireless devices
  Future<List<DeviceInfo>> getWirelessDevices();

  /// Enables TCP/IP mode on the specified device
  ///
  /// [deviceSerial] - The serial number of the USB device
  /// [port] - The port to use for TCP/IP (defaults to 5555)
  ///
  /// Returns true if TCP/IP mode was enabled successfully
  Future<bool> enableTcpIpMode(String deviceSerial, {int port = 5555});

  /// Gets the IP address of the device
  ///
  /// [deviceSerial] - The serial number of the device
  ///
  /// Returns the IP address string, or null if not found
  Future<String?> getDeviceIpAddress(String deviceSerial);

  /// Establishes a wireless connection to the device
  ///
  /// [ipAddress] - The IP address of the device
  /// [port] - The port to connect to (defaults to 5555)
  ///
  /// Returns true if connection was established successfully
  Future<bool> connectWireless(String ipAddress, {int port = 5555});

  /// Verifies that a wireless connection is active
  ///
  /// [ipAddress] - The IP address to verify
  /// [port] - The port to verify (defaults to 5555)
  ///
  /// Returns true if the device is connected wirelessly
  Future<bool> verifyWirelessConnection(String ipAddress, {int port = 5555});

  /// Performs the complete wireless connection flow
  ///
  /// This is a convenience method that combines:
  /// 1. Checking ADB installation
  /// 2. Detecting USB device
  /// 3. Enabling TCP/IP mode
  /// 4. Detecting IP address
  /// 5. Connecting wirelessly
  /// 6. Verifying connection
  ///
  /// [port] - The port to use for TCP/IP (defaults to 5555)
  ///
  /// Returns a [ConnectionResult] with the outcome
  Future<ConnectionResult> establishWirelessConnection({
    int port = 5555,
    void Function(ConnectionProgress)? onProgress,
  });

  /// Disconnects a wireless connection
  ///
  /// [ipAddress] - The IP address to disconnect
  /// [port] - The port to disconnect (defaults to 5555)
  ///
  /// Returns true if disconnection was successful
  Future<bool> disconnectWireless(String ipAddress, {int port = 5555});

  /// Starts listening for device connection changes
  ///
  /// [onDeviceChanged] - Callback when device list changes
  ///
  /// Returns a stream subscription that can be cancelled
  void startDeviceListening({
    required void Function(DeviceList devices) onDeviceChanged,
  });

  /// Stops listening for device connection changes
  void stopDeviceListening();

  /// Disposes of any resources used by the repository
  void dispose();
}
