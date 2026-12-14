#!/usr/bin/env python3
"""j43 parts: every source -> 1920x1080 30 fps H.264 (CRF 12), blue-gold grade, gentle denoise + lanczos upscale.
Speech clips keep their audio (levelled later in the mix). Archive = crop of the user's reference recording."""
import os, subprocess
R = "/home/user/-"; S = f"{R}/sources/b8"; A = f"{R}/jobs/j43/hf/assets"
GRADE = ("eq=contrast=1.08:saturation=0.96:gamma=0.98,"
         "colorbalance=rs=-0.03:gs=-0.01:bs=0.05:rm=0.01:gm=0.0:bm=-0.01:rh=0.05:gh=0.025:bh=-0.04,"
         "vignette=angle=PI/5.5:mode=forward")
UP = "hqdn3d=1.2:1.2:4:4,scale=1920:1080:flags=lanczos,unsharp=5:5:0.45:5:5:0"
def run(args): subprocess.run(["ffmpeg", "-v", "error", "-y"] + args, check=True)
def part(src, out, extra="", ss=None, t=None, audio=True):
    a = (["-ss", str(ss)] if ss is not None else []) + ["-i", f"{S}/{src}"] + (["-t", str(t)] if t else [])
    run(a + ["-vf", f"fps=30,{UP},{GRADE}{extra},format=yuv420p", "-c:v", "libx264", "-crf", "12", "-preset", "slow",
             "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709"]
        + (["-c:a", "pcm_s16le", "-ar", "48000", "-ac", "2"] if audio else ["-an"]) + [f"{A}/{out}"])
part("VID-20261214-WA0016.mp4", "school.mov", audio=False)
# hall walk-in with a speed ramp: 0-4 s at 2x, 4-8 s at 1x (the banner «35 жыл» arrives at normal speed)
run(["-i", f"{S}/VID-20261214-WA0018.mp4", "-filter_complex",
     f"[0:v]fps=30,{UP},{GRADE},split[a][b];[a]trim=0:4,setpts=(PTS-STARTPTS)/2[x];[b]trim=4:7.95,setpts=PTS-STARTPTS[y];"
     "[x][y]concat=n=2:v=1:a=0,format=yuv420p[v]", "-map", "[v]", "-an", "-c:v", "libx264", "-crf", "12", "-preset", "slow",
     "-colorspace", "bt709", "-color_primaries", "bt709", "-color_trc", "bt709", f"{A}/hall.mov"])
for src, out in [("7dd811c8b5d84580886e06837ca2a922.mp4", "s1_greet.mov"), ("VID-20261214-WA0030.mp4", "s2_arman.mov"),
                 ("0f5a7ccb38e148c59103b6cd952e5e99.mp4", "s3_1986.mov"), ("VID-20261214-WA0015.mp4", "s4_flag.mov"),
                 ("VID-20261214-WA0019.mp4", "s5_bolashak.mov"), ("VID-20261214-WA0038.mp4", "s6_chorus.mov")]:
    part(src, out)
# archive: crop the picture area of the screen recording (576x322 at y 56), denoise, upscale to 1440x810, neutral B&W + grain
run(["-ss", "18.45", "-t", "13.45", "-i", f"{S}/6d2e8e9d32f74589b6f9745fa22c4f2c.mp4", "-vf",
     "fps=30,crop=572:318:2:58,hqdn3d=2:2:6:6,scale=1440:810:flags=lanczos,unsharp=5:5:0.3:5:5:0,"
     "hue=s=0,eq=contrast=1.12:gamma=0.95,noise=alls=10:allf=t,format=yuv420p",
     "-an", "-c:v", "libx264", "-crf", "12", "-preset", "slow", f"{A}/archive.mov"])
for f in sorted(os.listdir(A)):
    d = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", f"{A}/{f}"], capture_output=True, text=True).stdout.strip()
    print(f, d)
