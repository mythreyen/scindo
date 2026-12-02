import AppKit
import SwiftUI

/// Colors derived dynamically from an application's icon or brand identity.
public struct AppThemeColors: Equatable {
    public let primaryColor: Color
    public let glowColor: Color
    public let petalGradient: LinearGradient
    public let topBevelColor: Color

    public static func == (lhs: AppThemeColors, rhs: AppThemeColors) -> Bool {
        lhs.primaryColor == rhs.primaryColor &&
        lhs.glowColor == rhs.glowColor &&
        lhs.topBevelColor == rhs.topBevelColor
    }

    public init(primaryColor: Color, glowColor: Color, petalGradient: LinearGradient, topBevelColor: Color) {
        self.primaryColor = primaryColor
        self.glowColor = glowColor
        self.petalGradient = petalGradient
        self.topBevelColor = topBevelColor
    }

    public static func from(accentTheme: AccentTheme) -> AppThemeColors {
        return AppThemeColors(
            primaryColor: accentTheme.primaryColor,
            glowColor: accentTheme.glowColor,
            petalGradient: accentTheme.petalGradient,
            topBevelColor: Color.white.opacity(0.85)
        )
    }

    public static func from(baseColor: NSColor) -> AppThemeColors {
        var hue: CGFloat = 0
        var sat: CGFloat = 0
        var bri: CGFloat = 0
        var alpha: CGFloat = 0

        // Convert to calibrated RGB / HSB
        let rgbColor = baseColor.usingColorSpace(.deviceRGB) ?? baseColor
        rgbColor.getHue(&hue, saturation: &sat, brightness: &bri, alpha: &alpha)

        // Ensure luminous, vibrant appearance against the dark frosted glass
        let targetSat = max(sat, 0.65)
        let targetBri = max(bri, 0.85)

        // Primary vivid color
        let primaryNS = NSColor(hue: hue, saturation: targetSat, brightness: targetBri, alpha: 1.0)
        let primary = Color(nsColor: primaryNS)

        // Glow color: luminous aura with soft diffusion
        let glowNS = NSColor(hue: hue, saturation: targetSat, brightness: targetBri, alpha: 0.50)
        let glow = Color(nsColor: glowNS)

        // Top petal sheen: luminous tint with slight white highlight
        let topNS = NSColor(hue: hue, saturation: max(targetSat * 0.55, 0.25), brightness: 1.0, alpha: 0.98)
        let topColor = Color(nsColor: topNS)

        // Bottom petal depth: rich, saturated baseline
        let bottomNS = NSColor(hue: hue, saturation: min(targetSat * 1.05, 1.0), brightness: max(targetBri * 0.78, 0.60), alpha: 0.95)
        let bottomColor = Color(nsColor: bottomNS)

        let gradient = LinearGradient(
            colors: [topColor, bottomColor],
            startPoint: .top,
            endPoint: .bottom
        )

        let bevel = Color(nsColor: NSColor(hue: hue, saturation: targetSat * 0.40, brightness: 1.0, alpha: 0.90))

        return AppThemeColors(
            primaryColor: primary,
            glowColor: glow,
            petalGradient: gradient,
            topBevelColor: bevel
        )
    }
}

/// Extracts and caches dominant application colors to dynamically illuminate the dial.
public final class AppColorExtractor {
    public static let shared = AppColorExtractor()

    private var cache: [String: AppThemeColors] = [:]
    private let lock = NSLock()

