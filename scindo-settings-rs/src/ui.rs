use crate::defaults::{self, keys};
use crate::model::{AccentTheme, PreviewMode, ScindoSettings, SettingsTab};
use crate::window_ctrl;
use rust_glass::prelude::*;
use std::f32::consts::TAU;

const MONO_ACCENT: Color = Color::gray(0.52);
const MONO_SLIDER: Color = Color::gray(0.80);
const MONO_TOGGLE_ON: Color = Color::gray(0.58);
const MONO_ICON_BRIGHT: Color = Color::gray(0.44);
const MONO_ICON_MID: Color = Color::gray(0.32);
const MONO_ICON_DIM: Color = Color::gray(0.20);
const APPEAR_BLUR: f32 = 8.0;

pub struct ScindoSettingsApp {
    settings: ScindoSettings,
    selected_tab_idx: usize,
    shown_tab_idx: usize,
    tab_appear: Spring,
    app_search_query: String,
    new_blacklist_bundle: String,
    preview_volume: f32,
    preview_muted: bool,
    preview_mode_idx: usize,
    showing_reset_confirm: bool,
    status_note: Option<String>,
}

impl Default for ScindoSettingsApp {
    fn default() -> Self {
        let settings = defaults::load_settings().unwrap_or_default();
        let initial_tab = std::env::var("SCINDO_TAB")
            .ok()
            .and_then(|s| s.parse::<usize>().ok())
            .filter(|&i| i < SettingsTab::ALL.len())
            .unwrap_or(0);
        Self {
            settings,
            selected_tab_idx: initial_tab,
            shown_tab_idx: initial_tab,
            tab_appear: Spring::new(1.0),
            app_search_query: String::new(),
            new_blacklist_bundle: String::new(),
            preview_volume: 0.72,
            preview_muted: false,
            preview_mode_idx: 0,
            showing_reset_confirm: false,
            status_note: None,
        }
    }
}

impl ScindoSettingsApp {
    fn reload_from_defaults(&mut self) {
        match defaults::load_settings() {
            Ok(loaded) => {
                self.settings = loaded;
                self.status_note = Some("Synced".to_string());
            }
            Err(_) => {
                self.status_note = Some("Sync failed".to_string());
            }
        }
    }

    fn draw_monochrome_backdrop(&self, ctx: &mut Context) {
        let screen = ctx.screen;
        let mut bg = ctx.background();

        // Deep obsidian-to-graphite gradient
        bg.gradient(
            screen.expand(40.0),
            0.0,
            Color::hex(0x0A0A0D),
            Color::hex(0x17171D),
            vec2(0.45, 0.20),
        );

        // Soft top-center caustic highlight behind the floating Liquid Glass TabBar
        let top_glow = Rect::from_center_size(
            vec2(screen.center().x, 56.0),
            vec2(460.0, 220.0),
        );
        bg.gradient(
            top_glow,
            110.0,
            Color::white(0.11),
            Color::rgba(0.0, 0.0, 0.0, 0.0),
            vec2(0.5, 0.5),
        );

        // Ambient silver mist across the main card column for glass depth
        let mid_glow = Rect::from_center_size(
            vec2(screen.center().x, screen.height() * 0.56),
            vec2(screen.width() * 0.85, screen.height() * 0.70),
        );
        bg.gradient(
            mid_glow,
            mid_glow.height() * 0.5,
            Color::white(0.06),
            Color::rgba(0.0, 0.0, 0.0, 0.0),
            vec2(0.5, 0.5),
        );

        // Subtle architectural hairline
        bg.fill(
            rect(0.0, screen.height() * 0.74, screen.width(), 1.0),
            0.0,
            Color::white(0.045),
        );
    }
}

impl App for ScindoSettingsApp {
    fn window_created(&mut self, window: &rust_glass::winit::window::Window) {
        window_ctrl::configure_seamless_window(window);
    }

