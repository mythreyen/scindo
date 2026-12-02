<div align="center">

# Scindo 🎛️✨
### Luminous Per-App Audio Mixer for macOS

<p align="center">
  <img src="assets/scindo-banner.png" alt="Scindo - The Tactile Volume Dial for macOS" width="100%">
</p>

[![macOS 14.2+](https://img.shields.io/badge/macOS-14.2%2B%20(Sonoma)-black?style=flat-square&logo=apple)](https://www.apple.com/macos/sonoma/)
[![Swift 5.9](https://img.shields.io/badge/Swift-5.9-F05138?style=flat-square&logo=swift&logoColor=white)](https://swift.org)
[![CoreAudio](https://img.shields.io/badge/CoreAudio-Process%20Tap-007AFF?style=flat-square&logo=apple)](https://developer.apple.com/documentation/coreaudio)
[![License: MIT](https://img.shields.io/badge/License-MIT-green.svg?style=flat-square)](https://opensource.org/licenses/MIT)

<p align="center">
  <b>Scindo is an ultra-fluid per-app audio mixer for macOS Sonoma and later. Featuring a luminous Liquid Glass rotary dial, live VU meters, edge-docking physics, and system-wide hotkeys, Scindo leverages native CoreAudio Process Taps to seamlessly isolate and fine-tune app volumes and muting without touching master audio.</b>
</p>

</div>

---

## 🎬 Product Film

<div align="center">
  <video src="assets/scindo-product-film.mp4" width="100%" controls autoplay loop muted></video>
  <p><i>Experience Scindo in action — Full HD 60fps Apple-style product launch film with dynamic CoreAudio process taps and adaptive liquid glass aesthetics.</i></p>
</div>

---

## 📸 Real Build Showcase

<div align="center">
  <img src="assets/scindo-hero.png" alt="Scindo Free-Floating Rotary Dial on macOS Sonoma Desktop" width="100%">
  <p><i>Desktop Workspace: Free-floating rotary dial over active music playback with live VU metering and acoustic aura.</i></p>
</div>

<br>

<div align="center">
  <img src="assets/scindo-features-bento.png" alt="Scindo Screen Edge Docking, Corner Sweep, and Auto-Tucked Resting Bubble" width="100%">
  <p><i>Magnetic Screen Docking: 11-petal semi-circle edge arc, 8-petal corner sweep, and compact resting bubble on macOS Sonoma.</i></p>
</div>

<br>

<div align="center">
  <img src="assets/scindo-dial-detail.png" alt="Scindo Dynamic Palette Extraction: Spotify Emerald, Apple Music Coral, Arc Sunset, Discord Blurple" width="100%">
  <p><i>Dynamic Brand Palette Extraction: Real-time illumination matching Spotify, Apple Music, Arc, and Discord.</i></p>
</div>

<br>

<div align="center">
  <img src="assets/scindo-radial-menu.png" alt="Scindo Tactile Radial Switcher with Progressive Depth-of-Field Blur" width="65%">
  <p><i>Tactile Radial Switcher: Long-press gesture navigation blooming active audio streams with progressive focal depth.</i></p>
</div>

---

## ✨ Key Features

- **Dynamic Per-App Brand Colors**: Dial petals, acoustic aura, and volume arcs automatically illuminate with the signature brand color of whichever application is currently active (Spotify green, Apple Music coral, Arc, Discord, Chrome, etc.), with automatic Retina icon dominant color extraction for any third-party app.
- **Per-App Audio Isolation**: Monitor, adjust, and mute volumes of running macOS applications individually without modifying master system volume.
- **Luminous Liquid Glass Aesthetic**: Multi-layered chromatic refraction, vector caustics, and frosted depth blending organically into dynamic macOS wallpapers.
- **Real-Time Live VU Meters**: 4-bar reactive audio equalizers and acoustic aura glow providing instantaneous RMS and peak volume feedback per process.
- **C¹-Smooth Soft-Knee Saturation**: Built-in DSP limiter preventing harsh digital clipping and distortion when boosting volume up to 150%.
- **Zero-Permission Global Hotkeys**: Carbon hotkeys to summon the dial (`⌥ D`), open the full mixer (`⌥ M`), switch apps instantly (`⌥ →` / `⌥ ←`), or toggle mute (`⌥ ⇧ M`) without accessibility permission prompts.
- **Smart Magnetic Edge Docking**: Drag freely or snap to screen edges and corners with auto-tuck resting bubble physics.
- **Curved Radial App Selector**: Long-press or wheel-scroll the dial core to bloom a circular app switcher with progressive depth-of-field blur.
- **Full App Mixer Console**: Expand the dial into a multi-track mixing console with live volume sliders, mute controls, and VU equalizers tinted in each app's signature brand hue.

<div align="center">
  <img src="assets/scindo-settings.png" alt="Scindo Native macOS Preferences Window & Appearance Customization" width="85%">
  <p><i>Native macOS Preferences Window: Real-time visualizer canvas, dynamic palette settings, and dark glass vibrancy.</i></p>
</div>

---

## 🛠️ Requirements

- **macOS 14.2 (Sonoma)** or newer (required for CoreAudio `AudioHardwareCreateProcessTap`)
- **Xcode 15.2+** with Command Line Tools
- **[XcodeGen](https://github.com/yonaskolb/XcodeGen)** (`brew install xcodegen`)

---

## 🚀 Quick Start

### Automated Build & Run
Run the included build script to generate the Xcode project, compile, apply entitlements, and launch:

```bash
./build_and_run.sh
```

### Manual Build Steps
1. **Generate the Xcode Project**:
   ```bash
   xcodegen generate
   ```

2. **Build the Application**:
   ```bash
   DEVELOPER_DIR="/Applications/Xcode.app/Contents/Developer" \
   xcodebuild -project VolumeDialApp.xcodeproj \
              -scheme VolumeDialApp \
              -configuration Debug \
              -derivedDataPath ./build \
              build
   ```

3. **Sign with CoreAudio Entitlements**:
   ```bash
   codesign --force --deep --sign - \
            --entitlements Config/VolumeDialApp.entitlements \
            ./build/Build/Products/Debug/VolumeDialApp.app
   ```

4. **Launch**:
   ```bash
   open ./build/Build/Products/Debug/VolumeDialApp.app
   ```

---

## 🎮 Controls & Shortcuts

| Action | Shortcut / Gesture | Description |
| :--- | :--- | :--- |
| **Adjust Volume** | Wheel Scroll / Ring Drag | Adjust volume for the selected app (up to 150% with soft limiter) |
| **Cycle Apps** | Tap Center Disc | Step through running audio apps |
| **Curved App Selector** | Long Press Center Disc | Bloom radial selector to immediately switch active app |
| **Move / Dock Dial** | Drag Disc | Move dial or snap magnetically to screen edges/corners |
| **Toggle Dial** | `⌥ D` / Menu Bar | Hide or unhide the floating dial anywhere on macOS |
| **Toggle Mixer Console** | `⌥ M` / Menu Bar | Expand multi-track volume mixing console |
| **Toggle App Mute** | `⌥ ⇧ M` / Context Menu | Toggle mute on currently selected app |
| **Volume Up (+5%)** | `⌥ ↑` | Increment active application volume |
| **Volume Down (-5%)**| `⌥ ↓` | Decrement active application volume |
| **Preferences Palette**| Menu Bar → Settings (`⌘ ,`) | Configure themes, global hotkeys, and appearance |

---

## 🏗️ Architecture

```
MacVolumeDialSwift/
├── Config/
│   ├── Info.plist                        # macOS app configuration & bundle metadata
│   └── VolumeDialApp.entitlements        # CoreAudio process tap entitlements
├── Sources/
│   ├── App/
│   │   ├── AppDelegate.swift             # App lifecycle, menu bar extra, panel mounting
│   │   ├── GlobalHotKeyManager.swift     # Carbon system-wide hotkey bindings
│   │   └── SnapshotGenerator.swift       # Native screenshot & showcase renderer
│   ├── CoreAudioEngine/
│   │   ├── AudioVolumeController.swift   # Process Tap engine, DSP limiter, live VU RMS
│   │   ├── AudioPersistenceManager.swift # Auto-pruning volume state persistence
│   │   ├── RunningAppsMonitor.swift      # Async app discovery & icon cache
│   │   └── AppSettings.swift             # App preferences and settings store
│   └── Windowing/
│       └── FloatingDialPanel.swift       # Always-on-top, non-activating floating NSPanel
├── Frontend/
│   ├── DialView.swift                    # Rotary dial, petal animations, live VU aura
│   ├── RootView.swift                    # Dial & mixer card coordinator, Live VU bars
│   ├── DockController.swift              # Snapping physics, screen geometry, bubble mode
│   ├── Models.swift                      # Observable model bridging CoreAudio to SwiftUI
│   ├── SettingsView.swift                # Settings & keyboard shortcuts palette
│   ├── SettingsWindowController.swift    # Preferences window lifecycle
│   └── Glass.swift                       # Liquid glass shader and depth modifiers
├── assets/
│   ├── scindo-hero.png                   # Hero banner: Liquid Glass Dial Trio Showcase
│   ├── scindo-features-bento.png         # Capabilities Bento: Brand Colors, Radial, Engine & Docking
│   ├── scindo-dial-detail.png            # Macro detail: Adaptive Spotify vs Apple Music brand signatures
│   ├── scindo-settings.png               # Native Preferences palette & Appearance controls
│   └── scindo-radial-menu.png            # Curved radial application selector with optical depth
├── project.yml                           # XcodeGen project specification
└── build_and_run.sh                      # One-click build, sign, and launch script
```

---

## 📄 License

MIT License. See [LICENSE](LICENSE) for details.
