import SwiftUI
import Combine
import ServiceManagement
import AppKit

// MARK: - Accent Themes

public enum AccentTheme: String, CaseIterable, Identifiable, Codable {
    case frost = "Luminous Frost"
    case cyan = "Electric Cyan"
    case amber = "Amber Caustic"
    case purple = "Aurora Violet"
    case emerald = "Emerald Mint"
    case sunset = "Sunset Coral"
    case solar = "Solar Gold"
    case slate = "Graphite Slate"

    public var id: String { rawValue }

    public var symbolName: String {
        switch self {
        case .frost: return "sparkles"
        case .cyan: return "bolt.fill"
        case .amber: return "flame.fill"
        case .purple: return "waveform.badge.magnifyingglass"
        case .emerald: return "leaf.fill"
        case .sunset: return "heart.fill"
        case .solar: return "sun.max.fill"
        case .slate: return "circle.fill"
        }
    }

    public var subtitle: String {
        switch self {
        case .frost: return "Diamond White & Specular Sheen"
        case .cyan: return "Aqua Marine & Vivid Neon"
        case .amber: return "Warm Sunset & Analog Glow"
        case .purple: return "Cosmic Orchid & Synthwave"
        case .emerald: return "Cyber Mint & Radiant Green"
        case .sunset: return "Vibrant Rose & Warm Coral"
        case .solar: return "Electric Sunburst & Gold"
        case .slate: return "Minimalist Stealth Titanium"
        }
    }

    public var primaryColor: Color {
        switch self {
        case .frost: return Color.white
        case .cyan: return Color(red: 0.15, green: 0.85, blue: 1.0)
        case .amber: return Color(red: 1.0, green: 0.65, blue: 0.20)
        case .purple: return Color(red: 0.80, green: 0.45, blue: 1.0)
        case .emerald: return Color(red: 0.25, green: 0.90, blue: 0.60)
        case .sunset: return Color(red: 1.0, green: 0.35, blue: 0.55)
        case .solar: return Color(red: 1.0, green: 0.82, blue: 0.30)
        case .slate: return Color(white: 0.85)
        }
    }

    public var glowColor: Color {
        switch self {
        case .frost: return Color.white.opacity(0.38)
        case .cyan: return Color(red: 0.10, green: 0.80, blue: 1.0, opacity: 0.45)
        case .amber: return Color(red: 1.0, green: 0.55, blue: 0.15, opacity: 0.48)
        case .purple: return Color(red: 0.75, green: 0.35, blue: 1.0, opacity: 0.45)
        case .emerald: return Color(red: 0.15, green: 0.90, blue: 0.50, opacity: 0.45)
        case .sunset: return Color(red: 1.0, green: 0.25, blue: 0.45, opacity: 0.48)
        case .solar: return Color(red: 1.0, green: 0.75, blue: 0.28, opacity: 0.48)
        case .slate: return Color.white.opacity(0.20)
        }
    }

    public var petalGradient: LinearGradient {
        switch self {
        case .frost:
            return LinearGradient(
                colors: [Color.white.opacity(0.98), Color.white.opacity(0.70)],
                startPoint: .top,
                endPoint: .bottom
            )
        case .cyan:
            return LinearGradient(
                colors: [Color(red: 0.5, green: 0.95, blue: 1.0), Color(red: 0.05, green: 0.65, blue: 0.95)],
                startPoint: .top,
                endPoint: .bottom
            )
        case .amber:
            return LinearGradient(
                colors: [Color(red: 1.0, green: 0.70, blue: 0.32), Color(red: 0.95, green: 0.42, blue: 0.12)],
                startPoint: .top,
                endPoint: .bottom
            )
        case .purple:
            return LinearGradient(
                colors: [Color(red: 0.90, green: 0.55, blue: 1.0), Color(red: 0.60, green: 0.20, blue: 0.95)],
                startPoint: .top,
                endPoint: .bottom
            )
        case .emerald:
            return LinearGradient(
                colors: [Color(red: 0.45, green: 0.98, blue: 0.75), Color(red: 0.10, green: 0.75, blue: 0.45)],
                startPoint: .top,
                endPoint: .bottom
            )
        case .sunset:
            return LinearGradient(
                colors: [Color(red: 1.0, green: 0.50, blue: 0.70), Color(red: 0.95, green: 0.20, blue: 0.40)],
                startPoint: .top,
                endPoint: .bottom
            )
        case .solar:
            return LinearGradient(
                colors: [Color(red: 1.0, green: 0.88, blue: 0.36), Color(red: 0.98, green: 0.68, blue: 0.28)],
                startPoint: .top,
                endPoint: .bottom
            )
        case .slate:
            return LinearGradient(
                colors: [Color(white: 0.92), Color(white: 0.65)],
                startPoint: .top,
                endPoint: .bottom
            )
        }
    }
}

