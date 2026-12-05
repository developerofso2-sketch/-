#!/usr/bin/env python3
"""Openverse -> local SFX library, with licence + attribution kept for every file.

  python3 tools/openverse_sfx.py search "whoosh" [--license cc0,by] [--max-dur 4] [-n 20]
  python3 tools/openverse_sfx.py fetch  CATEGORY "query" [--take 4] [--license cc0,by] [--max-dur 4]
  python3 tools/openverse_sfx.py plan   sfx_library/plan.json         # fetch every (category, query) in a plan
  python3 tools/openverse_sfx.py status                               # rate-limit / key status

Library layout (sfx_library/):
  <category>/<slug>__ov<id8>.wav   48 kHz stereo WAV, leading silence trimmed, peak -1 dBFS
  catalog.csv                       file,type,source,hit,hits_in_source (real-sfx format) + licence columns
  CREDITS.md                        human-readable attribution, regenerated on every fetch
  .openverse_cache/                 cached API answers (saves quota)

Licences: only cc0, pdm and by are accepted by default (commercial use, no share-alike, no NC/ND).
CC BY needs credit: CREDITS.md gives the line to paste in the post description.

Auth: anonymous = 100/min, 1000/day per IP (the cloud IP is shared and often exhausted).
Set OPENVERSE_CLIENT_ID / OPENVERSE_CLIENT_SECRET (registered app) for a personal quota.
"""
import argparse, csv, hashlib, json, os, re, subprocess, sys, time, urllib.parse, urllib.request

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
LIB = os.path.join(ROOT, "sfx_library")
CACHE = os.path.join(LIB, ".openverse_cache")
API = "https://api.openverse.org/v1"
UA = "kz-reels-sfx/1.0 (openverse client)"
OK_LICENSES = {"cc0", "pdm", "by"}
_token = None
# our category folder -> real-sfx pack type (scripts/common.py PACK_TYPE_ROLES)
PACK_TYPE = {"01_whoosh_transitions": "whoosh", "02_impacts": "impact", "03_ui_clicks": "click",
             "04_risers_accents": "riser", "05_glitch_digital": "glitch", "06_cinematic_atmos": "ambience",
             "07_text_appear": "pop", "08_object_motion": "foley", "09_camera_flash": "camera",
             "10_money_counter": "other", "11_reactions_meme": "other", "12_typing_keys": "typing",
             "13_paper_marker": "paper", "14_shine_sparkle": "chime", "15_bubble_pop": "pop",
             "16_notify_ding": "chime"}


def token():
    global _token
    cid, sec = os.environ.get("OPENVERSE_CLIENT_ID"), os.environ.get("OPENVERSE_CLIENT_SECRET")
    if not (cid and sec):
        return None
    if _token and _token[1] > time.time() + 60:
        return _token[0]
    data = urllib.parse.urlencode({"client_id": cid, "client_secret": sec, "grant_type": "client_credentials"}).encode()
    r = json.load(urllib.request.urlopen(urllib.request.Request(f"{API}/auth_tokens/token/", data=data, headers={"User-Agent": UA})))
    _token = (r["access_token"], time.time() + r.get("expires_in", 3600))
    return _token[0]


def get(path, params, use_cache=True):
    os.makedirs(CACHE, exist_ok=True)
    q = f"{API}/{path}?{urllib.parse.urlencode(params)}"
    key = os.path.join(CACHE, hashlib.sha1(q.encode()).hexdigest()[:16] + ".json")
    if use_cache and os.path.exists(key):
        return json.load(open(key))
    for attempt in range(4):
        h = {"User-Agent": UA}
        t = token()
        if t:
            h["Authorization"] = f"Bearer {t}"
        try:
            with urllib.request.urlopen(urllib.request.Request(q, headers=h), timeout=40) as r:
                d = json.load(r)
            if d.get("result_count"):
                json.dump(d, open(key, "w"))  # never cache an empty answer
            time.sleep(0.7)  # stay far under 100/min
            return d
        except urllib.error.HTTPError as e:
            if e.code == 429:
                wait = int(e.headers.get("retry-after", "60"))
                avail = e.headers.get("x-ratelimit-available-anon_sustained")
                if wait > 120 or avail == "0":
                    sys.exit(f"Openverse quota exhausted (retry in {wait}s, daily left: {avail}). "
                             "Set OPENVERSE_CLIENT_ID/SECRET for a personal quota, or retry later.")
                time.sleep(wait + 1)
                continue
            raise
    sys.exit("Openverse: too many retries")