    fn setup(&mut self, ctx: &mut Context) {
        ctx.theme.dark = true;
        ctx.theme.adaptive = true;
        ctx.theme.accent = MONO_ACCENT;
    }

    fn update(&mut self, ctx: &mut Context, _info: &FrameInfo) {
        ctx.theme.accent = MONO_ACCENT;
        self.draw_monochrome_backdrop(ctx);

        let screen = ctx.screen;

        // Animate Liquid Glass page transition whenever tab changes
        if self.shown_tab_idx != self.selected_tab_idx {
            self.shown_tab_idx = self.selected_tab_idx;
            self.tab_appear = Spring::new(0.0);
        }
        if self.tab_appear.step(1.0, Tuning::SMOOTH, ctx.dt) {
            ctx.request_repaint();
        }
        let appear = self.tab_appear.value.clamp(0.0, 1.0);

        // Scrollable page content beneath the floating Liquid Glass TabBar
        let active_tab = SettingsTab::ALL[self.selected_tab_idx];
        let page_rect = screen.translate(vec2(0.0, 14.0 * (1.0 - appear)));
        region(ctx, ("settings_page", self.selected_tab_idx), page_rect, |ui| {
            ui.opacity = appear;
            ScrollArea::new()
                .fade(42.0, 32.0)
                .insets(96.0, 28.0)
                .show(ui, |ui| {
                    ui.with_max_width(640.0, |ui| {
                        ui.spacing = 16.0;
                        ui.horizontal(|ui| {
                            ui.vertical(460.0, |ui| {
                                ui.heading(active_tab.label());
                                ui.caption("Scindo Preferences • Synced with VolumeDialApp");
                            });
                            if let Some(note) = &self.status_note {
                                ui.caption(note);
                            }
                        });

                        match active_tab {
                            SettingsTab::General => self.render_general_tab(ui, appear),
                            SettingsTab::Audio => self.render_audio_tab(ui, appear),
                            SettingsTab::Appearance => self.render_appearance_tab(ui, appear),
                            SettingsTab::Apps => self.render_apps_tab(ui, appear),
                        }
                    });
                });
        });

        // Draggable empty top bar strip behind the floating glass header controls
        let top_drag_id = Id::new("top_drag_strip");
        let top_drag_layer = ctx.layer(top_drag_id, Order::Content);
        let top_drag = ctx.interact(
            top_drag_id,
            rect(0.0, 0.0, screen.width(), 84.0),
            Rect::EVERYTHING,
            top_drag_layer,
            Sense::Drag,
        );
        if top_drag.pressed {
            window_ctrl::start_window_drag();
        }

        // Top-left floating glass pill for in-menu Close / Minimize / Zoom controls
        let controls_rect = rect(24.0, 29.0, 80.0, 34.0);
        Panel::new("window_controls", controls_rect)
            .corner(Corner::Capsule)
            .material(ctx.theme.regular)
            .padding(9.5)
            .adaptive()
            .show(ctx, |ui| {
                ui.horizontal(|ui| {
                    ui.spacing = 8.0;
                    if window_dot_button(ui, "win_close", Color::gray(0.70), "×") {
                        window_ctrl::close_window();
                    }
                    if window_dot_button(ui, "win_min", Color::gray(0.55), "−") {
                        window_ctrl::minimize_window();
                    }
                    if window_dot_button(ui, "win_zoom", Color::gray(0.55), "+") {
                        window_ctrl::zoom_window();
                    }
                });
            });

        // Top-center floating Liquid Glass TabBar with refractive draggable blob
        let tabs: Vec<(Icon, &str)> = SettingsTab::ALL
            .iter()
            .map(|t| (t.icon(), t.short_label()))
            .collect();
        ctx.theme.accent = Color::gray(0.95);
        TabBar::new(&mut self.selected_tab_idx, &tabs).show_at(
            ctx,
            Id::new("settings_tabbar"),
            vec2(screen.center().x, 46.0),
        );
        ctx.theme.accent = MONO_ACCENT;

        // Top-right floating glass Sync action pill
        let sync_rect = rect(screen.max.x - 90.0, 32.0, 66.0, 28.0);
        let sync_id = Id::new("sync_bar");
        let sync_layer = ctx.layer(sync_id, Order::Bar);
        let mut sync_ui = Ui::new(ctx, sync_layer, sync_id, sync_rect);
        if sync_ui.add(Button::new("Sync").small()).clicked() {
            self.reload_from_defaults();
        }

        if self.showing_reset_confirm {
            let modal_rect = Rect::from_center_size(screen.center(), vec2(360.0, 170.0));
            Panel::new("reset_modal", modal_rect)
                .order(Order::Modal)
                .corner(24.0)
                .padding(20.0)
                .show(ctx, |ui| {
                    ui.heading("Reset All App Volumes?");
                    ui.caption("Clears all persisted per-app volumes and mute states in UserDefaults.");
                    ui.space(12.0);
                    ui.horizontal(|ui| {
                        if ui.button("Cancel").clicked() {
                            self.showing_reset_confirm = false;
                        }
                        if ui.prominent_button("Reset to 100%").clicked() {
                            defaults::reset_all_volumes(
                                &mut self.settings.persisted_volumes,
                                &mut self.settings.persisted_muted,
                            );
                            self.showing_reset_confirm = false;
                            self.status_note = Some("Volumes cleared".to_string());
                        }
                    });
                });
        }
    }
}

