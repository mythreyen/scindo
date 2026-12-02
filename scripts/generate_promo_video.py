#!/usr/bin/env python3
"""
Generate an Apple-Style Product Launch Film for Scindo.
Creates a 1080p 60fps cinematic video with custom ambient electronic sound design.
Output: assets/scindo-product-film.mp4
"""

import os
import sys
import math
import struct
import subprocess
import time
import wave
import numpy as np
from PIL import Image, ImageDraw, ImageFont, ImageFilter, ImageEnhance

# Video Settings
WIDTH = 1920
HEIGHT = 1080
FPS = 60
TOTAL_SECONDS = 38.0
TOTAL_FRAMES = int(TOTAL_SECONDS * FPS)  # 2280 frames
SAMPLE_RATE = 48000

ASSETS_DIR = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", "assets"))
OUTPUT_VIDEO = os.path.join(ASSETS_DIR, "scindo-product-film.mp4")
TEMP_AUDIO = "/tmp/scindo_film_audio.wav"

# Fonts
FONT_REGULAR_PATH = "/System/Library/Fonts/SFNS.ttf"
FONT_ROUNDED_PATH = "/System/Library/Fonts/SFNSRounded.ttf"
if not os.path.exists(FONT_REGULAR_PATH):
    FONT_REGULAR_PATH = "/System/Library/Fonts/HelveticaNeue.ttc"
if not os.path.exists(FONT_ROUNDED_PATH):
    FONT_ROUNDED_PATH = FONT_REGULAR_PATH

def get_font(size, rounded=False):
    path = FONT_ROUNDED_PATH if rounded else FONT_REGULAR_PATH
    try:
        return ImageFont.truetype(path, int(size))
    except Exception:
        return ImageFont.load_default()

# Easing functions
def ease_in_out(t):
    """Smooth Hermite / cubic easing."""
    t = max(0.0, min(1.0, t))
    return t * t * (3.0 - 2.0 * t)

def ease_out_cubic(t):
    t = max(0.0, min(1.0, t)) - 1.0
    return t * t * t + 1.0

def ease_in_cubic(t):
    t = max(0.0, min(1.0, t))
    return t * t * t

def ease_out_expo(t):
    if t >= 1.0: return 1.0
    return 1.0 - math.pow(2.0, -10.0 * t)

# Load Source Assets
print("==> Loading source product captures...")
img_hero = Image.open(os.path.join(ASSETS_DIR, "scindo-hero.png")).convert("RGBA")
img_features = Image.open(os.path.join(ASSETS_DIR, "scindo-features-bento.png")).convert("RGBA")
img_detail = Image.open(os.path.join(ASSETS_DIR, "scindo-dial-detail.png")).convert("RGBA")
img_radial = Image.open(os.path.join(ASSETS_DIR, "scindo-radial-menu.png")).convert("RGBA")
img_settings = Image.open(os.path.join(ASSETS_DIR, "scindo-settings.png")).convert("RGBA")

