#!/usr/bin/env python3
"""Read the small Kazakh guide subtitles burned into the bottom of a source video.

Usage:
  python3 tools/ocr_subs.py source.mp4 -o build/guide_subs.json [--band 0.78,0.97] [--fps 4]

Output JSON: [{"start": s, "end": s, "text": "...", "conf": 0-100, "flag": bool}, ...]
plus a readable .txt next to it. Lines with low OCR confidence get flag=true:
those words must be checked against the audio or asked to the user, never guessed.

How: sample frames at --fps, crop the subtitle band (fractions of height),
binarise (white text with dark outline or on dark box), OCR with tesseract kaz+rus,
merge consecutive identical lines into timed segments.
"""
import argparse, json, os, subprocess, tempfile, difflib, re
import cv2, numpy as np

ap = argparse.ArgumentParser()
ap.add_argument("video")
ap.add_argument("-o", "--out", default="build/guide_subs.json")
ap.add_argument("--band", default="0.78,0.97", help="top,bottom of subtitle strip as fraction of height")
ap.add_argument("--fps", type=float, default=4.0)
ap.add_argument("--lang", default="kaz+rus")
ap.add_argument("--min-conf", type=float, default=70)
ap.add_argument("--any-color", action="store_true", help="text may be coloured (yellow etc.), not only white")
a = ap.parse_args()

cap = cv2.VideoCapture(a.video)
src_fps = cap.get(cv2.CAP_PROP_FPS) or 30
n = int(cap.get(cv2.CAP_PROP_FRAME_COUNT))
step = max(1, round(src_fps / a.fps))
top, bot = (float(x) for x in a.band.split(","))


def ocr(img):
    with tempfile.NamedTemporaryFile(suffix=".png", delete=False) as t:
        cv2.imwrite(t.name, img)
        r = subprocess.run(["tesseract", t.name, "-", "-l", a.lang, "--psm", "6", "tsv"],
                           capture_output=True, text=True)
        os.unlink(t.name)
    words, confs = [], []
    for row in r.stdout.splitlines()[1:]:
        p = row.split("\t")
        if len(p) == 12 and p[11].strip() and float(p[10]) >= 0:
            words.append(p[11]); confs.append(float(p[10]))
    return " ".join(words), (sum(confs) / len(confs) if confs else 0)


def prep(frame):
    h, w = frame.shape[:2]
    band = frame[int(h * top):int(h * bot), :]
    band = cv2.resize(band, None, fx=2, fy=2, interpolation=cv2.INTER_CUBIC)
    hsv = cv2.cvtColor(band, cv2.COLOR_BGR2HSV)
    # subtitle text = bright, unsaturated pixels that sit next to a dark outline/box
    bright = ((hsv[..., 2] > 170) & ((hsv[..., 1] < 60) | a.any_color)).astype(np.uint8) * 255
    dark = (hsv[..., 2] < 70).astype(np.uint8) * 255
    near_dark = cv2.dilate(dark, np.ones((7, 7), np.uint8))
    th = cv2.bitwise_and(bright, near_dark)
    th = cv2.morphologyEx(th, cv2.MORPH_OPEN, np.ones((2, 2), np.uint8))
    return 255 - th, th.mean()


segs = []
i = 0
while i < n:
    cap.set(cv2.CAP_PROP_POS_FRAMES, i)
    ok, fr = cap.read()
    if not ok:
        break
    t = i / src_fps
    img, ink = prep(fr)
    text, conf = ("", 0) if ink < 1.0 else ocr(img)
    text = re.sub(r"\s+", " ", text).strip(" |_—-")
    if segs and text and difflib.SequenceMatcher(None, segs[-1]["text"], text).ratio() > 0.6:
        s = segs[-1]; s["end"] = t + step / src_fps
        s["cands"].append((text, conf))
        best = max(s["cands"], key=lambda c: c[1] * sum(1 for d in s["cands"] if d[0] == c[0]))
        s["text"], s["conf"] = best
    elif text:
        segs.append({"start": round(t, 2), "end": round(t + step / src_fps, 2), "text": text, "conf": conf, "cands": [(text, conf)]})
    i += step

segs = [s for s in segs if s["end"] - s["start"] > 0.3 or s["conf"] > 85]
for s in segs:
    s.pop("cands", None)
    s["conf"] = round(s["conf"], 1)
    s["end"] = round(s["end"], 2)
    s["flag"] = s["conf"] < a.min_conf
os.makedirs(os.path.dirname(os.path.abspath(a.out)), exist_ok=True)
json.dump(segs, open(a.out, "w", encoding="utf-8"), ensure_ascii=False, indent=1)
with open(os.path.splitext(a.out)[0] + ".txt", "w", encoding="utf-8") as f:
    for s in segs:
        f.write(f"[{s['start']:7.2f}-{s['end']:7.2f}] {'?? ' if s['flag'] else ''}{s['text']}\n")
print(f"{len(segs)} lines, {sum(s['flag'] for s in segs)} flagged -> {a.out}")