fn focus_section(ui: &mut Ui, title: &str, appear: f32, f: impl FnOnce(&mut Ui)) {
    let (_, rect) = ui.scope(|ui| section(ui, title, f));
    if appear < 0.995 {
        ui.painter().blur(rect, 20.0, APPEAR_BLUR * (1.0 - appear));
    }
}

impl ScindoSettingsApp {
    fn render_general_tab(&mut self, ui: &mut Ui, appear: f32) {
        focus_section(ui, "System & Startup", appear, |ui| {
            ui.spacing = 4.0;
            let mut launch = self.settings.launch_at_login;
            SettingsRow::new("Launch at Login")
                .icon(Icon::Home, MONO_ICON_BRIGHT)
                .show(ui, |ui| {
                    if ui.add(Toggle::new(&mut launch).tint(MONO_TOGGLE_ON)).changed() {
                        self.settings.launch_at_login = launch;
                        defaults::write_bool(keys::LAUNCH_AT_LOGIN, launch);
                    }
                });
            ui.separator();
            SettingsRow::new("Join All Spaces & Fullscreen")
                .icon(Icon::Layers, MONO_ICON_MID)
                .show(ui, |ui| {
                    ui.caption("Active");
                });
        });

        focus_section(ui, "Global Keyboard Shortcuts", appear, |ui| {
            ui.spacing = 4.0;
            let mut hotkeys = self.settings.global_hotkeys_enabled;
            SettingsRow::new("Enable Global Shortcuts")
                .icon(Icon::Keyboard, MONO_ICON_BRIGHT)
                .show(ui, |ui| {
                    if ui.add(Toggle::new(&mut hotkeys).tint(MONO_TOGGLE_ON)).changed() {
                        self.settings.global_hotkeys_enabled = hotkeys;
                        defaults::write_bool(keys::GLOBAL_HOTKEYS_ENABLED, hotkeys);
                    }
                });

            if self.settings.global_hotkeys_enabled {
                for (label, keys_str) in [
                    ("Toggle Dial Visibility", "⌥ D"),
                    ("Toggle App Volumes Mixer", "⌥ M"),
                    ("Switch to Next App", "⌥ →"),
                    ("Switch to Previous App", "⌥ ←"),
                    ("Selected App Volume Up (+5%)", "⌥ ↑"),
                    ("Selected App Volume Down (-5%)", "⌥ ↓"),
                    ("Toggle Mute Selected App", "⌥ ⇧ M"),
                ] {
                    ui.separator();
                    SettingsRow::new(label).show(ui, |ui| {
                        ui.caption(keys_str);
                    });
                }
            }
        });

        focus_section(ui, "Resting & Idle Behavior", appear, |ui| {
            ui.spacing = 4.0;
            let mut auto_tuck = self.settings.auto_tuck;
            SettingsRow::new("Auto-Tuck at Screen Edge")
                .icon(Icon::Moon, MONO_ICON_MID)
                .show(ui, |ui| {
                    if ui.add(Toggle::new(&mut auto_tuck).tint(MONO_TOGGLE_ON)).changed() {
                        self.settings.auto_tuck = auto_tuck;
                        defaults::write_bool(keys::AUTO_TUCK, auto_tuck);
                    }
                });
            ui.separator();
            let mut attached = self.settings.attached_to_edge;
            SettingsRow::new("Attach to Screen Edge")
                .icon(Icon::Window, MONO_ICON_MID)
                .show(ui, |ui| {
                    if ui.add(Toggle::new(&mut attached).tint(MONO_TOGGLE_ON)).changed() {
                        self.settings.attached_to_edge = attached;
                        defaults::write_bool(keys::ATTACHED, attached);
                    }
                });
            ui.separator();
            let mut idle_opacity = self.settings.idle_opacity as f32;
            SettingsRow::new(&format!(
                "Idle Dial Opacity ({}%)",
                (idle_opacity * 100.0).round() as i32
            ))
            .icon(Icon::Eye, MONO_ICON_BRIGHT)
            .show(ui, |ui| {
                if ui
                    .add(Slider::new(&mut idle_opacity, 0.20..=1.0).width(170.0).tint(MONO_SLIDER))
                    .changed()
                {
                    self.settings.idle_opacity = idle_opacity as f64;
                    defaults::write_float(keys::IDLE_OPACITY, self.settings.idle_opacity);
                }
            });
        });
    }