// MARK: - AppSettings Store

public final class AppSettings: ObservableObject {
    public static let shared = AppSettings()
    public static let externalSettingsDidChangeNotification = Notification.Name("com.mythreyen.VolumeDialApp.settingsDidChange")

    private let defaults = UserDefaults.standard
    private var isReloading = false
    private var distributedObserver: NSObjectProtocol?

    private enum Keys {
        static let idleOpacity = "settings.idleOpacity"
        static let scrollSensitivity = "settings.scrollSensitivity"
        static let accentTheme = "settings.accentTheme"
        static let hapticFeedback = "settings.hapticFeedback"
        static let launchAtLogin = "settings.launchAtLogin"
        static let glowIntensity = "settings.glowIntensity"
        static let dialScale = "settings.dialScale"
        static let showVolumePercentage = "settings.showVolumePercentage"
        static let petalBounceEnabled = "settings.petalBounceEnabled"
        static let glassSpecularSheen = "settings.glassSpecularSheen"
        static let globalHotkeysEnabled = "settings.globalHotkeysEnabled"
        static let matchAppColor = "settings.matchAppColor"
    }

    @Published public var matchAppColor: Bool {
        didSet {
            guard !isReloading else { return }
            defaults.set(matchAppColor, forKey: Keys.matchAppColor)
        }
    }

    @Published public var idleOpacity: Double {
        didSet {
            guard !isReloading else { return }
            defaults.set(idleOpacity, forKey: Keys.idleOpacity)
        }
    }

    @Published public var scrollSensitivity: Double {
        didSet {
            guard !isReloading else { return }
            defaults.set(scrollSensitivity, forKey: Keys.scrollSensitivity)
        }
    }

    @Published public var accentTheme: AccentTheme {
        didSet {
            guard !isReloading else { return }
            defaults.set(accentTheme.rawValue, forKey: Keys.accentTheme)
        }
    }

    @Published public var hapticFeedback: Bool {
        didSet {
            guard !isReloading else { return }
            defaults.set(hapticFeedback, forKey: Keys.hapticFeedback)
        }
    }

    @Published public var launchAtLogin: Bool {
        didSet {
            setLaunchAtLogin(launchAtLogin)
            guard !isReloading else { return }
            defaults.set(launchAtLogin, forKey: Keys.launchAtLogin)
        }
    }

    @Published public var glowIntensity: Double {
        didSet {
            guard !isReloading else { return }
            defaults.set(glowIntensity, forKey: Keys.glowIntensity)
        }
    }

    @Published public var dialScale: Double {
        didSet {
            guard !isReloading else { return }
            defaults.set(dialScale, forKey: Keys.dialScale)
        }
    }

    @Published public var showVolumePercentage: Bool {
        didSet {
            guard !isReloading else { return }
            defaults.set(showVolumePercentage, forKey: Keys.showVolumePercentage)
        }
    }

    @Published public var petalBounceEnabled: Bool {
        didSet {
            guard !isReloading else { return }
            defaults.set(petalBounceEnabled, forKey: Keys.petalBounceEnabled)
        }
    }

    @Published public var glassSpecularSheen: Bool {
        didSet {
            guard !isReloading else { return }
            defaults.set(glassSpecularSheen, forKey: Keys.glassSpecularSheen)
        }
    }

    @Published public var globalHotkeysEnabled: Bool {
        didSet {
            if !isReloading {
                defaults.set(globalHotkeysEnabled, forKey: Keys.globalHotkeysEnabled)
            }
            NotificationCenter.default.post(name: NSNotification.Name("AppSettingsGlobalHotkeysChanged"), object: nil)
        }
    }

