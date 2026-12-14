#!/usr/bin/env python3
"""Fetch one queued item to research_cache/media/<slug>.mp4 (video) — only what discover.py put in the queue from an
audited source with a free licence. Lottie JSON is rendered locally frame by frame (lottie-web in Chromium) so its full
motion can be analysed. python3 tools/vi/fetch.py KEY   (KEY from research/queue.json)"""
import hashlib, json, os, subprocess, sys, tempfile

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
C = os.path.join(ROOT, "research_cache", "media"); os.makedirs(C, exist_ok=True)
UA = "KZReelsResearch/1.0 (motion-design study; low rate)"


def slug(key):
    return hashlib.sha1(key.encode()).hexdigest()[:12]


RENDER_JS = r"""
const { chromium } = require('playwright'); const fs = require('fs');
(async () => {
  const [json, outDir, W] = process.argv.slice(2); const data = fs.readFileSync(json, 'utf8');
  const b = await chromium.launch(); const p = await b.newPage({ viewport: { width: +W, height: +W } });
  await p.setContent(`<html><body style="margin:0;background:#fff"><div id=a style="width:${W}px;height:${W}px"></div>
    <script src="https://cdn.jsdelivr.net/npm/lottie-web@5.12.2/build/player/lottie.min.js"></script></body></html>`);
  await p.waitForFunction(() => window.lottie);
  const info = await p.evaluate((d) => { const j = JSON.parse(d); window.anim = lottie.loadAnimation({ container: document.getElementById('a'),
    renderer: 'svg', loop: false, autoplay: false, animationData: j }); return { fr: j.fr, ip: j.ip, op: j.op, w: j.w, h: j.h }; }, data);
  const n = Math.min(Math.round(info.op - info.ip), Math.round(info.fr * 12));
  for (let i = 0; i < n; i++) { await p.evaluate((f) => window.anim.goToAndStop(f, true), info.ip + i);
    await p.screenshot({ path: `${outDir}/f${String(i).padStart(5, '0')}.png` }); }
  fs.writeFileSync(`${outDir}/info.json`, JSON.stringify({ ...info, frames: n })); await b.close();
})();"""


def fetch(item):
    out = os.path.join(C, slug(item["key"]) + ".mp4")
    if os.path.exists(out):
        return out
    if item["kind"] == "lottie":
        t = tempfile.mkdtemp(dir=os.path.join(ROOT, "research_cache")); j = os.path.join(t, "a.json")
        subprocess.run(["curl", "-s", "-L", "--max-time", "60", "-A", UA, "-o", j, item["media"]], check=True)
        js = os.path.join(t, "r.js"); open(js, "w").write(RENDER_JS)
        subprocess.run(["node", js, j, t, "720"], check=True, cwd=os.path.join(ROOT, "research_cache"), timeout=900,
                       env=dict(os.environ, NODE_PATH=subprocess.run(["npm", "root", "-g"], capture_output=True, text=True).stdout.strip()))
        info = json.load(open(os.path.join(t, "info.json")))
        subprocess.run(["ffmpeg", "-v", "error", "-y", "-framerate", str(info["fr"]), "-i", os.path.join(t, "f%05d.png"),
                        "-c:v", "libx264", "-crf", "16", "-pix_fmt", "yuv420p", out], check=True)
        subprocess.run(["rm", "-rf", t])
    else:
        subprocess.run(["curl", "-s", "-L", "--max-time", "900", "-A", UA, "-o", out, item["media"]], check=True)
    v = subprocess.run(["ffprobe", "-v", "error", "-select_streams", "v:0", "-show_entries", "stream=codec_type", "-of", "csv=p=0", out],
                       capture_output=True, text=True).stdout.strip()
    if v != "video":
        os.remove(out); raise SystemExit(f"not a playable video: {item['media']}")
    return out


if __name__ == "__main__":
    q = {x["key"]: x for x in json.load(open(os.path.join(ROOT, "research", "queue.json")))}
    print(fetch(q[sys.argv[1]]))
