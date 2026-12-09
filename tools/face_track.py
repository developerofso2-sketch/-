#!/usr/bin/env python3
"""Face track for camera punch-ins: python3 tools/face_track.py EDIT.mov OUT.json [step_s=0.33]
Writes [[t, cx, cy, w], ...] in output pixels (1080x1920) using OpenCV Haar (largest frontal face per sample)."""
import json, subprocess, sys
import cv2, numpy as np

src, out = sys.argv[1], sys.argv[2]
step = float(sys.argv[3]) if len(sys.argv) > 3 else 0.33
W, H = 270, 480  # analyse at quarter size, report at 1080x1920
raw = subprocess.run(["ffmpeg", "-v", "error", "-i", src, "-vf", f"fps={1/step},scale={W}:{H}", "-f", "rawvideo", "-pix_fmt", "gray", "-"],
                     capture_output=True).stdout
n = len(raw) // (W * H)
cc = cv2.CascadeClassifier(cv2.data.haarcascades + "haarcascade_frontalface_default.xml")
res = []
for i in range(n):
    g = np.frombuffer(raw[i * W * H:(i + 1) * W * H], np.uint8).reshape(H, W)
    f = cc.detectMultiScale(g, 1.1, 5, minSize=(30, 30))
    if len(f):
        x, y, w, h = max(f, key=lambda r: r[2] * r[3])
        res.append([round(i * step, 2), int((x + w / 2) * 4), int((y + h / 2) * 4), int(w * 4)])
json.dump(res, open(out, "w"))
print(f"{len(res)}/{n} samples with a face")