def search(q, licenses="cc0,by", max_dur=6.0, min_dur=0.05, n=20, page=1):
    # no "category" filter: most Freesound items in Openverse carry no category and would be dropped
    d = get("audio/", {"q": q, "license": licenses, "page_size": n, "page": page, "source": "freesound,wikimedia_audio"})
    out = []
    for r in d.get("results", []):
        dur = (r.get("duration") or 0) / 1000.0
        if r.get("license") not in OK_LICENSES:
            continue
        if dur and not (min_dur <= dur <= max_dur):
            continue
        out.append(r)
    return out


def slug(s):
    s = re.sub(r"[^a-z0-9]+", "-", (s or "sound").lower()).strip("-")
    return s[:40] or "sound"


def credit_line(r):
    lic = r["license"].upper() + (" " + r["license_version"] if r.get("license_version") else "")
    by = r.get("creator") or "unknown"
    return f'"{r.get("title")}" by {by} ({r.get("source")}), {lic} — {r.get("foreign_landing_url")}'


def process(src, dst):
    # trim leading silence, 48k stereo, peak normalise to -1 dBFS (two-pass: measure then gain)
    tmp = dst + ".tmp.wav"
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", src, "-af",
                    "silenceremove=start_periods=1:start_threshold=-50dB:start_silence=0.005,"
                    "areverse,silenceremove=start_periods=1:start_threshold=-60dB:start_silence=0.05,areverse",
                    "-ar", "48000", "-ac", "2", tmp], check=True)
    vol = subprocess.run(["ffmpeg", "-v", "info", "-i", tmp, "-af", "volumedetect", "-f", "null", "-"],
                         capture_output=True, text=True).stderr
    m = re.search(r"max_volume: (-?[\d.]+) dB", vol)
    gain = -1.0 - float(m.group(1)) if m else 0
    subprocess.run(["ffmpeg", "-v", "error", "-y", "-i", tmp, "-af", f"volume={gain:.2f}dB", "-c:a", "pcm_s16le", dst], check=True)
    os.remove(tmp)
    dur = float(subprocess.run(["ffprobe", "-v", "error", "-show_entries", "format=duration", "-of", "csv=p=0", dst],
                               capture_output=True, text=True).stdout or 0)
    return dur


def catalog_rows():
    p = os.path.join(LIB, "catalog.csv")
    return list(csv.DictReader(open(p, encoding="utf-8"))) if os.path.exists(p) else []


FIELDS = ["file", "type", "source", "hit", "hits_in_source", "category", "title", "creator", "license",
          "license_version", "provider", "landing_url", "openverse_id", "duration", "query", "attribution"]


def save_catalog(rows):
    rows = sorted({r["file"]: r for r in rows}.values(), key=lambda r: r["file"])
    with open(os.path.join(LIB, "catalog.csv"), "w", newline="", encoding="utf-8") as f:
        w = csv.DictWriter(f, fieldnames=FIELDS, extrasaction="ignore")
        w.writeheader(); w.writerows(rows)
    with open(os.path.join(LIB, "CREDITS.md"), "w", encoding="utf-8") as f:
        f.write("# SFX credits\n\nFiles from Openverse. CC0/PDM need no credit; CC BY needs the line below in the "
                "post description or end card when that sound is used.\n\n")
        for r in rows:
            if r.get("openverse_id"):
                need = "credit required" if r["license"] == "by" else "no credit required"
                f.write(f"- `{r['file']}` — {r['attribution']} ({need})\n")


