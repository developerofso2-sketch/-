#!/usr/bin/env python3
"""Print quiet gaps (speech-band energy) of a source in a time range: python3 tools/gaps.py SRC START END [min_gap=0.12]"""
import subprocess, sys, numpy as np
src, a, b = sys.argv[1], float(sys.argv[2]), float(sys.argv[3]); mg = float(sys.argv[4]) if len(sys.argv) > 4 else 0.12
x = np.frombuffer(subprocess.run(["ffmpeg", "-v", "error", "-ss", str(a), "-t", str(b - a), "-i", src, "-ac", "1", "-ar", "16000",
                                  "-af", "highpass=f=120,lowpass=f=5000", "-f", "f32le", "-"], capture_output=True).stdout, np.float32)
hop = 160; e = np.sqrt(np.convolve(x ** 2, np.ones(400) / 400, "same")[::hop] + 1e-12); db = 20 * np.log10(e)
full = np.frombuffer(subprocess.run(["ffmpeg", "-v", "error", "-i", src, "-ac", "1", "-ar", "16000", "-af", "highpass=f=120,lowpass=f=5000", "-f", "f32le", "-"],
                                    capture_output=True).stdout, np.float32)
thr = np.percentile(20 * np.log10(np.sqrt(np.convolve(full ** 2, np.ones(400) / 400, "same")[::hop] + 1e-12)), 95) - 28
q = db < thr; out = []; i = 0
while i < len(q):
    if q[i]:
        j = i
        while j < len(q) and q[j]: j += 1
        if (j - i) * 0.01 >= mg: out.append(f"{a + i * 0.01:.2f}-{a + j * 0.01:.2f}")
        i = j
    else: i += 1
print(" ".join(out))
