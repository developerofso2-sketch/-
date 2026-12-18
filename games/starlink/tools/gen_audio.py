#!/usr/bin/env python3
"""Generates every STARLINK sound and both music tracks as WAV files (original, synthesised here).
Run once at build time: python3 tools/gen_audio.py  -> assets/sfx/*.wav
The game only plays these files: no audio is synthesised on the phone."""
import numpy as np, wave, os, zlib
R = 22050
OUT = os.path.join(os.path.dirname(__file__), "..", "assets", "sfx")
os.makedirs(OUT, exist_ok=True)

def tone(dur, f0, f1, wave_="sine", attack=0.005, decay=1.5, noise=0.0, vib=0.0, vibf=0.0, crush=0, seed=None):
    n = int(dur * R); t = np.arange(n) / R; u = t / dur
    f = (f0 + (f1 - f0) * (u * u * (3 - 2 * u))) * (1 + vib * np.sin(2 * np.pi * vibf * t))
    ph = np.cumsum(f / R) % 1.0
    rng = np.random.default_rng(seed if seed is not None else int(f0 * 7 + f1 * 13 + dur * 1000))
    if wave_ == "sine": v = np.sin(2 * np.pi * ph)
    elif wave_ == "square": v = np.where(ph < 0.5, 1.0, -1.0)
    elif wave_ == "saw": v = ph * 2 - 1
    elif wave_ == "tri": v = 4 * np.abs(ph - 0.5) - 1
    else: v = rng.uniform(-1, 1, n)
    if noise > 0: v = v * (1 - noise) + rng.uniform(-1, 1, n) * noise
    if crush > 0: v = np.repeat(v[::crush], crush)[:n]
    env = np.minimum(1, t / max(attack, 5e-4)) * np.maximum(0, 1 - u) ** decay
    return v * env

def mix(a, b, gb=1.0, off=0.0):
    o = int(off * R); n = max(len(a), len(b) + o)
    out = np.zeros(n); out[:len(a)] += a; out[o:o + len(b)] += b * gb
    return out

def lowpass(x, a=0.2):
    y = np.zeros_like(x); acc = 0.0
    for i in range(len(x)):   # one-pole
        acc += a * (x[i] - acc); y[i] = acc
    return y

def echo(x, delay=0.18, fb=0.35, taps=3):
    out = x.copy()
    for k in range(1, taps + 1):
        out = mix(out, x, fb ** k, delay * k)
    return out

def save(name, x, gain=1.0, loop=False):
    x = np.asarray(x, dtype=np.float64) * gain
    peak = np.max(np.abs(x)) if len(x) else 1
    if peak > 0.98: x = x / peak * 0.98
    if not loop and len(x) > 64:   # tiny fade-out, no clicks
        f = min(len(x), 220); x[-f:] *= np.linspace(1, 0, f)
    data = (x * 32000).astype("<i2").tobytes()
    with wave.open(os.path.join(OUT, name + ".wav"), "wb") as w:
        w.setnchannels(1); w.setsampwidth(2); w.setframerate(R); w.writeframes(data)