    fn render_audio_tab(&mut self, ui: &mut Ui, appear: f32) {
        focus_section(ui, "Dial Gestures & Controls", appear, |ui| {
            ui.spacing = 4.0;
            let mut sens = self.settings.scroll_sensitivity as f32;
            SettingsRow::new(&format!("Scroll Sensitivity ({:.1}x)", sens))
                .icon(Icon::Sliders, MONO_ICON_BRIGHT)
                .show(ui, |ui| {
                    if ui
                        .add(Slider::new(&mut sens, 0.5..=2.5).width(170.0).tint(MONO_SLIDER))
                        .changed()
                    {
                        self.settings.scroll_sensitivity = sens as f64;
                        defaults::write_float(
                            keys::SCROLL_SENSITIVITY,
                            self.settings.scroll_sensitivity,
                        );
                    }
                });
            ui.separator();
            let mut haptic = self.settings.haptic_feedback;
            SettingsRow::new("Haptic Tick Feedback")
                .icon(Icon::Flash, MONO_ICON_MID)
                .show(ui, |ui| {
                    if ui.add(Toggle::new(&mut haptic).tint(MONO_TOGGLE_ON)).changed() {
                        self.settings.haptic_feedback = haptic;
                        defaults::write_bool(keys::HAPTIC_FEEDBACK, haptic);
                    }
                });
        });

        focus_section(ui, "Smart App Filtering", appear, |ui| {
            ui.spacing = 4.0;
            let mut audio_only = self.settings.filter_audio_only;
            SettingsRow::new("Show Active Audio Apps Only")
                .icon(Icon::Music, MONO_ICON_BRIGHT)
                .show(ui, |ui| {
                    if ui.add(Toggle::new(&mut audio_only).tint(MONO_TOGGLE_ON)).changed() {
                        self.settings.filter_audio_only = audio_only;
                        defaults::write_bool(keys::FILTER_AUDIO_ONLY, audio_only);
                    }
                });
        });

        focus_section(ui, "CoreAudio Process Tap Engine", appear, |ui| {
            ui.spacing = 4.0;
            SettingsRow::new("Engine Status (Process Tap)")
                .icon(Icon::Check, MONO_ICON_BRIGHT)
                .show(ui, |ui| {
                    ui.caption("Operational");
                });
            ui.separator();
            SettingsRow::new("Reset All App Volumes")
                .icon(Icon::Volume, MONO_ICON_MID)
                .show(ui, |ui| {
                    if ui.button("Reset to 100%").clicked() {
                        self.showing_reset_confirm = true;
                    }
                });
        });
    }

