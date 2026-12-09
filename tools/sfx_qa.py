#!/usr/bin/env python3
"""Hard checks after sound design: the picture and the original audio must survive untouched.

  python3 tools/sfx_qa.py ORIGINAL.mp4 RESULT.mp4 [--sfx SFX_TRACK.wav] [--json out.json]

Checks (exit 1 if any FAIL):
  video_identical   decoded picture MD5 of RESULT == ORIGINAL (no re-encode, no edit)
  duration          same length within one frame
  sync              original audio found in the result at lag 0 (+-1 ms): no drift or offset
  original_kept     where the SFX track is silent the result equals the original (corr >= 0.97)
  true_peak         <= -1.0 dBTP          integrated   reported (target -14 LUFS for Reels)
  clipping          no runs of samples at full scale
"""
import argparse, json, re, subprocess, sys
import numpy as np

SR = 16000


def pcm(path, sr=SR):
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-vn", "-ac", "1", "-ar", str(sr), "-f", "f32le", "-"],
                         capture_output=True).stdout
    return np.frombuffer(raw, dtype=np.float32)


def pcm_st(path):
    raw = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-vn", "-ar", "48000", "-f", "f32le", "-"], capture_output=True).stdout
    return np.frombuffer(raw, dtype=np.float32)


def md5(path):
    r = subprocess.run(["ffmpeg", "-v", "error", "-i", path, "-map", "0:v:0", "-f", "md5", "-"], capture_output=True, text=True)
    return r.stdout.strip()


def probe(path):
    r = subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration:stream=r_frame_rate,codec_type",
                        "-of", "json", path], capture_output=True, text=True)
    d = json.loads(r.stdout)
    fps = next((s["r_frame_rate"] for s in d["streams"] if s["codec_type"] == "video"), "30/1")
    n, m = fps.split("/")
    return float(d["format"]["duration"]), float(n) / float(m)


def loud(path):
    e = subprocess.run(["ffmpeg", "-v", "info", "-i", path, "-af", "ebur128=peak=true", "-f", "null", "-"],
                       capture_output=True, text=True).stderr
    I = re.findall(r"I:\s+(-?[\d.]+) LUFS", e)
    tp = re.findall(r"Peak:\s+(-?[\d.]+) dBFS", e)
    return (float(I[-1]) if I else None), (float(tp[-1]) if tp else None)


def main():
    ap = argparse.ArgumentParser()
    ap.add_argument("original"); ap.add_argument("result")
    ap.add_argument("--sfx"); ap.add_argument("--json")
    a = ap.parse_args()
    res = {}

    def put(name, ok, detail):
        res[name] = {"ok": bool(ok) if ok is not None else None, "detail": detail}
        print(f"{'PASS' if ok else ('INFO' if ok is None else 'FAIL'):4s}  {name:15s} {detail}")

    m0, m1 = md5(a.original), md5(a.result)
    put("video_identical", m0 == m1, f"{m0[-12:]} vs {m1[-12:]}")
    d0, fps = probe(a.original); d1, _ = probe(a.result)
    put("duration", abs(d0 - d1) <= 1.0 / fps + 0.03, f"{d0:.3f}s vs {d1:.3f}s")

    x, y = pcm(a.original), pcm(a.result)
    n = min(len(x), len(y))
    if n and np.abs(x).max() > 1e-4:
        x, y = x[:n], y[:n]
        seg = slice(0, min(n, SR * 30))
        X = np.fft.rfft(x[seg], 2 * len(x[seg])); Y = np.fft.rfft(y[seg], 2 * len(y[seg]))
        cc = np.fft.irfft(X.conj() * Y)
        lag = int(np.argmax(np.abs(cc)))
        if lag > len(cc) // 2:
            lag -= len(cc)
        put("sync", abs(lag) <= SR // 1000, f"lag {lag / SR * 1000:+.1f} ms")
        mask = np.ones(n, bool)
        if a.sfx:
            s = pcm(a.sfx)[:n]
            env = np.convolve(np.abs(s), np.ones(SR // 50) / (SR // 50), "same")
            mask[: len(env)] = env < 10 ** (-60 / 20)
        if mask.sum() > SR // 2:
            xm, ym = x[mask], y[mask]
            c = float(np.dot(xm, ym) / (np.linalg.norm(xm) * np.linalg.norm(ym) + 1e-12))
            g = 20 * np.log10((np.std(ym) + 1e-9) / (np.std(xm) + 1e-9))
            put("original_kept", c >= 0.97, f"corr {c:.3f}, level change {g:+.1f} dB over {mask.sum() / SR:.1f}s without SFX")
        else:
            put("original_kept", None, "no SFX-free stretch to compare")
    else:
        put("sync", None, "original has no audio")

    I, tp = loud(a.result)
    I0, tp0 = loud(a.original)
    inherited = tp0 is not None and tp0 > -1.0
    ok_tp = tp is not None and (tp <= -1.0 or (inherited and tp <= tp0 + 0.1))
    put("true_peak", ok_tp, f"{tp} dBTP (original {tp0})" + (" — source itself is over -1 dBTP; not made worse" if inherited and ok_tp else ""))
    put("integrated", None, f"{I} LUFS (original {I0}; Reels target about -14)")
    # per channel (an AAC decoder asked for mono sums L+R without halving, which reads as false clipping)
    c1 = int(np.sum(np.abs(pcm_st(a.result)) >= 0.999))
    c0 = int(np.sum(np.abs(pcm_st(a.original)) >= 0.999))
    put("clipping", c1 <= c0 + 2, f"{c1} samples at full scale (original {c0})")
    if a.json:
        json.dump(res, open(a.json, "w"), indent=1)
    sys.exit(1 if any(v["ok"] is False for v in res.values()) else 0)


if __name__ == "__main__":
    main()
