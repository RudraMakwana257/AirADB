// Logger Service for AirADB
//
// A comprehensive production logging system with multiple severity levels,
// file-based storage with automatic rotation, and ADB command tracking.

import 'dart:async';
import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../constants/app_constants.dart';

/// Log severity levels
enum LogLevel {
  /// Debug-level information
  debug,

  /// Informational messages
  info,

  /// Warning messages
  warning,

  /// Error messages
  error,
}

/// Extension for LogLevel
extension LogLevelExtension on LogLevel {
  String get name {
    switch (this) {
      case LogLevel.debug:
        return 'DEBUG';
      case LogLevel.info:
        return 'INFO';
      case LogLevel.warning:
        return 'WARNING';
      case LogLevel.error:
        return 'ERROR';
    }
  }

  int get priority {
    switch (this) {
      case LogLevel.debug:
        return 0;
      case LogLevel.info:
        return 1;
      case LogLevel.warning:
        return 2;
      case LogLevel.error:
        return 3;
    }
  }
}

/// Log entry structure
class LogEntry {
  final DateTime timestamp;
  final LogLevel level;
  final String message;
  final String? context;
  final String? stackTrace;

  const LogEntry({
    required this.timestamp,
    required this.level,
    required this.message,
    this.context,
    this.stackTrace,
  });

  String toFormattedString() {
    final buffer = StringBuffer();
    buffer.write('[${timestamp.toIso8601String()}] ');
    buffer.write('[${level.name}] ');
    if (context != null && context!.isNotEmpty) {
      buffer.write('[$context] ');
    }
    buffer.write(message);
    if (stackTrace != null && stackTrace!.isNotEmpty) {
      buffer.writeln();
      buffer.write(stackTrace);
    }
    return buffer.toString();
  }
}

/// Logger Service - Singleton for application-wide logging
class LoggerService {
  static LoggerService? _instance;
  static LoggerService get instance => _instance ??= LoggerService._();

  LoggerService._();

  // Log file settings
  static const String _logFileName = 'airadb.log';
  static const String _logDirectoryName = 'logs';
  static const int _maxLogFileSizeBytes = 5 * 1024 * 1024; // 5MB
  static const int _maxLogFiles = 10;

  // Current log level
  LogLevel _currentLevel = LogLevel.info;

  // Log buffer for batching writes
  final List<LogEntry> _logBuffer = [];
  static const int _bufferFlushThreshold = 10;
  static const Duration _bufferFlushInterval = Duration(seconds: 5);

  // File handle
  File? _logFile;
  String? _logDirectoryPath;
  bool _isInitialized = false;
  Timer? _flushTimer;
  bool _disposed = false;

  // Stream controller for log events
  final _logStreamController = StreamController<LogEntry>.broadcast();
  Stream<LogEntry> get logStream => _logStreamController.stream;

  /// Current log level
  LogLevel get currentLevel => _currentLevel;

  /// Initialize the logger
  Future<void> initialize() async {
    if (_isInitialized) return;

    try {
      // Get application documents directory
      final appDir = await getApplicationDocumentsDirectory();
      _logDirectoryPath = '${appDir.path}/$_logDirectoryName';

      // Create logs directory if it doesn't exist
      final logDir = Directory(_logDirectoryPath!);
      if (!await logDir.exists()) {
        await logDir.create(recursive: true);
      }

      // Get current log level from preferences
      await _loadLogLevel();

      // Set up the current log file
      await _setupLogFile();

      // Start periodic flush timer
      _flushTimer = Timer.periodic(_bufferFlushInterval, (_) => _flushBuffer());

      _isInitialized = true;

      // Log startup
      info('LoggerService initialized', context: 'Logger');
    } catch (e) {
      // Use stderr for critical errors
      stderr.writeln('Failed to initialize logger: $e');
    }
  }