    // Curated brand signature colors for instant zero-latency match
    private let curatedColors: [String: NSColor] = [
        "com.spotify.client": NSColor(red: 0.11, green: 0.73, blue: 0.33, alpha: 1.0),       // Spotify Green #1DB954
        "com.apple.Music": NSColor(red: 0.99, green: 0.18, blue: 0.28, alpha: 1.0),          // Apple Music Coral Pink #FC2E47
        "com.apple.Safari": NSColor(red: 0.00, green: 0.42, blue: 1.00, alpha: 1.0),         // Safari Royal Azure #006CFF
        "com.google.Chrome": NSColor(red: 0.26, green: 0.52, blue: 0.96, alpha: 1.0),        // Google Chrome Blue #4285F4
        "org.mozilla.firefox": NSColor(red: 1.00, green: 0.37, blue: 0.23, alpha: 1.0),      // Firefox Sunset Orange
        "company.thebrowser.Browser": NSColor(red: 1.00, green: 0.33, blue: 0.33, alpha: 1.0), // Arc Coral
        "com.tinyspeck.slackmacgap": NSColor(red: 0.88, green: 0.12, blue: 0.35, alpha: 1.0),  // Slack Aubergine / Magenta
        "com.hnc.Discord": NSColor(red: 0.35, green: 0.40, blue: 0.95, alpha: 1.0),          // Discord Blurple #5865F2
        "ru.keepcoder.Telegram": NSColor(red: 0.16, green: 0.67, blue: 0.93, alpha: 1.0),    // Telegram Sky Blue
        "net.whatsapp.WhatsApp": NSColor(red: 0.15, green: 0.83, blue: 0.40, alpha: 1.0),    // WhatsApp Emerald Green
        "com.apple.QuickTimePlayerX": NSColor(red: 0.04, green: 0.52, blue: 1.00, alpha: 1.0),
        "com.apple.Podcasts": NSColor(red: 0.54, green: 0.25, blue: 0.85, alpha: 1.0),
        "com.apple.TV": NSColor(red: 0.00, green: 0.64, blue: 0.90, alpha: 1.0),
        "com.apple.dt.Xcode": NSColor(red: 0.08, green: 0.49, blue: 0.98, alpha: 1.0),
        "com.apple.Notes": NSColor(red: 0.97, green: 0.73, blue: 0.16, alpha: 1.0),
        "com.apple.reminders": NSColor(red: 1.00, green: 0.58, blue: 0.00, alpha: 1.0),
        "com.apple.iCal": NSColor(red: 1.00, green: 0.23, blue: 0.19, alpha: 1.0),
        "com.apple.Photos": NSColor(red: 1.00, green: 0.18, blue: 0.33, alpha: 1.0),
        "com.apple.FaceTime": NSColor(red: 0.20, green: 0.78, blue: 0.35, alpha: 1.0),
        "com.apple.Terminal": NSColor(red: 0.30, green: 0.85, blue: 0.39, alpha: 1.0),
        "com.microsoft.VSCode": NSColor(red: 0.00, green: 0.48, blue: 0.80, alpha: 1.0),
        "com.sublimetext.4": NSColor(red: 1.00, green: 0.60, blue: 0.00, alpha: 1.0),
        "us.zoom.xos": NSColor(red: 0.04, green: 0.36, blue: 1.00, alpha: 1.0),
        "com.valvesoftware.steam": NSColor(red: 0.40, green: 0.75, blue: 0.96, alpha: 1.0),
        "com.apple.logic10": NSColor(red: 0.88, green: 0.25, blue: 0.98, alpha: 1.0),
        "com.apple.FinalCut": NSColor(red: 1.00, green: 0.25, blue: 0.51, alpha: 1.0)
    ]

    private init() {}

    /// Retrieves or computes the luminous theme colors matching the application.
    public func themeColors(for bundleID: String, name: String, icon: NSImage?) -> AppThemeColors {
        let key = bundleID.isEmpty ? name : bundleID

        lock.lock()
        if let cached = cache[key] {
            lock.unlock()
            return cached
        }
        lock.unlock()

        // 1. Check curated signature brand dictionary
        for (curatedID, nsColor) in curatedColors {
            if bundleID.localizedCaseInsensitiveContains(curatedID) || curatedID.localizedCaseInsensitiveContains(bundleID) {
                let theme = AppThemeColors.from(baseColor: nsColor)
                lock.lock()
                cache[key] = theme
                lock.unlock()
                return theme
            }
        }

        // 2. Dynamic dominant color extraction from icon
        if let icon = icon, let dominant = extractDominantColor(from: icon) {
            let theme = AppThemeColors.from(baseColor: dominant)
            lock.lock()
            cache[key] = theme
            lock.unlock()
            return theme
        }

        // 3. Fallback to user default accent theme
        let fallback = AppThemeColors.from(accentTheme: AppSettings.shared.accentTheme)
        lock.lock()
        cache[key] = fallback
        lock.unlock()
        return fallback
    }

    /// Extracts the most prominent vibrant hue from an application's Retina icon.
    private func extractDominantColor(from icon: NSImage) -> NSColor? {
        guard let cgImage = icon.cgImage(forProposedRect: nil, context: nil, hints: nil) else {
            return nil
        }

        let width = 24
        let height = 24
        var rawData = [UInt8](repeating: 0, count: width * height * 4)
        let colorSpace = CGColorSpaceCreateDeviceRGB()

        guard let context = CGContext(
            data: &rawData,
            width: width,
            height: height,
            bitsPerComponent: 8,
            bytesPerRow: width * 4,
            space: colorSpace,
            bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue | CGBitmapInfo.byteOrder32Big.rawValue
        ) else {
            return nil
        }

        context.draw(cgImage, in: CGRect(x: 0, y: 0, width: width, height: height))

        var maxScore: Double = 0
        var bestColor: NSColor?

        for y in 0..<height {
            for x in 0..<width {
                let offset = (y * width + x) * 4
                let alpha = Double(rawData[offset + 3]) / 255.0
                guard alpha > 0.40 else { continue } // Ignore transparent padding

                let r = Double(rawData[offset]) / 255.0
                let g = Double(rawData[offset + 1]) / 255.0
                let b = Double(rawData[offset + 2]) / 255.0

                let maxVal = max(r, max(g, b))
                let minVal = min(r, min(g, b))
                let delta = maxVal - minVal

                // Ignore pure blacks/dark shadows or blown-out white
                guard maxVal > 0.18 && maxVal < 0.96 else { continue }
                // Ignore neutral desaturated greys
                guard delta > 0.12 else { continue }

                let saturation = delta / maxVal
                // Score quadratically by saturation and linearly by brightness
                let score = (saturation * saturation) * (0.35 + 0.65 * maxVal)

                if score > maxScore {
                    maxScore = score
                    bestColor = NSColor(red: r, green: g, blue: b, alpha: 1.0)
                }
            }
        }

        return bestColor
    }
}
