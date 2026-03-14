import 'dart:async';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../core/errors/exceptions.dart';
import '../../domain/repositories/device_repository.dart';
import '../../domain/entities/adb_status.dart';
import '../../domain/entities/device_info.dart';
import '../../domain/entities/connection_result.dart';
import '../../core/services/toast_service.dart';

class ConnectionProvider extends ChangeNotifier {
  final DeviceRepository _repository;

  AdbConnectionState _connectionState = AdbConnectionState.idle;

  /// Track previous device serials to suppress duplicate log spam
  String? _lastLoggedUsbSerial;
  String? _lastLoggedWirelessSerial;

  /// Whether initialize() has already been called (prevents double-init on hot-restart)
  bool _initialized = false;

  /// ADB installation status
  AdbStatus? _adbStatus;

  /// Connected USB device
  DeviceInfo? _usbDevice;

  /// Connected wireless device
  DeviceInfo? _wirelessDevice;

  /// Device list
  DeviceList _deviceList = DeviceList.empty();

  /// Connection result
  ConnectionResult? _connectionResult;

  /// Current progress message
  String _statusMessage = AppConstants.statusIdle;

  /// Current error message
  String? _errorMessage;

  /// Log messages for display
  final List<String> _logMessages = [];

  /// Current progress percentage (0-100)
  int _progressPercent = 0;

  /// Whether a connection is in progress
  bool _isConnecting = false;

  /// Auto-reconnect enabled
  bool _autoReconnectEnabled = false;

  /// Auto-reconnect timer
  Timer? _autoReconnectTimer;

  /// Last connected device IP (for auto-reconnect)
  String? _lastConnectedIp;

  /// Last connected device port (for auto-reconnect)
  int? _lastConnectedPort;

  ConnectionProvider({required DeviceRepository repository})
      : _repository = repository;

  /// Current connection state
  AdbConnectionState get connectionState => _connectionState;

  /// ADB installation status
  AdbStatus? get adbStatus => _adbStatus;

  /// Connected USB device
  DeviceInfo? get usbDevice => _usbDevice;

  /// Connected wireless device
  DeviceInfo? get wirelessDevice => _wirelessDevice;

  /// Device list
  DeviceList get deviceList => _deviceList;

  /// Connection result
  ConnectionResult? get connectionResult => _connectionResult;

  /// Current status message
  String get statusMessage => _statusMessage;

  /// Current error message
  String? get errorMessage => _errorMessage;

  /// Log messages for display
  List<String> get logMessages => List.unmodifiable(_logMessages);

  /// Current progress percentage (0-100)
  int get progressPercent => _progressPercent;

  /// Whether a connection is in progress
  bool get isConnecting => _isConnecting;

  /// Whether ADB is ready
  bool get isAdbReady => _adbStatus?.isReady ?? false;

  /// Whether a device is connected
  bool get isDeviceConnected => _usbDevice != null || _wirelessDevice != null;

  /// Whether connected wirelessly
  bool get isWirelessConnected => _wirelessDevice != null;

  /// Whether auto-reconnect is enabled
  bool get isAutoReconnectEnabled => _autoReconnectEnabled;

  /// Whether auto-reconnect is in progress
  bool get isAutoReconnecting =>
      _autoReconnectTimer != null && _autoReconnectTimer!.isActive;

  Future<void> initialize() async {
    if (_initialized) return;
    _initialized = true;
    _addLog('Initializing AirADB...');

    // Load persisted auto-reconnect settings
    await _loadPersistedSettings();

    await checkAdb();
    await refreshDevices();
    _startDeviceListening();

    // Attempt auto-reconnect on startup if enabled
    if (_autoReconnectEnabled) {
      _attemptAutoReconnect();
    }
  }

  Future<void> _loadPersistedSettings() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      _lastConnectedIp = prefs.getString('last_connected_ip');
      _lastConnectedPort = prefs.getInt('last_connected_port');
      // Note: 'auto_reconnect_enabled' is managed by the settings screen
      _autoReconnectEnabled = prefs.getBool('auto_reconnect_enabled') ?? false;

