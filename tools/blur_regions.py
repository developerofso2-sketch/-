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
            m = mask_for(*box_at(r, t))[..., None]
            f = (f * (1 - m) + blur * m).astype(np.uint8)
        hit += 1
    enc.stdin.write(f.tobytes()); n += 1
enc.stdin.close(); enc.wait(); dec.wait()
os.replace(tmp, src)
print(f"frames {n}, blurred {hit}")
