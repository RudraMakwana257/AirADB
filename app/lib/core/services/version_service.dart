import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../constants/app_constants.dart';
import '../config/app_config.dart';

/// Remote version info fetched from version.json
class RemoteVersionInfo {
  final String version;
  final String buildNumber;
  final String releaseDate;
  final String downloadUrl;
  final Map<String, dynamic> releaseNotes;
  final String minimumSystemVersion;
  final String? checksum;

  const RemoteVersionInfo({
    required this.version,
    required this.buildNumber,
    required this.releaseDate,
    required this.downloadUrl,
    required this.releaseNotes,
    required this.minimumSystemVersion,
    this.checksum,
  });

  factory RemoteVersionInfo.fromJson(Map<String, dynamic> json) {
    return RemoteVersionInfo(
      version: json['version'] as String? ?? '0.0.0',
      buildNumber: json['buildNumber'] as String? ?? '0',
      releaseDate: json['releaseDate'] as String? ?? '',
      downloadUrl: json['downloadUrl'] as String? ?? '',
      releaseNotes: json['releaseNotes'] as Map<String, dynamic>? ?? {},
      minimumSystemVersion:
          json['minimumSystemVersion'] as String? ?? 'Windows 10',
      checksum: json['checksum']?['sha256'] as String?,
    );
  }

  /// Get release notes for a specific language (default: English)
  List<String> getReleaseNotes({String language = 'en'}) {
    final notes = releaseNotes[language] as Map<String, dynamic>?;
    if (notes == null) return [];

    final highlights = notes['highlights'] as List<dynamic>?;
    return highlights?.cast<String>() ?? [];
  }
}

/// Result of version comparison
class UpdateInfo {
  final bool isUpdateAvailable;
  final RemoteVersionInfo? remoteInfo;
  final String currentVersion;
  final String? errorMessage;

  const UpdateInfo({
    required this.isUpdateAvailable,
    this.remoteInfo,
    required this.currentVersion,
    this.errorMessage,
  });

  factory UpdateInfo.noUpdate({required String currentVersion}) {
    return UpdateInfo(isUpdateAvailable: false, currentVersion: currentVersion);
  }

  factory UpdateInfo.updateAvailable({
    required String currentVersion,
    required RemoteVersionInfo remoteInfo,
  }) {
    return UpdateInfo(
      isUpdateAvailable: true,
      remoteInfo: remoteInfo,
      currentVersion: currentVersion,
    );
  }

  factory UpdateInfo.error({
    required String currentVersion,
    required String message,
  }) {
    return UpdateInfo(
      isUpdateAvailable: false,
      currentVersion: currentVersion,
      errorMessage: message,
    );
  }
}

/// Version Service for checking app updates
class VersionService {
  VersionService._();

  static final VersionService instance = VersionService._();

  /// Base URL for version.json - configurable for different environments
  /// In production, this should point to your deployed website
  /// Base URL for version.json - derived from AppConfig
  String get _defaultVersionUrl =>
      '${AppConfig.instance.apiBaseUrl}/version/latest';

  /// Timeout for version check requests (in seconds)
  static const int _timeoutSeconds = 10;

  /// The current local version from app constants
  String get localVersion => AppConstants.appVersion;

  /// Check for updates by fetching version.json from remote
  ///
  /// [customUrl] - Optional custom URL for version.json (useful for testing)
  Future<UpdateInfo> checkForUpdates({String? customUrl}) async {
    final String versionUrl = customUrl ?? _defaultVersionUrl;

    try {
      // Attempt to fetch version.json
      final response = await _fetchVersionJson(versionUrl);

      if (response == null) {
        return UpdateInfo.error(
          currentVersion: localVersion,
          message: 'Unable to check for updates. No internet connection.',
        );
      }

      final remoteInfo = RemoteVersionInfo.fromJson(response);

      // Compare versions
      final isUpdateAvailable = _isNewerVersion(
        remoteVersion: remoteInfo.version,
        currentVersion: localVersion,
      );

      if (isUpdateAvailable) {
        return UpdateInfo.updateAvailable(
          currentVersion: localVersion,
          remoteInfo: remoteInfo,
        );
      }

      return UpdateInfo.noUpdate(currentVersion: localVersion);
    } catch (e) {
      // Log error in debug mode
      debugPrint('Version check failed: $e');
      return UpdateInfo.error(
        currentVersion: localVersion,
        message: 'Failed to check for updates: ${e.toString()}',
      );
    }
  }

  /// Fetch version.json from the given URL
  Future<Map<String, dynamic>?> _fetchVersionJson(String url) async {
    try {
      // Using Uri.parse for proper URL handling
      final uri = Uri.parse(url);

      // Use http package to fetch the version.json
      // Note: In production, you might want to add the http package to pubspec.yaml
      // For now, we'll use a simple implementation that can be extended
      final client = HttpClient();
      client.connectionTimeout = Duration(seconds: _timeoutSeconds);

      final request = await client.getUrl(uri);
      final response = await request.close();

      if (response.statusCode == 200) {
        final responseBody = await response.transform(utf8.decoder).join();
        return json.decode(responseBody) as Map<String, dynamic>;
      }

      return null;
    } catch (e) {
      debugPrint('Failed to fetch version.json: $e');
      return null;
    }
  }

  /// Compare two version strings and determine if remote is newer
  ///
  /// Returns true if remoteVersion is newer than currentVersion
  bool _isNewerVersion({
    required String remoteVersion,
    required String currentVersion,
  }) {
    final remote = _parseVersion(remoteVersion);
    final current = _parseVersion(currentVersion);

    // Compare major version
    if (remote.major > current.major) return true;
    if (remote.major < current.major) return false;

    // Compare minor version
    if (remote.minor > current.minor) return true;
    if (remote.minor < current.minor) return false;

    // Compare patch version
    if (remote.patch > current.patch) return true;
    if (remote.patch < current.patch) return false;

    // Versions are equal
    return false;
  }

  /// Parse version string into components
  _VersionParts _parseVersion(String version) {
    // Remove 'v' prefix if present
    final cleanVersion =
        version.startsWith('v') ? version.substring(1) : version;

    final parts = cleanVersion.split('.');
    final major = parts.isNotEmpty ? int.tryParse(parts[0]) ?? 0 : 0;
    final minor = parts.length > 1 ? int.tryParse(parts[1]) ?? 0 : 0;
    final patch = parts.length > 2 ? int.tryParse(parts[2]) ?? 0 : 0;

    return _VersionParts(major: major, minor: minor, patch: patch);
  }
}

/// Helper class for version parsing
class _VersionParts {
  final int major;
  final int minor;
  final int patch;

  const _VersionParts({
    required this.major,
    required this.minor,
    required this.patch,
  });
}