      if (_lastConnectedIp != null) {
        _addLog(
            'Loaded saved connection: $_lastConnectedIp:${_lastConnectedPort ?? 5555}');
      }
    } catch (e) {
      // Ignore errors loading settings
    }
  }

  Future<void> checkAdb() async {
    _updateState(
      AdbConnectionState.checkingAdb,
      AppConstants.statusCheckingAdb,
    );

    try {
      _adbStatus = await _repository.checkAdbInstallation();

      if (_adbStatus!.isReady) {
        // Only update to idle if we were in a checking state
        if (_connectionState == AdbConnectionState.checkingAdb) {
          _updateState(AdbConnectionState.idle, AppConstants.statusIdle);
        }
      } else {
        _addLog('ADB not found');
        _setError(AppConstants.errorAdbNotFound);
      }
      // NOTE: notifyListeners() is already called inside _updateState() / _setError()
      // Do NOT call it again here — that would cause a duplicate rebuild.
    } catch (e) {
      _setError('Failed to check ADB: $e');
    }
  }

  Future<void> refreshDevices() async {
    if (!isAdbReady) return;

    try {
      _deviceList = await _repository.getConnectedDevices();

      // Update USB device
      _usbDevice = _deviceList.firstAuthorizedUsbDevice;

      // Update wireless device
      _wirelessDevice = _deviceList.firstAuthorizedWirelessDevice;

      // Update connection state based on device status
      if (_wirelessDevice != null) {
        _updateState(
          AdbConnectionState.connected,
          AppConstants.statusConnected,
        );
        // Only log when the wireless device serial actually changes
        final wsSerial = _wirelessDevice!.connectionString;
        if (_lastLoggedWirelessSerial != wsSerial) {
          _lastLoggedWirelessSerial = wsSerial;
          _addLog('Wireless device connected: $wsSerial');
        }
      } else if (_usbDevice != null) {
        _updateState(AdbConnectionState.idle, AppConstants.statusIdle);
        // Only log when the USB device serial actually changes
        final usbSerial = _usbDevice!.serial;
        if (_lastLoggedUsbSerial != usbSerial) {
          _lastLoggedUsbSerial = usbSerial;
          _addLog('USB device connected: $usbSerial');
        }
      } else {
        // No device — reset tracking so next plug-in is logged
        _lastLoggedUsbSerial = null;
        _lastLoggedWirelessSerial = null;
        _updateState(AdbConnectionState.idle, AppConstants.statusIdle);
      }

      notifyListeners();
    } catch (e) {
      _addLog('Error refreshing devices: $e');
    }
  }

  void _startDeviceListening() {
    _repository.startDeviceListening(
      onDeviceChanged: (devices) {
        _deviceList = devices;
        _usbDevice = devices.firstAuthorizedUsbDevice;
        final newWireless = devices.firstAuthorizedWirelessDevice;

        // Update state if wireless connection established
        if (newWireless != null) {
          _updateState(
            AdbConnectionState.connected,
            AppConstants.statusConnected,
          );
          // Only log when the wireless device serial actually changes
          final wsSerial = newWireless.connectionString;
          if (_lastLoggedWirelessSerial != wsSerial) {
            _lastLoggedWirelessSerial = wsSerial;
            _addLog('Device connected wirelessly: $wsSerial');
          }
        } else if (_wirelessDevice != null && newWireless == null) {
          // Wireless device just disconnected
          _lastLoggedWirelessSerial = null;
          _updateState(AdbConnectionState.idle, AppConstants.statusIdle);
          _addLog('Wireless device disconnected');
        }

        _wirelessDevice = newWireless;
        notifyListeners();
      },
    );
  }

  /// Initiates the wireless connection flow
  Future<void> connectWireless() async {
    if (_isConnecting) return;
    if (!isAdbReady) {
      _setError(AppConstants.errorAdbNotFound);
      return;
    }

    _isConnecting = true;
    _errorMessage = null;
    _connectionResult = null;
    _progressPercent = 0;
    _clearLog();
    _addLog('Starting wireless connection...');

    try {
      _connectionResult = await _repository.establishWirelessConnection(
        port: AppConstants.adbTcpPort,
        onProgress: (progress) {
          _progressPercent = progress.progressPercent;
          _statusMessage = progress.message;

          // To prevent log spam, only log the main message if it changed
          if (_logMessages.isEmpty ||
              !_logMessages.last.contains(progress.message)) {
            _addLog(progress.message);
          }
          if (progress.subMessage != null &&
              (_logMessages.isEmpty ||
                  !_logMessages.last.contains(progress.subMessage!))) {
            _addLog(progress.subMessage!);
          }
          notifyListeners();
        },
      );

      if (_connectionResult!.isSuccess) {
        _updateState(
          AdbConnectionState.connected,
          AppConstants.statusConnected,
        );
        _addLog(AppConstants.successConnected);
        _addLog('Device: ${_connectionResult!.connectionString}');
        // Save for auto-reconnect
        if (_connectionResult!.ipAddress != null) {
          _saveLastConnectedDevice(
            _connectionResult!.ipAddress!,
            _connectionResult!.port ?? AppConstants.adbTcpPort,
          );
        }
      } else {
        _updateState(AdbConnectionState.error, _connectionResult!.userMessage);
        _setError(
          _connectionResult!.errorMessage ??
              AppConstants.errorGenericConnection,
        );
      }
    } catch (e) {
      _updateState(
        AdbConnectionState.error,
        AppConstants.errorGenericConnection,
      );
      _setError('Connection error: $e');
    } finally {
      _isConnecting = false;
      await refreshDevices();
    }
  }

  /// Disconnects the wireless connection
  Future<void> disconnectWireless() async {
    if (_wirelessDevice == null) return;

    _addLog('Disconnecting wireless...');

    try {
      final success = await _repository.disconnectWireless(
        _wirelessDevice!.ipAddress!,
        port: _wirelessDevice!.port ?? AppConstants.adbTcpPort,
      );

      if (success) {
        _wirelessDevice = null;
        _updateState(AdbConnectionState.idle, AppConstants.statusIdle);
        _addLog('Disconnected successfully');
        await refreshDevices();
      } else {
        _addLog('Failed to disconnect');
      }
    } catch (e) {
      _addLog('Disconnect error: $e');
    }
  }

  // =======================================================================
  // Helper Methods
  // =======================================================================

  /// Updates the connection state and status message
  void _updateState(AdbConnectionState state, String message) {
    _connectionState = state;
    _statusMessage = message;
    notifyListeners();
  }

  /// Sets an error message
  void _setError(String message) {
    _errorMessage = message;
    _connectionState = AdbConnectionState.error;
    ToastService.showError(message);
    notifyListeners();
  }

  /// Adds a message to the log
  void _addLog(String message) {
    final timestamp = DateTime.now().toString().substring(11, 19);
    _logMessages.add('[$timestamp] $message');

    // Keep log size manageable
    if (_logMessages.length > AppConstants.maxLogLines) {
      _logMessages.removeRange(
        0,
        _logMessages.length - AppConstants.maxLogLines,
      );
    }
    // NOTE: notifyListeners() is NOT called here — callers are responsible
    // for calling it at meaningful points to avoid rebuilding on every log line.
  }

  /// Clears the log
  void _clearLog() {
    _logMessages.clear();
    notifyListeners();
  }

  /// Clears only the log messages (does not reset connection state)
  /// This is used by the "Clear logs" button in the UI
  void clearLog() {
    _clearLog();
  }

  /// Clears the error message and resets connection state if in error
  void clearError() {
    _errorMessage = null;
    _clearLog();
    if (_connectionState == AdbConnectionState.error) {
      _connectionState = AdbConnectionState.idle;
      _statusMessage = AppConstants.statusIdle;
    }
    notifyListeners();
  }

  /// Resets the connection state
  void reset() {
    _connectionState = AdbConnectionState.idle;
    _statusMessage = AppConstants.statusIdle;
    _errorMessage = null;
    _connectionResult = null;
    _progressPercent = 0;
    notifyListeners();
  }

  /// Enables auto-reconnect functionality
  Future<void> enableAutoReconnect() async {
    _autoReconnectEnabled = true;
    _addLog('Auto-reconnect enabled');
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('auto_reconnect_enabled', true);
    } catch (_) {}
    notifyListeners();
  }

  /// Disables auto-reconnect functionality
  Future<void> disableAutoReconnect() async {
    _autoReconnectEnabled = false;
    _autoReconnectTimer?.cancel();
    _autoReconnectTimer = null;
    _addLog('Auto-reconnect disabled');
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setBool('auto_reconnect_enabled', false);
    } catch (_) {}
    notifyListeners();
  }

  /// Toggles auto-reconnect on/off
  void toggleAutoReconnect() {
    if (_autoReconnectEnabled) {
      disableAutoReconnect();
    } else {
      enableAutoReconnect();
    }
  }

  /// Attempts to auto-reconnect to the last known device
  Future<void> _attemptAutoReconnect() async {
    if (!_autoReconnectEnabled) return;
    if (_lastConnectedIp == null) return;
    if (_isConnecting) return;
    if (_wirelessDevice != null) return; // Already connected

    _addLog(
      'Attempting auto-reconnect to $_lastConnectedIp:${_lastConnectedPort ?? 5555}...',
    );

    try {
      // First try simple wireless connection (if device is still in TCP/IP mode)
      var success = await _repository.connectWireless(
        _lastConnectedIp!,
        port: _lastConnectedPort ?? AppConstants.adbTcpPort,
      );

      if (success) {
        _addLog('Auto-reconnect successful!');
        await refreshDevices();
      } else {
        _addLog('Simple reconnect failed, trying full connection flow...');
        // Fallback: try the full establishment flow (requires USB)
        success = await _repository
            .establishWirelessConnection(
              port: _lastConnectedPort ?? AppConstants.adbTcpPort,
            )
            .then((result) => result.isSuccess);

        if (success) {
          _addLog('Auto-reconnect successful via full flow!');
          await refreshDevices();
        } else {
          _addLog('Auto-reconnect failed');
          // Schedule another attempt
          _scheduleAutoReconnect();
        }
      }
    } catch (e) {
      _addLog('Auto-reconnect error: $e');
      _scheduleAutoReconnect();
    }
  }

  /// Schedules the next auto-reconnect attempt
  void _scheduleAutoReconnect() {
    if (!_autoReconnectEnabled) return;

    _autoReconnectTimer?.cancel();
    _autoReconnectTimer = Timer(
      const Duration(seconds: 10),
      _attemptAutoReconnect,
    );
  }

  /// Saves the last connected device info for auto-reconnect
  Future<void> _saveLastConnectedDevice(String ip, int port) async {
    _lastConnectedIp = ip;
    _lastConnectedPort = port;

    // Persist to SharedPreferences for cross-session auto-reconnect
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('last_connected_ip', ip);
      await prefs.setInt('last_connected_port', port);
    } catch (_) {}
  }

  @override
  void dispose() {
    _autoReconnectTimer?.cancel();
    _repository.stopDeviceListening();
    _repository.dispose();
    super.dispose();
  }
}
