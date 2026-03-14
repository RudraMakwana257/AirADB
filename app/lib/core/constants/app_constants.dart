class AppConstants {
  AppConstants._();

  /// The default TCP/IP port used for wireless ADB connections
  static const int adbTcpPort = 5555;

  /// The ADB executable name
  static const String adbExecutable = 'adb';

  /// Command to check ADB installation and version
  static const String cmdAdbVersion = 'version';

  /// Command to list all connected ADB devices
  static const String cmdAdbDevices = 'devices';

  /// Command template to enable TCP/IP mode on a specific port
  static const String cmdAdbTcpip = 'tcpip';

  /// Command template to get IP address from wlan0 interface
  static const String cmdAdbIpAddrWlan0 = 'ip addr show wlan0';

  /// Command template to get IP address from wlan0 using ifconfig (fallback)
  static const String cmdAdbIfconfigWlan0 = 'ifconfig wlan0';

  /// Command template to get IP address from rndis0 (hotspot interface fallback)
  static const String cmdAdbIpAddrRndis0 = 'ip addr show rndis0';

  /// Command template to get IP address from ap0 (hotspot interface fallback)
  static const String cmdAdbIpAddrAp0 = 'ip addr show ap0';

  /// Command template to connect to device via IP
  static const String cmdAdbConnect = 'connect';

  /// Timeout for ADB version check command
  static const int adbVersionCheckTimeout = 5000;

  /// Timeout for device detection polling
  static const int devicePollingInterval = 2000;

  /// Timeout for TCP/IP mode activation
  static const int tcpIpActivationTimeout = 10000;

  /// Timeout for IP address detection
  static const int ipDetectionTimeout = 15000;

  /// Timeout for wireless connection
  static const int wirelessConnectionTimeout = 30000;

  /// Timeout for connection verification
  static const int verificationTimeout = 10000;

  /// Maximum retries for IP address detection
  static const int maxIpDetectionRetries = 3;

  /// Application title
  static const String appTitle = 'AirADB';

  /// Application subtitle
  static const String appSubtitle = 'Wireless ADB Debugging Automation';

  /// Application version
  static const String appVersion = '1.0.0';

  /// Build number
  static const String buildNumber = '1';

  /// Build date (ISO 8601 format)
  static const String buildDate = '2026-03-14';

  /// Window title with version
  static const String windowTitle = 'AirADB - v$appVersion';

  /// Copyright text
  static const String copyright = '© 2026 AirADB. All rights reserved.';

  /// Status: Initial idle state
  static const String statusIdle = 'Ready to connect';

  /// Status: Checking ADB installation
  static const String statusCheckingAdb = 'Checking ADB installation...';

  /// Status: Detecting USB device
  static const String statusDetectingDevice = 'Detecting USB device...';

  /// Status: Enabling TCP/IP mode
  static const String statusActivatingTcpIp = 'Enabling TCP/IP mode...';

  /// Status: Detecting device IP address
  static const String statusDetectingIp = 'Detecting device IP address...';

  /// Status: Establishing wireless connection
  static const String statusConnecting = 'Establishing wireless connection...';

  /// Status: Verifying connection
  static const String statusVerifying = 'Verifying connection...';

  /// Status: Successfully connected
  static const String statusConnected = 'Connected successfully!';

  /// Status: Not connected
  static const String statusNotConnected = 'Not connected';

  /// Connect button label
  static const String btnConnect = 'Enable Wireless';

  /// Disconnect button label
  static const String btnDisconnect = 'Disconnect';

  /// Refresh button label
  static const String btnRefresh = 'Refresh';

  /// Error: ADB not found
  static const String errorAdbNotFound =
      'ADB not found. Please install Android SDK Platform Tools and ensure '
      'it is in your system PATH.';

  /// Error: ADB version check failed
  static const String errorAdbVersionCheck =
      'Unable to verify ADB version. Please ensure ADB is properly installed.';

  /// Error: No USB device connected
  static const String errorNoUsbDevice =
      'No USB device found. Please connect your Android device via USB and '
      'ensure USB Debugging is enabled in Developer Options.';

  /// Error: Device unauthorized
  static const String errorDeviceUnauthorized =
      'Device found but not authorized. Please accept the USB debugging '
      'prompt on your phone.';

  /// Error: Device offline
  static const String errorDeviceOffline =
      'Device is offline. Please reconnect the USB cable and try again.';

  /// Error: TCP/IP activation failed
  static const String errorTcpIpFailed =
      'Failed to enable TCP/IP mode. Please ensure your device is properly '
      'connected and try again.';

  /// Error: IP address detection failed
  static const String errorIpDetectionFailed =
      'Could not determine device IP address. Please ensure WiFi is enabled '
      'on your phone and you are connected to a network.';

  /// Error: Wireless connection failed
  static const String errorWirelessConnectionFailed =
      'Could not establish wireless connection. Please ensure both your '
      'computer and phone are on the same network.';

  /// Error: Connection verification failed
  static const String errorVerificationFailed =
      'Connection could not be verified. Please try again or check your '
      'network connection.';

  /// Error: Generic connection error
  static const String errorGenericConnection =
      'An error occurred during the connection process. Please try again.';

  /// Success: Connected message
  static const String successConnected =
      'Connected! You can now unplug the USB cable and debug wirelessly.';

  /// Success: ADB ready message
  static const String successAdbReady = 'ADB is ready';

  /// Success: Device detected message
  static const String successDeviceDetected = 'Device detected';

  /// Help text for enabling USB debugging
  static const String helpUsbDebugging =
      'To enable USB Debugging: Go to Settings > About Phone > Tap "Build '
      'Number" 7 times > Go to Developer Options > Enable USB Debugging';

  /// Help text for ADB installation
  static const String helpAdbInstallation =
      'To install ADB: Download Android SDK Platform Tools from '
      'https://developer.android.com/studio/releases/platform-tools';

  /// Primary network interface for WiFi
  static const String interfaceWlan0 = 'wlan0';

  /// Fallback interface for USB tethering/hotspot
  static const String interfaceRndis0 = 'rndis0';

  /// Fallback interface for Android hotspot
  static const String interfaceAp0 = 'ap0';

  /// List of interfaces to try for IP detection (in order of preference)
  static const List<String> ipDetectionInterfaces = [
    interfaceWlan0,
    interfaceRndis0,
    interfaceAp0,
  ];

  /// Regex pattern to extract IPv4 address from command output
  static const String ipv4RegexPattern =
      r'(\d{1,3}\.\d{1,3}\.\d{1,3}\.\d{1,3})';

  /// Regex pattern to match successful TCP/IP mode activation
  static const String tcpIpSuccessPattern =
      r'restarting in TCP mode port:\s*\d+';

  /// Regex pattern to match successful wireless connection
  static const String connectSuccessPattern = r'connected to';

  /// Regex pattern to match "already connected" message
  static const String alreadyConnectedPattern = r'already connected';

  /// Regex pattern to match device status in adb devices output
  static const String deviceStatusPattern = r'device$';

  /// Minimum window width
  static const double minWindowWidth = 480.0;

  /// Minimum window height
  static const double minWindowHeight = 600.0;

  /// Default window width
  static const double defaultWindowWidth = 900.0;

  /// Default window height
  static const double defaultWindowHeight = 650.0;

  /// Animation duration in milliseconds
  static const int animationDuration = 300;

  /// Log output maximum lines
  static const int maxLogLines = 100;
}
