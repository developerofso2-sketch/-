#!/usr/bin/env python3
"""Build the user's own SFX collection (Google Drive folder, ~200 files) into sfx_user/<category>/<slug>.wav.

python3 tools/sfx_user_build.py [RAW_DIR=sfx_drive] [OUT=sfx_user]
- category from the file name (rules below; ambiguous packs were identified by listening with earshot on 2026-12-12)
- decode -> 48 kHz stereo 24-bit WAV, leading silence trimmed to 10 ms before the first sound (so cue time = sound
  start), trailing silence trimmed; levels are NOT normalised (the mixer measures every file)
- duplicates (same name stem in mp3+wav, "(1)" copies) skipped; non-audio files reported
- writes OUT/catalog.json and tools/sfx_user_catalog.json (category, file, source name, duration, peak dB, LUFS)
Raw download: gdown https://drive.google.com/drive/folders/1VBARoQFH9cbmTuvJLPF2h2HKE0iU-YFC -O sfx_drive
"""
import json, os, re, subprocess, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
RAW = os.path.abspath(sys.argv[1] if len(sys.argv) > 1 else os.path.join(ROOT, "sfx_drive"))
OUT = os.path.abspath(sys.argv[2] if len(sys.argv) > 2 else os.path.join(ROOT, "sfx_user"))

RULES = [  # (category, regex on the original file name) — first match wins
    ("99_music_tracks", r"No Quarter|Taheda"),
    ("17_meme", r"^(bruh|huh|ceeday huh|vine boom|амонг ас|Фаа|шок|shocking|подозрение|потрачено|бам-бам-баам|good-idea)\b"),
    ("12_camera", r"camera flash|shutter"),
    ("01_whoosh", r"вуш|[Ww]hoosh|woosh|^Long\d|^Normal\d|^Short\d|^Other\d|Video Transition|Classic, Airy|Classic, Hollow|Musical, Blood|tape-rewind"),
    ("06_riser", r"[Rr]iser|BUILD-UP|Build Up|^01HWCVNC8MJD68EA040EMQDADP"),
    ("05_subdrop", r"Subdrop|Sub Drop|808|^riz\."),
    ("04_hit", r"^Hit\d|punch|[Ii]mpact|Gritty|Short, Deep, Dry|Stove, Dry"),
    ("07_money", r"Money|cha-ching"),
    ("09_error", r"[Оо]шибка|Wrong Answer|Windows XP Error|^core\."),
    ("08_notify", r"Notification|notification|Уведомление|^ding|^bell|correct sfx"),
    ("11_keyboard", r"Keyboard"),
    ("10_digital", r"Digital counting|Display Digits|Data Loading|DA - Data|Glitch|^car\."),
    ("03_pop", r"Pops|Bloop"),
    ("02_click", r"Click|click|тап|Mouth, Finger|Interface App|alien-technology-button|UI Menu|Menu, Interactions|UI Sound Effects|Hitech GUI|Anime, UI|Calculating Machine"),
    ("13_paper", r"Paper|Marker"),
    ("14_mechanical", r"Gears|Wooden Gear|Clock Ticking|engine reverb"),
    ("15_fire", r"Fire|Flame|fire|Skin crackling"),
    ("16_ambience", r"Rave Party|Trolley|Truck|Boat|Radio Transmission|Wind|Clothes"),
]
TR = dict(zip("абвгдеёжзийклмнопрстуфхцчшщъыьэюяәғқңөұүһі",
              ["a", "b", "v", "g", "d", "e", "e", "zh", "z", "i", "i", "k", "l", "m", "n", "o", "p", "r", "s", "t", "u", "f", "h", "ts", "ch",
               "sh", "sch", "", "y", "", "e", "yu", "ya", "a", "g", "q", "n", "o", "u", "u", "h", "i"]))


def slug(name):
    s = os.path.splitext(name)[0].lower()
    s = "".join(TR.get(c, c) for c in s)
    s = re.sub(r"epidemic sound|audio extracted|аудио извлечено|sound effect|\(hd\)|-?[0-9a-z]{11}-128k-\d+", "", s)
    s = re.sub(r"[^a-z0-9]+", "-", s).strip("-")
    return s[:60] or "sfx"


def probe(path):
    r = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", path], capture_output=True, text=True)
    try:
        return float(r.stdout.strip())
    except ValueError:
        return None


def loud(path):
    r = subprocess.run(["ffmpeg", "-v", "info", "-i", path, "-af", "ebur128=peak=sample", "-f", "null", "-"], capture_output=True, text=True).stderr
    i = re.findall(r"I:\s+(-?[\d.]+) LUFS", r); p = re.findall(r"Peak:\s+(-?[\d.]+) dBFS", r)
    return (float(i[-1]) if i else None), (float(p[-1]) if p else None)


def main():
    files = sorted((f for f in os.listdir(RAW) if os.path.isfile(os.path.join(RAW, f))), key=lambda f: (os.path.splitext(f)[0], not f.lower().endswith(".wav")))
    stems = {}
    cat, skipped, bad = [], [], []
    for f in files:
        src = os.path.join(RAW, f)
        if probe(src) is None:
            bad.append(f); continue
        base = re.sub(r" \(1\)$", "", os.path.splitext(f)[0])
        if base in stems and abs(probe(src) - stems[base]) < 0.05:
            skipped.append(f); continue
        stems[base] = probe(src)
        c = next((c for c, rx in RULES if re.search(rx, f)), "18_other")
        d = os.path.join(OUT, c); os.makedirs(d, exist_ok=True)
        name = slug(f); dst = os.path.join(d, name + ".wav"); k = 2
        while os.path.exists(dst) and not any(x["source"] == f for x in cat):
            dst = os.path.join(d, f"{name}-{k}.wav"); k += 1
        af = "aresample=48000,silenceremove=start_periods=1:start_threshold=-50dB:start_silence=0.01,areverse," \
             "silenceremove=start_periods=1:start_threshold=-60dB:start_silence=0.05,areverse"
        r = subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", src, "-vn", "-af", af, "-ac", "2", "-ar", "48000", "-c:a", "pcm_s24le", dst],
                           capture_output=True, text=True)
        if r.returncode or not os.path.exists(dst):
            bad.append(f); continue
        lufs, peak = loud(dst)
        cat.append(dict(category=c, file=os.path.relpath(dst, OUT), source=f, dur=round(probe(dst) or 0, 3), lufs=lufs, peak_db=peak))
    meta = dict(source="https://drive.google.com/drive/folders/1VBARoQFH9cbmTuvJLPF2h2HKE0iU-YFC", count=len(cat),
                skipped_duplicates=skipped, not_audio=bad, sounds=cat)
    for p in (os.path.join(OUT, "catalog.json"), os.path.join(ROOT, "tools", "sfx_user_catalog.json")):
        json.dump(meta, open(p, "w"), ensure_ascii=False, indent=1)
    from collections import Counter
    for c, n in sorted(Counter(x["category"] for x in cat).items()):
        print(f"{c:18} {n}")
    print("sounds", len(cat), "| duplicates skipped", len(skipped), skipped, "| not audio", bad)


if __name__ == "__main__":
    main()
