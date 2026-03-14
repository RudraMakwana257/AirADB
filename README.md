# AirADB — Wireless ADB Debugging Automated

**AirADB** is a free, open-source Windows desktop application that automates wireless Android debugging in one click. No terminal. No commands. No hassle.

![AirADB Banner](images/banner.png)

## ✨ Key Features

- **One-Click Connection** — Automates `adb tcpip` + `adb connect` + verification
- **Hotspot Support** — Detects device IP on mobile hotspots, not just router WiFi
- **Works on Android 7.0+** — Not limited to Android 11+ like Studio's built-in WiFi debug
- **Standalone** — No Android Studio required, works with any IDE
- **Plain-English Feedback** — Real-time status with helpful error messages for beginners

## 🚀 Quick Start

1. **Prerequisites** — Install [Android SDK Platform Tools](https://developer.android.com/studio/releases/platform-tools) and ensure `adb` is in your PATH
2. **Download** — Grab the latest `.msix` from [Releases](https://github.com/RudraMakwana257/AirADB/releases)
3. **Connect** — Plug in your Android device via USB with USB Debugging enabled
4. **Click "Enable Wireless"** — Done. Unplug the cable.

## 🛠️ Build from Source

```powershell
# Prerequisites: Flutter 3.x with Windows desktop enabled
flutter config --enable-windows-desktop

git clone https://github.com/RudraMakwana257/AirADB.git
cd airadb/app
flutter pub get
flutter run -d windows

# Release build
flutter build windows --release
```

## 📂 Repository Structure

```
airadb/
├── app/          → Flutter Desktop source code (Windows)
├── docs/         → Technical spec, installation guide, legal docs
└── images/       → Project assets and banner
```

## 📖 Documentation

| Doc                                              | Description                               |
| ------------------------------------------------ | ----------------------------------------- |
| [Installation Guide](docs/INSTALLATION_GUIDE.md) | For end-users — setup and troubleshooting |
| [Privacy Policy](docs/PRIVACY_POLICY.md)         | Zero data collection — all local          |
| [Contributing Guide](docs/CONTRIBUTING.md)       | How to contribute code or report bugs     |
| [Code of Conduct](docs/CODE_OF_CONDUCT.md)       | Community standards and behavior          |
| [Security Policy](docs/SECURITY.md)              | Reporting vulnerabilities                 |

## 🤝 Contributing

All contributions are welcome! Please read [CONTRIBUTING.md](CONTRIBUTING.md) first.

- 🐛 [Report a Bug](.github/ISSUE_TEMPLATE/bug_report.md)
- 💡 [Request a Feature](.github/ISSUE_TEMPLATE/feature_request.md)
- 💬 [Start a Discussion](https://github.com/RudraMakwana257/AirADB/discussions)

## ⚖️ License

MIT License — see [LICENSE](LICENSE) for details.

---

**Built with ❤️ using Flutter Desktop**
_© 2026 Rudra Makwana — [rudramakwana.dev@gmail.com](mailto:rudramakwana.dev@gmail.com)_
