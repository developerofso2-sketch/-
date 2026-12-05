#!/usr/bin/env python3
"""Word timings for Kazakh speech: faster-whisper large-v3 (kk) on CPU, int8.
Run with ~/.shorts-skill/bin/python tools/asr_words.py IN.wav OUT.json   (feeds numpy audio: avoids a PyAV bug)
Whisper may hallucinate repeats near the end of long clips: re-run on the tail alone if the text loops."""
import json,sys
from faster_whisper import WhisperModel
m=WhisperModel("large-v3",device="cpu",compute_type="int8",cpu_threads=4)
import numpy as np,subprocess
aud=np.frombuffer(subprocess.run(["ffmpeg","-v","error","-i",sys.argv[1],"-ac","1","-ar","16000","-f","f32le","-"],capture_output=True).stdout,dtype=np.float32)
segs,info=m.transcribe(aud,language="kk",word_timestamps=True,beam_size=5,vad_filter=False)
out=[]
for s in segs:
    for w in s.words: out.append({"w":w.word.strip(),"s":round(w.start,3),"e":round(w.end,3),"p":round(w.probability,3)})
json.dump(out,open(sys.argv[2],"w"),ensure_ascii=False,indent=0)
print(" ".join(x["w"] for x in out))
