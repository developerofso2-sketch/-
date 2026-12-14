#!/usr/bin/env python3
"""Frame-sequence analysis of one video (never a single frame or a preview).
python3 tools/vi/analyze.py MEDIA.mp4 KEY [--title T --url U --source S --licence L]
 -> research/analyses/<slug>.json (measured numbers) + research_cache/sheets/<slug>_*.jpg (frame sequences to LOOK at)

Measured: cuts (scene change), shot lengths, per-shot global motion from dense optical flow (static / pan / tilt /
push-in / pull-out / handheld) and the shape of the motion-speed curve (ease-in / ease-out / ease-in-out / linear /
snap), luma/contrast/saturation/temperature per shot, black-and-white shots, a 5-colour palette, audio loudness,
onsets, and how many cuts land on an onset. `frames_analyzed` counts every frame that went through the measures."""
import argparse, hashlib, json, os, re, subprocess
import cv2, numpy as np

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
A = os.path.join(ROOT, "research", "analyses"); S = os.path.join(ROOT, "research_cache", "sheets")
os.makedirs(A, exist_ok=True); os.makedirs(S, exist_ok=True)
FPS = 8; W = 240


def slug(key):
    return hashlib.sha1(key.encode()).hexdigest()[:12]


def probe(p):
    r = json.loads(subprocess.run(["ffprobe", "-v", "error", "-show_entries", "stream=codec_type,width,height,r_frame_rate:format=duration",
                                   "-of", "json", p], capture_output=True, text=True).stdout)
    v = [s for s in r["streams"] if s["codec_type"] == "video"][0]
    n, d = v["r_frame_rate"].split("/")
    return float(r["format"]["duration"]), v["width"], v["height"], float(n) / float(d or 1), any(s["codec_type"] == "audio" for s in r["streams"])


def frames(p, dur, w=W):
    """All frames at FPS, small, BGR."""
    h = None
    cmd = ["ffmpeg", "-v", "error", "-i", p, "-vf", f"fps={FPS},scale={w}:-2", "-f", "rawvideo", "-pix_fmt", "bgr24", "-"]
    raw = subprocess.run(cmd, capture_output=True).stdout
    _, ww, hh, _, _ = probe(p); h = int(round(hh * w / ww / 2) * 2)
    arr = np.frombuffer(raw, np.uint8)
    n = len(arr) // (w * h * 3)
    return arr[: n * w * h * 3].reshape(n, h, w, 3)


def cuts_of(p, thr=0.3):
    r = subprocess.run(["ffmpeg", "-v", "info", "-i", p, "-vf", f"select='gt(scene,{thr})',showinfo", "-an", "-f", "null", "-"],
                       capture_output=True, text=True).stderr
    return [round(float(x), 3) for x in re.findall(r"pts_time:([\d.]+)", r)]


def flow_stats(fr):
    """Per frame pair: camera (global similarity transform via RANSAC on tracked corners) and overall motion energy.
    Returns rows (tx, ty, zoom%, mag): tx/ty in px of the 240-wide frame, zoom = scale change in %, mag = mean dense flow."""
    g = [cv2.cvtColor(f, cv2.COLOR_BGR2GRAY) for f in fr]
    out = []
    for a, b in zip(g, g[1:]):
        f = cv2.calcOpticalFlowFarneback(a, b, None, 0.5, 3, 15, 3, 5, 1.2, 0)
        mag = float(np.mean(np.hypot(f[..., 0], f[..., 1])))
        tx = ty = z = 0.0
        p0 = cv2.goodFeaturesToTrack(a, 200, 0.01, 6)
        if p0 is not None and len(p0) >= 12:
            p1, st, _ = cv2.calcOpticalFlowPyrLK(a, b, p0, None)
            ok = st.ravel() == 1
            if ok.sum() >= 12:
                M, inl = cv2.estimateAffinePartial2D(p0[ok], p1[ok], method=cv2.RANSAC, ransacReprojThreshold=1.0)
                if M is not None and inl is not None and inl.mean() > 0.6:  # most of the frame agrees -> it is the camera
                    sc = float(np.hypot(M[0, 0], M[1, 0])); tx, ty, z = float(M[0, 2]), float(M[1, 2]), (sc - 1) * 100
        out.append((tx, ty, z, mag))
    return np.array(out) if out else np.zeros((0, 4))


