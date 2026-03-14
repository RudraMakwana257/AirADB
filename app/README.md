# AirADB 🚀

**AirADB** is a Windows desktop application built with Flutter that automates the Android wireless ADB connection flow into a single button press.

## Features ✨

- **One-Click Connection**: Automates USB detection, TCP/IP activation, and wireless connection.
- **Visual Progress**: Real-time step-by-step progress indicator for every stage of the connection flow.
- **Window Persistence**: Remembers your window size and position across sessions.
- **Hotspot Support**: Intelligent IP detection that works even across mobile hotspots.
- **Smart Feedback**: Clear instructions on when it's safe to unplug your USB cable.
- **Clean Architecture**: Built with a robust, maintainable codebase.

## Why AirADB? 🤔

Setting up wireless ADB manually involves multiple terminal commands and manual IP parsing. AirADB reduces a 5-minute task to under 10 seconds.

## Installation & Downloads 📦

You can download the latest version of AirADB from the **[Releases](https://github.com/yourusername/AirADB/releases)** page. We provide two formats:

1.  **Portable Zip**: Just download, extract, and run `AirADB.exe`. No installation required!
2.  **MSIX Installer**: A professional Windows installer that adds AirADB to your Start menu and handles updates.

## Getting Started 🛠️

1. Ensure you have the **Android SDK Platform Tools (ADB)** installed.
2. Connect your Android device via USB.
3. Enable **USB Debugging** on your device.
4. Launch AirADB and click **Connect Wirelessly**.
5. Once connected, unplug your USB cable and enjoy wireless debugging!

## Technical Stack 💻

- **Framework**: Flutter Desktop
- **Language**: Dart
- **Pattern**: Clean Architecture (Data, Domain, Presentation)
- **State Management**: Provider
