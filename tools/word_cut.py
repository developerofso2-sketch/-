#!/usr/bin/env python3
"""Build JOB/edit.json from kept WORD ranges of an ASR transcript, each boundary snapped to the quietest 20 ms
between the two words (so cutting inside a sentence never clips a syllable).

  python3 tools/word_cut.py show ASR.json                 # numbered words with times
  python3 tools/word_cut.py build JOB/keeps.json          # -> JOB/edit.json (pieces for tools/cut_multi.py)

keeps.json: {"src": "sources/b6/ftt1.mov", "asr": "jobs/b6asr/ftt1.json", "grade": "soft",
             "keeps": [["A", 0, 2], ["B", 7, 11], ...]}   # inclusive word indices; order = edit order
"""
import json, os, subprocess, sys
import numpy as np

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))


def env(src):
    x = np.frombuffer(subprocess.run(["ffmpeg", "-v", "error", "-i", src, "-ac", "1", "-ar", "16000", "-af", "highpass=f=100,lowpass=f=5000",
                                      "-f", "f32le", "-"], capture_output=True).stdout, np.float32)
    hop = 80  # 5 ms
    e = np.sqrt(np.convolve(x ** 2, np.ones(320) / 320, "same")[::hop] + 1e-12)
    return 20 * np.log10(e), hop / 16000


def quiet(db, step, a, b):
    """quietest 20 ms window centre in [a, b] seconds"""
    i0, i1 = max(0, int(a / step)), min(len(db) - 4, int(b / step))
    if i1 <= i0:
        return (a + b) / 2
    win = np.convolve(db, np.ones(4) / 4, "same")[i0:i1]
    return (i0 + int(np.argmin(win))) * step


def build(spec_path):
    sp = json.load(open(spec_path)); W = json.load(open(os.path.join(ROOT, sp["asr"])))
    src = os.path.join(ROOT, sp["src"]); db, step = env(src); dur = len(db) * step
    pieces = []
    for lab, i, j in sp["keeps"]:
        prev_e = W[i - 1]["e"] if i > 0 else 0.0
        s_lo, s_hi = max(prev_e - 0.05, W[i]["s"] - 0.35), W[i]["s"] + 0.04
        s = quiet(db, step, s_lo, s_hi) if i > 0 else max(0.0, W[i]["s"] - 0.08)
        next_s = W[j + 1]["s"] if j + 1 < len(W) else dur
        e_lo, e_hi = W[j]["e"] - 0.06, min(next_s + 0.06, W[j]["e"] + 0.45)
        e = quiet(db, step, e_lo, e_hi) if j + 1 < len(W) else min(dur, W[j]["e"] + 0.35)
        pieces.append([sp["src"], round(s, 3), round(e, 3), lab])
        print(f"{lab:4} {s:7.2f}-{e:7.2f}  " + " ".join(w["w"] for w in W[i:j + 1]))
    out = os.path.join(os.path.dirname(spec_path), "edit.json")
    json.dump({"grade": sp.get("grade", "soft"), "pieces": pieces}, open(out, "w"), ensure_ascii=False, indent=1)
    print("total", round(sum(p[2] - p[1] for p in pieces), 2), "s ->", out)


if __name__ == "__main__":
    if sys.argv[1] == "show":
        for k, w in enumerate(json.load(open(sys.argv[2]))):
            print(f"{k}:{w['w']}[{w['s']:.2f}]", end="  ")
        print()
    else:
        build(sys.argv[2])
