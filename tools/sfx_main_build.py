#!/usr/bin/env python3
"""Build the SFX library (since 2026-12-19) into sfx_user/<category>/<file>.wav + catalog.json.

Sources, in this order of preference:
  1. the user's own pack: Drive folder 1gr15VhTFiOZvn5P3q9Hwn2pRKVJemtFJ (23 files) -> raw in sfx_drive2/
  2. a few CC0 Freesound picks for what the pack lacks (WEB list below, chosen by earshot rank + noise floor < -55 dBFS)
The old 200-file collection, Openverse/Mixkit and synthesized sounds were dropped at the user's request (bad quality,
explosion-like booms). Meme sounds (vine boom, bruh, ...) are tier "meme": only on a line that is really a joke.

usage: python3 tools/sfx_main_build.py   (needs sfx_drive2/ from gdown; downloads WEB picks itself)
"""
import os, re, json, subprocess, urllib.request

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
RAW, OUT = os.path.join(ROOT, "sfx_drive2"), os.path.join(ROOT, "sfx_user")
DRIVE = "https://drive.google.com/drive/folders/1gr15VhTFiOZvn5P3q9Hwn2pRKVJemtFJ"

# user's pack: source file -> (category, slug, tier, use)
USER = {
    "DA - Pop - 3.mp3": ("03_pop", "da-pop-3", "main", "text / plate appears (the soft pop)"),
    "DA - Pop - 4.mp3": ("03_pop", "da-pop-4", "main", "text / plate appears, alternate"),
    "1 тап @nmntzh.mp3": ("03_pop", "tap", "main", "tiny tap: word highlight, small icon"),
    "Click.mp3": ("02_click", "click", "main", "button / cursor click"),
    "Click - Sound Effect (HD).mp3": ("02_click", "click-hd", "main", "UI click, checkbox"),
    "Button Click Sound Effect.wav": ("02_click", "button-click", "main", "button press"),
    "мышь клик 3.wav": ("02_click", "mouse-click", "main", "mouse click on screen recording"),
    "Apple Clicks.mp3": ("11_typing", "apple-clicks-38s", "main", "typing / keyboard bed (cut a piece)"),
    "Long.mp3": ("01_whoosh", "whoosh-long", "main", "slow transition, big slide-in"),
    "Long2.mp3": ("01_whoosh", "whoosh-long2", "main", "transition, alternate"),
    "Short.mp3": ("01_whoosh", "whoosh-short", "main", "fast swipe, punch-in, card slide"),
    "riser effect.mp3": ("06_riser", "riser", "main", "build-up into a reveal"),
    "ding.mp3": ("08_notify", "ding", "main", "check mark, correct, notification"),
    "cha-ching money.mp3": ("07_money", "cha-ching", "main", "money / price / profit appears"),
    "Camera Flash.mp3": ("12_camera", "camera-flash", "main", "flash frame, photo freeze"),
    "camera-shutter.wav": ("12_camera", "camera-shutter", "main", "screenshot / freeze frame"),
    "core.mp3": ("10_digital", "core-buzz", "main", "error, wrong, glitch accent"),
    "vine boom.mp3": ("20_meme", "vine-boom", "meme", "meme: dramatic reveal joke only"),
    "bruh.mp3": ("20_meme", "bruh", "meme", "meme: facepalm joke only"),
    "fahhh.mp3": ("20_meme", "fahhh", "meme", "meme: fail joke only"),
    "ceeday huh.mp3": ("20_meme", "huh", "meme", "meme: confusion joke only"),
    "shocking.mp3": ("20_meme", "shocking", "meme", "meme: shock joke only"),
    "riz.mp3": ("20_meme", "riz", "meme", "meme: flirty / smooth joke only"),
}
# CC0 Freesound picks: id, user, category, slug, use
WEB = [
    (401542, "03_pop", "fs-soft-pop", "soft bubble pop, extra variant"),
    (319107, "03_pop", "fs-pop", "pop, extra variant"),
    (879797, "13_sparkle", "fs-shine-chime", "sparkle on a highlighted word / result"),
    (880771, "13_sparkle", "fs-sparkle-burst", "sparkle burst on a reveal"),
    (878622, "14_success", "fs-secret-found", "success / unlocked moment"),
    (816261, "01_whoosh", "fs-soft-low-whoosh", "soft low whoosh"),
    (701104, "01_whoosh", "fs-light-whoosh", "light stereo whoosh transition"),
    (515625, "15_swipe", "fs-swipe", "fast swipe"),
    (72191, "15_swipe", "fs-whip", "whip pan"),
    (348238, "11_typing", "fs-mech-key-2", "single key press (typing text on screen)"),
    (348239, "11_typing", "fs-mech-key-1", "single key press, alternate"),
    (534094, "16_tick", "fs-clock-tick", "single tick: counter, timer, number step"),
    (212181, "16_tick", "fs-ticking-loop", "ticking clock bed"),
    (431780, "20_meme", "fs-record-scratch", "meme: record scratch / stop joke only"),
]
UA = {"User-Agent": "Mozilla/5.0"}