# =============================================================================
# AUDIO SYNTHESIS: Ambient Apple-Style Soundtrack
# =============================================================================
def generate_soundtrack(output_path, duration_sec):
    print("==> Synthesizing Apple-style cinematic audio track...")
    total_samples = int(duration_sec * SAMPLE_RATE)
    time_arr = np.linspace(0, duration_sec, total_samples, endpoint=False)
    
    # Left & Right audio channels (stereo)
    audio_l = np.zeros(total_samples, dtype=np.float32)
    audio_r = np.zeros(total_samples, dtype=np.float32)
    
    # Helper: Add sine wave with envelope
    def add_tone(freq, start_sec, dur_sec, amp, pan=0.0, harmonics=[1.0, 0.4, 0.15]):
        s_idx = int(start_sec * SAMPLE_RATE)
        e_idx = min(total_samples, int((start_sec + dur_sec) * SAMPLE_RATE))
        count = e_idx - s_idx
        if count <= 0: return
        t_local = np.linspace(0, dur_sec, count, endpoint=False)
        
        # Envelope: Attack (15%), Sustain, Release (35%)
        att = int(count * 0.15)
        rel = int(count * 0.35)
        sus = count - att - rel
        env = np.concatenate([
            np.linspace(0, 1, att),
            np.ones(max(0, sus)),
            np.linspace(1, 0, rel)
        ])[:count]
        
        sig = np.zeros(count, dtype=np.float32)
        for h_idx, h_amp in enumerate(harmonics):
            sig += h_amp * np.sin(2.0 * np.pi * freq * (h_idx + 1) * t_local)
        sig *= (amp * env)
        
        pan_l = 0.5 * (1.0 - pan)
        pan_r = 0.5 * (1.0 + pan)
        audio_l[s_idx:e_idx] += sig * pan_l
        audio_r[s_idx:e_idx] += sig * pan_r

    # Helper: Sub-bass drop
    def add_sub_bass(start_sec, dur_sec, start_freq=90.0, end_freq=38.0, amp=0.45):
        s_idx = int(start_sec * SAMPLE_RATE)
        e_idx = min(total_samples, int((start_sec + dur_sec) * SAMPLE_RATE))
        count = e_idx - s_idx
        if count <= 0: return
        t = np.linspace(0, 1, count, endpoint=False)
        # Exponential pitch drop
        freqs = start_freq * np.power(end_freq / start_freq, t)
        phase = 2.0 * np.pi * np.cumsum(freqs) / SAMPLE_RATE
        env = np.exp(-3.5 * t)
        sig = amp * np.sin(phase) * env
        audio_l[s_idx:e_idx] += sig * 0.5
        audio_r[s_idx:e_idx] += sig * 0.5

    # Helper: Crystal Chime Arpeggio
    def add_chime_arpeggio(start_sec, chord_freqs, note_spacing=0.07, note_dur=0.7, amp=0.18, pan_start=-0.6, pan_end=0.6):
        for idx, f in enumerate(chord_freqs):
            t_note = start_sec + idx * note_spacing
            pan = pan_start + (pan_end - pan_start) * (idx / max(1, len(chord_freqs) - 1))
            add_tone(f, t_note, note_dur, amp, pan=pan, harmonics=[1.0, 0.35, 0.08, 0.02])

    # 1. Warm Ambient Drone Foundation (Eb Major / C Minor)
    # Chord 1: 0s to 10s (Eb maj7: Eb2, Bb2, G3, D4)
    drone_notes_1 = [77.78, 116.54, 196.00, 293.66]
    for n in drone_notes_1:
        add_tone(n, 0.2, 10.5, 0.12, pan=np.random.uniform(-0.3, 0.3), harmonics=[1.0, 0.5, 0.2, 0.05])

    # Chord 2: 10s to 18s (C min9: C2, G2, Eb3, Bb3, D4)
    drone_notes_2 = [65.41, 98.00, 155.56, 233.08, 293.66]
    for n in drone_notes_2:
        add_tone(n, 10.0, 8.5, 0.14, pan=np.random.uniform(-0.3, 0.3), harmonics=[1.0, 0.55, 0.22, 0.06])

    # Chord 3: 18s to 25s (Ab maj9: Ab2, Eb3, G3, C4)
    drone_notes_3 = [103.83, 155.56, 196.00, 261.63]
    for n in drone_notes_3:
        add_tone(n, 17.5, 7.5, 0.15, pan=np.random.uniform(-0.3, 0.3), harmonics=[1.0, 0.5, 0.2, 0.05])

    # Chord 4: 25s to 33s (F min9 / Bb: Bb1, F2, D3, F3, A3)
    drone_notes_4 = [58.27, 87.31, 146.83, 174.61, 220.00]
    for n in drone_notes_4:
        add_tone(n, 24.5, 8.5, 0.15, pan=np.random.uniform(-0.3, 0.3), harmonics=[1.0, 0.5, 0.2, 0.05])

    # Chord 5: 33s to 40s (Eb maj add9 Finale: Eb2, G2, Bb2, F3, G3, D4)
    drone_notes_5 = [77.78, 98.00, 116.54, 174.61, 196.00, 293.66]
    for n in drone_notes_5:
        add_tone(n, 32.5, 7.5, 0.18, pan=np.random.uniform(-0.3, 0.3), harmonics=[1.0, 0.6, 0.25, 0.08])

    # 2. Sub-Bass Transition Hits
    add_sub_bass(0.5, 2.5, 75.0, 36.0, amp=0.35)
    add_sub_bass(5.0, 2.8, 85.0, 38.0, amp=0.50)
    add_sub_bass(10.5, 2.6, 90.0, 40.0, amp=0.48)
    add_sub_bass(17.5, 2.5, 80.0, 38.0, amp=0.42)
    add_sub_bass(24.0, 2.5, 85.0, 38.0, amp=0.45)
    add_sub_bass(30.5, 2.5, 80.0, 36.0, amp=0.42)
    add_sub_bass(35.5, 3.5, 95.0, 34.0, amp=0.55)

    # 3. Crystal Acoustic Chimes & Kinetic Accents
    # Intro hook
    add_chime_arpeggio(2.8, [587.33, 880.00, 1174.66], note_spacing=0.08, note_dur=0.8, amp=0.12)
    # Reveal
    add_chime_arpeggio(5.2, [622.25, 932.33, 1244.51, 1567.98], note_spacing=0.06, note_dur=1.0, amp=0.20)
    # Adaptive Colors Switch Chimes (Spotify -> Apple Music -> Arc -> Discord)
    add_chime_arpeggio(11.2, [523.25, 659.25, 783.99, 1046.50], note_spacing=0.05, note_dur=0.9, amp=0.18) # Spotify green
    add_chime_arpeggio(13.2, [587.33, 739.99, 880.00, 1174.66], note_spacing=0.05, note_dur=0.9, amp=0.18) # Apple Music coral
    add_chime_arpeggio(15.2, [659.25, 830.61, 987.77, 1318.51], note_spacing=0.05, note_dur=0.9, amp=0.18) # Arc sunset
    # Bezel Docking chime
    add_chime_arpeggio(18.0, [466.16, 698.46, 932.33, 1396.91], note_spacing=0.07, note_dur=1.1, amp=0.20)
    # Radial Switcher bloom chime
    add_chime_arpeggio(24.3, [587.33, 783.99, 987.77, 1174.66, 1567.98], note_spacing=0.05, note_dur=1.2, amp=0.22)
    # Settings window glide
    add_chime_arpeggio(30.8, [523.25, 783.99, 1046.50, 1318.51], note_spacing=0.06, note_dur=1.0, amp=0.18)
    # Grand Finale Chime
    add_chime_arpeggio(35.8, [622.25, 932.33, 1244.51, 1567.98, 1864.66, 2489.02], note_spacing=0.06, note_dur=2.5, amp=0.25)

    # 4. Master Soft Limiting & Fade Out
    max_val = max(np.max(np.abs(audio_l)), np.max(np.abs(audio_r)), 1e-4)
    target_peak = 0.88
    audio_l = (audio_l / max_val) * target_peak
    audio_r = (audio_r / max_val) * target_peak

    # Fade out last 2 seconds
    fade_len = int(2.0 * SAMPLE_RATE)
    fade_curve = np.linspace(1.0, 0.0, fade_len)
    audio_l[-fade_len:] *= fade_curve
    audio_r[-fade_len:] *= fade_curve

    # Convert to 16-bit PCM WAV
    int_l = np.clip(audio_l * 32767.0, -32768, 32767).astype(np.int16)
    int_r = np.clip(audio_r * 32767.0, -32768, 32767).astype(np.int16)
    stereo_interleaved = np.empty((total_samples * 2,), dtype=np.int16)
    stereo_interleaved[0::2] = int_l
    stereo_interleaved[1::2] = int_r

    with wave.open(output_path, "wb") as wf:
        wf.setnchannels(2)
        wf.setsampwidth(2)
        wf.setframerate(SAMPLE_RATE)
        wf.writeframes(stereo_interleaved.tobytes())
    print("  -> Sound track synthesized:", output_path)

