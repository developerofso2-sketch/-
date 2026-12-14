#!/usr/bin/env python3
"""Blur moving regions (phone screens) in JOB/build/edit.mov -> same file, original kept as edit_noblur.mov.

  python3 tools/blur_regions.py JOB            # reads JOB/blur.json
  python3 tools/blur_regions.py JOB --preview  # writes JOB/build/blur_preview.jpg (keyframes with boxes) only

blur.json: [{"t0": 1.2, "t1": 3.4, "keys": [[t, cx, cy, w, h, angle_deg], ...]}, ...]  (edit seconds, pixels of 1080x1920)
Boxes are linearly interpolated between keys (held before the first / after the last), drawn as a rotated rounded
rectangle with a feathered edge; inside, the picture is replaced by a heavy Gaussian blur (screen unreadable)."""
import json, os, shutil, subprocess, sys
import cv2, numpy as np

J = os.path.abspath(sys.argv[1]); B = os.path.join(J, "build")
regions = json.load(open(os.path.join(J, "blur.json")))
W, H, FPS = 1080, 1920, 30


def detect_green(f, prev=None):
    """Telegram-green phone screen -> rotated rect (cx, cy, w, h, ang) in full-res px, or None.
    Candidates must look like a screen (rectangular fill, phone aspect); nearest to the previous box wins."""
    hsv = cv2.cvtColor(cv2.resize(f, (270, 480)), cv2.COLOR_BGR2HSV)
    m = ((hsv[..., 0] > 30) & (hsv[..., 0] < 90) & (hsv[..., 1] > 12) & (hsv[..., 1] < 140) & (hsv[..., 2] > 150)).astype(np.uint8) * 255
    m = cv2.morphologyEx(m, cv2.MORPH_CLOSE, np.ones((9, 9), np.uint8)); m = cv2.morphologyEx(m, cv2.MORPH_OPEN, np.ones((3, 3), np.uint8))
    cs, _ = cv2.findContours(m, cv2.RETR_EXTERNAL, cv2.CHAIN_APPROX_SIMPLE)
    k = 1080 / 270; best, bs = None, -1
    for c in cs:
        ar = cv2.contourArea(c)
        if ar < 270 * 480 * 0.0012:
            continue
        h = cv2.convexHull(c); (cx, cy), (w, hh), a = cv2.minAreaRect(h)
        asp = min(w, hh) / max(w, hh, 1); fill = cv2.contourArea(h) / max(w * hh, 1)
        if not (0.3 < asp < 0.85 and fill > 0.72):
            continue
        sc = ar * fill
        if prev is not None:
            d = np.hypot(cx * k - prev[0], cy * k - prev[1]); sc = sc / (1 + d / 120)
        if sc > bs:
            best, bs = [cx * k, cy * k, w * k * 1.16 + 28, hh * k * 1.12 + 28, a], sc
    return best


def box_at(r, t):
    k = r["keys"]
    if t <= k[0][0]:
        return k[0][1:]
    if t >= k[-1][0]:
        return k[-1][1:]
    for a, b in zip(k, k[1:]):
        if a[0] <= t <= b[0]:
            u = (t - a[0]) / max(b[0] - a[0], 1e-6)
            return [a[i] + (b[i] - a[i]) * u for i in range(1, 6)]


