#!/usr/bin/env python3
"""Cut an edit from several sources (any order), HDR->SDR + a named grade, frame-exact, low memory.
python3 tools/cut_multi.py JOB_DIR   (reads JOB/edit.json: {"grade": "warm|film|none", "pieces": [["src.MOV", s, e, "label"], ...]})
Writes JOB/build/edit.mov (1080x1920, 30 fps, H.264 CRF 14, PCM 48k) and JOB/build/map.json
([{src, s, e, t0, t1, label}]) so graphics can be timed by (piece label, source time)."""
import json, os, subprocess, sys, tempfile

J = os.path.abspath(sys.argv[1]); spec = json.load(open(os.path.join(J, "edit.json")))
B = os.path.join(J, "build"); os.makedirs(B, exist_ok=True)
HDR = ("zscale=tin=arib-std-b67:min=bt2020nc:pin=bt2020:rin=tv:t=linear:npl=100,format=gbrpf32le,zscale=p=bt709,"
       "tonemap=tonemap=mobius:param=0.4:desat=0,zscale=t=bt709:m=bt709:r=tv,format=yuv420p")
GRADES = {
    # commercial warm: a little contrast, warm highlights, cleaner blacks, gentle vignette
    "warm": "eq=contrast=1.06:saturation=1.08:gamma=0.98,colorbalance=rs=0.02:bs=-0.03:rh=0.03:bh=-0.03,vignette=angle=PI/5:mode=forward",
    # cinematic doc: cooler shadows, warm skin, softer saturation, deeper contrast, film vignette
    "film": "eq=contrast=1.09:saturation=0.94:gamma=0.97,colorbalance=rs=-0.04:gs=-0.01:bs=0.05:rm=0.02:bm=-0.02:rh=0.03:bh=-0.04,vignette=angle=PI/4.5:mode=forward",
    # bright studio: tame pink skin + blown highlights, a touch of contrast, neutral (b5 studio sources)
    "soft": "eq=contrast=1.06:saturation=0.93:gamma=0.96,colorbalance=rs=-0.02:gs=0.0:bs=0.01:rh=-0.03:gh=-0.01:bh=0.01,vignette=angle=PI/5:mode=forward",
    # moody editorial: darker mids, desaturated, heavier vignette (ref r2/r5 look)
    "moody": "eq=contrast=1.12:saturation=0.82:gamma=0.90,colorbalance=rs=-0.03:bs=0.03:rh=-0.02:bh=0.02,vignette=angle=PI/3.6:mode=forward",
    "none": "null",
    # source colour of the user's iPhone HLG clips: matrix decode + the white-balance shift they accepted (2026-12-17)
    # source colour as the user's phone shows it (fitted to their screenshot of IMG_4012, 2026-12-18); the earlier 7600K shift
    # washed the image out («аппақ»). Name kept so every job using it picks this up.
    "srcwb": "lut3d=" + os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "luts", "phone_look.cube"),
}
grade = GRADES[spec.get("grade", "warm")]
tmp = tempfile.mkdtemp(dir=os.environ.get("TMPDIR", "/tmp")); lst = os.path.join(tmp, "l.txt"); out = []; t = 0.0
with open(lst, "w") as L:
    for i, p in enumerate(spec["pieces"]):
        src, s, e = p[0], round(round(p[1] * 30) / 30, 4), round(round(p[2] * 30) / 30, 4)
        lab = p[3] if len(p) > 3 else f"p{i}"
        trc = subprocess.run(["ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries", "stream=color_transfer", "-of", "csv=p=0", src],
                             capture_output=True, text=True).stdout.strip()
        hdr = trc in ("arib-std-b67", "smpte2084")
        look = HDR if hdr else "format=yuv420p"
        d = round(e - s, 4); f = os.path.join(tmp, f"p{i:03d}.mov")
        r = subprocess.run(["ffmpeg", "-v", "error", "-y", "-ss", str(s), "-i", src, "-t", str(d), "-threads", "2",
                            "-vf", (f"fps=30,{look},scale=1080:1920:flags=lanczos,{grade},unsharp=5:5:0.35:5:5:0,format=yuv420p" if spec.get("grade", "warm") not in ("none", "srcwb") else
                                    # «без ЦК» (user, 2026-12-14): no tone-map, no grade, no sharpening — only the YUV matrix
                                    f"fps=30,scale=1080:1920:flags=lanczos:in_color_matrix={'bt2020' if hdr else 'bt709'}:out_color_matrix=bt709:in_range=tv:out_range=tv{(',' + grade) if spec.get('grade') == 'srcwb' else ''},format=yuv420p"),
                            "-af", f"aresample=48000,afade=t=in:d=0.01,afade=t=out:st={d - 0.01}:d=0.01",
                            "-c:v", "libx264", "-preset", "slow", "-crf", "14", "-colorspace", "bt709", "-color_trc", "bt709",
                            "-color_primaries", "bt709", "-c:a", "pcm_s16le", f], capture_output=True, text=True)
        if r.returncode: sys.exit(r.stderr)
        L.write(f"file '{f}'\n"); out.append(dict(src=os.path.basename(src), s=s, e=e, t0=round(t, 4), t1=round(t + d, 4), label=lab)); t += d
subprocess.run(["ffmpeg", "-v", "error", "-y", "-f", "concat", "-safe", "0", "-i", lst, "-c", "copy", os.path.join(B, "edit.mov")], check=True)
json.dump(out, open(os.path.join(B, "map.json"), "w"), indent=1)
for o in out: print(f"{o['t0']:7.2f}-{o['t1']:7.2f}  {o['label']:<6} {o['src']} {o['s']}-{o['e']}")
print("total", round(t, 3))
