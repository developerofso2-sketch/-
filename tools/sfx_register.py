#!/usr/bin/env python3
"""Add every WAV in sfx_library/ that is missing from catalog.csv (files made with earshot: name contains "__es"),
then rebuild the Real SFX index. Usage: python3 tools/sfx_register.py"""
import csv, os, subprocess

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
LIB = os.path.join(ROOT, "sfx_library")
F = ["file", "type", "source", "hit", "hits_in_source", "category", "title", "creator", "license", "license_version",
     "provider", "landing_url", "openverse_id", "duration", "query", "attribution"]
TYPE = {"01_whoosh_transitions": "whoosh", "02_impacts": "impact", "03_ui_clicks": "click", "04_risers_accents": "riser",
        "05_glitch_digital": "glitch", "06_cinematic_atmos": "ambience", "07_text_appear": "pop", "08_object_motion": "foley",
        "09_camera_flash": "camera", "10_money_counter": "other", "11_reactions_meme": "other", "12_typing_keys": "typing",
        "13_paper_marker": "paper", "14_shine_sparkle": "chime", "15_bubble_pop": "pop", "16_notify_ding": "chime"}
cat = os.path.join(LIB, "catalog.csv")
rows = list(csv.DictReader(open(cat, encoding="utf-8"))) if os.path.exists(cat) and os.path.getsize(cat) > 10 else []
have = {r["file"] for r in rows}
new = 0
for d in sorted(os.listdir(LIB)):
    if d not in TYPE:
        continue
    for f in sorted(os.listdir(os.path.join(LIB, d))):
        rel = f"{d}/{f}"
        if not f.endswith(".wav") or rel in have or "__es" not in f:
            continue
        dur = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0",
                              os.path.join(LIB, rel)], capture_output=True, text=True).stdout.strip()
        rows.append(dict(file=rel, type=TYPE[d], source="earshot:" + f[:-4], hit=1, hits_in_source=1, category=d,
                         title=f.split("__")[0].replace("-", " "), creator="generated with earshot", license="own",
                         provider="earshot", landing_url="https://github.com/Leonxlnx/earshot", duration=dur,
                         attribution="generated locally with earshot (MIT tool); no credit required"))
        new += 1
with open(cat, "w", newline="", encoding="utf-8") as fh:
    w = csv.DictWriter(fh, fieldnames=F, extrasaction="ignore"); w.writeheader(); w.writerows(rows)
print(f"{new} new, {len(rows)} in catalog")
subprocess.run(["python3", os.path.expanduser("~/.claude/skills/real-sfx/scripts/build_index.py")], capture_output=True)