def probe(p):
    r = subprocess.run(["ffmpeg", "-hide_banner", "-i", p, "-af", "ebur128=peak=sample", "-f", "null", "-"],
                       capture_output=True, text=True).stderr
    d = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", p],
                       capture_output=True, text=True).stdout.strip()
    i = re.findall(r"I:\s+(-?[\d.]+) LUFS", r); pk = re.findall(r"Peak:\s+(-?[\d.inf]+) dBFS", r)
    return float(d or 0), float(i[-1]) if i else None, float(pk[-1]) if pk and pk[-1] != "-inf" else None


def to_wav(src, dst):
    os.makedirs(os.path.dirname(dst), exist_ok=True)
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", src, "-af", "silenceremove=start_periods=1:start_threshold=-60dB",
                    "-ar", "48000", "-c:a", "pcm_s24le", dst], check=True)


def web_get(sid):
    page = urllib.request.urlopen(urllib.request.Request(f"https://freesound.org/s/{sid}/", headers=UA), timeout=30)
    html, url = page.read().decode("utf8", "ignore"), page.geturl()
    assert "creativecommons.org/publicdomain/zero" in html, f"{sid} not CC0"
    m = re.search(r"https://cdn\.freesound\.org/previews/\d+/\d+_\d+-hq\.mp3", html)
    t = re.search(r"<title>([^<]*)</title>", html)
    for u in (m.group(0)[:-4] + ".ogg", m.group(0)):
        try:
            return urllib.request.urlopen(urllib.request.Request(u, headers=UA), timeout=30).read(), url, (t.group(1) if t else "")
        except Exception:
            pass
    raise RuntimeError(sid)


cat = []
for src, (c, slug, tier, use) in USER.items():
    p = os.path.join(RAW, src)
    if not os.path.exists(p):
        print("missing", src); continue
    f = f"{c}/{slug}.wav"; to_wav(p, os.path.join(OUT, f)); d, i, pk = probe(os.path.join(OUT, f))
    cat.append(dict(file=f, category=c, tier=tier, use=use, source="user pack: " + src, licence="user's own",
                    dur=round(d, 3), lufs=i, peak_db=pk))
tmp = os.path.join(ROOT, "build", "_fs"); os.makedirs(tmp, exist_ok=True)
for sid, c, slug, use in WEB:
    data, url, title = web_get(sid); raw = os.path.join(tmp, f"{sid}.audio"); open(raw, "wb").write(data)
    f = f"{c}/{slug}.wav"; to_wav(raw, os.path.join(OUT, f)); d, i, pk = probe(os.path.join(OUT, f))
    cat.append(dict(file=f, category=c, tier="meme" if c == "20_meme" else "web", use=use, source=url, title=title,
                    licence="CC0", dur=round(d, 3), lufs=i, peak_db=pk))
json.dump(dict(source=DRIVE, built="tools/sfx_main_build.py", count=len(cat), sounds=cat),
          open(os.path.join(OUT, "catalog.json"), "w"), ensure_ascii=False, indent=1)
print(len(cat), "sounds ->", OUT)