# =============================================================================
# CINEMATIC COMPOSITOR & FRAME GENERATION
# =============================================================================

def draw_apple_typography(draw, eyebrow="", headline="", subtitle="", center_x=WIDTH//2, center_y=160, alpha=1.0, font_scale=1.0, align="center"):
    """Draws typography in Apple SF Pro style with pristine tracking and contrast."""
    if alpha <= 0.01: return
    a = int(255 * alpha)
    anchor = "mm" if align == "center" else "lm"
    text_x = center_x

    # Eyebrow
    if eyebrow:
        eyebrow_font = get_font(int(19 * font_scale), rounded=False)
        spaced_eyebrow = "  ".join(list(eyebrow.upper()))
        draw.text((text_x, center_y - int(48 * font_scale)), spaced_eyebrow, font=eyebrow_font, fill=(160, 160, 175, a), anchor=anchor)

    # Headline
    if headline:
        headline_font = get_font(int(56 * font_scale), rounded=True)
        draw.text((text_x, center_y), headline, font=headline_font, fill=(255, 255, 255, a), anchor=anchor)

    # Subtitle
    if subtitle:
        sub_font = get_font(int(22 * font_scale), rounded=False)
        draw.text((text_x, center_y + int(48 * font_scale)), subtitle, font=sub_font, fill=(180, 185, 200, int(a * 0.90)), anchor=anchor)

def render_frame(frame_idx):
    """Renders frame `frame_idx` (0 .. TOTAL_FRAMES-1) into an RGB image."""
    t = frame_idx / FPS
    
    # Base Obsidian Space Canvas
    img = Image.new("RGBA", (WIDTH, HEIGHT), (8, 8, 13, 255))
    draw = ImageDraw.Draw(img)

    # =========================================================================
    # ACT 1: THE TEASER (0.0s – 4.5s, frames 0 – 270)
    # =========================================================================
    if t < 4.5:
        pulse = 0.5 + 0.5 * math.sin(t * 1.8)
        glow_size = int(540 + 80 * pulse)
        glow_img = Image.new("RGBA", (glow_size, glow_size), (0, 0, 0, 0))
        gdraw = ImageDraw.Draw(glow_img)
        gdraw.ellipse([0, 0, glow_size, glow_size], fill=(29, 185, 84, int(22 * pulse)))
        glow_img = glow_img.filter(ImageFilter.GaussianBlur(95))
        img.alpha_composite(glow_img, (WIDTH // 2 - glow_size // 2, HEIGHT // 2 - glow_size // 2))

        if t < 2.6:
            p_alpha = 1.0
            if t < 1.0:
                p_alpha = ease_out_cubic(t / 1.0)
            elif t > 1.9:
                p_alpha = max(0.0, 1.0 - (t - 1.9) / 0.7)
            
            draw_apple_typography(
                draw,
                eyebrow="MACOS AUDIO",
                headline="Sound on Mac has always been all or nothing.",
                subtitle="One global volume slider. Zero individual control.",
                center_y=HEIGHT // 2,
                alpha=p_alpha
            )
        else:
            t_rel = t - 2.6
            u_alpha = 1.0
            if t_rel < 0.8:
                u_alpha = ease_out_cubic(t_rel / 0.8)
            elif t > 3.8:
                u_alpha = max(0.0, 1.0 - (t - 3.8) / 0.7)

            draw_apple_typography(
                draw,
                headline="Until now.",
                center_y=HEIGHT // 2,
                alpha=u_alpha,
                font_scale=1.25
            )

    # =========================================================================
    # ACT 2: THE INTRODUCTION (4.5s – 10.0s, frames 270 – 600)
    # Full-bleed Desktop Free Floating with Push-in Zoom
    # =========================================================================
    elif t < 10.0:
        t_rel = t - 4.5
        dur = 5.5
        prog = t_rel / dur
        
        # Base scale to fill 1920x1080 without black borders is 1.62. Push-in to 1.88.
        zoom = 1.62 + 0.26 * ease_in_out(prog)
        
        alpha = 1.0
        if t_rel < 0.8:
            alpha = ease_out_cubic(t_rel / 0.8)
        elif t_rel > dur - 0.7:
            alpha = max(0.0, (dur - t_rel) / 0.7)

        target_w = int(img_hero.width * zoom)
        target_h = int(img_hero.height * zoom)
        scaled_hero = img_hero.resize((target_w, target_h), Image.Resampling.LANCZOS)
        
        dial_center_x = int(600 * zoom)
        dial_center_y = int(410 * zoom)
        
        crop_x = dial_center_x - WIDTH // 2
        crop_y = dial_center_y - (HEIGHT // 2 + 50)
        crop_x = max(0, min(scaled_hero.width - WIDTH, crop_x))
        crop_y = max(0, min(scaled_hero.height - HEIGHT, crop_y))
        
        frame_crop = scaled_hero.crop((crop_x, crop_y, crop_x + WIDTH, crop_y + HEIGHT))
        
        if alpha < 0.99:
            frame_crop.putalpha(int(255 * alpha))
        img.alpha_composite(frame_crop, (0, 0))

        # Typography Overlay
        text_alpha = 1.0
        if t_rel < 1.0:
            text_alpha = ease_out_cubic(t_rel / 1.0)
        elif t_rel > dur - 0.9:
            text_alpha = max(0.0, (dur - t_rel) / 0.9)
            
        draw_apple_typography(
            draw,
            eyebrow="INTRODUCING SCINDO",
            headline="Liquid Glass Audio Control.",
            subtitle="Independent volume per application. Anywhere on your desktop.",
            center_y=135,
            alpha=text_alpha
        )

    # =========================================================================
    # ACT 3: DYNAMIC ADAPTIVE COLOR INTELLIGENCE (10.0s – 16.5s, frames 600 – 990)
    # 4 Dials side-by-side in Studio Void
    # =========================================================================
    elif t < 16.5:
        t_rel = t - 10.0
        dur = 6.5
        prog = t_rel / dur
        
        alpha = 1.0
        if t_rel < 0.8:
            alpha = ease_out_cubic(t_rel / 0.8)
        elif t_rel > dur - 0.7:
            alpha = max(0.0, (dur - t_rel) / 0.7)

        # Scale 4 dials image to fit nicely in the studio void
        zoom = 1.62 + 0.10 * math.sin(prog * math.pi)
        scaled = img_detail.resize((int(img_detail.width * zoom), int(img_detail.height * zoom)), Image.Resampling.LANCZOS)

        pos_x = (WIDTH - scaled.width) // 2
        pos_y = HEIGHT // 2 - 40

        if alpha < 0.99:
            scaled.putalpha(int(255 * alpha))
        img.alpha_composite(scaled, (pos_x, pos_y))

        # Dynamic subtitles
        sub_text = "Live CoreAudio process taps with real-time icon palette illumination."
        if t_rel < 1.8:
            sub_text = "Spotify (Emerald Green)  •  Apple Music (Coral Pink)  •  Arc (Sunset)  •  Discord (Blurple)"
        elif t_rel < 4.5:
            sub_text = "Pills illuminate dynamically with the signature color of whichever app is active."

        draw_apple_typography(
            draw,
            eyebrow="ADAPTIVE INTELLIGENCE",
            headline="Every App. Its Signature Light.",
            subtitle=sub_text,
            center_y=150,
            alpha=alpha
        )

    # =========================================================================
    # ACT 4: MAGNETIC BEZEL DOCKING (16.5s – 23.0s, frames 990 – 1380)
    # Full-bleed Bezel Docking Pan Across Wallpaper
    # =========================================================================
    elif t < 23.0:
        t_rel = t - 16.5
        dur = 6.5
        prog = t_rel / dur

        alpha = 1.0
        if t_rel < 0.8:
            alpha = ease_out_cubic(t_rel / 0.8)
        elif t_rel > dur - 0.7:
            alpha = max(0.0, (dur - t_rel) / 0.7)

        # Base scale to fill 1920x1080 without black borders is 1.62
        zoom = 1.65 + 0.12 * math.sin(prog * math.pi)
        target_w = int(img_features.width * zoom)
        target_h = int(img_features.height * zoom)
        scaled = img_features.resize((target_w, target_h), Image.Resampling.LANCZOS)

        # Smooth horizontal camera pan across wallpaper
        pan = ease_in_out(prog)
        cam_x = (1.0 - pan) * (target_w - WIDTH) * 0.95 + pan * (target_w - WIDTH) * 0.05
        cam_y = (target_h - HEIGHT) * 0.45

        crop_x = int(max(0, min(scaled.width - WIDTH, cam_x)))
        crop_y = int(max(0, min(scaled.height - HEIGHT, cam_y)))

        frame_crop = scaled.crop((crop_x, crop_y, crop_x + WIDTH, crop_y + HEIGHT))
        if alpha < 0.99:
            frame_crop.putalpha(int(255 * alpha))
        img.alpha_composite(frame_crop, (0, 0))

        draw_apple_typography(
            draw,
            eyebrow="MAGNETIC BEZEL DOCKING",
            headline="Out of your way. At a glance.",
            subtitle="Submerges into screen borders. Auto-tucks into a living liquid resting bubble.",
            center_y=135,
            alpha=alpha
        )

    # =========================================================================
    # ACT 5: TACTILE RADIAL SWITCHER (23.0s – 29.0s, frames 1380 – 1740)
    # Split Layout: Radial Switcher on Left, Apple Typography on Right
    # =========================================================================
    elif t < 29.0:
        t_rel = t - 23.0
        dur = 6.0
        prog = t_rel / dur

        alpha = 1.0
        if t_rel < 0.8:
            alpha = ease_out_cubic(t_rel / 0.8)
        elif t_rel > dur - 0.7:
            alpha = max(0.0, (dur - t_rel) / 0.7)

        # Left side: Radial Switcher scaled to 720x720
        zoom = 1.34 + 0.08 * ease_out_cubic(prog)
        scaled = img_radial.resize((int(img_radial.width * zoom), int(img_radial.height * zoom)), Image.Resampling.LANCZOS)

        pos_x = 130
        pos_y = (HEIGHT - scaled.height) // 2

        if alpha < 0.99:
            scaled.putalpha(int(255 * alpha))
        img.alpha_composite(scaled, (pos_x, pos_y))

        # Right side: Typography
        text_x = 980
        draw_apple_typography(
            draw,
            eyebrow="TACTILE RADIAL SWITCHING",
            headline="Curved App Constellation.",
            subtitle="Long-press to cycle active audio streams.\nProgressive optical blur and haptic alignment.",
            center_x=text_x + 360,
            center_y=HEIGHT // 2,
            alpha=alpha,
            align="center"
        )

    # =========================================================================
    # ACT 6: CRAFTSMANSHIP & PREFERENCES (29.0s – 34.0s, frames 1740 – 2040)
    # Split Layout: Preferences Window on Left, Specs on Right
    # =========================================================================
    elif t < 34.0:
        t_rel = t - 29.0
        dur = 5.0
        prog = t_rel / dur

        alpha = 1.0
        if t_rel < 0.8:
            alpha = ease_out_cubic(t_rel / 0.8)
        elif t_rel > dur - 0.7:
            alpha = max(0.0, (dur - t_rel) / 0.7)

        # Left side: Settings Window scaled to 760x813
        zoom = 0.88 + 0.04 * ease_in_out(prog)
        scaled = img_settings.resize((int(img_settings.width * zoom), int(img_settings.height * zoom)), Image.Resampling.LANCZOS)

        pos_x = 90
        pos_y = (HEIGHT - scaled.height) // 2

        if alpha < 0.99:
            scaled.putalpha(int(255 * alpha))
        img.alpha_composite(scaled, (pos_x, pos_y))

        # Right side: Craftsmanship Typography & Feature Highlights
        draw_apple_typography(
            draw,
            eyebrow="ENGINEERED FOR MAC",
            headline="Native Craftsmanship.",
            subtitle="Built strictly with SwiftUI & native CoreAudio.\n0.0% idle CPU and ~33 MB memory footprint.",
            center_x=1380,
            center_y=HEIGHT // 2 - 30,
            alpha=alpha,
            align="center"
        )

    # =========================================================================
    # ACT 7: THE GRAND FINALE (34.0s – 38.0s, frames 2040 – 2280)
    # Hero Call-to-Action & Logo Lockup
    # =========================================================================
    else:
        t_rel = t - 34.0
        dur = 4.0
        prog = t_rel / dur

        alpha = 1.0
        if t_rel < 0.8:
            alpha = ease_out_cubic(t_rel / 0.8)
        elif t_rel > dur - 0.8:
            alpha = max(0.0, (dur - t_rel) / 0.8)

        # Multi-chromatic caustic glow in background
        pulse = 0.5 + 0.5 * math.sin(t_rel * 2.0)
        glow_size = int(600 + 100 * pulse)
        glow_img = Image.new("RGBA", (glow_size, glow_size), (0, 0, 0, 0))
        gdraw = ImageDraw.Draw(glow_img)
        gdraw.ellipse([0, 0, glow_size, glow_size], fill=(0, 210, 255, int(20 * alpha * pulse)))
        glow_img = glow_img.filter(ImageFilter.GaussianBlur(110))
        img.alpha_composite(glow_img, (WIDTH // 2 - glow_size // 2, HEIGHT // 2 - glow_size // 2 - 40))

        # Dial in center from detail image
        dial_crop = img_detail.crop((174 - 95, 190 - 95, 174 + 95, 190 + 95))
        dial_crop = dial_crop.resize((210, 210), Image.Resampling.LANCZOS)
        
        # Circular mask so there are zero square bounding box artifacts
        circle_mask = Image.new("L", (210, 210), 0)
        cm_draw = ImageDraw.Draw(circle_mask)
        cm_draw.ellipse([2, 2, 208, 208], fill=int(255 * alpha))
        dial_crop.putalpha(circle_mask)

        dial_x = WIDTH // 2 - 105
        dial_y = HEIGHT // 2 - 170

        img.alpha_composite(dial_crop, (dial_x, dial_y))

        # Typography Lockup
        draw_apple_typography(
            draw,
            headline="Scindo",
            subtitle="Sound, refined.",
            center_y=HEIGHT // 2 + 100,
            alpha=alpha,
            font_scale=1.35
        )

        # Feature pills at bottom
        pill_text = "macOS Sonoma & Sequoia  •  Native CoreAudio  •  Zero Background Battery Impact"
        pill_font = get_font(18, rounded=False)
        draw.text((WIDTH // 2, HEIGHT // 2 + 200), pill_text, font=pill_font, fill=(140, 145, 160, int(255 * alpha * 0.85)), anchor="mm")

    return img.convert("RGB")

# =============================================================================
# MAIN ENCODER PIPELINE
# =============================================================================
def main():
    print("=" * 70)
    print("🎬 Scindo Apple-Grade Product Launch Video Generator")
    print(f"   Target: {OUTPUT_VIDEO}")
    print(f"   Spec: {WIDTH}x{HEIGHT} @ {FPS} fps, Total Frames: {TOTAL_FRAMES} (~{TOTAL_SECONDS}s)")
    print("=" * 70)

    # 1. Synthesize soundtrack
    generate_soundtrack(TEMP_AUDIO, TOTAL_SECONDS)

    # 2. Launch FFmpeg process with piped raw RGB video and multiplexed audio
    cmd = [
        "ffmpeg", "-y",
        "-f", "rawvideo",
        "-pix_fmt", "rgb24",
        "-s", f"{WIDTH}x{HEIGHT}",
        "-r", str(FPS),
        "-i", "-",                     # Video from stdin
        "-i", TEMP_AUDIO,              # Audio from temp WAV
        "-c:v", "libx264",
        "-preset", "veryfast",
        "-crf", "17",                  # High visual fidelity
        "-pix_fmt", "yuv420p",
        "-c:a", "aac",
        "-b:a", "256k",
        "-shortest",
        OUTPUT_VIDEO
    ]

    print("==> Encoding 60fps Full HD video with FFmpeg...")
    log_file = open("/tmp/ffmpeg_scindo_render.log", "w")
    proc = subprocess.Popen(cmd, stdin=subprocess.PIPE, stdout=subprocess.DEVNULL, stderr=log_file)

    start_time = time.time()
    for f in range(TOTAL_FRAMES):
        frame = render_frame(f)
        proc.stdin.write(frame.tobytes())

        if (f + 1) % 120 == 0 or (f + 1) == TOTAL_FRAMES:
            pct = (f + 1) / TOTAL_FRAMES * 100.0
            elapsed = time.time() - start_time
            fps_speed = (f + 1) / max(0.001, elapsed)
            eta = (TOTAL_FRAMES - (f + 1)) / max(0.001, fps_speed)
            sys.stdout.write(f"\r  -> Progress: {f+1}/{TOTAL_FRAMES} frames ({pct:5.1f}%) | Speed: {fps_speed:4.1f} fps | ETA: {eta:4.1f}s")
            sys.stdout.flush()

    print("\n==> Finalizing multiplexing and flushing stream...")
    proc.stdin.close()
    proc.wait()
    log_file.close()

    if proc.returncode != 0:
        with open("/tmp/ffmpeg_scindo_render.log", "r") as lf:
            print("❌ FFmpeg error:", lf.read())
        sys.exit(1)

    # Clean up temp audio
    if os.path.exists(TEMP_AUDIO):
        os.remove(TEMP_AUDIO)

    total_time = time.time() - start_time
    file_size_mb = os.path.getsize(OUTPUT_VIDEO) / (1024 * 1024)
    print("=" * 70)
    print(f"✨ Video successfully produced: {OUTPUT_VIDEO}")
    print(f"   Size: {file_size_mb:.2f} MB")
    print(f"   Render Time: {total_time:.1f}s ({TOTAL_FRAMES / total_time:.1f} avg fps)")
    print("=" * 70)

if __name__ == "__main__":
    main()