    private init() {
        let savedOpacity = defaults.object(forKey: Keys.idleOpacity) as? Double ?? 0.65
        self.idleOpacity = max(0.20, min(1.0, savedOpacity))

        let savedSens = defaults.object(forKey: Keys.scrollSensitivity) as? Double ?? 1.0
        self.scrollSensitivity = max(0.25, min(3.0, savedSens))

        let savedThemeRaw = defaults.string(forKey: Keys.accentTheme) ?? AccentTheme.frost.rawValue
        self.accentTheme = AccentTheme(rawValue: savedThemeRaw) ?? .frost

        self.hapticFeedback = defaults.object(forKey: Keys.hapticFeedback) as? Bool ?? true

        let savedGlow = defaults.object(forKey: Keys.glowIntensity) as? Double ?? 0.70
        self.glowIntensity = max(0.20, min(1.0, savedGlow))

        let savedScale = defaults.object(forKey: Keys.dialScale) as? Double ?? 1.0
        self.dialScale = max(0.85, min(1.15, savedScale))

        self.showVolumePercentage = defaults.object(forKey: Keys.showVolumePercentage) as? Bool ?? true
        self.petalBounceEnabled = defaults.object(forKey: Keys.petalBounceEnabled) as? Bool ?? true
        self.glassSpecularSheen = defaults.object(forKey: Keys.glassSpecularSheen) as? Bool ?? true
        self.globalHotkeysEnabled = defaults.object(forKey: Keys.globalHotkeysEnabled) as? Bool ?? true
        self.matchAppColor = defaults.object(forKey: Keys.matchAppColor) as? Bool ?? true

        // Read system status for launch at login
        if #available(macOS 13.0, *) {
            self.launchAtLogin = SMAppService.mainApp.status == .enabled
        } else {
            self.launchAtLogin = defaults.bool(forKey: Keys.launchAtLogin)
        }

        self.distributedObserver = DistributedNotificationCenter.default().addObserver(
            forName: Self.externalSettingsDidChangeNotification,
            object: nil,
            queue: .main
        ) { [weak self] _ in
            self?.reloadFromDefaults()
        }
    }

    public func reloadFromDefaults() {
        CFPreferencesAppSynchronize(kCFPreferencesCurrentApplication)
        isReloading = true
        defer { isReloading = false }

        let savedOpacity = defaults.object(forKey: Keys.idleOpacity) as? Double ?? 0.65
        let clampedOpacity = max(0.20, min(1.0, savedOpacity))
        if idleOpacity != clampedOpacity { idleOpacity = clampedOpacity }

        let savedSens = defaults.object(forKey: Keys.scrollSensitivity) as? Double ?? 1.0
        let clampedSens = max(0.25, min(3.0, savedSens))
        if scrollSensitivity != clampedSens { scrollSensitivity = clampedSens }

        let savedThemeRaw = defaults.string(forKey: Keys.accentTheme) ?? AccentTheme.frost.rawValue
        let parsedTheme = AccentTheme(rawValue: savedThemeRaw) ?? .frost
        if accentTheme != parsedTheme { accentTheme = parsedTheme }

        let newHaptic = defaults.object(forKey: Keys.hapticFeedback) as? Bool ?? true
        if hapticFeedback != newHaptic { hapticFeedback = newHaptic }

        let savedGlow = defaults.object(forKey: Keys.glowIntensity) as? Double ?? 0.70
        let clampedGlow = max(0.20, min(1.0, savedGlow))
        if glowIntensity != clampedGlow { glowIntensity = clampedGlow }

        let savedScale = defaults.object(forKey: Keys.dialScale) as? Double ?? 1.0
        let clampedScale = max(0.85, min(1.15, savedScale))
        if dialScale != clampedScale { dialScale = clampedScale }

        let newShowPct = defaults.object(forKey: Keys.showVolumePercentage) as? Bool ?? true
        if showVolumePercentage != newShowPct { showVolumePercentage = newShowPct }

        let newBounce = defaults.object(forKey: Keys.petalBounceEnabled) as? Bool ?? true
        if petalBounceEnabled != newBounce { petalBounceEnabled = newBounce }

        let newSheen = defaults.object(forKey: Keys.glassSpecularSheen) as? Bool ?? true
        if glassSpecularSheen != newSheen { glassSpecularSheen = newSheen }

        let newHotkeys = defaults.object(forKey: Keys.globalHotkeysEnabled) as? Bool ?? true
        if globalHotkeysEnabled != newHotkeys { globalHotkeysEnabled = newHotkeys }

        let newMatch = defaults.object(forKey: Keys.matchAppColor) as? Bool ?? true
        if matchAppColor != newMatch { matchAppColor = newMatch }

        if let newLaunch = defaults.object(forKey: Keys.launchAtLogin) as? Bool, launchAtLogin != newLaunch {
            launchAtLogin = newLaunch
        }
    }

    private func setLaunchAtLogin(_ enabled: Bool) {
        if #available(macOS 13.0, *) {
            do {
                if enabled {
                    if SMAppService.mainApp.status != .enabled {
                        try SMAppService.mainApp.register()
                    }
                } else {
                    if SMAppService.mainApp.status == .enabled {
                        try SMAppService.mainApp.unregister()
                    }
                }
            } catch {
                print("[AppSettings] Failed to update LaunchAtLogin: \(error)")
            }
        }
    }
}
