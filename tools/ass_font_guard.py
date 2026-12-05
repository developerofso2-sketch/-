#!/usr/bin/env python3
"""Fail if libass resolves any ASS style to a font outside our checked font folder.

Usage: python3 tools/ass_font_guard.py subs.ass [--fontsdir assets/fonts/static]

libass silently substitutes a missing family with whatever fontconfig finds
(we saw "Golos Text ExtraBold" -> Inter-Regular). This runs the real ffmpeg
subtitles filter in verbose mode, parses its `fontselect:` lines and exits 1
if any font came from the system instead of our folder, or if any Kazakh
letter in the file is not in the chosen font.
"""
import re, subprocess, sys, os, argparse
from fontTools.ttLib import TTFont

ap = argparse.ArgumentParser()
ap.add_argument("ass")
ap.add_argument("--fontsdir", default=os.path.join(os.path.dirname(__file__), "..", "assets", "fonts", "static"))
a = ap.parse_args()
fontsdir = os.path.abspath(a.fontsdir)

# map PostScript/full name -> file in our folder
ours = {}
for fn in os.listdir(fontsdir):
    if fn.lower().endswith((".ttf", ".otf")):
        f = TTFont(os.path.join(fontsdir, fn))
        for rec in f["name"].names:
            if rec.nameID in (4, 6):
                ours[rec.toUnicode()] = os.path.join(fontsdir, fn)

esc = a.ass.replace("\\", "/").replace(":", "\\:").replace("'", "\\'")
fd = fontsdir.replace(":", "\\:")
cmd = ["ffmpeg", "-v", "verbose", "-nostdin", "-f", "lavfi", "-i", "color=s=1080x1920:d=0.1",
       "-vf", f"subtitles='{esc}':fontsdir='{fd}'", "-frames:v", "1", "-f", "null", "-"]
out = subprocess.run(cmd, capture_output=True, text=True).stderr
sel = re.findall(r"fontselect: \((.+?), (\d+), (\d+)\) -> (.+?), (\d+), (\S+)", out)
if not sel:
    print("no fontselect lines (no dialogue rendered?)"); sys.exit(2)

text = open(a.ass, encoding="utf-8").read()
kaz = set(c for c in text if c in "ӘәҒғҚқҢңӨөҰұҮүҺһІі")
bad = False
for fam, w, it, path, idx, ps in sorted(set(sel)):
    src = ours.get(ps) or (path if path.startswith(fontsdir) else None)
    if not src:
        print(f"FAIL  '{fam}' -> SYSTEM {path} ({ps})"); bad = True; continue
    cmap = TTFont(src).getBestCmap()
    miss = [c for c in kaz if ord(c) not in cmap]
    print(f"{'FAIL' if miss else 'ok  '}  '{fam}' -> {os.path.basename(src)}" + (f"  missing {''.join(miss)}" if miss else ""))
    bad |= bool(miss)
sys.exit(1 if bad else 0)