# ---------------------------------------------------------------- UI
save("ui_click", mix(tone(0.045, 1500, 1000, "tri", 0.001, 2), tone(0.03, 3000, 2500, "sine", 0.001, 3), 0.3), 0.5)
save("ui_back", tone(0.09, 760, 420, "tri", 0.001, 2), 0.5)
save("ui_select", mix(tone(0.07, 880, 880, "tri"), tone(0.12, 1320, 1320, "tri"), 0.8, 0.055), 0.45)
save("ui_ready", mix(mix(tone(0.1, 660, 660, "square", 0.002, 1, crush=3), tone(0.1, 880, 880, "square", 0.002, 1, crush=3), 1, 0.09), tone(0.22, 1320, 1320, "square", 0.002, 1.5, crush=3), 1, 0.18), 0.25)
save("ui_error", mix(tone(0.12, 220, 200, "square"), tone(0.15, 180, 160, "square"), 1, 0.12), 0.22)
save("ui_whoosh", lowpass(tone(0.28, 1, 1, "noise", 0.08, 1.2, seed=3), 0.12) * 2.5, 0.5)
save("ui_hover", tone(0.03, 2200, 2400, "sine", 0.001, 2), 0.25)
# ---------------------------------------------------------------- weapons
save("fire_single", tone(0.09, 1500, 500, "square", 0.001, 2.2, 0.05, crush=2), 0.22)
save("fire_double", mix(tone(0.08, 1700, 600, "square", 0.001, 2.4, crush=2), tone(0.08, 1300, 500, "square", 0.001, 2.4, crush=2), 0.7, 0.025), 0.2)
save("fire_twin_alt", tone(0.08, 1250, 450, "square", 0.001, 2.2, 0.05, crush=2), 0.22)
save("fire_spread", tone(0.12, 900, 300, "saw", 0.001, 2.0, 0.35), 0.25)
save("fire_scatter", tone(0.14, 700, 220, "saw", 0.001, 2.0, 0.45), 0.25)
save("fire_burst", tone(0.07, 1900, 900, "square", 0.001, 2.5, crush=2), 0.2)
save("fire_orb", tone(0.16, 700, 350, "sine", 0.003, 1.6, 0.0, 0.1, 30), 0.32)
save("fire_heavy", mix(tone(0.22, 260, 80, "saw", 0.002, 1.8, 0.2), tone(0.08, 900, 300, "square"), 0.3), 0.35)
save("fire_needle", tone(0.14, 2600, 1800, "sine", 0.001, 1.2, 0.0, 0.03, 60), 0.22)
save("fire_wave", tone(0.18, 500, 900, "sine", 0.01, 1.2, 0.0, 0.12, 25), 0.3)
# ---------------------------------------------------------------- combat
save("hit", tone(0.08, 400, 120, "noise", 0.001, 2.5), 0.35)
save("hurt", mix(tone(0.16, 300, 90, "square", 0.001, 1.6, 0.3, crush=3), tone(0.1, 120, 60, "sine")), 0.4)
save("deflect", tone(0.1, 2200, 3200, "tri", 0.001, 2.0), 0.25)
save("shield", mix(tone(0.5, 300, 900, "tri", 0.02, 1.0, 0, 0.05, 12), tone(0.5, 450, 1350, "sine", 0.02, 1.2), 0.6), 0.35)
save("explode", lowpass(tone(0.5, 160, 40, "noise", 0.002, 1.6, crush=2), 0.35), 0.8)
save("explode_big", mix(lowpass(tone(1.3, 120, 30, "noise", 0.002, 1.3, crush=3), 0.25), tone(0.9, 90, 28, "sine", 0.002, 1.2), 0.9), 0.85)
save("charge", tone(0.12, 400, 800, "tri", 0.005, 1.0), 0.25)
t = np.arange(int(0.5 * R)) / R
save("charge_loop", 0.18 * (np.sin(2 * np.pi * 220 * t) + 0.5 * np.sin(2 * np.pi * 330 * t + np.sin(2 * np.pi * 6 * t))) * (0.7 + 0.3 * np.sin(2 * np.pi * 8 * t)), 1.0, loop=True)
t = np.arange(int(1.0 * R)) / R
save("engine_loop", lowpass(np.random.default_rng(5).uniform(-1, 1, len(t)), 0.05) * 1.4 + 0.08 * np.sin(2 * np.pi * 55 * t), 0.5, loop=True)
save("fizzle", tone(0.25, 600, 120, "saw", 0.001, 1.2, 0.5), 0.25)
save("ult_ready", mix(tone(0.12, 1046, 1046, "sine", 0.002, 1.4), tone(0.3, 1568, 1568, "sine", 0.002, 1.6), 0.9, 0.08), 0.35)
save("go", mix(tone(0.12, 880, 880, "square", 0.002, 1, crush=2), tone(0.4, 1760, 1760, "square", 0.002, 1.4, crush=2), 1, 0.1), 0.22)
save("count", tone(0.12, 660, 660, "square", 0.002, 1.5, crush=2), 0.2)
save("round", mix(tone(0.3, 523, 523, "tri"), tone(0.5, 784, 784, "tri"), 1, 0.15), 0.4)
v = np.zeros(1)
for i, n_ in enumerate([523.25, 659.25, 783.99, 1046.5]):
    v = mix(v, tone(0.6 if i == 3 else 0.16, n_, n_, "square", 0.002, 1.2, 0, 0.01, 6, 2), 1, i * 0.13)
save("victory", echo(v, 0.15, 0.3), 0.22)
v = np.zeros(1)
for i, n_ in enumerate([392.0, 349.23, 311.13, 261.63]):
    v = mix(v, tone(0.6 if i == 3 else 0.22, n_, n_ * 0.98, "tri", 0.004, 1.2), 1, i * 0.2)
