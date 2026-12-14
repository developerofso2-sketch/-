#!/usr/bin/env python3
"""j43 sound: levelled + denoised voices at their picture times, a few real SFX from sfx_user/, optional music bed
ducked under the voices. Two-pass level control (measure, then static gain) - never one-pass loudnorm.
Run: python3 jobs/j43/mix.py [--music FILE --music-start S --music-in T]   -> build/mix.wav, build/j43_final.mp4"""
import argparse, json, os, re, subprocess
R = "/home/user/-"; J = f"{R}/jobs/j43"; A = f"{J}/hf/assets"; B = f"{J}/build"; X = f"{R}/sfx_user"
ap = argparse.ArgumentParser(); ap.add_argument("--music"); ap.add_argument("--music-start", type=float, default=0.0)
ap.add_argument("--music-in", type=float, default=0.0, help="song position (s) that lands on t=0")
ap.add_argument("--music-db", type=float, default=-8.0, help="bed level between speeches (dB re its own -14 LUFS)")
ap.add_argument("--duck-db", type=float, default=-15.0, help="extra cut under speech")
a = ap.parse_args()
DUR = 52.5
VOICE = [("s1_greet", 8.9), ("s2_arman", 15.15), ("s3_1986", 22.3), ("s4_flag", 35.6), ("s5_bolashak", 40.25), ("s6_chorus", 44.2)]
SFX = [  # (time, file, gain dB, why)
    (2.80, "01_whoosh/es-classic-airy.wav", -14, "title flies through camera"),
    (8.70, "01_whoosh/11-vush-klassicheskii-ya-ego-v-99-sluchaev-ispolzuyu.wav", -16, "whip into the first speaker"),
    (22.15, "01_whoosh/es-medium-video-transition-motion-07.wav", -18, "vertical push"),
    (23.50, "12_camera/shutter-228.wav", -20, "film flicker into the archive"),
    (23.40, "16_ambience/organic-wind-soft-normal-cinematic-01.wav", -24, "December cold under the chronicle"),
    (33.35, "14_mechanical/epic-stock-media-trailer-force-vintage-clock-ticking-loop-4-.wav", -20, "years roll 1986->1991"),
    (35.10, "05_subdrop/impact-sub-drop-reverberant.wav", -18, "the sun appears (match cut to the flag)"),
    (43.80, "01_whoosh/long2.wav", -18, "navy panel sweep into the chorus"),
]
def sh(c): return subprocess.run(c, capture_output=True, text=True)
def lufs(f, flt=""):
    out = sh(["ffmpeg", "-nostats", "-i", f, "-af", (flt + "," if flt else "") + "ebur128", "-f", "null", "-"]).stderr
    return float(re.findall(r"I:\s+(-?[\d.]+) LUFS", out)[-1])
CLEAN = "highpass=f=75,afftdn=nf=-30:nr=10,acompressor=threshold=-24dB:ratio=2.2:attack=8:release=120:makeup=1"
ins, fl = [], []
for i, (n, t) in enumerate(VOICE):
    f = f"{A}/{n}.mov"; g = -16.0 - lufs(f, CLEAN)
    d = float(sh(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", f]).stdout)
    ins += ["-i", f]
    fl.append(f"[{i}:a]aformat=sample_rates=48000:channel_layouts=stereo,{CLEAN},volume={g:.2f}dB,afade=t=in:d=0.04,"
              f"afade=t=out:st={d - 0.25:.3f}:d=0.25,adelay={int(t * 1000)}:all=1[v{i}]")
    print(f"voice {n}: gain {g:+.1f} dB at {t}")
nv = len(VOICE)
fl.append("".join(f"[v{i}]" for i in range(nv)) + f"amix=inputs={nv}:normalize=0,apad=whole_dur={DUR}[voice]")
for k, (t, f, g, _) in enumerate(SFX):
    ins += ["-i", f"{X}/{f}"]; j = nv + k
    lim = ",atrim=0:9,afade=t=out:st=8:d=1" if "ambience" in f else (",atrim=0:1.4,afade=t=out:st=1.1:d=0.3" if "clock" in f else "")
    fl.append(f"[{j}:a]aformat=sample_rates=48000:channel_layouts=stereo{lim},volume={g}dB,adelay={int(t * 1000)}:all=1[s{k}]")
ns = len(SFX)
fl.append("".join(f"[s{k}]" for k in range(ns)) + f"amix=inputs={ns}:normalize=0,apad=whole_dur={DUR}[sfx]")
mix_in = "[voice][sfx]"; n_in = 2
if a.music:
    ins += ["-i", a.music]; m = nv + ns
    gm = -14.0 - lufs(a.music) + a.music_db
    fl.append(f"[{m}:a]aformat=sample_rates=48000:channel_layouts=stereo,atrim=start={a.music_in},asetpts=PTS-STARTPTS,"
              f"volume={gm:.2f}dB,adelay={int(a.music_start * 1000)}:all=1,afade=t=out:st={DUR - 2.2}:d=2.2,apad=whole_dur={DUR}[mus]")
    fl.append("[voice]asplit[voice][vkey]")
    fl.append(f"[mus][vkey]sidechaincompress=threshold=0.02:ratio=6:attack=40:release=450:makeup=1[musd]")
    mix_in += "[musd]"; n_in = 3
fl.append(f"{mix_in}amix=inputs={n_in}:normalize=0,atrim=0:{DUR},alimiter=limit=0.89:attack=3:release=60[out]")
open(f"{B}/mix_graph.txt", "w").write(";\n".join(fl))
r = sh(["ffmpeg", "-v", "error", "-y"] + ins + ["-filter_complex", ";".join(fl), "-map", "[out]", "-ar", "48000", "-c:a", "pcm_s24le", f"{B}/mix_pre.wav"])
if r.returncode: raise SystemExit(r.stderr)
# pass 2: static gain to -14 LUFS integrated, true-peak safety by the limiter above
g = -14.0 - lufs(f"{B}/mix_pre.wav")
sh(["ffmpeg", "-v", "error", "-y", "-i", f"{B}/mix_pre.wav", "-af", f"volume={g:.2f}dB,alimiter=limit=0.89:attack=3:release=60", "-c:a", "pcm_s24le", f"{B}/mix.wav"])
print(f"mix gain {g:+.2f} dB -> {lufs(f'{B}/mix.wav'):.1f} LUFS")
json.dump([{"t": t, "file": f, "gain": gg, "why": w} for t, f, gg, w in SFX], open(f"{B}/sfx_cues.json", "w"), ensure_ascii=False, indent=1)
if os.path.exists(f"{B}/visual.mp4"):
    out = f"{B}/j43_final.mp4"
    r = sh(["ffmpeg", "-v", "error", "-y", "-i", f"{B}/visual.mp4", "-i", f"{B}/mix.wav", "-map", "0:v", "-map", "1:a", "-c:v", "copy",
            "-c:a", "aac", "-b:a", "320k", "-ar", "48000", "-shortest", "-movflags", "+faststart", out])
    print("muxed" if not r.returncode else r.stderr, out)
