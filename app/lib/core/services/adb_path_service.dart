// ADB Path Service for AirADB
//
// This service provides robust ADB path detection and management including
// auto-detection, manual selection, and fallback mechanisms.

import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';
import 'logger_service.dart';

/// ADB path detection result
class AdbPathResult {
  final String path;
  final bool isValid;
  final String? version;
  final String? error;

  const AdbPathResult({
    required this.path,
    required this.isValid,
    this.version,
    this.error,
  });
}

/// ADB path source
enum AdbPathSource {
  /// ADB was auto-detected from system
  autoDetected,

  /// ADB path was manually configured
  manual,

  /// No valid ADB found
  notFound,
}

/// ADB Path Service for detection and management
class AdbPathService {
  static AdbPathService? _instance;
  static AdbPathService get instance => _instance ??= AdbPathService._();

  AdbPathService._();

  // Known possible ADB locations
  List<String> get _commonAdbPaths {
    return [
      // System PATH - just 'adb'
      'adb',
      'adb.exe',
      // Windows common locations
      'C:\\Android\\Sdk\\platform-tools\\adb.exe',
      'C:\\Android\\platform-tools\\adb.exe',
      'C:\\Program Files\\Android\\Sdk\\platform-tools\\adb.exe',
      'C:\\Program Files (x86)\\Android\\Sdk\\platform-tools\\adb.exe',
      // User-local Android SDK
      '%LOCALAPPDATA%\\Android\\Sdk\\platform-tools\\adb.exe',
      // Legacy locations
      'D:\\Android\\Sdk\\platform-tools\\adb.exe',
      'E:\\Android\\Sdk\\platform-tools\\adb.exe',
      // macOS common locations
      '/Users/${Platform.environment['USER']}/Library/Android/sdk/platform-tools/adb',
      '/usr/local/android-sdk/platform-tools/adb',
      '/opt/android-sdk/platform-tools/adb',
      // Linux common locations
      '/usr/lib/android-sdk/platform-tools/adb',
      '/opt/android-sdk/platform-tools/adb',
      '~/Android/Sdk/platform-tools/adb',
    ];
  }

  // Preference keys
  static const String _prefAdbPath = 'adb_path';

  // Current state
  String? _configuredPath;
  AdbPathSource _pathSource = AdbPathSource.notFound;
  AdbPathResult? _lastValidation;

  /// Get the configured ADB path
  String? get configuredPath => _configuredPath;

  /// Get the path source
  AdbPathSource get pathSource => _pathSource;

  /// Get last validation result
  AdbPathResult? get lastValidation => _lastValidation;

  /// Initialize and detect ADB
  Future<void> initialize() async {
    // Load saved configuration
    await _loadConfiguration();

    // If we have a configured path, verify it
    if (_configuredPath != null && _configuredPath!.isNotEmpty) {
      final result = await validateAdbPath(_configuredPath!);
      if (result.isValid) {
        _pathSource = AdbPathSource.manual;
        _lastValidation = result;
        logger.info(
          'Using manually configured ADB: $_configuredPath',
          context: 'AdbPath',
        );
        return;
      } else {
        // Configured path is invalid, try auto-detection
        logger.warning(
          'Configured ADB path invalid: ${result.error}',
          context: 'AdbPath',
        );
        _configuredPath = null;
      }
    }

    // Auto-detect ADB
    await autoDetectAdb();
  }

