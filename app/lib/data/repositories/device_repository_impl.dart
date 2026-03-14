import '../../domain/entities/adb_status.dart';
import '../../domain/entities/device_info.dart';
import '../../domain/entities/connection_result.dart';
import '../../domain/repositories/device_repository.dart';
import '../services/adb_service.dart';

class DeviceRepositoryImpl implements DeviceRepository {
  final AdbService _adbService;

  DeviceRepositoryImpl({AdbService? adbService})
      : _adbService = adbService ?? AdbService();

  @override
  Future<AdbStatus> checkAdbInstallation() async {
    return _adbService.checkAdbInstallation();
  }

  @override
  Future<DeviceList> getConnectedDevices() async {
    return _adbService.getConnectedDevices();
  }

  @override
  Future<List<DeviceInfo>> getUsbDevices() async {
    return _adbService.getUsbDevices();
  }

  @override
  Future<List<DeviceInfo>> getWirelessDevices() async {
    return _adbService.getWirelessDevices();
  }

  @override
  Future<bool> enableTcpIpMode(String deviceSerial, {int port = 5555}) async {
    return _adbService.enableTcpIpMode(deviceSerial, port: port);
  }

  @override
  Future<String?> getDeviceIpAddress(String deviceSerial) async {
    return _adbService.getDeviceIpAddress(deviceSerial);
  }

  @override
  Future<bool> connectWireless(String ipAddress, {int port = 5555}) async {
    return _adbService.connectWireless(ipAddress, port: port);
  }

  @override
  Future<bool> verifyWirelessConnection(
    String ipAddress, {
    int port = 5555,
  }) async {
    return _adbService.verifyWirelessConnection(ipAddress, port: port);
  }

  @override
  Future<ConnectionResult> establishWirelessConnection({
    int port = 5555,
    void Function(ConnectionProgress)? onProgress,
  }) async {
    return _adbService.establishWirelessConnection(
      port: port,
      onProgress: onProgress,
    );
  }

  @override
  Future<bool> disconnectWireless(String ipAddress, {int port = 5555}) async {
    return _adbService.disconnectWireless(ipAddress, port: port);
  }

  @override
  void startDeviceListening({
    required void Function(DeviceList devices) onDeviceChanged,
  }) {
    _adbService.startDevicePolling(onDeviceChanged: onDeviceChanged);
  }

  @override
  void stopDeviceListening() {
    _adbService.stopDevicePolling();
  }

  @override
  void dispose() {
    _adbService.dispose();
  }
}
