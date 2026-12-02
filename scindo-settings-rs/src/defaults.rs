use crate::model::{AccentTheme, ScindoSettings};
use serde_json::Value;
use std::collections::{BTreeMap, BTreeSet};
use std::io::Write;
use std::process::{Command, Stdio};
use std::sync::mpsc::{self, Sender};
use std::sync::OnceLock;

pub const DOMAIN: &str = "com.mythreyen.VolumeDialApp";

pub mod keys {
    pub const LAUNCH_AT_LOGIN: &str = "settings.launchAtLogin";
    pub const GLOBAL_HOTKEYS_ENABLED: &str = "settings.globalHotkeysEnabled";
    pub const IDLE_OPACITY: &str = "settings.idleOpacity";
    pub const SCROLL_SENSITIVITY: &str = "settings.scrollSensitivity";
    pub const HAPTIC_FEEDBACK: &str = "settings.hapticFeedback";
    pub const ACCENT_THEME: &str = "settings.accentTheme";
    pub const MATCH_APP_COLOR: &str = "settings.matchAppColor";
    pub const DIAL_SCALE: &str = "settings.dialScale";
    pub const GLOW_INTENSITY: &str = "settings.glowIntensity";
    pub const GLASS_SPECULAR_SHEEN: &str = "settings.glassSpecularSheen";
    pub const PETAL_BOUNCE_ENABLED: &str = "settings.petalBounceEnabled";
    pub const SHOW_VOLUME_PERCENTAGE: &str = "settings.showVolumePercentage";

    pub const AUTO_TUCK: &str = "dock.autoTuck";
    pub const ATTACHED: &str = "dock.attached";

    pub const FILTER_AUDIO_ONLY: &str = "audio.filterAudioOnly";
    pub const PERSISTED_VOLUMES: &str = "audio.persisted.volumes";
    pub const PERSISTED_MUTED: &str = "audio.persisted.muted";
    pub const PERSISTED_HIDDEN: &str = "audio.persisted.hidden";
}

