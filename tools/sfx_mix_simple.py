#!/usr/bin/env python3
"""Deterministic sound mix for a rendered job: voice (from build/visual.mp4) + ducked music + hand-placed real SFX.
Cues: build/sfx_cues7.json [{t, file (under sfx_user/), db, len}] written by jobs/b6/lib7.py.
Every SFX file is first measured (sample peak) and set so its peak sits at BASE_PEAK + db, so the
written dB is a real, comparable level whatever the file's own mastering. Two-pass loudness (measure, then static
gain + limiter) - never one-pass loudnorm. Picture is stream-copied.
Run: python3 tools/sfx_mix_simple.py jobs/jNN --music NAME [--music-db -24] [--base-peak -9]
Out: jobs/jNN/out/jNN_final.mp4, jNN_без_sfx.mp4, jNN_sfx_track.wav"""
import argparse, json, os, re, subprocess
ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
MUSIC = os.path.expanduser("~/.claude/skills/ghost-editor/library/music")
ap = argparse.ArgumentParser(); ap.add_argument("job"); ap.add_argument("--music", default="infinity")
ap.add_argument("--music-start", type=float, default=0); ap.add_argument("--music-db", type=float, default=-24)
ap.add_argument("--base-peak", type=float, default=-9.0); ap.add_argument("--denoise", type=float, default=0, help="afftdn noise reduction dB (0 = off)")
a = ap.parse_args()
J = os.path.abspath(a.job); B = os.path.join(J, "build"); O = os.path.join(J, "out"); os.makedirs(O, exist_ok=True)
name = os.path.basename(J); vis = os.path.join(B, "visual.mp4")


def sh(c):
    r = subprocess.run(c, capture_output=True, text=True)
    if r.returncode:
        raise SystemExit(r.stderr[-2000:])
    return r.stdout + r.stderr


def lufs(f):
    return float(re.findall(r"I:\s+(-?[\d.]+) LUFS", sh(["ffmpeg", "-nostats", "-i", f, "-af", "ebur128", "-f", "null", "-"]))[-1])


def peak(f, dur=None):
    out = sh(["ffmpeg", "-nostats", "-i", f] + (["-t", str(dur)] if dur else []) + ["-af", "astats=measure_overall=Peak_level:measure_perchannel=0", "-f", "null", "-"])
    return float(re.findall(r"Peak level dB:\s*(-?[\d.]+|-inf)", out)[-1].replace("-inf", "-90"))


D = float(sh(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", vis]).strip())
cues = json.load(open(os.path.join(B, "sfx_cues7.json")))
vc = os.path.join(B, "voice7.wav")
sh(["ffmpeg", "-v", "error", "-y", "-i", vis, "-vn", "-af", "aresample=48000,highpass=f=70," + (f"afftdn=nr={a.denoise}:nf=-40:tn=1," if a.denoise else "") + "acompressor=threshold=-32dB:ratio=3:attack=8:release=120:knee=4",
    "-c:a", "pcm_s24le", vc])
gv = round(-16 - lufs(vc), 2)
ins = ["-i", vc, "-ss", str(a.music_start), "-t", str(D), "-i", os.path.join(MUSIC, a.music + ".mp3")]
fl = [f"[0:a]volume={gv}dB,alimiter=limit=0.79:attack=3:release=50:level=false,asplit=3[v][key][v2]",
      f"[1:a]aresample=48000,aformat=channel_layouts=stereo,volume={a.music_db}dB,afade=t=in:d=0.2,afade=t=out:st={D - 1.5:.2f}:d=1.5[m]",
      "[m][key]sidechaincompress=threshold=0.03:ratio=6:attack=25:release=350:makeup=1,asplit=2[md][md2]"]
labels = []
for i, c in enumerate(cues):
    fn, _, rate = c["file"].partition("@")  # «file@1.06» = same sound pitched (and shortened) by that rate
    f = os.path.join(ROOT, "sfx_user", fn); ln = c.get("len")
    g = round(a.base_peak + c["db"] - peak(f, ln), 2)
    trim = f"atrim=0:{ln},afade=t=out:st={max(ln - 0.12, 0.01):.2f}:d=0.12," if ln else ""
    if rate:
        trim = f"asetrate={int(48000 * float(rate))},aresample=48000," + trim
    ins += ["-i", f]
    fl.append(f"[{i + 2}:a]aresample=48000,aformat=channel_layouts=stereo,{trim}volume={g}dB,adelay={int(c['t'] * 1000)}:all=1[s{i}]")
    labels.append(f"[s{i}]"); c["applied_gain_db"] = g
fl.append("".join(labels) + f"amix=inputs={len(labels)}:normalize=0,apad=whole_dur={D},atrim=0:{D},asplit=2[sx][sx2]")
fl.append(f"[v][md][sx]amix=inputs=3:normalize=0:duration=first[mix]")
fl.append(f"[v2][md2]amix=inputs=2:normalize=0:duration=first[clean]")
pre, cln, stem = os.path.join(B, "mix7_pre.wav"), os.path.join(B, "mix7_clean.wav"), os.path.join(O, f"{name}_sfx_track.wav")
sh(["ffmpeg", "-v", "error", "-y"] + ins + ["-filter_complex", ";".join(fl), "-map", "[mix]", "-c:a", "pcm_s24le", pre,
                                            "-map", "[clean]", "-c:a", "pcm_s24le", cln, "-map", "[sx2]", "-c:a", "pcm_s24le", stem])
for src, dst in [(pre, f"{name}_final.mp4"), (cln, f"{name}_без_sfx.mp4")]:
    g = round(-14 - lufs(src), 2)
    sh(["ffmpeg", "-v", "error", "-y", "-i", vis, "-i", src, "-map", "0:v", "-map", "1:a", "-c:v", "copy", "-af",
        f"volume={g}dB,alimiter=limit=0.75:attack=2:release=60:level=false", "-c:a", "aac", "-b:a", "256k", "-ar", "48000",
        "-movflags", "+faststart", os.path.join(O, dst)])
json.dump(cues, open(os.path.join(B, "sfx_cues7_applied.json"), "w"), ensure_ascii=False, indent=1)
fin = os.path.join(O, f"{name}_final.mp4")
print(f"voice {gv:+.1f} dB; {len(cues)} sfx; final {lufs(fin):.1f} LUFS, peak {peak(fin):.1f} dBFS")
