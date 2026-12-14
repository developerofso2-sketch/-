#!/usr/bin/env python3
"""Finish a reel after the HyperFrames render: voice chain -> music bed -> real SFX -> QA -> deliverables.

  python3 tools/finish_job.py jobs/jN --music brainiac --music-start 16.3 [--music-db -22]

Needs in jobs/jN/build/: edit.mov (the cut), visual.mp4 (render), events.json (sound event map written from the
frames), sfx/map.json (kind -> library ids, ids resolved by name at run time: {"kind": {"names": [...], "role": r}}).
Writes jobs/jN/out/jN_final.mp4, jN_sfx_track.wav, jN_contact.jpg, jN_credits.txt and prints every check.
"""
import argparse, json, os, re, subprocess, sys
import numpy as np
from numpy.fft import rfft, irfft

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
RS = os.path.expanduser("~/.claude/skills/real-sfx/scripts")
MUSIC = os.path.expanduser("~/.claude/skills/ghost-editor/library/music")


def sh(cmd, **kw):
    r = subprocess.run(cmd, shell=isinstance(cmd, str), capture_output=True, text=True, **kw)
    if r.returncode:
        sys.exit(f"FAILED: {cmd}\n{r.stdout[-1500:]}\n{r.stderr[-1500:]}")
    return r.stdout + r.stderr


def lufs(path):
    out = sh(["ffmpeg", "-v", "info", "-i", path, "-af", "ebur128", "-f", "null", "-"])
    return float(re.findall(r"I:\s+(-?[\d.]+) LUFS", out)[-1])


def pcm(path):
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-vn", "-ac", "1", "-ar", "16000", "-f", "f32le", "-"],
                         capture_output=True).stdout
    return np.frombuffer(raw, np.float32)


def band(a):
    A = rfft(a); fr = np.fft.rfftfreq(len(a), 1 / 16000); A[(fr < 300) | (fr > 3000)] = 0
    b = irfft(A, len(a)); return np.sqrt(np.convolve(b ** 2, np.ones(320) / 320, "same"))[::320]