save("defeat", v, 0.35)
save("wave", mix(tone(0.4, 200, 400, "saw", 0.02, 1, 0.1), tone(0.4, 300, 600, "saw", 0.02, 1, 0.1), 0.7, 0.1), 0.25)
save("chaos", tone(0.6, 200, 1200, "square", 0.01, 1, 0.1, 0.2, 9, 3), 0.2)
save("connect", mix(tone(0.12, 600, 900, "sine"), tone(0.2, 900, 1350, "sine"), 1, 0.1), 0.4)
save("disconnect", mix(tone(0.15, 900, 600, "sine"), tone(0.25, 600, 300, "sine"), 1, 0.12), 0.4)

# ---------------------------------------------------------------- 24 ultimates, each its own recipe
ULTS = ["lance", "nova_burst", "missiles", "satellites", "ram", "blades", "megashell", "turrets",
        "pulse_waves", "chain", "twin_beams", "emp", "railgun", "decoys", "gravity_well", "darkness", "helix_stream", "prism_burst", "nebula_cloud", "black_hole",
        "mines", "starfall", "shockwave", "swarm",
        # 4.0 interactive ultimates
        "reflect", "hijack", "portal", "mirror", "bulwark", "splinter", "siphon", "tether", "snare", "echo", "orbital", "hook",
        "jammer", "sticky", "invert", "reverse", "grid", "pursuer", "bouncer", "stasis", "vortex", "rod"]
for idx, uid in enumerate(ULTS):
    base = 120.0 + (zlib.crc32(uid.encode()) % 200)
    if uid in ("lance", "twin_beams", "railgun", "prism_burst", "siphon", "grid"):
        body = mix(tone(0.9, base * 4, base * 2, "saw", 0.01, 1, 0.1, 0.04, 30), tone(0.9, base * 2, base, "sine", 0.01, 0.8), 0.8)
    elif uid in ("nova_burst", "pulse_waves", "emp", "reverse", "invert", "jammer"):
        body = mix(tone(0.8, base * 2, base * 0.5, "square", 0.002, 1.4, 0.3, crush=3), tone(0.6, 80, 30, "sine", 0.002, 1.2), 1)
    elif uid in ("missiles", "turrets", "helix_stream", "megashell", "pursuer", "splinter", "sticky", "bouncer"):
        body = tone(0.25, base * 3, base, "square", 0.002, 2, 0.2, crush=2)
        for i in range(4): body = mix(body, tone(0.18, base * (3.5 - i * 0.3), base, "square", 0.002, 2, 0.25, crush=2), 0.8, 0.1 * (i + 1))
    elif uid in ("black_hole", "gravity_well", "darkness", "vortex", "stasis", "portal"):
        body = mix(tone(1.5, 300, 40, "sine", 0.05, 0.8, 0, 0.08, 3), lowpass(tone(1.5, 60, 25, "saw", 0.1, 0.6, 0.4), 0.2), 0.8)
    elif uid in ("hijack", "decoys", "ram", "hook", "snare", "tether"):
        body = mix(tone(0.5, base * 6, base * 1.5, "sine", 0.005, 1, 0, 0.2, 18), tone(0.4, base * 3, base * 8, "tri", 0.005, 1.4), 0.5)
    elif uid in ("mirror", "bulwark", "satellites", "nebula_cloud", "reflect"):
        body = mix(tone(0.9, base * 2, base * 2.5, "tri", 0.03, 0.8, 0, 0.03, 5), tone(0.9, base * 3, base * 3.75, "tri", 0.03, 0.8), 0.7)
    elif uid in ("blades", "chain", "rod", "echo", "orbital"):
        body = mix(tone(0.4, 3000, 800, "noise", 0.001, 1.8), tone(0.5, base * 5, base * 2, "square", 0.001, 1.5, 0.2, crush=2), 0.6)
    else:
        body = tone(0.7, base * 3, base, "saw", 0.005, 1.2, 0.2)
    save("ult_" + uid, echo(mix(body, tone(0.15, 90, 40, "sine", 0.001, 1.5), 1.0), 0.12, 0.25, 2), 0.45)

