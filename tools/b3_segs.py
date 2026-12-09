#!/usr/bin/env python3
"""Cut list for a talking head: keep speech, drop filler/false-start words and silences.
python3 tools/b3_segs.py jobs/jN SRC --drop "0,17,29,74-76" [--start i] [--end i]
Writes jobs/jN/build/segs.txt and prints the kept text with edit times."""
import argparse, json, os, subprocess
import numpy as np

ap = argparse.ArgumentParser(); ap.add_argument("job"); ap.add_argument("src")
ap.add_argument("--drop", default=""); ap.add_argument("--start", type=int, default=0); ap.add_argument("--end", type=int, default=10 ** 6)
ap.add_argument("--sil", type=float, default=0.28, help="cut silences longer than this")
a = ap.parse_args()
B = os.path.join(a.job, "build")
words = json.load(open(os.path.join(B, "asr.json")))
drop = set()
for p in filter(None, a.drop.split(",")):
    lo, _, hi = p.partition("-"); drop.update(range(int(lo), int(hi or lo) + 1))
sr = 16000
x = np.frombuffer(subprocess.run(["ffmpeg", "-v", "error", "-i", a.src, "-ac", "1", "-ar", str(sr), "-af", "highpass=f=120,lowpass=f=5000",
                                  "-f", "f32le", "-"], capture_output=True).stdout, np.float32)
hop = 160  # 10 ms
rms = np.sqrt(np.convolve(x ** 2, np.ones(400) / 400, "same")[::hop] + 1e-12)
db = 20 * np.log10(rms)
thr = np.percentile(db, 95) - 30
speech = db > thr

keep = [(i, w) for i, w in enumerate(words) if a.start <= i <= a.end and i not in drop]
# 1) spans of kept words, dropped words removed
spans = []
for i, w in keep:
    s, e = w["s"], w["e"]
    if spans and abs(s - spans[-1][1]) < 0.02 and (i - 1) not in drop:
        spans[-1][1] = e
    else:
        spans.append([s, e])
# 2) inside each span cut long silences; trim span edges to speech
out = []
for s, e in spans:
    i0, i1 = int(s * 100), int(e * 100)
    act = speech[i0:i1]
    if not act.any():
        continue
    idx = np.where(act)[0]
    s2, e2 = (i0 + idx[0]) / 100 - 0.06, (i0 + idx[-1]) / 100 + 0.12
    cur = [max(s, s2), min(e + 0.12, e2)]
    # silences inside
    run = 0
    for k in range(int(cur[0] * 100), int(cur[1] * 100)):
        if not speech[k]:
            run += 1
        else:
            if run * 0.01 > a.sil:
                a0, a1 = (k - run) / 100, k / 100
                out.append([cur[0], a0 + 0.12]); cur[0] = a1 - 0.08
            run = 0
    out.append(cur)
segs = []
for s, e in out:
    if e - s < 0.12:
        continue
    if segs and s - segs[-1][1] < 0.06:
        segs[-1][1] = e
    else:
        segs.append([round(s, 3), round(e, 3)])
open(os.path.join(B, "segs.txt"), "w").write("\n".join(f"{s:.3f} {e:.3f}" for s, e in segs) + "\n")
acc = 0; txt = []
for s, e in segs:
    ws = [w["w"] for i, w in keep if s - 0.05 <= (w["s"] + w["e"]) / 2 <= e + 0.05]
    txt.append(f"[{acc:5.2f}|{s:6.2f}-{e:6.2f}] {' '.join(ws)}"); acc += e - s
print("\n".join(txt)); print(f"cut: {len(segs)} segments, {acc:.1f} s (source {words[-1]['e']:.1f} s)")