def mask_for(cx, cy, w, h, ang):
    m = np.zeros((H, W), np.uint8)
    rr = cv2.boxPoints(((cx, cy), (w, h), ang)).astype(np.int32)
    cv2.fillConvexPoly(m, rr, 255)
    k = max(3, int(min(w, h) * 0.18) | 1)
    m = cv2.erode(m, np.ones((5, 5), np.uint8), iterations=max(1, k // 10))  # rounded corners via erode+blur
    return cv2.GaussianBlur(m, (k, k), 0).astype(np.float32) / 255.0


src = os.path.join(B, "edit.mov")
if "--preview" in sys.argv:
    tiles = []
    for r in regions:
        for kk in r["keys"]:
            t = kk[0]
            im = cv2.imdecode(np.frombuffer(subprocess.run(["ffmpeg", "-v", "error", "-ss", str(t), "-i", src, "-frames:v", "1", "-f", "image2pipe",
                                                             "-vcodec", "png", "-"], capture_output=True).stdout, np.uint8), cv2.IMREAD_COLOR)
            cx, cy, w, h, a = kk[1:]
            cv2.drawContours(im, [cv2.boxPoints(((cx, cy), (w, h), a)).astype(np.int32)], 0, (0, 0, 255), 6)
            cv2.putText(im, f"{t:.2f}", (30, 90), cv2.FONT_HERSHEY_SIMPLEX, 3, (0, 255, 255), 6)
            tiles.append(cv2.resize(im, (270, 480)))
    rows = [np.hstack(tiles[i:i + 6] + [np.zeros_like(tiles[0])] * (6 - len(tiles[i:i + 6]))) for i in range(0, len(tiles), 6)]
    cv2.imwrite(os.path.join(B, "blur_preview.jpg"), np.vstack(rows)); print(os.path.join(B, "blur_preview.jpg")); sys.exit()

orig = os.path.join(B, "edit_noblur.mov")
if not os.path.exists(orig):
    shutil.copy(src, orig)
YB = {}
if any(r.get("yolo") for r in regions):  # pass 1: COCO "cell phone" detector on every frame (ultralytics YOLO11m)
    yb_path = os.path.join(B, "yolo_boxes.json")
    if os.path.exists(yb_path) and os.path.getmtime(yb_path) > os.path.getmtime(orig):
        YB = {int(k): v for k, v in json.load(open(yb_path)).items()}
    else:
        from ultralytics import YOLO
        ym = YOLO(os.environ.get("YOLO_PT", os.path.expanduser("~/.cache/yolo11m.pt")))
        d0 = subprocess.Popen(["ffmpeg", "-v", "error", "-i", orig, "-f", "rawvideo", "-pix_fmt", "bgr24", "-"], stdout=subprocess.PIPE); k = 0
        while True:
            buf = d0.stdout.read(W * H * 3)
            if len(buf) < W * H * 3:
                break
            res = ym.predict(np.frombuffer(buf, np.uint8).reshape(H, W, 3), classes=[67], conf=0.2, verbose=False, imgsz=1280)[0]
            YB[k] = [[round(v) for v in b] + [round(float(c), 2)] for b, c in zip(res.boxes.xyxy.tolist(), res.boxes.conf.tolist())
                     if (b[2] - b[0]) * (b[3] - b[1]) >= 9000 and min(b[2] - b[0], b[3] - b[1]) >= 70]
            k += 1
        json.dump(YB, open(yb_path, "w"))
        print("yolo frames", k, "with phone", sum(1 for v in YB.values() if v))


def yolo_mask(n, r):
    hold = r.get("hold", 4); m = np.zeros((H, W), np.uint8)
    for j in range(n - hold, n + hold + 1):
        for x0, y0, x1, y1, c in YB.get(j, []):
            if c < r.get("conf", 0.3):
                continue
            px = (x1 - x0) * 0.08; py = (y1 - y0) * 0.08
            cv2.rectangle(m, (int(x0 - px), int(y0 - py)), (int(x1 + px), int(y1 + py)), 255, -1)
    if not m.any():
        return None
    k = 41
    return cv2.GaussianBlur(m, (k, k), 0).astype(np.float32) / 255.0


dec = subprocess.Popen(["ffmpeg", "-v", "error", "-i", orig, "-f", "rawvideo", "-pix_fmt", "bgr24", "-"], stdout=subprocess.PIPE)
tmp = os.path.join(B, "edit_blur_tmp.mov")
enc = subprocess.Popen(["ffmpeg", "-v", "error", "-y", "-f", "rawvideo", "-pix_fmt", "bgr24", "-s", f"{W}x{H}", "-r", str(FPS), "-i", "-", "-i", orig,
                        "-map", "0:v", "-map", "1:a", "-c:v", "libx264", "-preset", "slow", "-crf", "14", "-pix_fmt", "yuv420p",
                        "-colorspace", "bt709", "-color_trc", "bt709", "-color_primaries", "bt709", "-c:a", "copy", tmp], stdin=subprocess.PIPE)
n = 0; hit = 0
while True:
    buf = dec.stdout.read(W * H * 3)
    if len(buf) < W * H * 3:
        break
    f = np.frombuffer(buf, np.uint8).reshape(H, W, 3); t = n / FPS
    act = [r for r in regions if r["t0"] <= t <= r["t1"]]
    if act:
        f = f.copy(); blur = cv2.GaussianBlur(f, (0, 0), 28)
        for r in act:
            if r.get("yolo"):
                ym_ = yolo_mask(n, r)
                if ym_ is not None:
                    m = ym_[..., None]; f = (f * (1 - m) + blur * m).astype(np.uint8)
                continue
            if r.get("auto"):
                d = detect_green(f, r["_last"][1] if "_last" in r else None)
                if d is not None:
                    if "_last" in r and t - r["_last"][0] < 0.2 and abs(d[4] - r["_last"][1][4]) < 20:
                        d = [0.5 * x + 0.5 * y for x, y in zip(d, r["_last"][1])]  # light smoothing, no lag
                    r["_last"] = (t, d)
                if "_last" not in r or t - r["_last"][0] > 0.35:
                    continue
                box = r["_last"][1]
            elif r.get("auto_track"):
                g = cv2.cvtColor(f, cv2.COLOR_BGR2GRAY)
                cut = any(abs(t - c) < 0.5 / FPS for c in r.get("cuts", []))
                if cut:
                    r.pop("_box", None)
                if "_box" in r and r.get("_pts") is not None and len(r["_pts"]) >= 6:
                    nxt, st, _ = cv2.calcOpticalFlowPyrLK(r["_g"], g, r["_pts"], None, winSize=(31, 31), maxLevel=4)
                    ok = st.ravel() == 1
                    M = cv2.estimateAffinePartial2D(r["_pts"][ok], nxt[ok], method=cv2.RANSAC, ransacReprojThreshold=3)[0] if ok.sum() >= 6 else None
                    if M is not None:
                        cx, cy, w, h, a = r["_box"]; ncx, ncy = M @ np.array([cx, cy, 1.0])
                        sc = float(np.hypot(M[0, 0], M[1, 0])); rot = float(np.degrees(np.arctan2(M[1, 0], M[0, 0])))
                        r["_box"] = [float(ncx), float(ncy), w * sc, h * sc, a + rot]; r["_lost"] = 0
                    else:
                        r["_lost"] = r.get("_lost", 0) + 1
                d = detect_green(f, r.get("_box"))
                if d is not None and ("_box" not in r or np.hypot(d[0] - r["_box"][0], d[1] - r["_box"][1]) < 0.9 * max(r["_box"][2], r["_box"][3])
                                      or r.get("_lost", 0) > 3):
                    r["_box"] = d; r["_lost"] = 0
                if "_box" not in r:
                    r["_g"] = g; r["_pts"] = None
                    continue
                m0 = (mask_for(*r["_box"]) > 0.5).astype(np.uint8) * 255
                r["_pts"] = cv2.goodFeaturesToTrack(g, 120, 0.01, 6, mask=m0); r["_g"] = g
                box = r["_box"]
            elif r.get("track"):
                g = cv2.cvtColor(f, cv2.COLOR_BGR2GRAY)
                if "_box" not in r:
                    r["_box"] = list(r["track"])
                else:
                    pts, pg = r["_pts"], r["_g"]
                    if pts is not None and len(pts) >= 6:
                        nxt, st, _ = cv2.calcOpticalFlowPyrLK(pg, g, pts, None, winSize=(31, 31), maxLevel=4)
                        ok = st.ravel() == 1
                        if ok.sum() >= 6:
                            M, inl = cv2.estimateAffinePartial2D(pts[ok], nxt[ok], method=cv2.RANSAC, ransacReprojThreshold=3)
                            if M is not None:
                                cx, cy, w, h, a = r["_box"]
                                ncx, ncy = M @ np.array([cx, cy, 1.0])
                                sc = float(np.hypot(M[0, 0], M[1, 0])); rot = float(np.degrees(np.arctan2(M[1, 0], M[0, 0])))
                                r["_box"] = [float(ncx), float(ncy), w * sc, h * sc, a + rot]
                d = detect_green(f, r["_box"])  # re-anchor on the visible green screen when it is near the tracked box
                if d is not None and np.hypot(d[0] - r["_box"][0], d[1] - r["_box"][1]) < 0.9 * max(r["_box"][2], r["_box"][3]):
                    r["_box"] = d
                m0 = (mask_for(*r["_box"]) > 0.5).astype(np.uint8) * 255
                r["_pts"] = cv2.goodFeaturesToTrack(g, 120, 0.01, 6, mask=m0); r["_g"] = g
                box = r["_box"]
            else:
                box = box_at(r, t)
            m = mask_for(*box)[..., None]
            f = (f * (1 - m) + blur * m).astype(np.uint8)
        hit += 1
    enc.stdin.write(f.tobytes()); n += 1
enc.stdin.close(); enc.wait(); dec.wait()
os.replace(tmp, src)
print(f"frames {n}, blurred {hit}")
