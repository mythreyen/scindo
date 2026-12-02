use rust_glass::prelude::{Color, Icon};
use std::collections::{BTreeMap, BTreeSet};

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum SettingsTab {
    General,
    Audio,
    Appearance,
    Apps,
}

impl SettingsTab {
    pub const ALL: [SettingsTab; 4] = [
        SettingsTab::General,
        SettingsTab::Audio,
        SettingsTab::Appearance,
        SettingsTab::Apps,
    ];

    pub fn label(self) -> &'static str {
        match self {
            SettingsTab::General => "General",
            SettingsTab::Audio => "Audio & Dial",
            SettingsTab::Appearance => "Appearance",
            SettingsTab::Apps => "Apps & Blacklist",
        }
    }

    pub fn short_label(self) -> &'static str {
        match self {
            SettingsTab::General => "General",
            SettingsTab::Audio => "Audio",
            SettingsTab::Appearance => "Appearance",
            SettingsTab::Apps => "Apps",
        }
    }

    pub fn icon(self) -> Icon {
        match self {
            SettingsTab::General => Icon::Gear,
            SettingsTab::Audio => Icon::Sliders,
            SettingsTab::Appearance => Icon::Palette,
            SettingsTab::Apps => Icon::Grid,
        }
    }
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum PreviewMode {
    Expanded,
    Bubble,
}

#[derive(Debug, Clone, Copy, PartialEq, Eq)]
pub enum AccentTheme {
    Frost,
    Cyan,
    Amber,
    Purple,
    Emerald,
    Sunset,
    Solar,
    Slate,
}

impl AccentTheme {
    pub const ALL: [AccentTheme; 8] = [
        AccentTheme::Frost,
        AccentTheme::Cyan,
        AccentTheme::Amber,
        AccentTheme::Purple,
        AccentTheme::Emerald,
        AccentTheme::Sunset,
        AccentTheme::Solar,
        AccentTheme::Slate,
    ];

    pub fn raw_value(self) -> &'static str {
        match self {
            AccentTheme::Frost => "Luminous Frost",
            AccentTheme::Cyan => "Electric Cyan",
            AccentTheme::Amber => "Amber Caustic",
            AccentTheme::Purple => "Aurora Violet",
            AccentTheme::Emerald => "Emerald Mint",
            AccentTheme::Sunset => "Sunset Coral",
            AccentTheme::Solar => "Solar Gold",
            AccentTheme::Slate => "Graphite Slate",
        }
    }

    pub fn from_raw(raw: &str) -> Self {
        Self::ALL
            .iter()
            .copied()
            .find(|t| t.raw_value() == raw)
            .unwrap_or(AccentTheme::Frost)
    }

    #[allow(dead_code)]
    pub fn subtitle(self) -> &'static str {
        match self {
            AccentTheme::Frost => "Diamond White & Specular Sheen",
            AccentTheme::Cyan => "Aqua Marine & Vivid Neon",
            AccentTheme::Amber => "Warm Sunset & Analog Glow",
            AccentTheme::Purple => "Cosmic Orchid & Synthwave",
            AccentTheme::Emerald => "Cyber Mint & Radiant Green",
            AccentTheme::Sunset => "Vibrant Rose & Warm Coral",
            AccentTheme::Solar => "Electric Sunburst & Gold",
            AccentTheme::Slate => "Minimalist Stealth Titanium",
        }
    }

    #[allow(dead_code)]
    pub fn primary_color(self) -> Color {
        match self {
            AccentTheme::Frost => Color::WHITE,
            AccentTheme::Cyan => Color::rgb(0.15, 0.85, 1.0),
            AccentTheme::Amber => Color::rgb(1.0, 0.65, 0.20),
            AccentTheme::Purple => Color::rgb(0.80, 0.45, 1.0),
            AccentTheme::Emerald => Color::rgb(0.25, 0.90, 0.60),
            AccentTheme::Sunset => Color::rgb(1.0, 0.35, 0.55),
            AccentTheme::Solar => Color::rgb(1.0, 0.82, 0.30),
            AccentTheme::Slate => Color::gray(0.85),
        }
    }
}

#[derive(Debug, Clone)]
pub struct ScindoSettings {
    // General
    pub launch_at_login: bool,
    pub global_hotkeys_enabled: bool,
    pub auto_tuck: bool,
    pub attached_to_edge: bool,
    pub idle_opacity: f64,

    // Audio & Dial
    pub scroll_sensitivity: f64,
    pub haptic_feedback: bool,
    pub filter_audio_only: bool,

    // Appearance
    pub match_app_color: bool,
    pub accent_theme: AccentTheme,
    pub dial_scale: f64,
    pub glow_intensity: f64,
    pub glass_specular_sheen: bool,
    pub petal_bounce_enabled: bool,
    pub show_volume_percentage: bool,

    // Apps & Blacklist
    pub persisted_volumes: BTreeMap<String, f64>,
    pub persisted_muted: BTreeMap<String, bool>,
    pub hidden_apps: BTreeSet<String>,
}

impl Default for ScindoSettings {
    fn default() -> Self {
        Self {
            launch_at_login: false,
            global_hotkeys_enabled: true,
            auto_tuck: false,
            attached_to_edge: true,
            idle_opacity: 0.65,
            scroll_sensitivity: 1.0,
            haptic_feedback: true,
            filter_audio_only: false,
            match_app_color: true,
            accent_theme: AccentTheme::Frost,
            dial_scale: 1.0,
            glow_intensity: 0.70,
            glass_specular_sheen: true,
            petal_bounce_enabled: true,
            show_volume_percentage: true,
            persisted_volumes: BTreeMap::new(),
            persisted_muted: BTreeMap::new(),
            hidden_apps: BTreeSet::new(),
        }
    }
}
