# DoList Manager

<p align="center">
  <img src="DoList Manager/Assets.xcassets/AppIcon.appiconset/mac_512_2x.png" width="150" alt="DoList Manager Logo">
</p>

A lightweight, highly polished, iOS 18-inspired macOS menu bar application designed to seamlessly manage your tasks and notebooks without cluttering your dock. Built fully with Swift, SwiftUI, and SwiftData.

## ✨ Features

- **Menu Bar Exclusive:** Completely borderless, floating UI (`NSPanel`) that operates entirely out of the macOS status bar (`.accessory` activation policy).
- **Live Drag & Drop:** Custom SwiftUI `DropDelegate` implementation that provides ultra-smooth, Apple-native `.spring` animations. Watch your lists effortlessly shuffle out of the way *before* you even drop the task.
- **Translucent Aesthetics:** Beautiful frosted glass UI utilizing `.thinMaterial` backgrounds and modern rounded squircles.
- **SwiftData Persistence:** Robust local storage that instantly saves your lists, notes, and task order states between reboots using Apple's latest `@Model` macro framework.
- **Launch at Login:** Native macOS integration via `SMAppService` allows the app to silently auto-start with your computer.
- **Multi-Space Aware:** Intelligently tracks `NSWorkspace` notifications to cleanly dismiss itself when swiping across full-screen apps and desktop spaces.

## 🚀 Getting Started

### Prerequisites
- macOS 14.0 (Sonoma) or newer.
- Xcode 15 or newer (for building the source).

### Installation (Building from Source)
1. Clone the repository:
   ```bash
   git clone https://github.com/naveenrenati/DoList-Manager.git
   ```
2. Open `DoList Manager.xcodeproj` in Xcode.
3. Select your Mac as the build target.
4. Hit **Run** (`Cmd + R`).

*Note: You can permanently install the app by clicking `Product > Archive` in Xcode and exporting the `.app` bundle to your Applications folder.*

## 🛠 Tech Stack
- **Swift 5+**
- **SwiftUI**
- **SwiftData**
- **AppKit** (For custom `NSStatusItem` and `NSPanel` bridging)

## 🤝 Contributing
Contributions, issues, and feature requests are always welcome! Feel free to check the [issues page](../../issues).

## 📝 License
This project is licensed under the MIT License - see the [LICENSE](LICENSE) file for details.

---
*Developed with ♥ by [Naveen Renati](https://github.com/naveenrenati)*
