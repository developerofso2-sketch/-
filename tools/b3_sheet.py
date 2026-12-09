#!/usr/bin/env python3
"""QA sheet of a finished batch-3 reel: one frame per graphic (0.8 s after it appears) + start/end. python3 tools/b3_sheet.py jN"""
import json, os, subprocess, sys
j = sys.argv[1]; R = "/home/user/-"; B = f"{R}/jobs/{j}/build"
T = json.load(open(f"{B}/timing.json"))["T"]
ts = sorted({0.4} | {round(v + 0.8, 2) for k, v in T.items() if k.endswith("_in") or k in ("cta_tap",)} | {round(T.get("cta_tap", 1) + 1.2, 2)})
dur = float(subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", f"{R}/jobs/{j}/out/{j}_final.mp4"], capture_output=True, text=True).stdout)
ts = [t for t in ts if t < dur - 0.1] + [round(dur - 0.3, 2)]
out = f"/tmp/claude-0/s/918229028147/scratchpad/qa_{j}"; os.makedirs(out, exist_ok=True)
for i, t in enumerate(ts):
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-ss", str(t), "-i", f"{R}/jobs/{j}/out/{j}_final.mp4", "-frames:v", "1", "-vf",
                    f"scale=360:-1,drawtext=fontfile={R}/assets/fonts/static/GolosText-Bold.ttf:text='{t}':x=6:y=6:fontsize=26:fontcolor=yellow:box=1:boxcolor=black",
                    f"{out}/f{i:02d}.png"])
n = len(ts); cols = 6; rows = (n + cols - 1) // cols
subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", f"{out}/f%02d.png", "-vf", f"tile={cols}x{rows}", "-frames:v", "1", f"{out}/sheet.jpg"])
print(f"{out}/sheet.jpg", n, "frames")