pub fn load_settings() -> Result<ScindoSettings, String> {
    let export = Command::new("defaults")
        .args(["export", DOMAIN, "-"])
        .output()
        .map_err(|e| format!("Failed to run defaults export: {e}"))?;

    if !export.status.success() {
        return Ok(ScindoSettings::default());
    }

    let mut plutil = Command::new("plutil")
        .args(["-convert", "json", "-o", "-", "-"])
        .stdin(Stdio::piped())
        .stdout(Stdio::piped())
        .stderr(Stdio::piped())
        .spawn()
        .map_err(|e| format!("Failed to spawn plutil: {e}"))?;

    if let Some(mut stdin) = plutil.stdin.take() {
        stdin
            .write_all(&export.stdout)
            .map_err(|e| format!("Failed to write plist to plutil: {e}"))?;
    }

    let json_out = plutil
        .wait_with_output()
        .map_err(|e| format!("Failed to wait for plutil: {e}"))?;

    if !json_out.status.success() {
        return Err(String::from_utf8_lossy(&json_out.stderr).to_string());
    }

    let root: Value = serde_json::from_slice(&json_out.stdout)
        .map_err(|e| format!("Failed to parse UserDefaults JSON: {e}"))?;

    let mut s = ScindoSettings::default();
    let Some(obj) = root.as_object() else {
        return Ok(s);
    };

    if let Some(v) = obj.get(keys::LAUNCH_AT_LOGIN).and_then(Value::as_bool) {
        s.launch_at_login = v;
    }
    if let Some(v) = obj.get(keys::GLOBAL_HOTKEYS_ENABLED).and_then(Value::as_bool) {
        s.global_hotkeys_enabled = v;
    }
    if let Some(v) = obj.get(keys::AUTO_TUCK).and_then(Value::as_bool) {
        s.auto_tuck = v;
    }
    if let Some(v) = obj.get(keys::ATTACHED).and_then(Value::as_bool) {
        s.attached_to_edge = v;
    }
    if let Some(v) = obj.get(keys::IDLE_OPACITY).and_then(Value::as_f64) {
        s.idle_opacity = v.clamp(0.20, 1.0);
    }
    if let Some(v) = obj.get(keys::SCROLL_SENSITIVITY).and_then(Value::as_f64) {
        s.scroll_sensitivity = v.clamp(0.25, 3.0);
    }
    if let Some(v) = obj.get(keys::HAPTIC_FEEDBACK).and_then(Value::as_bool) {
        s.haptic_feedback = v;
    }
    if let Some(v) = obj.get(keys::FILTER_AUDIO_ONLY).and_then(Value::as_bool) {
        s.filter_audio_only = v;
    }
    if let Some(v) = obj.get(keys::MATCH_APP_COLOR).and_then(Value::as_bool) {
        s.match_app_color = v;
    }
    if let Some(v) = obj.get(keys::ACCENT_THEME).and_then(Value::as_str) {
        s.accent_theme = AccentTheme::from_raw(v);
    }
    if let Some(v) = obj.get(keys::DIAL_SCALE).and_then(Value::as_f64) {
        s.dial_scale = v.clamp(0.85, 1.15);
    }
    if let Some(v) = obj.get(keys::GLOW_INTENSITY).and_then(Value::as_f64) {
        s.glow_intensity = v.clamp(0.20, 1.0);
    }
    if let Some(v) = obj.get(keys::GLASS_SPECULAR_SHEEN).and_then(Value::as_bool) {
        s.glass_specular_sheen = v;
    }
    if let Some(v) = obj.get(keys::PETAL_BOUNCE_ENABLED).and_then(Value::as_bool) {
        s.petal_bounce_enabled = v;
    }
    if let Some(v) = obj.get(keys::SHOW_VOLUME_PERCENTAGE).and_then(Value::as_bool) {
        s.show_volume_percentage = v;
    }

    if let Some(map) = obj.get(keys::PERSISTED_VOLUMES).and_then(Value::as_object) {
        s.persisted_volumes = map
            .iter()
            .filter_map(|(k, v)| v.as_f64().map(|f| (k.clone(), f)))
            .collect();
    }
    if let Some(map) = obj.get(keys::PERSISTED_MUTED).and_then(Value::as_object) {
        s.persisted_muted = map
            .iter()
            .filter_map(|(k, v)| v.as_bool().map(|b| (k.clone(), b)))
            .collect();
    }
    if let Some(arr) = obj.get(keys::PERSISTED_HIDDEN).and_then(Value::as_array) {
        s.hidden_apps = arr
            .iter()
            .filter_map(|v| v.as_str().map(str::to_string))
            .collect();
    }

    Ok(s)
}

enum WriteOp {
    Bool(String, bool),
    Float(String, f64),
    Str(String, String),
    Hidden(BTreeSet<String>),
    ResetVolumes,
}