    fn render_appearance_tab(&mut self, ui: &mut Ui, appear: f32) {
        focus_section(ui, "Interactive Dial Canvas", appear, |ui| {
            ui.spacing = 10.0;
            ui.horizontal(|ui| {
                ui.caption("Live Visualizer");
                let mut mode = self.preview_mode_idx;
                ui.add(Segmented::new(&mut mode, &["Dial Ring", "Resting Bubble"]));
                self.preview_mode_idx = mode;
            });

            let canvas_rect = ui.allocate(vec2(ui.available_width(), 165.0));
            self.draw_live_preview(ui, canvas_rect);

            ui.horizontal(|ui| {
                let mute_label = if self.preview_muted { "Unmute" } else { "Mute" };
                if ui.button(mute_label).clicked() {
                    self.preview_muted = !self.preview_muted;
                }
                let slider_w = (ui.available_width() - 56.0).max(160.0);
                ui.add(
                    Slider::new(&mut self.preview_volume, 0.0..=1.0)
                        .width(slider_w)
                        .tint(MONO_SLIDER),
                );
                ui.caption(&format!(
                    "{}%",
                    (self.preview_volume * 100.0).round() as i32
                ));
            });

            ui.horizontal(|ui| {
                for (label, pct) in [("25%", 0.25), ("50%", 0.50), ("75%", 0.75), ("100%", 1.0)] {
                    if ui.add(Button::new(label).small()).clicked() {
                        self.preview_volume = pct;
                        self.preview_muted = false;
                    }
                }
            });
        });

        focus_section(ui, "Dynamic Per-App Colors", appear, |ui| {
            ui.spacing = 4.0;
            let mut match_app = self.settings.match_app_color;
            SettingsRow::new("Match Selected App Color")
                .icon(Icon::Drop, MONO_ICON_BRIGHT)
                .show(ui, |ui| {
                    if ui.add(Toggle::new(&mut match_app).tint(MONO_TOGGLE_ON)).changed() {
                        self.settings.match_app_color = match_app;
                        defaults::write_bool(keys::MATCH_APP_COLOR, match_app);
                    }
                });
        });

        focus_section(ui, "Dial Accent Themes", appear, |ui| {
            ui.spacing = 4.0;
            for (idx, theme) in AccentTheme::ALL.iter().enumerate() {
                if idx > 0 {
                    ui.separator();
                }
                let is_selected = self.settings.accent_theme == *theme;
                SettingsRow::new(theme.raw_value())
                    .icon(
                        Icon::Palette,
                        if is_selected {
                            MONO_ICON_BRIGHT
                        } else {
                            MONO_ICON_DIM
                        },
                    )
                    .show(ui, |ui| {
                        let btn_label = if is_selected { "Active" } else { "Select" };
                        let clicked = if is_selected {
                            ui.add(Button::new(btn_label).small().prominent()).clicked()
                        } else {
                            ui.add(Button::new(btn_label).small()).clicked()
                        };
                        if clicked {
                            self.settings.accent_theme = *theme;
                            defaults::write_string(keys::ACCENT_THEME, theme.raw_value());
                        }
                    });
            }
        });

        focus_section(ui, "Display Scale & Luminescence", appear, |ui| {
            ui.spacing = 4.0;
            let mut scale = self.settings.dial_scale as f32;
            SettingsRow::new(&format!(
                "Dial Display Scale ({}%)",
                (scale * 100.0).round() as i32
            ))
            .icon(Icon::Grid, MONO_ICON_BRIGHT)
            .show(ui, |ui| {
                if ui
                    .add(Slider::new(&mut scale, 0.85..=1.15).width(170.0).tint(MONO_SLIDER))
                    .changed()
                {
                    self.settings.dial_scale = scale as f64;
                    defaults::write_float(keys::DIAL_SCALE, self.settings.dial_scale);
                }
            });
            ui.separator();
            let mut glow = self.settings.glow_intensity as f32;
            SettingsRow::new(&format!(
                "Caustic Glow Intensity ({}%)",
                (glow * 100.0).round() as i32
            ))
            .icon(Icon::Sun, MONO_ICON_MID)
            .show(ui, |ui| {
                if ui
                    .add(Slider::new(&mut glow, 0.20..=1.0).width(170.0).tint(MONO_SLIDER))
                    .changed()
                {
                    self.settings.glow_intensity = glow as f64;
                    defaults::write_float(keys::GLOW_INTENSITY, self.settings.glow_intensity);
                }
            });
            ui.separator();
            let mut sheen = self.settings.glass_specular_sheen;
            SettingsRow::new("Specular Lens Flare & Reflections")
                .icon(Icon::Sun, MONO_ICON_BRIGHT)
                .show(ui, |ui| {
                    if ui.add(Toggle::new(&mut sheen).tint(MONO_TOGGLE_ON)).changed() {
                        self.settings.glass_specular_sheen = sheen;
                        defaults::write_bool(keys::GLASS_SPECULAR_SHEEN, sheen);
                    }
                });
            ui.separator();
            let mut bounce = self.settings.petal_bounce_enabled;
            SettingsRow::new("Elastic Petal Bounce")
                .icon(Icon::Drop, MONO_ICON_MID)
                .show(ui, |ui| {
                    if ui.add(Toggle::new(&mut bounce).tint(MONO_TOGGLE_ON)).changed() {
                        self.settings.petal_bounce_enabled = bounce;
                        defaults::write_bool(keys::PETAL_BOUNCE_ENABLED, bounce);
                    }
                });
            ui.separator();
            let mut show_pct = self.settings.show_volume_percentage;
            SettingsRow::new("Volume Percentage Overlay")
                .icon(Icon::Sliders, MONO_ICON_MID)
                .show(ui, |ui| {
                    if ui.add(Toggle::new(&mut show_pct).tint(MONO_TOGGLE_ON)).changed() {
                        self.settings.show_volume_percentage = show_pct;
                        defaults::write_bool(keys::SHOW_VOLUME_PERCENTAGE, show_pct);
                    }
                });
        });
    }

