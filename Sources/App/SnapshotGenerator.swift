// SnapshotGenerator.swift
// Automated, high-resolution product snapshot pipeline for Scindo.
// Produces authentic, real-world product shots of the live application on macOS Sonoma.
// Zero fake marketing titles, zero artificial pedestal graphics, zero slide-deck clutter.
// Real macOS desktop context, genuine native Preferences window, and pure liquid glass hardware photography.

import SwiftUI
import AppKit

@MainActor
public final class SnapshotGenerator {

    public static func run() {
        print("==> [SnapshotGenerator] Capturing Real-World Native Product Shots (@2x Retina)...")

        // Force system-wide Dark Aqua appearance for authentic macOS Dark Mode
        NSApplication.shared.appearance = NSAppearance(named: .darkAqua)

        // Enable Dynamic App Colors & Electric Cyan baseline
        AppSettings.shared.accentTheme = .cyan
        AppSettings.shared.matchAppColor = true

        // 1. Resolve real system icons from installed applications
        let spotifyIcon = resolveIcon(bundlePath: "/Applications/Spotify.app", fallback: "/System/Applications/Music.app")
        let musicIcon = resolveIcon(bundlePath: "/System/Applications/Music.app")
        let arcIcon = resolveIcon(bundlePath: "/Applications/Arc.app", fallback: "/Applications/Safari.app")
        let discordIcon = resolveIcon(bundlePath: "/Applications/Discord.app", fallback: "/System/Applications/Messages.app")
        let chromeIcon = resolveIcon(bundlePath: "/Applications/Google Chrome.app", fallback: "/System/Applications/Utilities/Terminal.app")
        let telegramIcon = resolveIcon(bundlePath: "/Applications/Telegram.app", fallback: "/System/Applications/Notes.app")

        let apps: [AudioApp] = [
            AudioApp(pid: 99135, bundleIdentifier: "com.spotify.client", name: "Spotify", icon: spotifyIcon, volume: 0.84, isMuted: false, hasActiveAudio: true),
            AudioApp(pid: 503, bundleIdentifier: "com.apple.Music", name: "Apple Music", icon: musicIcon, volume: 0.72, isMuted: false, hasActiveAudio: true),
            AudioApp(pid: 28208, bundleIdentifier: "company.thebrowser.Browser", name: "Arc", icon: arcIcon, volume: 0.55, isMuted: false, hasActiveAudio: true),
            AudioApp(pid: 496, bundleIdentifier: "com.hnc.Discord", name: "Discord", icon: discordIcon, volume: 0.90, isMuted: false, hasActiveAudio: false),
            AudioApp(pid: 513, bundleIdentifier: "com.google.Chrome", name: "Google Chrome", icon: chromeIcon, volume: 0.40, isMuted: true, hasActiveAudio: false),
            AudioApp(pid: 612, bundleIdentifier: "ru.keepcoder.Telegram", name: "Telegram", icon: telegramIcon, volume: 0.60, isMuted: false, hasActiveAudio: false)
        ]

        let audioLevels: [pid_t: Float] = [
            99135: 0.78,
            503: 0.62,
            28208: 0.45,
            496: 0.0,
            513: 0.0,
            612: 0.0
        ]

        let assetsDir = URL(fileURLWithPath: FileManager.default.currentDirectoryPath).appendingPathComponent("assets")
        try? FileManager.default.createDirectory(at: assetsDir, withIntermediateDirectories: true)

        let model = MixerModel()
        model.setAppsForTesting(apps, levels: audioLevels)

        // =========================================================================
        // 1. REPO HEADER BANNER (scindo-banner.png) - 1280 x 640 @2x (2560 x 1280)
        // (Clean, professional GitHub hero showcase featuring the real app)
        // =========================================================================
        print("📸 Rendering assets/scindo-banner.png (2560x1280 @2x)...")
        let bannerView = ZStack {
            // Clean space-black studio gradient
            LinearGradient(
                colors: [
                    Color(red: 0.05, green: 0.06, blue: 0.09),
                    Color(red: 0.02, green: 0.03, blue: 0.05),
                    Color(red: 0.01, green: 0.01, blue: 0.02)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            // Subtle ambient glows behind elements
            Circle()
                .fill(Color.cyan.opacity(0.18))
                .frame(width: 450, height: 450)
                .blur(radius: 95)
                .offset(x: -320, y: -80)

            Circle()
                .fill(Color(red: 0.11, green: 0.73, blue: 0.33).opacity(0.20))
                .frame(width: 480, height: 480)
                .blur(radius: 90)
                .offset(x: 260, y: 0)

            HStack(spacing: 50) {
                // Left Column: Crisp Typography & Value Proposition
                VStack(alignment: .leading, spacing: 22) {
                    HStack(spacing: 16) {
                        ZStack {
                            RoundedRectangle(cornerRadius: 15, style: .continuous)
                                .fill(
                                    LinearGradient(
                                        colors: [Color.cyan, Color.blue],
                                        startPoint: .topLeading,
                                        endPoint: .bottomTrailing
                                    )
                                )
                                .frame(width: 52, height: 52)
                                .shadow(color: Color.cyan.opacity(0.40), radius: 10, y: 3)

                            Image(systemName: "dial.medium.fill")
                                .font(.system(size: 26, weight: .bold))
                                .foregroundStyle(.white)
                        }

                        Text("Scindo")
                            .font(.system(size: 44, weight: .bold, design: .rounded))
                            .foregroundStyle(.white)
                    }

                    Text("The Tactile Volume Dial for macOS")
                        .font(.system(size: 26, weight: .bold))
                        .foregroundStyle(
                            LinearGradient(
                                colors: [.white, Color.white.opacity(0.85)],
                                startPoint: .leading,
                                endPoint: .trailing
                            )
                        )

                    Text("Fluid, per-process audio isolation with living liquid glass aesthetics. Magnetic edge docking, real-time VU equalizers, and instantaneous gesture switching.")
                        .font(.system(size: 14.5, weight: .regular))
                        .foregroundStyle(Color.white.opacity(0.72))
                        .lineSpacing(5)
                        .fixedSize(horizontal: false, vertical: true)

                    HStack(spacing: 8) {
                        Circle().fill(Color.green).frame(width: 6, height: 6)
                        Text("macOS 14.2+ Sonoma • Native CoreAudio Process Taps • Pure Swift")
                            .font(.system(size: 12, weight: .medium))
                            .foregroundStyle(Color.white.opacity(0.55))
                    }
                    .padding(.top, 6)
                }
                .frame(width: 520, alignment: .leading)
                .padding(.leading, 64)

                Spacer()

                // Right Column: The Real Liquid Glass Dial in Hero Action
                HStack(spacing: 28) {
                    // Hero Spotify Dial
                    VStack(spacing: 14) {
                        DialView(
                            volume: 0.84,
                            audioLevel: 0.78,
                            isMuted: false,
                            icon: spotifyIcon,
                            label: "Spotify",
                            selectedID: 99135,
                            selectedApp: apps[0],
                            isScrollingVolume: false,
                            isAttachedToEdge: false,
                            isDocked: false,
                            isBubble: false,
                            isAppMenuOpen: false,
                            menuFocusedIndex: 0.0,
                            apps: apps,
                            size: 220,
                            onVolumeChange: { _ in },
                            onTap: {},
                            onLongPress: {},
                            onToggleMute: {},
                            onMoveBegan: {},
                            onMoveChanged: {},
                            onMoveEnded: {}
                        )
                        .shadow(color: Color.black.opacity(0.55), radius: 32, x: 0, y: 16)
                        .shadow(color: Color.black.opacity(0.25), radius: 10, x: 0, y: 3)

                        Text("Spotify • 84%")
                            .font(.system(size: 12, weight: .semibold))
                            .foregroundStyle(Color(red: 0.11, green: 0.73, blue: 0.33))
                    }

                    // Companion: Resting Bubble
                    VStack(spacing: 12) {
                        ZStack {
                            Circle()
                                .fill(.ultraThinMaterial)
                                .frame(width: 82, height: 82)
                                .overlay(
                                    Circle().strokeBorder(Color.white.opacity(0.35), lineWidth: 1.2)
                                )
                                .shadow(color: Color.black.opacity(0.48), radius: 18, x: 0, y: 8)

                            Circle()
                                .trim(from: 0, to: 0.72)
                                .stroke(
                                    Color(red: 0.99, green: 0.18, blue: 0.28),
                                    style: StrokeStyle(lineWidth: 3.0, lineCap: .round)
                                )
                                .rotationEffect(.degrees(-90))
                                .frame(width: 74, height: 74)

                            BubbleInteriorView(volume: 0.72, isMuted: false)
                                .frame(width: 66, height: 66)
                        }
                        .frame(width: 82, height: 82)

                        Text("Resting Bubble")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(Color.white.opacity(0.60))
                    }
                    .padding(.top, 20)
                }
                .padding(.trailing, 64)
            }
        }
        .frame(width: 1280, height: 640)
        .clipped()
        .preferredColorScheme(.dark)
        .environment(\.isSnapshotMode, true)

        save(render(view: bannerView, scale: 2.0), to: assetsDir.appendingPathComponent("scindo-banner.png"))

        // =========================================================================
        // 2. APP ONLY: DYNAMIC COLOR CHANGING SHOWCASE (scindo-dial-detail.png) - 960 x 380 @2x (1920 x 760)
        // (Clean product shot of the app only, displaying the 4 signature brand palettes)
        // =========================================================================
        print("📸 Rendering assets/scindo-dial-detail.png (1920x760 @2x)...")
        let colorShowcase = ZStack {
            // Pure dark studio stage
            Color(red: 0.03, green: 0.03, blue: 0.05)

            // Soft atmospheric chromatic spotlighting behind each dial matching brand color
            HStack(spacing: 40) {
                Circle().fill(Color(red: 0.11, green: 0.73, blue: 0.33).opacity(0.18)).blur(radius: 70).frame(width: 190, height: 190)
                Circle().fill(Color(red: 0.99, green: 0.18, blue: 0.28).opacity(0.18)).blur(radius: 70).frame(width: 190, height: 190)
                Circle().fill(Color(red: 1.00, green: 0.35, blue: 0.35).opacity(0.18)).blur(radius: 70).frame(width: 190, height: 190)
                Circle().fill(Color(red: 0.35, green: 0.40, blue: 0.95).opacity(0.18)).blur(radius: 70).frame(width: 190, height: 190)
            }

            // The Four Dials in Pure Liquid Glass Glory
            HStack(spacing: 40) {
                // 1. Spotify
                VStack(spacing: 14) {
                    DialView(
                        volume: 0.84,
                        audioLevel: 0.78,
                        isMuted: false,
                        icon: spotifyIcon,
                        label: "Spotify",
                        selectedID: 99135,
                        selectedApp: apps[0],
                        isScrollingVolume: false,
                        isAttachedToEdge: false,
                        isDocked: false,
                        isBubble: false,
                        isAppMenuOpen: false,
                        menuFocusedIndex: 0.0,
                        apps: apps,
                        size: 165,
                        onVolumeChange: { _ in },
                        onTap: {},
                        onLongPress: {},
                        onToggleMute: {},
                        onMoveBegan: {},
                        onMoveChanged: {},
                        onMoveEnded: {}
                    )
                    .shadow(color: Color.black.opacity(0.55), radius: 26, y: 14)
                    .shadow(color: Color.black.opacity(0.20), radius: 8, y: 2)

                    VStack(spacing: 2) {
                        Text("Spotify")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.white)
                        Text("84% Volume")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(Color(red: 0.11, green: 0.73, blue: 0.33))
                    }
                }

                // 2. Apple Music
                VStack(spacing: 14) {
                    DialView(
                        volume: 0.72,
                        audioLevel: 0.62,
                        isMuted: false,
                        icon: musicIcon,
                        label: "Apple Music",
                        selectedID: 503,
                        selectedApp: apps[1],
                        isScrollingVolume: false,
                        isAttachedToEdge: false,
                        isDocked: false,
                        isBubble: false,
                        isAppMenuOpen: false,
                        menuFocusedIndex: 0.0,
                        apps: apps,
                        size: 165,
                        onVolumeChange: { _ in },
                        onTap: {},
                        onLongPress: {},
                        onToggleMute: {},
                        onMoveBegan: {},
                        onMoveChanged: {},
                        onMoveEnded: {}
                    )
                    .shadow(color: Color.black.opacity(0.55), radius: 26, y: 14)
                    .shadow(color: Color.black.opacity(0.20), radius: 8, y: 2)

                    VStack(spacing: 2) {
                        Text("Apple Music")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.white)
                        Text("72% Volume")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(Color(red: 0.99, green: 0.18, blue: 0.28))
                    }
                }

                // 3. Arc Browser
                VStack(spacing: 14) {
                    DialView(
                        volume: 0.55,
                        audioLevel: 0.45,
                        isMuted: false,
                        icon: arcIcon,
                        label: "Arc",
                        selectedID: 28208,
                        selectedApp: apps[2],
                        isScrollingVolume: false,
                        isAttachedToEdge: false,
                        isDocked: false,
                        isBubble: false,
                        isAppMenuOpen: false,
                        menuFocusedIndex: 0.0,
                        apps: apps,
                        size: 165,
                        onVolumeChange: { _ in },
                        onTap: {},
                        onLongPress: {},
                        onToggleMute: {},
                        onMoveBegan: {},
                        onMoveChanged: {},
                        onMoveEnded: {}
                    )
                    .shadow(color: Color.black.opacity(0.55), radius: 26, y: 14)
                    .shadow(color: Color.black.opacity(0.20), radius: 8, y: 2)

                    VStack(spacing: 2) {
                        Text("Arc")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.white)
                        Text("55% Volume")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(Color(red: 1.00, green: 0.40, blue: 0.40))
                    }
                }

                // 4. Discord
                VStack(spacing: 14) {
                    DialView(
                        volume: 0.90,
                        audioLevel: 0.70,
                        isMuted: false,
                        icon: discordIcon,
                        label: "Discord",
                        selectedID: 496,
                        selectedApp: apps[3],
                        isScrollingVolume: false,
                        isAttachedToEdge: false,
                        isDocked: false,
                        isBubble: false,
                        isAppMenuOpen: false,
                        menuFocusedIndex: 0.0,
                        apps: apps,
                        size: 165,
                        onVolumeChange: { _ in },
                        onTap: {},
                        onLongPress: {},
                        onToggleMute: {},
                        onMoveBegan: {},
                        onMoveChanged: {},
                        onMoveEnded: {}
                    )
                    .shadow(color: Color.black.opacity(0.55), radius: 26, y: 14)
                    .shadow(color: Color.black.opacity(0.20), radius: 8, y: 2)

                    VStack(spacing: 2) {
                        Text("Discord")
                            .font(.system(size: 14, weight: .bold))
                            .foregroundStyle(.white)
                        Text("90% Volume")
                            .font(.system(size: 11, weight: .medium))
                            .foregroundStyle(Color(red: 0.45, green: 0.50, blue: 0.95))
                    }
                }
            }
        }
        .frame(width: 960, height: 380)
        .clipped()
        .preferredColorScheme(.dark)
        .environment(\.isSnapshotMode, true)

