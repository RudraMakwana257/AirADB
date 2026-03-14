# AirADB Installation & Setup Guide

Welcome to **AirADB**! This guide will walk you through everything you need to set up and run AirADB on your Windows PC for seamless wireless Android debugging.

---

## 💻 System Requirements

Before you begin, ensure your system meets these minimum requirements:

- **OS**: Windows 10 (64-bit) or Windows 11.
- **Android Device**: Android 7.0 (Nougat) or higher.
- **Connection**: PC and Android device must be on the same network (Home WiFi or Mobile Hotspot).

---

## 🛠️ Software Prerequisites

To use AirADB, you need a few essential tools installed on your PC.

### 1. Android SDK Platform-Tools (ADB)

ADB (Android Debug Bridge) is the core engine that allows AirADB to communicate with your phone.

- **Download**: [Official Platform-Tools for Windows](https://developer.android.com/studio/releases/platform-tools)
- **Instructions**: Extract the downloaded ZIP file and add the folder path to your system's "Environment Variables" (PATH).

### 2. Universal ADB Drivers

These drivers allow Windows to recognize your Android device via USB.

- **Download**: [Google USB Driver](https://developer.android.com/studio/run/win-usb) or [Universal ADB Drivers](https://adb.clockworkmod.com/)
- **Instructions**: Run the installer and follow the on-screen prompts.

---

## 🚀 Step-by-Step Installation

### Step 1: Download & Extract AirADB

1. Download the latest `AirADB_Installer.msix` from the [Releases](https://github.com/RudraMakwana257/AirADB/releases) page.
2. Run the installer and follow the prompts to install the application.

### Step 2: Prepare Your Android Device

1. Go to **Settings > About Phone**.
2. Tap **Build Number** 7 times until you see "You are now a developer!"
3. Go back to **Settings > System > Developer Options**.
4. Enable **USB Debugging**.

### Step 3: Launch AirADB

1. Connect your Android device to your PC via USB cable.
2. Open the **AirADB** application from your Start Menu.
3. If prompted on your phone, check **"Always allow from this computer"** and tap **OK**.

### Step 4: Enable Wireless Debugging

1. In AirADB, click the **"Enable Wireless"** button.
2. Once the status turns green and says "Connected!", you can safely unplug your USB cable.
3. Your device is now ready for wireless debugging in VS Code, Android Studio, or any other IDE!

---

## 🔍 Troubleshooting Common Issues

| Error Message              | Possible Cause                       | Solution                                                                                        |
| :------------------------- | :----------------------------------- | :---------------------------------------------------------------------------------------------- |
| **"ADB not found"**        | ADB is not installed or not in PATH. | Ensure Platform-Tools are installed and added to your System Environment Variables.             |
| **"No USB device found"**  | USB cable issue or drivers missing.  | Try a different USB cable/port or reinstall the ADB Drivers.                                    |
| **"Device unauthorized"**  | Debugging prompt wasn't accepted.    | Check your phone's screen and tap "Allow" for the USB debugging prompt.                         |
| **"Connection timed out"** | Network isolation or Firewall.       | Ensure both devices are on the same WiFi/Hotspot. Check if your firewall is blocking port 5555. |

---

## ✉️ Support

If you encounter any other issues or have suggestions for improvement, please feel free to reach out.

- **Developer**: Rudra Makwana
- **Email**: [rudramakwana.dev@gmail.com](mailto:rudramakwana.dev@gmail.com)

---

_© 2026 AirADB. Simplifying development workflows._