def fetch(category, query, take=4, licenses="cc0,by", max_dur=6.0, min_dur=0.05, typ=None):
    os.makedirs(os.path.join(LIB, category), exist_ok=True)
    rows = catalog_rows()
    have = {r.get("openverse_id") for r in rows}
    got = 0
    for r in search(query, licenses, max_dur, min_dur, n=20):
        if got >= take:
            break
        if r["id"] in have or not r.get("url"):
            continue
        name = f"{slug(r.get('title'))}__ov{r['id'][:8]}.wav"
        dst = os.path.join(LIB, category, name)
        raw = os.path.join(CACHE, r["id"] + "." + (r.get("filetype") or "bin"))
        try:
            if not os.path.exists(raw):
                req = urllib.request.Request(r["url"], headers={"User-Agent": UA})
                with urllib.request.urlopen(req, timeout=60) as resp, open(raw, "wb") as f:
                    f.write(resp.read())
            dur = process(raw, dst)
        except Exception as e:
            print(f"  skip {r['id'][:8]} ({e})")
            continue
        if dur < 0.03:
            os.remove(dst); continue
        rows.append({"file": f"{category}/{name}", "type": typ or PACK_TYPE.get(category, "other"), "source": "openverse:" + r["id"][:8], "hit": 1,
                     "hits_in_source": 1, "category": category, "title": r.get("title"), "creator": r.get("creator"),
                     "license": r["license"], "license_version": r.get("license_version"),
                     "provider": r.get("provider"), "landing_url": r.get("foreign_landing_url"),
                     "openverse_id": r["id"], "duration": f"{dur:.3f}", "query": query, "attribution": credit_line(r)})
        got += 1
        print(f"  + {category}/{name}  {dur:.2f}s  {r['license']}  {r.get('creator')}")
    save_catalog(rows)
    return got


def main():
    ap = argparse.ArgumentParser()
    sp = ap.add_subparsers(dest="cmd", required=True)
    s = sp.add_parser("search"); s.add_argument("q"); s.add_argument("--license", default="cc0,by")
    s.add_argument("--max-dur", type=float, default=6); s.add_argument("-n", type=int, default=20)
    f = sp.add_parser("fetch"); f.add_argument("category"); f.add_argument("q"); f.add_argument("--take", type=int, default=4)
    f.add_argument("--license", default="cc0,by"); f.add_argument("--max-dur", type=float, default=6)
    f.add_argument("--min-dur", type=float, default=0.05); f.add_argument("--type")
    p = sp.add_parser("plan"); p.add_argument("plan")
    sp.add_parser("status")
    a = ap.parse_args()
    if a.cmd == "search":
        for r in search(a.q, a.license, a.max_dur, n=a.n):
            print(f"{r['id'][:8]} {(r.get('duration') or 0)/1000:5.2f}s {r['license']:4s} {r.get('provider'):10s} {r.get('title')[:50]} — {r.get('creator')}")
    elif a.cmd == "fetch":
        print(f"{fetch(a.category, a.q, a.take, a.license, a.max_dur, a.min_dur, a.type)} new files")
    elif a.cmd == "plan":
        plan = json.load(open(a.plan))
        for item in plan:
            print(f"[{item['category']}] {item['q']}")
            fetch(item["category"], item["q"], item.get("take", 3), item.get("license", "cc0,by"),
                  item.get("max_dur", 6), item.get("min_dur", 0.05), item.get("type"))
    elif a.cmd == "status":
        req = urllib.request.Request(f"{API}/audio/?q=test&page_size=1", headers={"User-Agent": UA}, method="HEAD")
        t = token()
        if t:
            req.add_header("Authorization", f"Bearer {t}")
        try:
            r = urllib.request.urlopen(req); h = r.headers
        except urllib.error.HTTPError as e:
            h = e.headers
        print({k: v for k, v in h.items() if "ratelimit" in k.lower() or k.lower() == "retry-after"},
              "key" if t else "anonymous")


if __name__ == "__main__":
    main()
