import 'dart:async';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:window_manager/window_manager.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'core/config/app_config.dart';
import 'core/constants/app_constants.dart';
import 'core/services/logger_service.dart';
import 'core/services/version_service.dart';
import 'core/services/window_service.dart';

import 'data/repositories/device_repository_impl.dart';
import 'presentation/providers/connection_provider.dart';
import 'presentation/screens/dashboard_screen.dart';
import 'presentation/theme/app_theme.dart';
import 'presentation/widgets/common/update_dialog.dart';

Future<void> _checkForUpdates() async {
  await Future.delayed(const Duration(seconds: 3));

  final updateInfo = await VersionService.instance.checkForUpdates();

  if (updateInfo.isUpdateAvailable && updateInfo.remoteInfo != null) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (AirADBDevApp.navigatorKey.currentContext != null) {
        UpdateDialog.show(
          context: AirADBDevApp.navigatorKey.currentContext!,
          updateInfo: updateInfo,
        );
      }
    });
  }
}

void main() async {
  const String envString = String.fromEnvironment(
    'ENVIRONMENT',
    defaultValue: 'production',
  );
  final AppEnvironment env = AppEnvironment.values.firstWhere(
    (e) => e.name == envString,
    orElse: () => AppEnvironment.production,
  );
  AppConfig.initialize(env);

  final logger = LoggerService.instance;
  await logger.initialize();

  if (AppConfig.instance.isProduction) {
    await logger.setLevel(LogLevel.warning);
  } else {
    await logger.setLevel(LogLevel.debug);
  }

  runZonedGuarded<Future<void>>(
    () async {
      WidgetsFlutterBinding.ensureInitialized();
      await windowManager.ensureInitialized();

      await WindowService.instance.restoreWindowState();

      const windowOptions = WindowOptions(
        minimumSize: Size(800, 600),
        backgroundColor: AppColors.primaryBackground,
        skipTaskbar: false,
        titleBarStyle: TitleBarStyle.hidden,
        title: AppConstants.windowTitle,
      );

      await windowManager.waitUntilReadyToShow(windowOptions, () async {
        await windowManager.setPreventClose(true);
        await windowManager.show();
        await windowManager.focus();
      });

      windowManager.addListener(_WindowStateListener());
      runApp(const AirADBDevApp());
      _checkForUpdates();
    },
    (Object error, StackTrace stackTrace) {
      _handleError(error, stackTrace, 'Uncaught Async Error', logger);
    },
  );

  FlutterError.onError = (FlutterErrorDetails details) {
    _handleError(
      details.exception,
      details.stack ?? StackTrace.current,
      'Flutter Error',
      logger,
    );
  };
}

class _WindowStateListener extends WindowListener {
  bool _isClosing = false;

  @override
  void onWindowClose() async {
    if (_isClosing) return;
    _isClosing = true;

    try {
      final prefs = await SharedPreferences.getInstance();
      final autoDisconnect = prefs.getBool('auto_disconnect_on_close') ?? false;

      if (autoDisconnect) {
        final context = AirADBDevApp.navigatorKey.currentContext;
        if (context != null && context.mounted) {
          final provider = Provider.of<ConnectionProvider>(
            context,
            listen: false,
          );
          if (provider.isWirelessConnected) {
            await provider.disconnectWireless();
            await Future.delayed(const Duration(milliseconds: 300));
          }
        }
      }
    } catch (_) {}

    await windowManager.destroy();
  }

  @override
  void onWindowResize() {
    WindowService.instance.saveWindowState();
  }

  @override
  void onWindowMove() {
    WindowService.instance.saveWindowState();
  }
}

void _handleError(
  Object error,
  StackTrace stackTrace,
  String source,
  LoggerService logger,
) {
  final timestamp = DateTime.now().toIso8601String();
  final errorMessage = '[$timestamp] $source: $error\n$stackTrace';

  logger.error('Error in $source: $error', stackTrace: stackTrace.toString());
  stderr.writeln(errorMessage);
}

class AirADBDevApp extends StatelessWidget {
  const AirADBDevApp({super.key});

  static final GlobalKey<NavigatorState> navigatorKey =
      GlobalKey<NavigatorState>();

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) =>
          ConnectionProvider(repository: DeviceRepositoryImpl())..initialize(),
      child: MaterialApp(
        navigatorKey: navigatorKey,
        title: AppConstants.appTitle,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.darkTheme,
        home: const DashboardScreen(),
      ),
    );
  }
}