def curve_shape(m):
    if len(m) < 4 or m.max() < 0.4:
        return "static"
    m = np.convolve(m, np.ones(3) / 3, "same"); k = int(np.argmax(m)); n = len(m); pos = k / max(n - 1, 1)
    if m.max() > 4 * (np.median(m) + 0.05) and (m > 0.5 * m.max()).sum() <= max(2, n // 6):
        return "snap (short burst)"
    if pos < 0.25:
        return "ease-out (fast start, slow settle)"
    if pos > 0.75:
        return "ease-in (accelerating)"
    if np.std(m) / (np.mean(m) + 1e-6) < 0.25:
        return "linear / constant drift"
    return "ease-in-out"


def cam_type(fs):
    if len(fs) == 0:
        return "static", 0
    tx, ty, z, mag = np.abs(fs).mean(0); mz = fs[:, 2].mean(); sgn = np.sign(fs[:, 0]); flips = (np.diff(sgn[np.abs(fs[:, 0]) > 0.15]) != 0).mean() if (np.abs(fs[:, 0]) > 0.15).sum() > 3 else 0
    if max(tx, ty) < 0.15 and z < 0.12:
        return ("local motion (graphics/subject, camera locked)" if mag > 0.4 else "static"), mag
    if flips > 0.45 and max(tx, ty) < 2.0:
        return "handheld / shake", mag
    if z >= 0.12 and z * 2.4 > max(tx, ty):
        return ("push-in" if mz > 0 else "pull-out"), mag
    return ("pan" if tx >= ty else "tilt"), mag


def colour(fr):
    hsv = cv2.cvtColor(np.ascontiguousarray(fr.reshape(-1, fr.shape[-2], 3)), cv2.COLOR_BGR2HSV).reshape(-1, 3)
    b, g, r = fr[..., 0].mean(), fr[..., 1].mean(), fr[..., 2].mean()
    luma = 0.299 * fr[..., 2] + 0.587 * fr[..., 1] + 0.114 * fr[..., 0]
    sat = hsv[:, 1].mean() / 255
    return dict(luma=round(float(luma.mean() / 255), 3), contrast=round(float(luma.std() / 255), 3), sat=round(float(sat), 3),
                temp=round(float((r - b) / 255), 3), achromatic=bool(sat < 0.06))


def palette(fr, k=5):
    from sklearn.cluster import KMeans
    px = fr[:, ::4, ::4].reshape(-1, 3).astype(np.float32)
    if len(px) > 20000:
        px = px[np.random.default_rng(0).choice(len(px), 20000, replace=False)]
    km = KMeans(k, n_init=3, random_state=0).fit(px); cnt = np.bincount(km.labels_, minlength=k)
    return [("#%02x%02x%02x" % tuple(int(c) for c in km.cluster_centers_[i][::-1]), round(float(cnt[i] / cnt.sum()), 3)) for i in np.argsort(-cnt)]


def audio(p):
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", p, "-ac", "1", "-ar", "16000", "-f", "f32le", "-"], capture_output=True).stdout
    x = np.frombuffer(raw, np.float32)
    if len(x) < 16000:
        return None
    hop = 160; e = np.sqrt(np.convolve(x ** 2, np.ones(320) / 320, "same")[::hop] + 1e-12); db = 20 * np.log10(e)
    d = np.diff(db, prepend=db[0]); thr = np.median(np.abs(d)) * 6 + 3
    on = [i * 0.01 for i in range(1, len(d)) if d[i] > thr and db[i] > db.max() - 30]
    ons = []
    for t in on:
        if not ons or t - ons[-1] > 0.08:
            ons.append(round(t, 2))
    r = subprocess.run(["ffmpeg", "-v", "info", "-i", p, "-af", "ebur128", "-f", "null", "-"], capture_output=True, text=True).stderr
    i = re.findall(r"I:\s+(-?[\d.]+) LUFS", r)
    return dict(lufs=float(i[-1]) if i else None, onsets=ons, onsets_per_s=round(len(ons) / (len(x) / 16000), 2))


def sheets(p, shots, sl, dur):
    """Six frames across every shot (first/last included) — 4 shots per sheet — plus the first 3 s at 6 fps."""
    files = []
    rows = []
    for (t0, t1) in shots[:24]:
        ts = np.linspace(t0 + 0.02, max(t0 + 0.03, t1 - 0.04), 6)
        rows.append([round(float(t), 3) for t in ts])
    for k in range(0, len(rows), 4):
        ims = []
        for row in rows[k:k + 4]:
            line = []
            for t in row:
                r = subprocess.run(["ffmpeg", "-v", "error", "-ss", str(t), "-i", p, "-frames:v", "1", "-vf", "scale=170:-2", "-f", "image2pipe",
                                    "-vcodec", "png", "-"], capture_output=True).stdout
                im = cv2.imdecode(np.frombuffer(r, np.uint8), cv2.IMREAD_COLOR) if r else None
                if im is None:
                    continue
                cv2.putText(im, f"{t:.2f}s", (4, 16), cv2.FONT_HERSHEY_SIMPLEX, 0.45, (0, 255, 255), 1, cv2.LINE_AA); line.append(im)
            if line:
                h = min(i.shape[0] for i in line); line = [i[:h] for i in line]
                while len(line) < 6:
                    line.append(np.zeros_like(line[0]))
                ims.append(np.hstack(line))
        if ims:
            w = min(i.shape[1] for i in ims); f = os.path.join(S, f"{sl}_seq{k // 4 + 1}.jpg")
            cv2.imwrite(f, np.vstack([i[:, :w] for i in ims]), [cv2.IMWRITE_JPEG_QUALITY, 82]); files.append(f)
    hook = os.path.join(S, f"{sl}_hook.jpg")
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-t", str(min(3.0, dur)), "-i", p, "-vf", "fps=6,scale=180:-2,tile=9x2", "-frames:v", "1", hook])
    files.append(hook)
    return files


def main():
    ap = argparse.ArgumentParser(); ap.add_argument("media"); ap.add_argument("key")
    for k in ("title", "url", "source", "licence", "author"):
        ap.add_argument("--" + k, default="")
    a = ap.parse_args(); sl = slug(a.key)
    dur, w, h, fps, has_a = probe(a.media)
    global FPS
    FPS = 24 if dur <= 12 else 12 if dur <= 40 else 8   # short motion pieces need dense sampling
    fr = frames(a.media, dur)
    cuts = [c for c in cuts_of(a.media) if 0.2 < c < dur - 0.2]
    bounds = [0.0] + cuts + [dur]; shots = list(zip(bounds, bounds[1:]))
    fs = flow_stats(fr)
    per = []
    for t0, t1 in shots:
        i0, i1 = int(t0 * FPS), max(int(t0 * FPS) + 2, int(t1 * FPS))
        seg = fs[i0:i1 - 1]; ct, mag = cam_type(seg)
        sub = fr[i0:i1]
        per.append(dict(t0=round(t0, 3), t1=round(t1, 3), len=round(t1 - t0, 2), camera=ct, motion=round(float(mag), 2),
                        speed_curve=curve_shape(seg[:, 3]) if len(seg) else "static", **(colour(sub) if len(sub) else {})))
    aud = audio(a.media) if has_a else None
    on_beat = None
    if aud and cuts:
        on_beat = round(sum(1 for c in cuts if any(abs(c - o) <= 0.08 for o in aud["onsets"])) / len(cuts), 2)
    res = dict(key=a.key, slug=sl, title=a.title, url=a.url, source=a.source, licence=a.licence, author=a.author,
               duration=round(dur, 2), size=[w, h], fps=round(fps, 2), aspect="vertical" if h > w else "horizontal" if w > h else "square",
               frames_analyzed=int(len(fr)), analysis_fps=FPS, cuts=cuts, shots=per,
               cuts_per_10s=round(10 * len(cuts) / dur, 2), avg_shot=round(dur / len(shots), 2),
               hook_first_3s=dict(cuts=sum(1 for c in cuts if c < 3), motion=round(float(fs[: 3 * FPS, 3].mean()) if len(fs) else 0, 2)),
               palette=palette(fr), audio=None if not aud else dict(lufs=aud["lufs"], onsets_per_s=aud["onsets_per_s"]),
               cuts_on_onsets=on_beat)
    res["sheets"] = [os.path.relpath(f, ROOT) for f in sheets(a.media, shots, sl, dur)]
    json.dump(res, open(os.path.join(A, sl + ".json"), "w"), ensure_ascii=False, indent=1)
    print(json.dumps({k: res[k] for k in ("title", "duration", "frames_analyzed", "cuts_per_10s", "avg_shot", "cuts_on_onsets", "audio")}, ensure_ascii=False))
    for s in per:
        print(f"  {s['t0']:6.2f}-{s['t1']:6.2f} {s['camera']:<22} {s['speed_curve']:<34} luma {s.get('luma')} sat {s.get('sat')} {'achromatic' if s.get('achromatic') else ''}")
    print("sheets:", *res["sheets"])


if __name__ == "__main__":
    main()