ap = argparse.ArgumentParser()
ap.add_argument("job"); ap.add_argument("--music", default="brainiac"); ap.add_argument("--music-start", type=float, default=16.3)
ap.add_argument("--music-db", type=float, default=-22); ap.add_argument("--hit-trim", type=float, default=-2)
ap.add_argument("--skip-premix", action="store_true"); ap.add_argument("--sfx-db", type=float, default=0.0); ap.add_argument("--voice-depth", default="normal"); ap.add_argument("--ceiling", default="-1.5")
a = ap.parse_args()
J = os.path.abspath(a.job); name = os.path.basename(J); B = os.path.join(J, "build"); O = os.path.join(J, "out")
os.makedirs(os.path.join(B, "sfx"), exist_ok=True); os.makedirs(O, exist_ok=True)
vis = os.path.join(B, "visual.mp4"); pre = os.path.join(B, "premix.mov")
D = float(sh(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", vis]).strip())

# 1. voice: highpass + gentle compression, then fixed gain to -16 LUFS (never one-pass loudnorm)
if not a.skip_premix:
    vc = os.path.join(B, "voice_comp.wav")
    sh(["ffmpeg", "-v", "error", "-y", "-i", vis, "-vn", "-af",
        "aresample=48000,highpass=f=70,acompressor=threshold=-32dB:ratio=3:attack=8:release=120:knee=4", "-c:a", "pcm_s24le", vc])
    g = round(-16 - lufs(vc), 2)
    fo = round(D - 1.5, 2)
    sh(["ffmpeg", "-v", "error", "-y", "-i", vis, "-i", vc, "-ss", str(a.music_start), "-t", str(D), "-i", os.path.join(MUSIC, a.music + ".mp3"),
        "-filter_complex",
        f"[1:a]volume={g}dB,alimiter=limit=0.79:attack=3:release=50:level=false,asplit=2[v][key];"
        f"[2:a]aresample=48000,volume={a.music_db}dB,afade=t=in:d=0.2,afade=t=out:st={fo}:d=1.5[m];"
        "[m][key]sidechaincompress=threshold=0.03:ratio=6:attack=25:release=350:makeup=1[md];"
        "[v][md]amix=inputs=2:normalize=0:duration=first[a]",
        "-map", "0:v", "-map", "[a]", "-c:v", "copy", "-c:a", "pcm_s24le", pre])
    print(f"voice gain {g:+.1f} dB; music {a.music} from {a.music_start}s at {a.music_db} dB")

# 2. resolve sound ids by file name in the current index
idx = json.load(open(os.path.join(os.path.dirname(RS), "library_index.json")))
items = idx["sounds"] if isinstance(idx, dict) and "sounds" in idx else idx
raw = json.load(open(os.path.join(B, "sfx", "map.json")))
mp = {}
for k, v in raw.items():
    v = dict(v)
    if "names" in v:
        ids = []
        for n in v.pop("names"):
            hit = [s["id"] for s in items if n in json.dumps(s)]
            if not hit:
                sys.exit(f"sound not in index: {n}")
            ids.append(hit[0])
        v["ids"] = ids
    mp[k] = v
cues = os.path.join(B, "sfx", "cues.json")
out = sh(["python3", os.path.join(RS, "from_cues.py"), os.path.join(B, "events.json"), "--video", pre, "--out", cues,
          "--ui", "library", "--map", json.dumps(mp)], cwd=os.path.dirname(RS))
print([l for l in out.splitlines() if "declared" in l][0])
d = json.load(open(cues)); cs = d["cues"] if isinstance(d, dict) else d
ov = json.load(open(os.path.join(B, "sfx", "overrides.json"))) if os.path.exists(os.path.join(B, "sfx", "overrides.json")) else {}
for c in cs:
    if '"role": "hit"' in json.dumps(c.get("pick", {})):
        c["highpass"] = 220; c["gain_db"] = c.get("gain_db", 0) + a.hit_trim
    c["gain_db"] = c.get("gain_db", 0) + a.sfx_db
    for t, extra in ov.items():
        if abs(c["t"] - float(t)) < 0.03:
            c["gain_db"] = c.get("gain_db", 0) + extra.get("gain_db", 0)
            if "highpass" in extra:
                c["highpass"] = max(c.get("highpass", 0), extra["highpass"])
json.dump(d, open(cues, "w"), ensure_ascii=False, indent=1)

# 3. mix + critique
res = os.path.join(B, "sfx", "result", f"{name}_sfx.mp4")
out = sh(["python3", os.path.join(RS, "mix.py"), cues, "--out", res, "--voice-safe", "--voice-depth", a.voice_depth, "--target-lufs", "-14", "--ceiling-db", a.ceiling], cwd=os.path.dirname(RS))
print([l for l in out.splitlines() if l.startswith("loudness")][0][:90])
rc = res.replace(".mp4", "_resolved_cues.json"); trk = res.replace(".mp4", "_sfx_track.wav")
crit = subprocess.run(["python3", os.path.join(RS, "critique.py"), rc, trk], capture_output=True, text=True, cwd=os.path.dirname(RS)).stdout
open(os.path.join(B, "sfx", "critique.txt"), "w").write(crit)
for l in crit.splitlines():
    if l.startswith("**") or re.match(r"^\| (speech|variety|sync|low_end)", l) or re.match(r"^\d\. ", l):
        print("  ", l[:170])

# 4. hard QA
print(sh(["python3", os.path.join(ROOT, "tools", "sfx_qa.py"), pre, res, "--sfx", trk, "--json", os.path.join(B, "sfx", "qa.json")]).strip())
bf = sh(["ffmpeg", "-v", "info", "-i", res, "-vf", "blackdetect=d=0.1,freezedetect=n=0.003:d=1.2", "-an", "-f", "null", "-"])
print("black/freeze events:", len(re.findall(r"black_start|freeze_start", bf)))
e, f, s = pcm(os.path.join(B, "edit.mov")), pcm(res), pcm(trk); n = min(map(len, (e, f, s)))
E, F, S = [band(x[:n]) for x in (e, f, s)]; L = len(E); m = S[L - 150:] < np.percentile(S[L - 150:], 50)
c_end = np.corrcoef(E[L - 150:][m], F[L - 150:][m])[0, 1]
print(f"voice to the last word (last 3 s, SFX-free frames): {c_end:.2f} {'PASS' if c_end >= 0.9 else 'FAIL'}")
st = json.loads(sh(["ffprobe", "-v", "error", "-show_entries", "stream=codec_type,width,height,bit_rate", "-of", "json", res]))
print("streams:", [(x["codec_type"], x.get("width"), x.get("height"), int(x.get("bit_rate", 0)) // 1000) for x in st["streams"]])

# 5. deliverables
sh(["cp", res, os.path.join(O, f"{name}_final.mp4")])
sh(["ffmpeg", "-v", "error", "-y", "-i", res.replace(".mp4", "_sfx_track_in_mix_level.wav"), "-c:a", "pcm_s16le", os.path.join(O, f"{name}_sfx_track.wav")])
step = max(2.0, D / 12)
sh(["ffmpeg", "-v", "error", "-y", "-i", res, "-vf",
    f"select='isnan(prev_selected_t)+gte(t-prev_selected_t\\,{step:.2f})',scale=270:-1,drawtext=text='%{{pts\\:hms}}':x=6:y=6:fontsize=18:fontcolor=yellow:box=1:boxcolor=black@0.6,tile=6x2",
    "-frames:v", "1", "-fps_mode", "vfr", os.path.join(O, f"{name}_contact.jpg")])
print(sh(["python3", os.path.join(ROOT, "tools", "sfx_credits.py"), rc, "-o", os.path.join(O, f"{name}_credits.txt")]).strip())
print("DONE", os.path.join(O, f"{name}_final.mp4"))
