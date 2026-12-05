#!/usr/bin/env python3
"""Zoomed caption strips from a final render, one per caption (picked from build/timing.json), for the Kazakh-letter check.
python3 tools/kz_sheet.py jobs/jN [--n 12] -> jobs/jN/build/kz_check.png"""
import json, os, subprocess, sys
Y = int(sys.argv[sys.argv.index("--y") + 1]) if "--y" in sys.argv else 1080
J = os.path.abspath(sys.argv[1]); n = int(sys.argv[sys.argv.index("--n") + 1]) if "--n" in sys.argv else 12
name = os.path.basename(J); B = os.path.join(J, "build")
caps = json.load(open(os.path.join(B, "timing.json")))["caps"]
kz = set("ӘәҒғҚқҢңӨөҰұҮүҺһІі")
caps = sorted(caps, key=lambda c: -sum(ch in kz for ch in c[2]))[:n]
caps.sort()
vid = os.path.join(J, "out", f"{name}_final.mp4"); tiles = []
for i, (s, e, t) in enumerate(caps):
    p = os.path.join(B, f"_k{i}.png"); tiles.append(p)
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-ss", f"{min(s + 0.4, e - 0.02):.2f}", "-i", vid, "-frames:v", "1", "-vf",
                    f"crop=1080:360:0:{Y},scale=540:-1", p], check=True)
inp = sum((["-i", p] for p in tiles), [])
k = len(tiles); rows = (k + 1) // 2
layout = "|".join(f"{'w0' if i % 2 else '0'}_{'+'.join(['h0'] * (i // 2)) or '0'}" for i in range(k))
subprocess.run(["ffmpeg", "-v", "error", "-y", *inp, "-filter_complex", "".join(f"[{i}:v]" for i in range(k)) + f"xstack=inputs={k}:layout={layout}:fill=black",
                os.path.join(B, "kz_check.png")], check=True)
for p in tiles: os.remove(p)
print(os.path.join(B, "kz_check.png"))
