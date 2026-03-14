// Command Executor Utility for AirADB MVP Version 1.0
//
// This utility class provides a clean interface for executing system commands
// using Dart's Process.run API. It handles command execution, timeout
// management, and result parsing for ADB operations.

import 'dart:async';
import 'dart:io';

/// Result of a command execution containing exit code, stdout, and stderr
class CommandResult {
  /// The exit code returned by the command
  final int exitCode;

  /// Standard output from the command
  final String stdout;

  /// Standard error from the command
  final String stderr;

  const CommandResult({
    required this.exitCode,
    required this.stdout,
    required this.stderr,
  });

  /// Returns true if the command executed successfully
  bool get isSuccess => exitCode == 0;

  /// Returns true if the command failed
  bool get isFailure => exitCode != 0;

  /// Returns the combined output (stdout + stderr)
  String get combinedOutput => '$stdout$stderr'.trim();

  @override
  String toString() =>
      'CommandResult(exitCode: $exitCode, stdout: "$stdout", stderr: "$stderr")';
}

/// Command Executor class for running system commands
///
/// This class provides a simplified interface for executing system commands
/// with proper timeout handling and error management.
class CommandExecutor {
  /// Default timeout in milliseconds (30 seconds)
  static const int defaultTimeout = 30000;

  /// Creates a new CommandExecutor instance
  const CommandExecutor();

  /// Executes a command with the given arguments
  ///
  /// [command] - The command to execute (e.g., 'adb')
  /// [args] - List of arguments for the command
  /// [timeout] - Timeout in milliseconds (optional, defaults to 30 seconds)
  /// [runInShell] - Whether to run the command in a shell (optional)
  ///
  /// Returns a [CommandResult] containing the exit code, stdout, and stderr
  Future<CommandResult> run(
    String command,
    List<String> args, {
    int? timeout,
    bool runInShell = false, // Disabled by default for security
  }) async {
    final effectiveTimeout = timeout ?? defaultTimeout;

    try {
      final process = await Process.start(
        command,
        args,
        runInShell: runInShell,
      );

      // Collect stdout, stderr, and exitCode concurrently in a single Future.wait.
      // This prevents the race where exitCode resolves before streams are fully drained,
      // which can cause the last chunk of stdout to be lost on large outputs.
      final results = await Future.wait<dynamic>([
        process.stdout.transform(const SystemEncoding().decoder).join(),
        process.stderr.transform(const SystemEncoding().decoder).join(),
        process.exitCode.timeout(
          Duration(milliseconds: effectiveTimeout),
          onTimeout: () {
            process.kill();
            return -1;
          },
        ),
      ]);

      final stdout = results[0] as String;
      final stderr = results[1] as String;
      final exitCode = results[2] as int;

      return CommandResult(exitCode: exitCode, stdout: stdout, stderr: stderr);
    } on TimeoutException {
      return CommandResult(
        exitCode: -1,
        stdout: '',
        stderr: 'Command timed out after $effectiveTimeout ms',
      );
    } on FileSystemException catch (e) {
      return CommandResult(
        exitCode: -1,
        stdout: '',
        stderr: 'File system error: ${e.message}',
      );
    } catch (e) {
      return CommandResult(
        exitCode: -1,
        stdout: '',
        stderr: 'Unexpected error: $e',
      );
    }
  }

  /// Executes a command with a single combined argument string
  ///
  /// This is useful for commands like 'adb version' where the command
  /// and arguments are passed as a single string
  ///
  /// [commandLine] - The complete command line string
  /// [timeout] - Timeout in milliseconds (optional)
  Future<CommandResult> runLine(String commandLine, {int? timeout}) async {
    // Parse the command line properly handling quotes
    final parts = <String>[];
    final currentPart = StringBuffer();
    bool inQuotes = false;

    for (int i = 0; i < commandLine.length; i++) {
      final char = commandLine[i];
      if (char == '"') {
        inQuotes = !inQuotes;
      } else if (char == ' ' && !inQuotes) {
        if (currentPart.isNotEmpty) {
          parts.add(currentPart.toString());
          currentPart.clear();
        }
      } else {
        currentPart.write(char);
      }
    }
    if (currentPart.isNotEmpty) {
      parts.add(currentPart.toString());
    }

    if (parts.isEmpty) {
      return const CommandResult(
        exitCode: -1,
        stdout: '',
        stderr: 'Empty command',
      );
    }

    final command = parts.first;
    final args = parts.length > 1 ? parts.sublist(1) : <String>[];

    return run(command, args, timeout: timeout);
  }

  /// Checks if a command exists in the system PATH
  ///
  /// [command] - The command to check
  ///
  /// Returns true if the command exists and is executable
  Future<bool> commandExists(String command) async {
    try {
      // Try to run the command with --version or -version flag
      final result = await run(command, ['--version'], timeout: 5000);
      return result.isSuccess;
    } catch (_) {
      return false;
    }
  }

  /// Gets the version of a command if available
  ///
  /// [command] - The command to check
  /// [versionFlag] - The flag to get version (defaults to --version)
  ///
  /// Returns the version string if available, null otherwise
  Future<String?> getCommandVersion(
    String command, {
    String versionFlag = '--version',
  }) async {
    try {
      final result = await run(command, [versionFlag], timeout: 5000);
      if (result.isSuccess && result.stdout.isNotEmpty) {
        return result.stdout.trim();
      }
      return null;
    } catch (_) {
      return null;
    }
  }
}