  Future<void> _loadConfiguration() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedPath = prefs.getString(_prefAdbPath);
      if (savedPath != null && savedPath.isNotEmpty) {
        _configuredPath = savedPath;
        _pathSource = AdbPathSource.manual;
      }
    } catch (e) {
      logger.error('Failed to load ADB configuration: $e', context: 'AdbPath');
    }
  }

  /// Auto-detect ADB executable
  Future<AdbPathResult> autoDetectAdb() async {
    logger.info('Starting ADB auto-detection', context: 'AdbPath');

    // First try system PATH
    final pathResult = await _trySystemPath();
    if (pathResult.isValid) {
      _configuredPath = pathResult.path;
      _pathSource = AdbPathSource.autoDetected;
      _lastValidation = pathResult;
      logger.info(
        'ADB found in system PATH: ${pathResult.path}',
        context: 'AdbPath',
      );
      return pathResult;
    }

    // Try common locations
    for (final location in _commonAdbPaths) {
      // Skip system PATH entry
      if (location == 'adb' || location == 'adb.exe') continue;

      // Expand environment variables
      final expandedPath = _expandEnvironmentVariables(location);
      final result = await validateAdbPath(expandedPath);

      if (result.isValid) {
        _configuredPath = result.path;
        _pathSource = AdbPathSource.autoDetected;
        _lastValidation = result;
        logger.info('ADB found at: ${result.path}', context: 'AdbPath');
        return result;
      }
    }

    // No ADB found
    _pathSource = AdbPathSource.notFound;
    _configuredPath = null;
    final notFoundResult = AdbPathResult(
      path: '',
      isValid: false,
      error: 'ADB not found in system PATH or common locations',
    );
    _lastValidation = notFoundResult;
    logger.warning('ADB not found', context: 'AdbPath');
    return notFoundResult;
  }

  Future<AdbPathResult> _trySystemPath() async {
    try {
      // Try running 'adb' command
      final result = await Process.run('adb', ['version']);

      if (result.exitCode == 0) {
        final versionOutput = result.stdout.toString();
        final version = _parseVersion(versionOutput);
        return AdbPathResult(path: 'adb', isValid: true, version: version);
      }
    } catch (e) {
      // ADB not in PATH
    }

    // Try adb.exe on Windows
    if (Platform.isWindows) {
      try {
        final result = await Process.run('adb.exe', ['version']);
        if (result.exitCode == 0) {
          final versionOutput = result.stdout.toString();
          final version = _parseVersion(versionOutput);
          return AdbPathResult(
            path: 'adb.exe',
            isValid: true,
            version: version,
          );
        }
      } catch (e) {
        // Not found
      }
    }

    return const AdbPathResult(
      path: '',
      isValid: false,
      error: 'ADB not found in system PATH',
    );
  }

  /// Validate an ADB path
  Future<AdbPathResult> validateAdbPath(String path) async {
    if (path.isEmpty) {
      return const AdbPathResult(
        path: '',
        isValid: false,
        error: 'Path is empty',
      );
    }

    // Expand environment variables
    final expandedPath = _expandEnvironmentVariables(path);

    try {
      // Check if file exists
      final file = File(expandedPath);
      if (!Platform.isWindows && !expandedPath.contains('adb.exe')) {
        // On non-Windows, also check if it's in PATH (just the command name)
        if (!expandedPath.contains(RegExp(r'[/\\]'))) {
          try {
            final result = await Process.run(expandedPath, ['version']);
            if (result.exitCode == 0) {
              final version = _parseVersion(result.stdout.toString());
              return AdbPathResult(
                path: expandedPath,
                isValid: true,
                version: version,
              );
            }
          } catch (e) {
            // Continue to check file
          }
        }
      }

      // Check if file exists
      if (await file.exists()) {
        final result = await Process.run(expandedPath, ['version']);
        if (result.exitCode == 0) {
          final version = _parseVersion(result.stdout.toString());
          return AdbPathResult(
            path: expandedPath,
            isValid: true,
            version: version,
          );
        }
      }

      // Check if directory with adb inside
      final dir = Directory(expandedPath);
      if (await dir.exists()) {
        final adbFile = Platform.isWindows
            ? File('$expandedPath\\adb.exe')
            : File('$expandedPath/adb');

        if (await adbFile.exists()) {
          final result = await Process.run(adbFile.path, ['version']);
          if (result.exitCode == 0) {
            final version = _parseVersion(result.stdout.toString());
            return AdbPathResult(
              path: adbFile.path,
              isValid: true,
              version: version,
            );
          }
        }
      }

      return AdbPathResult(
        path: expandedPath,
        isValid: false,
        error: 'File does not exist or is not executable',
      );
    } catch (e) {
      return AdbPathResult(
        path: expandedPath,
        isValid: false,
        error: e.toString(),
      );
    }
  }

  /// Set a manual ADB path
  Future<AdbPathResult> setManualPath(String path) async {
    logger.info('Setting manual ADB path: $path', context: 'AdbPath');

    // Validate the path first
    final result = await validateAdbPath(path);

    if (result.isValid) {
      _configuredPath = result.path;
      _pathSource = AdbPathSource.manual;
      _lastValidation = result;

      // Save to preferences
      try {
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_prefAdbPath, result.path);
        logger.info('ADB path saved: ${result.path}', context: 'AdbPath');
      } catch (e) {
        logger.error('Failed to save ADB path: $e', context: 'AdbPath');
      }
    }

    return result;
  }

  /// Clear manual path and re-detect
  Future<void> clearAndRedetect() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_prefAdbPath);
    } catch (e) {
      // Ignore
    }

    _configuredPath = null;
    _pathSource = AdbPathSource.notFound;

    await autoDetectAdb();
  }

  /// Get ADB executable name (for use in commands)
  String getAdbExecutable() {
    if (_configuredPath != null && _configuredPath!.isNotEmpty) {
      return _configuredPath!;
    }
    return AppConstants.adbExecutable;
  }

  /// Parse version from ADB version output
  String? _parseVersion(String output) {
    final versionRegex = RegExp(r'(\d+\.\d+\.\d+)');
    final match = versionRegex.firstMatch(output);
    return match?.group(1);
  }

  /// Expand environment variables in path
  String _expandEnvironmentVariables(String path) {
    var expanded = path;

    // Expand %VAR% on Windows
    if (Platform.isWindows) {
      final varRegex = RegExp(r'%([^%]+)%');
      for (final match in varRegex.allMatches(path)) {
        final varName = match.group(1);
        if (varName != null) {
          final value = Platform.environment[varName];
          if (value != null) {
            expanded = expanded.replaceAll('%$varName%', value);
          }
        }
      }
    }

    // Expand ~ on Unix-like systems
    if (!Platform.isWindows) {
      if (expanded.startsWith('~/')) {
        final home = Platform.environment['HOME'];
        if (home != null) {
          expanded = expanded.replaceFirst('~/', '$home/');
        }
      }
    }

    return expanded;
  }

  /// Get ADB status for display
  String getAdbStatus() {
    if (_lastValidation == null) {
      return 'Not checked';
    }

    if (!_lastValidation!.isValid) {
      return 'Not found';
    }

    final source = _pathSource == AdbPathSource.manual ? 'Manual' : 'Auto';
    return 'v${_lastValidation!.version} ($source)';
  }

  /// Whether ADB is configured
  bool get isAdbConfigured =>
      _configuredPath != null && _configuredPath!.isNotEmpty;

  /// Whether ADB is valid
  bool get isAdbValid => _lastValidation?.isValid ?? false;
}

/// Global instance
final adbPathService = AdbPathService.instance;