  Future<void> _loadLogLevel() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final levelString = prefs.getString('log_level');
      if (levelString != null) {
        _currentLevel = LogLevel.values.firstWhere(
          (l) => l.name == levelString,
          orElse: () => LogLevel.info,
        );
      }
    } catch (e) {
      // Use default level
    }
  }

  Future<void> _setupLogFile() async {
    if (_logDirectoryPath == null) return;

    final logFilePath = '$_logDirectoryPath/$_logFileName';
    _logFile = File(logFilePath);

    // Check if rotation is needed
    await _checkRotation();

    // Create file if it doesn't exist
    if (!await _logFile!.exists()) {
      await _logFile!.create(recursive: true);
    }
  }

  Future<void> _checkRotation() async {
    if (_logFile == null || _logDirectoryPath == null) return;

    try {
      final fileSize = await _logFile!.length();

      if (fileSize >= _maxLogFileSizeBytes) {
        // Rotate logs
        await _rotateLogFiles();
      }
    } catch (e) {
      stderr.writeln('Error checking log rotation: $e');
    }
  }

  Future<void> _rotateLogFiles() async {
    if (_logDirectoryPath == null) return;

    try {
      // Delete oldest logs beyond max
      final dir = Directory(_logDirectoryPath!);
      final files = await dir
          .list()
          .where((entity) => entity is File)
          .map((entity) => entity as File)
          .where((file) => file.path.contains('airadb'))
          .toList();

      // Sort by modification time (oldest first)
      files.sort((a, b) {
        final aTime = a.statSync().modified;
        final bTime = b.statSync().modified;
        return aTime.compareTo(bTime);
      });

      // Delete oldest files if we have too many
      while (files.length >= _maxLogFiles) {
        final oldest = files.removeAt(0);
        await oldest.delete();
      }

      // Rename current log file with timestamp
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final newName = '$_logDirectoryPath/airadb_$timestamp.log';
      await _logFile!.rename(newName);

      // Create new log file
      _logFile = File('$_logDirectoryPath/$_logFileName');
      await _logFile!.create(recursive: true);
    } catch (e) {
      stderr.writeln('Error rotating logs: $e');
    }
  }

  /// Set the current log level
  Future<void> setLevel(LogLevel level) async {
    _currentLevel = level;

    // Persist the setting
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('log_level', level.name);
    } catch (e) {
      // Ignore
    }
  }

  /// Log a debug message
  void debug(String message, {String? context}) {
    _log(LogLevel.debug, message, context: context);
  }

  /// Log an info message
  void info(String message, {String? context}) {
    _log(LogLevel.info, message, context: context);
  }

  /// Log a warning message
  void warning(String message, {String? context}) {
    _log(LogLevel.warning, message, context: context);
  }

  /// Log an error message
  void error(String message, {String? context, String? stackTrace}) {
    _log(LogLevel.error, message, context: context, stackTrace: stackTrace);
  }

  /// Log an ADB command
  void logCommand(String command, {String? output, int? exitCode}) {
    final buffer = StringBuffer();
    buffer.write('ADB Command: $command');
    if (exitCode != null) {
      buffer.write(' (exit code: $exitCode)');
    }
    if (output != null && output.isNotEmpty) {
      buffer.write('\nOutput: $output');
    }

    _log(LogLevel.info, buffer.toString(), context: 'ADB');
  }

  /// Log a connection flow stage
  void logConnectionStage(String stage, {String? details}) {
    final buffer = StringBuffer();
    buffer.write('Stage: $stage');
    if (details != null && details.isNotEmpty) {
      buffer.write(' - $details');
    }
    _log(LogLevel.info, buffer.toString(), context: 'Connection');
  }

  /// Log an error with context
  void logError(Object error, {String? context, String? stackTrace}) {
    final buffer = StringBuffer();
    buffer.write(error.toString());

    _log(
      LogLevel.error,
      buffer.toString(),
      context: context,
      stackTrace: stackTrace,
    );
  }

  void _log(
    LogLevel level,
    String message, {
    String? context,
    String? stackTrace,
  }) {
    // Skip if below current level
    if (level.priority < _currentLevel.priority) return;

    final entry = LogEntry(
      timestamp: DateTime.now(),
      level: level,
      message: message,
      context: context,
      stackTrace: stackTrace,
    );

    // Add to buffer
    _logBuffer.add(entry);

    // Flush if buffer is full
    if (_logBuffer.length >= _bufferFlushThreshold) {
      _flushBuffer();
    }

    // Also emit to stream for real-time listeners
    _logStreamController.add(entry);
  }

  Future<void> _flushBuffer() async {
    if (_logBuffer.isEmpty || _logFile == null || _disposed) return;

    final entriesToWrite = List<LogEntry>.from(_logBuffer);
    _logBuffer.clear();

    try {
      final sink = _logFile!.openWrite(mode: FileMode.append);

      for (final entry in entriesToWrite) {
        sink.writeln(entry.toFormattedString());
      }

      await sink.flush();
      await sink.close();

      // Check if rotation is needed
      await _checkRotation();
    } catch (e) {
      stderr.writeln('Error writing logs: $e');
    }
  }

  /// Export logs to a specified location
  Future<String?> exportLogs(String destinationPath) async {
    try {
      if (_logFile == null || !await _logFile!.exists()) {
        return null;
      }

      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final exportFileName =
          'AirADB_logs_${AppConstants.appVersion}_$timestamp.log';
      final exportPath = '$destinationPath/$exportFileName';

      final content = await _logFile!.readAsString();
      final exportFile = File(exportPath);
      await exportFile.writeAsString(content);

      return exportPath;
    } catch (e) {
      error('Failed to export logs: $e', context: 'Logger');
      return null;
    }
  }

  /// Get all log files
  Future<List<File>> getLogFiles() async {
    if (_logDirectoryPath == null) return [];

    try {
      final dir = Directory(_logDirectoryPath!);
      if (!await dir.exists()) return [];

      final files = await dir
          .list()
          .where((entity) => entity is File)
          .map((entity) => entity as File)
          .where((file) => file.path.contains('airadb'))
          .toList();

      // Sort by modification time (newest first)
      files.sort((a, b) {
        final aTime = a.statSync().modified;
        final bTime = b.statSync().modified;
        return bTime.compareTo(aTime);
      });

      return files;
    } catch (e) {
      return [];
    }
  }

  /// Get the current log file path
  String? get currentLogPath => _logFile?.path;

  /// Get the log directory path
  String? get logDirectoryPath => _logDirectoryPath;

  /// Flush all pending logs
  Future<void> flush() async {
    await _flushBuffer();
  }

  /// Dispose of the logger
  Future<void> dispose() async {
    if (_disposed) return;
    _disposed = true;

    _flushTimer?.cancel();
    await _flushBuffer();
    await _logStreamController.close();

    _instance = null;
  }
}

/// Global logger instance
final logger = LoggerService.instance;