fn writer_tx() -> &'static Sender<WriteOp> {
    static TX: OnceLock<Sender<WriteOp>> = OnceLock::new();
    TX.get_or_init(|| {
        let (tx, rx) = mpsc::channel::<WriteOp>();
        std::thread::spawn(move || {
            while let Ok(first) = rx.recv() {
                // Coalesce burst slider updates waiting in the channel
                let mut ops = vec![first];
                while let Ok(next) = rx.try_recv() {
                    ops.push(next);
                }

                // Deduplicate consecutive float updates for the same key
                let mut filtered: Vec<WriteOp> = Vec::with_capacity(ops.len());
                for op in ops {
                    if let WriteOp::Float(ref k, _) = op {
                        if let Some(pos) = filtered
                            .iter()
                            .position(|prev| matches!(prev, WriteOp::Float(pk, _) if pk == k))
                        {
                            filtered.remove(pos);
                        }
                    }
                    filtered.push(op);
                }

                for op in filtered {
                    match op {
                        WriteOp::Bool(key, value) => {
                            let val = if value { "TRUE" } else { "FALSE" };
                            let _ = Command::new("defaults")
                                .args(["write", DOMAIN, &key, "-bool", val])
                                .status();
                        }
                        WriteOp::Float(key, value) => {
                            let _ = Command::new("defaults")
                                .args(["write", DOMAIN, &key, "-float", &format!("{value:.4}")])
                                .status();
                        }
                        WriteOp::Str(key, value) => {
                            let _ = Command::new("defaults")
                                .args(["write", DOMAIN, &key, "-string", &value])
                                .status();
                        }
                        WriteOp::Hidden(hidden) => {
                            if hidden.is_empty() {
                                let _ = Command::new("defaults")
                                    .args(["write", DOMAIN, keys::PERSISTED_HIDDEN, "-array"])
                                    .status();
                            } else {
                                let mut args = vec![
                                    "write".to_string(),
                                    DOMAIN.to_string(),
                                    keys::PERSISTED_HIDDEN.to_string(),
                                    "-array".to_string(),
                                ];
                                args.extend(hidden);
                                let _ = Command::new("defaults").args(&args).status();
                            }
                        }
                        WriteOp::ResetVolumes => {
                            let _ = Command::new("defaults")
                                .args(["delete", DOMAIN, keys::PERSISTED_VOLUMES])
                                .status();
                            let _ = Command::new("defaults")
                                .args(["delete", DOMAIN, keys::PERSISTED_MUTED])
                                .status();
                        }
                    }
                }
                notify_swift_app();
            }
        });
        tx
    })
}

pub fn write_bool(key: &str, value: bool) {
    let _ = writer_tx().send(WriteOp::Bool(key.to_string(), value));
}

pub fn write_float(key: &str, value: f64) {
    let _ = writer_tx().send(WriteOp::Float(key.to_string(), value));
}

pub fn write_string(key: &str, value: &str) {
    let _ = writer_tx().send(WriteOp::Str(key.to_string(), value.to_string()));
}

pub fn write_hidden_apps(hidden: &BTreeSet<String>) {
    let _ = writer_tx().send(WriteOp::Hidden(hidden.clone()));
}

pub fn reset_all_volumes(
    volumes: &mut BTreeMap<String, f64>,
    muted: &mut BTreeMap<String, bool>,
) {
    volumes.clear();
    muted.clear();
    let _ = writer_tx().send(WriteOp::ResetVolumes);
}

#[link(name = "CoreFoundation", kind = "framework")]
extern "C" {
    fn CFNotificationCenterGetDistributedCenter() -> *mut std::ffi::c_void;
    fn CFNotificationCenterPostNotification(
        center: *mut std::ffi::c_void,
        name: *const std::ffi::c_void,
        object: *const std::ffi::c_void,
        user_info: *const std::ffi::c_void,
        deliver_immediately: u8,
    );
    fn CFStringCreateWithCString(
        alloc: *const std::ffi::c_void,
        c_str: *const std::ffi::c_char,
        encoding: u32,
    ) -> *const std::ffi::c_void;
    fn CFRelease(cf: *const std::ffi::c_void);
}

fn notify_swift_app() {
    const UTF8_ENCODING: u32 = 0x0800_0100;
    const NOTIF_NAME: &[u8] = b"com.mythreyen.VolumeDialApp.settingsDidChange\0";
    unsafe {
        let center = CFNotificationCenterGetDistributedCenter();
        if center.is_null() {
            return;
        }
        let name = CFStringCreateWithCString(
            std::ptr::null(),
            NOTIF_NAME.as_ptr().cast(),
            UTF8_ENCODING,
        );
        if !name.is_null() {
            CFNotificationCenterPostNotification(
                center,
                name,
                std::ptr::null(),
                std::ptr::null(),
                1,
            );
            CFRelease(name);
        }
    }
}
