#!/usr/bin/env python3
"""Chunked Kazakh word timings (avoids Whisper looping on long clips).
Run: ~/.shorts-skill/bin/python tools/asr_chunked.py IN.wav OUT.json [chunk_s=22]
Cuts at the quietest 50 ms near every chunk boundary, transcribes each piece, offsets times."""
import json, subprocess, sys
import numpy as np
from faster_whisper import WhisperModel
src, out = sys.argv[1], sys.argv[2]; L = float(sys.argv[3]) if len(sys.argv) > 3 else 22
a = np.frombuffer(subprocess.run(["ffmpeg", "-v", "error", "-i", src, "-ac", "1", "-ar", "16000", "-f", "f32le", "-"], capture_output=True).stdout, np.float32)
sr = 16000; n = len(a); fr = 800
rms = np.array([np.sqrt((a[i:i + fr] ** 2).mean()) for i in range(0, n - fr, fr)])
cuts = [0]
while cuts[-1] + L * sr < n - 8 * sr:
    lo, hi = int((cuts[-1] + (L - 4) * sr) / fr), int((cuts[-1] + (L + 4) * sr) / fr)
    cuts.append((lo + int(np.argmin(rms[lo:hi]))) * fr + fr // 2)
cuts.append(n)
import os; m = WhisperModel(os.environ.get("ASR_MODEL", "large-v3"), device="cpu", compute_type="int8", cpu_threads=4)
words = []
for s, e in zip(cuts, cuts[1:]):
    segs, _ = m.transcribe(a[s:e], language="kk", word_timestamps=True, beam_size=5, condition_on_previous_text=False)
    for sg in segs:
        for w in sg.words:
            words.append({"w": w.word.strip(), "s": round(w.start + s / sr, 3), "e": round(w.end + s / sr, 3), "p": round(w.probability, 3)})
json.dump(words, open(out, "w"), ensure_ascii=False, indent=0)
print(" ".join(f"{x['w']}[{x['s']:.2f}]" for x in words))