# Reflector "Payback": a glassy tick when a hit is soaked, and a deep rising boom when the shell releases
save("reflect_absorb", mix(tone(0.08, 2400, 1800, "sine", 0.001, 2.0), tone(0.1, 900, 1200, "tri", 0.001, 1.6), 0.6), 0.25)
v = mix(tone(0.5, 60, 220, "saw", 0.02, 0.8, 0.2), tone(0.9, 180, 40, "sine", 0.005, 1.2), 1.0, 0.25)
v = mix(v, tone(0.7, 3000, 500, "noise", 0.002, 1.5), 0.5, 0.25)
save("reflect_release", echo(v, 0.14, 0.3, 2), 0.5)

# ---------------------------------------------------------------- music: menu (calm) and battle (driving)
def music(bpm, chords, bars, drums, arp_gain, bass_gain, pad_gain, seed):
    beat = 60.0 / bpm; n = int(bars * 4 * beat * R); t = np.arange(n) / R
    bar = (t / (4 * beat)).astype(int) % bars
    out = np.zeros(n)
    rng = np.random.default_rng(seed)
    for b in range(bars):
        ch = chords[(b // 2) % len(chords)]
        m = bar == b
        for f in ch: out[m] += np.sin(2 * np.pi * f * 0.5 * t[m]) * pad_gain + np.sin(2 * np.pi * f * 0.502 * t[m]) * pad_gain * 0.6
        # arpeggio, 8th notes
        st = (t[m] / (beat / 2)).astype(int)
        af = np.array([ch[[0, 1, 2, 1, 0, 2, 1, 2][s % 8]] * 2 for s in st])
        ph = (af * t[m]) % 1
        out[m] += np.where(ph < 0.5, 1, -1) * arp_gain * np.exp(-((t[m] % (beat / 2)) * 9))
        # bass on beats
        out[m] += np.sin(2 * np.pi * ch[0] * 0.25 * t[m]) * bass_gain * np.exp(-((t[m] % beat) * 3))
    bt = t % beat
    beat_i = (t / beat).astype(int)
    kick = np.sin(2 * np.pi * (55 + 40 * np.exp(-bt * 30)) * bt) * np.exp(-bt * 9)
    if drums == "calm":
        out += kick * 0.18 * (beat_i % 2 == 0)
    else:
        out += kick * 0.3
        ht = t % (beat / 2)
        out += rng.uniform(-1, 1, n) * np.exp(-ht * 60) * 0.06            # hats
        st = t % (2 * beat)
        snare = rng.uniform(-1, 1, n) * np.exp(-(st - beat) * 18) * (st >= beat) * 0.16
        out += snare
    return echo(out, beat * 0.75, 0.22, 2)[:n]

amin = [[220.0, 261.63, 329.63], [174.61, 220.0, 261.63], [196.0, 246.94, 293.66], [164.81, 207.65, 246.94]]
save("music_menu", music(88, amin, 8, "calm", 0.025, 0.08, 0.05, 1), 1.0, loop=True)
emin = [[164.81, 196.0, 246.94], [130.81, 164.81, 196.0], [146.83, 185.0, 220.0], [123.47, 155.56, 185.0]]
save("music_battle", music(124, emin, 8, "battle", 0.035, 0.14, 0.035, 2), 1.0, loop=True)
print("audio written to", os.path.abspath(OUT), len(os.listdir(OUT)), "files")

# 3.0: event warning (two-tone alarm) and event start (whoosh + low hit)
al = np.zeros(1)
for i in range(3):
    al = mix(al, tone(0.16, 880, 880, "square", 0.002, 0.6, crush=2), 1, i * 0.36)
    al = mix(al, tone(0.16, 660, 660, "square", 0.002, 0.6, crush=2), 1, i * 0.36 + 0.18)
save("event_warn", al, 0.2)
save("event_start", mix(lowpass(tone(0.7, 1, 1, "noise", 0.2, 1.0, seed=9), 0.08) * 3, tone(0.5, 70, 40, "sine", 0.01, 1.2), 0.9), 0.55)
save("spawn_warp", mix(tone(0.45, 200, 1600, "sine", 0.01, 1.0), tone(0.45, 300, 2400, "tri", 0.01, 1.2), 0.4), 0.3)
save("victory_fanfare", echo(mix(mix(tone(0.25, 523, 523, "saw", 0.01, 0.8, crush=2), tone(0.25, 659, 659, "saw", 0.01, 0.8, crush=2), 1, 0.2), tone(0.7, 784, 784, "saw", 0.01, 1.0, crush=2), 1, 0.4), 0.18, 0.3), 0.18)
print("3.0 sounds added")