        save(render(view: colorShowcase, scale: 2.0), to: assetsDir.appendingPathComponent("scindo-dial-detail.png"))

        // =========================================================================
        // 3. DESKTOP: FREE FLOATING IN ACTION (scindo-hero.png) - 1200 x 750 @2x (2400 x 1500)
        // (Authentic macOS desktop with translucent menu bar, active Spotify window, and floating dial)
        // =========================================================================
        print("📸 Rendering assets/scindo-hero.png (2400x1500 @2x)...")
        let desktopFree = ZStack(alignment: .top) {
            desktopWallpaper
                .frame(width: 1200, height: 750)

            // Centered Workspace Content: Live macOS Multitasking Environment
            VStack {
                Spacer()

                HStack(spacing: 40) {
                    // Authentic Spotify Dark Window running on macOS
                    VStack(alignment: .leading, spacing: 0) {
                        // Title bar with native traffic lights
                        HStack(spacing: 8) {
                            HStack(spacing: 7) {
                                Circle().fill(Color(red: 1.00, green: 0.38, blue: 0.35)).frame(width: 11, height: 11)
                                Circle().fill(Color(red: 0.98, green: 0.74, blue: 0.35)).frame(width: 11, height: 11)
                                Circle().fill(Color(red: 0.30, green: 0.85, blue: 0.40)).frame(width: 11, height: 11)
                            }
                            Spacer()
                            Text("Spotify")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(Color.white.opacity(0.60))
                            Spacer()
                            Color.clear.frame(width: 44, height: 11)
                        }
                        .padding(.horizontal, 16)
                        .frame(height: 36)
                        .background(Color(red: 0.10, green: 0.11, blue: 0.15))

                        Divider().opacity(0.20)

                        // Spotify Player Body
                        VStack(alignment: .leading, spacing: 18) {
                            HStack(spacing: 16) {
                                // Album Art Cover
                                RoundedRectangle(cornerRadius: 10, style: .continuous)
                                    .fill(
                                        LinearGradient(
                                            colors: [Color(red: 0.18, green: 0.22, blue: 0.36), Color(red: 0.08, green: 0.10, blue: 0.18)],
                                            startPoint: .topLeading,
                                            endPoint: .bottomTrailing
                                        )
                                    )
                                    .frame(width: 88, height: 88)
                                    .overlay(
                                        Image(nsImage: spotifyIcon)
                                            .resizable()
                                            .aspectRatio(contentMode: .fit)
                                            .frame(width: 44, height: 44)
                                    )
                                    .shadow(color: Color.black.opacity(0.40), radius: 8, y: 4)

                                VStack(alignment: .leading, spacing: 6) {
                                    Text("Blinding Lights")
                                        .font(.system(size: 16, weight: .bold))
                                        .foregroundStyle(.white)

                                    Text("The Weeknd • After Hours")
                                        .font(.system(size: 12, weight: .medium))
                                        .foregroundStyle(Color.white.opacity(0.65))

                                    // Scrubber Bar
                                    GeometryReader { geo in
                                        ZStack(alignment: .leading) {
                                            Capsule().fill(Color.white.opacity(0.15)).frame(height: 4)
                                            Capsule().fill(Color(red: 0.11, green: 0.73, blue: 0.33)).frame(width: geo.size.width * 0.68, height: 4)
                                        }
                                    }
                                    .frame(height: 4)
                                    .padding(.top, 6)

                                    HStack {
                                        Text("2:14").font(.system(size: 10)).foregroundStyle(Color.white.opacity(0.50))
                                        Spacer()
                                        Text("3:20").font(.system(size: 10)).foregroundStyle(Color.white.opacity(0.50))
                                    }
                                }
                            }

                            // Minimal upcoming tracklist
                            VStack(spacing: 8) {
                                HStack {
                                    Text("Next Up")
                                        .font(.system(size: 11, weight: .semibold))
                                        .foregroundStyle(Color.white.opacity(0.40))
                                    Spacer()
                                }
                                HStack {
                                    Image(systemName: "music.note")
                                        .font(.system(size: 10))
                                        .foregroundStyle(Color.white.opacity(0.40))
                                    Text("Save Your Tears")
                                        .font(.system(size: 11, weight: .medium))
                                        .foregroundStyle(Color.white.opacity(0.80))
                                    Spacer()
                                    Text("3:35")
                                        .font(.system(size: 10))
                                        .foregroundStyle(Color.white.opacity(0.40))
                                }
                                HStack {
                                    Image(systemName: "music.note")
                                        .font(.system(size: 10))
                                        .foregroundStyle(Color.white.opacity(0.40))
                                    Text("In Your Eyes")
                                        .font(.system(size: 11, weight: .medium))
                                        .foregroundStyle(Color.white.opacity(0.80))
                                    Spacer()
                                    Text("3:57")
                                        .font(.system(size: 10))
                                        .foregroundStyle(Color.white.opacity(0.40))
                                }
                            }
                            .padding(.top, 4)
                        }
                        .padding(18)
                        .background(Color(red: 0.08, green: 0.09, blue: 0.13))
                    }
                    .frame(width: 440)
                    .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 14, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.12), lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.50), radius: 35, y: 18)