    fn render_apps_tab(&mut self, ui: &mut Ui, appear: f32) {
        focus_section(ui, "Filter & Blacklist", appear, |ui| {
            ui.spacing = 8.0;
            let field_w = (ui.available_width() - 128.0).max(200.0);
            let search_w = if self.settings.hidden_apps.is_empty() {
                ui.available_width()
            } else {
                field_w
            };
            ui.horizontal(|ui| {
                ui.add(
                    TextEdit::new(&mut self.app_search_query)
                        .search()
                        .hint("Search persisted bundle IDs...")
                        .width(search_w),
                );
                if !self.settings.hidden_apps.is_empty()
                    && ui
                        .button(&format!("Unhide All ({})", self.settings.hidden_apps.len()))
                        .clicked()
                {
                    self.settings.hidden_apps.clear();
                    defaults::write_hidden_apps(&self.settings.hidden_apps);
                }
            });

            ui.horizontal(|ui| {
                ui.add(
                    TextEdit::new(&mut self.new_blacklist_bundle)
                        .hint("Add bundle ID to hide (e.g. com.apple.finder)")
                        .width(field_w),
                );
                if ui.prominent_button("Hide App").clicked() {
                    let trimmed = self.new_blacklist_bundle.trim().to_string();
                    if !trimmed.is_empty() {
                        self.settings.hidden_apps.insert(trimmed);
                        defaults::write_hidden_apps(&self.settings.hidden_apps);
                        self.new_blacklist_bundle.clear();
                    }
                }
            });
        });

        let mut all_keys: Vec<String> = self
            .settings
            .persisted_volumes
            .keys()
            .chain(self.settings.persisted_muted.keys())
            .chain(self.settings.hidden_apps.iter())
            .cloned()
            .collect();
        all_keys.sort();
        all_keys.dedup();

        let query = self.app_search_query.trim().to_lowercase();
        let filtered: Vec<String> = all_keys
            .into_iter()
            .filter(|k| query.is_empty() || k.to_lowercase().contains(&query))
            .collect();

        focus_section(ui, "Persisted & Blacklisted Apps", appear, |ui| {
            ui.spacing = 4.0;
            if filtered.is_empty() {
                ui.caption("No matching persisted or blacklisted apps found.");
                return;
            }
            for (idx, key) in filtered.iter().enumerate() {
                if idx > 0 {
                    ui.separator();
                }
                let vol = self
                    .settings
                    .persisted_volumes
                    .get(key)
                    .copied()
                    .unwrap_or(1.0);
                let is_hidden = self.settings.hidden_apps.contains(key);
                let muted = self
                    .settings
                    .persisted_muted
                    .get(key)
                    .copied()
                    .unwrap_or(false);

                SettingsRow::new(key)
                    .icon(
                        Icon::Volume,
                        if muted || is_hidden {
                            MONO_ICON_DIM
                        } else {
                            MONO_ICON_BRIGHT
                        },
                    )
                    .show(ui, |ui| {
                        ui.caption(&format!(
                            "{}%{}",
                            (vol * 100.0).round() as i32,
                            if muted { " • Muted" } else { "" }
                        ));
                        let label = if is_hidden { "Unhide" } else { "Hide" };
                        if ui.add(Button::new(label).small()).clicked() {
                            if is_hidden {
                                self.settings.hidden_apps.remove(key);
                            } else {
                                self.settings.hidden_apps.insert(key.clone());
                            }
                            defaults::write_hidden_apps(&self.settings.hidden_apps);
                        }
                    });
            }
        });
    }

