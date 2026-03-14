import 'package:flutter_test/flutter_test.dart';
import 'package:airadb/data/services/adb_service.dart';
import 'package:airadb/core/utils/command_executor.dart';
import 'package:airadb/core/errors/exceptions.dart';

class MockCommandExecutor extends CommandExecutor {
  CommandResult? nextResult;

  @override
  Future<CommandResult> run(
    String command,
    List<String> args, {
    int? timeout,
    bool runInShell = false,
  }) async {
    if (nextResult == null) {
      return const CommandResult(
        exitCode: -1,
        stdout: '',
        stderr: 'No mock result set',
      );
    }
    return nextResult!;
  }
}

void main() {
  late AdbService adbService;
  late MockCommandExecutor mockExecutor;

  setUp(() {
    mockExecutor = MockCommandExecutor();
    adbService = AdbService(executor: mockExecutor);
  });

  group('AdbService - Parsing Logic', () {
    test(
      'getConnectedDevices - should parse USB and Wireless devices correctly',
      () async {
        // Use NO TABS, JUST SPACES to be safe with all environments
        final mockOutput = 'List of devices attached\n'
            'ZY223BTX6S device product:bramble model:Pixel_4a_5G device:bramble transport_id:1\n'
            '192.168.1.10:5555 device product:sunfish model:Pixel_4 device:sunfish transport_id:2\n'
            'unauthorized_dev unauthorized product:unknown model:unknown device:unknown transport_id:3';

        mockExecutor.nextResult = CommandResult(
          exitCode: 0,
          stdout: mockOutput,
          stderr: '',
        );

        final devices = await adbService.getConnectedDevices();

        expect(
          devices.totalCount,
          3,
          reason:
              'Found summary: ${devices.allDevices.map((d) => "${d.serial} (${d.connectionType})").toList()}',
        );
        expect(devices.usbDevices.length, 2);
        expect(devices.wirelessDevices.length, 1);

        // Check USB device details
        final pixel4a = devices.usbDevices.firstWhere(
          (d) => d.serial == 'ZY223BTX6S',
        );
        expect(pixel4a.model, 'Pixel 4a 5G');
        expect(pixel4a.status, DeviceStatus.device);

        // Check unauthorized device
        final unauthorized = devices.usbDevices.firstWhere(
          (d) => d.serial == 'unauthorized_dev',
        );
        expect(unauthorized.status, DeviceStatus.unauthorized);
      },
    );

    test(
      'getDeviceIpAddress - should extract IP from ip addr show output',
      () async {
        const mockIpAddrOutput =
            'inet 192.168.1.15/24 brd 192.168.1.255 scope global wlan0';
        mockExecutor.nextResult = const CommandResult(
          exitCode: 0,
          stdout: mockIpAddrOutput,
          stderr: '',
        );
        final ip = await adbService.getDeviceIpAddress('any_serial');
        expect(ip, '192.168.1.15');
      },
    );

    test(
      'getDeviceIpAddress - should handle multiple interfaces and skip localhost',
      () async {
        const mockIpAddrOutput =
            'inet 127.0.0.1/8 scope host lo\ninet 10.0.0.50/24 brd 10.0.0.255 scope global wlan0';
        mockExecutor.nextResult = const CommandResult(
          exitCode: 0,
          stdout: mockIpAddrOutput,
          stderr: '',
        );
        final ip = await adbService.getDeviceIpAddress('any_serial');
        expect(ip, '10.0.0.50');
      },
    );
  });
}