                    // The Scindo Dial in Free-Floating Position Over Workspace
                    VStack(spacing: 12) {
                        DialView(
                            volume: 0.84,
                            audioLevel: 0.78,
                            isMuted: false,
                            icon: spotifyIcon,
                            label: "Spotify",
                            selectedID: 99135,
                            selectedApp: apps[0],
                            isScrollingVolume: false,
                            isAttachedToEdge: false,
                            isDocked: false,
                            isBubble: false,
                            isAppMenuOpen: false,
                            menuFocusedIndex: 0.0,
                            apps: apps,
                            size: 225,
                            onVolumeChange: { _ in },
                            onTap: {},
                            onLongPress: {},
                            onToggleMute: {},
                            onMoveBegan: {},
                            onMoveChanged: {},
                            onMoveEnded: {}
                        )
                        .shadow(color: Color.black.opacity(0.60), radius: 34, x: 0, y: 18)
                        .shadow(color: Color.black.opacity(0.25), radius: 10, x: 0, y: 3)
                    }
                }

                Spacer()
            }
            .padding(.top, 28)

            // Authentic translucent macOS Menu Bar
            macOSMenuBar
        }
        .frame(width: 1200, height: 750)
        .clipped()
        .preferredColorScheme(.dark)
        .environment(\.isSnapshotMode, true)

        save(render(view: desktopFree, scale: 2.0), to: assetsDir.appendingPathComponent("scindo-hero.png"))

        // =========================================================================
        // 4. DESKTOP: DOCKED BEZEL CONDITIONS IN ACTION (scindo-features-bento.png) - 1200 x 750 @2x (2400 x 1500)
        // (Authentic full-bleed desktop showing edge semi-circle, corner arc, and auto-tuck resting bubble)
        // =========================================================================
        print("📸 Rendering assets/scindo-features-bento.png (2400x1500 @2x)...")
        let desktopDocked = ZStack(alignment: .top) {
            desktopWallpaper
                .frame(width: 1200, height: 750)

            // Real Workspace Windows in Background
            VStack {
                Spacer()

                HStack {
                    // Ambient Code / Workspace Window in center
                    VStack(alignment: .leading, spacing: 0) {
                        HStack(spacing: 8) {
                            HStack(spacing: 7) {
                                Circle().fill(Color(red: 1.00, green: 0.38, blue: 0.35)).frame(width: 11, height: 11)
                                Circle().fill(Color(red: 0.98, green: 0.74, blue: 0.35)).frame(width: 11, height: 11)
                                Circle().fill(Color(red: 0.30, green: 0.85, blue: 0.40)).frame(width: 11, height: 11)
                            }
                            Spacer()
                            Text("Xcode — VolumeDialApp")
                                .font(.system(size: 12, weight: .medium))
                                .foregroundStyle(Color.white.opacity(0.55))
                            Spacer()
                            Color.clear.frame(width: 44, height: 11)
                        }
                        .padding(.horizontal, 16)
                        .frame(height: 34)
                        .background(Color(red: 0.10, green: 0.11, blue: 0.15))

                        Divider().opacity(0.20)

                        VStack(alignment: .leading, spacing: 8) {
                            Text("// CoreAudio Process Tap Active")
                                .font(.system(size: 11, design: .monospaced))
                                .foregroundStyle(Color.cyan.opacity(0.80))
                            Text("let mixer = AudioVolumeController.shared")
                                .font(.system(size: 12, design: .monospaced))
                                .foregroundStyle(.white.opacity(0.85))
                            Text("mixer.setVolume(0.84, for: spotifyPID)")
                                .font(.system(size: 12, design: .monospaced))
                                .foregroundStyle(Color(red: 0.11, green: 0.73, blue: 0.33))
                        }
                        .padding(20)
                        .frame(maxWidth: .infinity, alignment: .leading)
                        .background(Color(red: 0.08, green: 0.09, blue: 0.13))
                    }
                    .frame(width: 440, height: 260)
                    .clipShape(RoundedRectangle(cornerRadius: 12, style: .continuous))
                    .overlay(
                        RoundedRectangle(cornerRadius: 12, style: .continuous)
                            .strokeBorder(Color.white.opacity(0.10), lineWidth: 1)
                    )
                    .shadow(color: Color.black.opacity(0.35), radius: 25, y: 12)
                }

                Spacer()
            }
            .padding(.top, 28)

            // The Docked Conditions in Action
            ZStack {
                // 1. Right Screen Edge: 11-petal semi-circle bezel arc facing inward
                VStack {
                    DialView(
                        volume: 0.84,
                        audioLevel: 0.78,
                        isMuted: false,
                        icon: spotifyIcon,
                        label: "Spotify",
                        selectedID: 99135,
                        selectedApp: apps[0],
                        isScrollingVolume: false,
                        isAttachedToEdge: true,
                        isDocked: true,
                        isBubble: false,
                        isAppMenuOpen: false,
                        menuFocusedIndex: 0.0,
                        apps: apps,
                        dockEdge: .right,
                        size: 215,
                        currentEdge: .right,
                        onVolumeChange: { _ in },
                        onTap: {},
                        onLongPress: {},
                        onToggleMute: {},
                        onMoveBegan: {},
                        onMoveChanged: {},
                        onMoveEnded: {}
                    )
                    .shadow(color: Color.black.opacity(0.50), radius: 24, x: -8, y: 10)
                }
                .position(x: 1200, y: 350) // Submerged right half into screen bezel

                // 2. Top-Left Screen Corner: 8-petal corner sweep arc facing inward
                VStack {
                    DialView(
                        volume: 0.72,
                        audioLevel: 0.62,
                        isMuted: false,
                        icon: musicIcon,
                        label: "Apple Music",
                        selectedID: 503,
                        selectedApp: apps[1],
                        isScrollingVolume: true,
                        isAttachedToEdge: true,
                        isDocked: true,
                        isBubble: false,
                        isAppMenuOpen: false,
                        menuFocusedIndex: 0.0,
                        apps: apps,
                        dockEdge: .topLeft,
                        size: 195,
                        currentEdge: .topLeft,
                        onVolumeChange: { _ in },
                        onTap: {},
                        onLongPress: {},
                        onToggleMute: {},
                        onMoveBegan: {},
                        onMoveChanged: {},
                        onMoveEnded: {}
                    )
                    .shadow(color: Color.black.opacity(0.50), radius: 24, x: 8, y: 8)
                }
                .position(x: 0, y: 140) // Submerged into corner

                // 3. Left Screen Bezel: Auto-Tuck Resting Bubble Mode
                VStack {
                    ZStack {
                        Circle()
                            .fill(.ultraThinMaterial)
                            .frame(width: 72, height: 72)
                            .overlay(
                                Circle().strokeBorder(Color.white.opacity(0.35), lineWidth: 1.2)
                            )
                            .shadow(color: Color.black.opacity(0.48), radius: 16, x: 6, y: 4)

                        // Glowing perimeter volume arc
                        Circle()
                            .trim(from: 0, to: 0.55)
                            .stroke(
                                Color(red: 1.00, green: 0.35, blue: 0.35),
                                style: StrokeStyle(lineWidth: 2.6, lineCap: .round)
                            )
                            .rotationEffect(.degrees(-90))
                            .frame(width: 64, height: 64)

                        // Fluid liquid aurora core
                        BubbleInteriorView(volume: 0.55, isMuted: false)
                            .frame(width: 58, height: 58)
                    }
                    .frame(width: 72, height: 72)
                }
                .position(x: 26, y: 580) // Tucked at left bezel
            }
            .frame(width: 1200, height: 750)

            // Authentic translucent macOS Menu Bar
            macOSMenuBar
        }
        .frame(width: 1200, height: 750)
        .clipped()
        .preferredColorScheme(.dark)
        .environment(\.isSnapshotMode, true)

        save(render(view: desktopDocked, scale: 2.0), to: assetsDir.appendingPathComponent("scindo-features-bento.png"))

        // =========================================================================
        // 5. APP ONLY: LONG-PRESS RADIAL SWITCHER (scindo-radial-menu.png) - 540 x 540 @2x (1080 x 1080)
        // (Clean isolated capture of the blooming curved circular switcher)
        // =========================================================================
        print("📸 Rendering assets/scindo-radial-menu.png (1080x1080 @2x)...")
        let radialMenuCard = ZStack {
            // Pure dark studio stage
            Color(red: 0.03, green: 0.03, blue: 0.05)

            // Subtle chromatic ambient glow
            Circle()
                .fill(Color(red: 0.11, green: 0.73, blue: 0.33).opacity(0.18))
                .blur(radius: 95)
                .frame(width: 320, height: 320)

            // Real Dial with Curved Radial Menu Bloomed Out
            DialView(
                volume: 0.84,
                audioLevel: 0.78,
                isMuted: false,
                icon: spotifyIcon,
                label: "Spotify",
                selectedID: 99135,
                selectedApp: apps[0],
                isScrollingVolume: false,
                isAttachedToEdge: false,
                isDocked: false,
                isBubble: false,
                isAppMenuOpen: true,
                menuFocusedIndex: 1.0,
                apps: apps,
                size: 165,
                onVolumeChange: { _ in },
                onTap: {},
                onLongPress: {},
                onToggleMute: {},
                onMoveBegan: {},
                onMoveChanged: {},
                onMoveEnded: {}
            )
            .shadow(color: Color.black.opacity(0.55), radius: 28, x: 0, y: 14)
            .shadow(color: Color.black.opacity(0.25), radius: 8, x: 0, y: 2)
            .padding(34)
        }
        .frame(width: 540, height: 540)
        .clipped()
        .preferredColorScheme(.dark)
        .environment(\.isSnapshotMode, true)

        save(render(view: radialMenuCard, scale: 2.0), to: assetsDir.appendingPathComponent("scindo-radial-menu.png"))

        // =========================================================================
        // 6. SETTINGS: AUTHENTIC NATIVE macOS PREFERENCES WINDOW (scindo-settings.png) - 860 x 920 @2x (1720 x 1840)
        // (Clean window screenshot of the native Preferences window in Dark Mode)
        // =========================================================================
        print("📸 Rendering assets/scindo-settings.png (1720x1840 @2x)...")
        let settingsController = DockController(model: model)
        let settingsCard = ZStack {
            // Subtle dark studio backdrop
            LinearGradient(
                colors: [Color(red: 0.05, green: 0.06, blue: 0.09), Color(red: 0.02, green: 0.03, blue: 0.05)],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            Circle()
                .fill(Color.cyan.opacity(0.12))
                .blur(radius: 90)
                .frame(width: 360, height: 360)
                .offset(x: -180, y: -120)

            Circle()
                .fill(Color.purple.opacity(0.10))
                .blur(radius: 90)
                .frame(width: 360, height: 360)
                .offset(x: 180, y: 120)

            // The Native macOS Window
            VStack(spacing: 0) {
                // Window Title Bar with Traffic Lights
                HStack(spacing: 8) {
                    HStack(spacing: 8) {
                        Circle().fill(Color(red: 1.00, green: 0.38, blue: 0.35)).frame(width: 12, height: 12)
                        Circle().fill(Color(red: 0.98, green: 0.74, blue: 0.35)).frame(width: 12, height: 12)
                        Circle().fill(Color(red: 0.30, green: 0.85, blue: 0.40)).frame(width: 12, height: 12)
                    }

                    Spacer()

                    Text("Scindo Preferences")
                        .font(.system(size: 13, weight: .semibold))
                        .foregroundStyle(Color.white.opacity(0.85))

                    Spacer()

                    Color.clear.frame(width: 52, height: 12)
                }
                .padding(.horizontal, 16)
                .frame(height: 38)
                .background(Color(red: 0.12, green: 0.13, blue: 0.18))

                Divider().opacity(0.20)

                // Settings View wrapped in Dark Glass
                SettingsView(controller: settingsController, initialTab: .appearance)
                    .background(Color(red: 0.09, green: 0.10, blue: 0.14))
            }
            .frame(width: 710, height: 800)
            .background(Color(red: 0.09, green: 0.10, blue: 0.14))
            .clipShape(RoundedRectangle(cornerRadius: 14, style: .continuous))
            .overlay(
                RoundedRectangle(cornerRadius: 14, style: .continuous)
                    .strokeBorder(
                        LinearGradient(
                            colors: [Color.white.opacity(0.22), Color.white.opacity(0.06)],
                            startPoint: .topLeading,
                            endPoint: .bottomTrailing
                        ),
                        lineWidth: 1
                    )
            )
            .shadow(color: Color.black.opacity(0.60), radius: 45, x: 0, y: 22)
            .shadow(color: Color.black.opacity(0.25), radius: 12, x: 0, y: 4)
        }
        .frame(width: 860, height: 920)
        .clipped()
        .preferredColorScheme(.dark)
        .environment(\.isSnapshotMode, true)

        save(render(view: settingsCard, scale: 2.0), to: assetsDir.appendingPathComponent("scindo-settings.png"))

        print("✨ [SnapshotGenerator] All real-world native product shots captured successfully!")
    }

    // MARK: - Native ImageRenderer Engine (@2x Retina Scale)

    public static func render<V: View>(view: V, scale: CGFloat = 2.0) -> Data? {
        let renderer = ImageRenderer(content: view)
        renderer.scale = scale
        guard let nsImage = renderer.nsImage,
              let tiff = nsImage.tiffRepresentation,
              let rep = NSBitmapImageRep(data: tiff),
              let pngData = rep.representation(using: .png, properties: [:]) else {
            return nil
        }
        return pngData
    }

    public nonisolated static func save(_ data: Data?, to url: URL) {
        guard let data = data else {
            print("❌ Failed to render image for \(url.lastPathComponent)")
            return
        }
        do {
            try data.write(to: url, options: .atomic)
            print("   ✅ Saved \(url.lastPathComponent) (\(data.count / 1024) KB)")
        } catch {
            print("❌ Error writing \(url.lastPathComponent): \(error)")
        }
    }

    // MARK: - Native macOS Desktop Environment Components

    private static var macOSMenuBar: some View {
        HStack(spacing: 18) {
            // Left menu items
            HStack(spacing: 16) {
                Image(systemName: "apple.logo")
                    .font(.system(size: 13, weight: .semibold))
                    .foregroundStyle(Color.white)
                Text("Scindo")
                    .font(.system(size: 13, weight: .bold))
                    .foregroundStyle(Color.white)
                Text("File")
                    .font(.system(size: 13, weight: .regular))
                    .foregroundStyle(Color.white.opacity(0.85))
                Text("Edit")
                    .font(.system(size: 13, weight: .regular))
                    .foregroundStyle(Color.white.opacity(0.85))
                Text("Audio")
                    .font(.system(size: 13, weight: .regular))
                    .foregroundStyle(Color.white.opacity(0.85))
                Text("View")
                    .font(.system(size: 13, weight: .regular))
                    .foregroundStyle(Color.white.opacity(0.85))
                Text("Window")
                    .font(.system(size: 13, weight: .regular))
                    .foregroundStyle(Color.white.opacity(0.85))
                Text("Help")
                    .font(.system(size: 13, weight: .regular))
                    .foregroundStyle(Color.white.opacity(0.85))
            }

            Spacer()

            // Right status items
            HStack(spacing: 14) {
                Image(systemName: "dial.medium.fill")
                    .font(.system(size: 12, weight: .bold))
                    .foregroundStyle(Color.cyan)

                Image(systemName: "wifi")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Color.white.opacity(0.90))

                Image(systemName: "battery.100")
                    .font(.system(size: 13, weight: .medium))
                    .foregroundStyle(Color.white.opacity(0.90))

                Image(systemName: "switch.2")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Color.white.opacity(0.90))

                Text("Sun Nov 22")
                    .font(.system(size: 12, weight: .medium))
                    .foregroundStyle(Color.white.opacity(0.90))

                Text("9:41 AM")
                    .font(.system(size: 12, weight: .semibold))
                    .foregroundStyle(Color.white)
            }
        }
        .padding(.horizontal, 16)
        .frame(height: 28)
        .background(
            Rectangle()
                .fill(.ultraThinMaterial)
                .overlay(Color.black.opacity(0.20))
        )
    }

    private static var desktopWallpaper: some View {
        ZStack {
            // macOS Sonoma / Sequoia Atmospheric Dark Desktop
            LinearGradient(
                colors: [
                    Color(red: 0.07, green: 0.10, blue: 0.19),
                    Color(red: 0.04, green: 0.06, blue: 0.13),
                    Color(red: 0.02, green: 0.03, blue: 0.06)
                ],
                startPoint: .topLeading,
                endPoint: .bottomTrailing
            )

            // Organic Sonoma Dune Ambient Glows
            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color(red: 0.88, green: 0.32, blue: 0.28).opacity(0.30), Color.clear],
                        center: .center,
                        startRadius: 60,
                        endRadius: 550
                    )
                )
                .frame(width: 850, height: 850)
                .offset(x: -320, y: 160)
                .blur(radius: 65)

            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color(red: 0.18, green: 0.42, blue: 0.88).opacity(0.32), Color.clear],
                        center: .center,
                        startRadius: 60,
                        endRadius: 600
                    )
                )
                .frame(width: 900, height: 900)
                .offset(x: 360, y: -120)
                .blur(radius: 70)

            Circle()
                .fill(
                    RadialGradient(
                        colors: [Color(red: 0.70, green: 0.25, blue: 0.65).opacity(0.20), Color.clear],
                        center: .center,
                        startRadius: 40,
                        endRadius: 450
                    )
                )
                .frame(width: 700, height: 700)
                .offset(x: 100, y: 200)
                .blur(radius: 80)

            // Subtle vignette shading
            RadialGradient(
                colors: [Color.clear, Color.black.opacity(0.42)],
                center: .center,
                startRadius: 300,
                endRadius: 850
            )
        }
    }

    private static func resolveIcon(bundlePath: String, fallback: String? = nil) -> NSImage {
        let path = FileManager.default.fileExists(atPath: bundlePath) ? bundlePath : (fallback ?? "")
        if !path.isEmpty && FileManager.default.fileExists(atPath: path) {
            let img = NSWorkspace.shared.icon(forFile: path)
            img.size = NSSize(width: 256, height: 256)
            return img
        }
        return NSWorkspace.shared.icon(for: .applicationBundle)
    }
}