    fn draw_live_preview(&self, ui: &mut Ui, rect: Rect) {
        let center = rect.center();
        let scale = self.settings.dial_scale as f32;
        let glow_alpha = if self.preview_muted {
            0.04
        } else {
            (self.settings.glow_intensity as f32) * 0.22
        };

        let pct_label = if self.preview_muted {
            "MUTE".to_string()
        } else {
            format!("{}%", (self.preview_volume * 100.0).round() as i32)
        };
        let label_layout = if self.settings.show_volume_percentage {
            let style = TextStyle::new(11.5 * scale).weight(Weight::Semibold);
            Some(ui.layout_text(&pct_label, &style))
        } else {
            None
        };

        let mut painter = ui.painter();
        painter.fill(rect, 20.0, Color::rgba(0.04, 0.04, 0.05, 0.65));
        painter.stroke(rect, 20.0, 1.0, Color::white(0.12));

        let glow_r = 68.0 * scale;
        painter.fill(
            Rect::from_center_size(center, vec2(glow_r * 2.0, glow_r * 2.0)),
            glow_r,
            Color::white(glow_alpha),
        );

        let mode = if self.preview_mode_idx == 0 {
            PreviewMode::Expanded
        } else {
            PreviewMode::Bubble
        };

        match mode {
            PreviewMode::Expanded => {
                let base_r = 55.0 * scale;
                painter.fill(
                    Rect::from_center_size(center, vec2(base_r * 2.0, base_r * 2.0)),
                    base_r,
                    Color::rgba(0.10, 0.10, 0.12, 0.88),
                );
                painter.stroke(
                    Rect::from_center_size(center, vec2(base_r * 2.0, base_r * 2.0)),
                    base_r,
                    1.0,
                    Color::white(0.20),
                );

                let petal_count = 16usize;
                let active = if self.preview_muted {
                    0
                } else {
                    (self.preview_volume * petal_count as f32).round() as usize
                };

                for i in 0..petal_count {
                    let angle = (i as f32 / petal_count as f32) * TAU - std::f32::consts::FRAC_PI_2;
                    let is_active = i < active;
                    let r_mid = if is_active { 40.0 * scale } else { 38.0 * scale };
                    let petal_center = vec2(
                        center.x + angle.cos() * r_mid,
                        center.y + angle.sin() * r_mid,
                    );
                    let size = if is_active { 4.6 * scale } else { 3.2 * scale };
                    let color = if is_active {
                        Color::white(0.95)
                    } else {
                        Color::white(0.15)
                    };
                    painter.fill(
                        Rect::from_center_size(petal_center, vec2(size * 2.0, size * 2.0)),
                        size,
                        color,
                    );
                }

                let inner_r = 21.0 * scale;
                painter.fill(
                    Rect::from_center_size(center, vec2(inner_r * 2.0, inner_r * 2.0)),
                    inner_r,
                    Color::rgba(0.06, 0.06, 0.08, 0.94),
                );
                if self.settings.glass_specular_sheen {
                    painter.stroke(
                        Rect::from_center_size(center, vec2(inner_r * 2.0, inner_r * 2.0)),
                        inner_r,
                        1.0,
                        Color::white(0.28),
                    );
                }
                if let Some(layout) = label_layout {
                    let pos = center - layout.size * 0.5;
                    painter.text(
                        pos,
                        &layout,
                        if self.preview_muted {
                            Color::gray(0.55)
                        } else {
                            Color::white(0.92)
                        },
                    );
                }
            }
            PreviewMode::Bubble => {
                let r = 27.0 * scale;
                painter.fill(
                    Rect::from_center_size(center, vec2(r * 2.0, r * 2.0)),
                    r,
                    Color::rgba(0.10, 0.10, 0.12, 0.92),
                );
                painter.stroke(
                    Rect::from_center_size(center, vec2(r * 2.0, r * 2.0)),
                    r,
                    1.2,
                    Color::white(0.65),
                );
                if let Some(layout) = label_layout {
                    let pos = center - layout.size * 0.5;
                    painter.text(pos, &layout, Color::white(0.92));
                }
            }
        }
    }
}

fn window_dot_button(ui: &mut Ui, id_str: &str, base: Color, glyph: &str) -> bool {
    let rect = ui.allocate(vec2(15.0, 15.0));
    let resp = ui.ctx.interact(Id::new(id_str), rect, ui.clip, ui.layer, Sense::Click);
    let fill = if resp.hovered() {
        Color::white(0.90)
    } else {
        base.alpha(0.34)
    };
    let style = TextStyle::new(10.5).weight(Weight::Bold);
    let layout = ui.layout_text(glyph, &style);
    let mut painter = ui.painter();
    painter.fill(rect, 7.5, fill);
    painter.stroke(rect, 7.5, 0.8, Color::white(0.32));
    let glyph_color = if resp.hovered() {
        Color::black(0.88)
    } else {
        Color::white(0.55)
    };
    let pos = rect.center() - layout.size * 0.5 - vec2(0.0, 0.5);
    painter.text(pos, &layout, glyph_color);
    resp.clicked()
}
