#!/usr/bin/env python3
"""Fetch CC0 SFX candidates from Freesound web search (no API key): HQ previews -> OUT/<cat>/fs-<id>_<slug>.ogg + meta.json.
usage: fs_fetch.py OUT "cat:query" [...]  (top 6 by downloads, duration < 4 s, CC0 only)"""
import sys, os, re, json, time, urllib.request, urllib.parse, html
UA = {"User-Agent": "Mozilla/5.0"}
def get(u): return urllib.request.urlopen(urllib.request.Request(u, headers=UA), timeout=30).read()
out = sys.argv[1]; meta = {}
for arg in sys.argv[2:]:
    cat, q = arg.split(":", 1); os.makedirs(f"{out}/{cat}", exist_ok=True)
    u = "https://freesound.org/search/?" + urllib.parse.urlencode({"q": q, "f": 'license:"Creative Commons 0" duration:[0 TO 4]', "s": "Downloads (most first)"})
    page = get(u).decode("utf8", "ignore")
    hits = []
    for m in re.finditer(r'/people/([^/"]+)/sounds/(\d+)/', page):
        if m.group(2) not in [h[1] for h in hits]: hits.append((urllib.parse.unquote(m.group(1)), m.group(2)))
    for user, sid in hits[:6]:
        sp = get(f"https://freesound.org/people/{urllib.parse.quote(user)}/sounds/{sid}/").decode("utf8", "ignore")
        mm = re.search(r'https://cdn\.freesound\.org/previews/\d+/\d+_\d+-hq\.mp3', sp)
        t = re.search(r'<title>([^<]*)</title>', sp); title = html.unescape(t.group(1)).split(" by ")[0].replace('"', '') if t else sid
        if not mm or "creativecommons.org/publicdomain/zero" not in sp: continue
        slug = re.sub(r'[^a-z0-9]+', '-', title.lower())[:40].strip('-')
        dst = f"{out}/{cat}/fs-{sid}_{slug}.ogg"
        try: data = get(mm.group(0)[:-4] + ".ogg")
        except Exception: data = get(mm.group(0)); dst = dst[:-4] + ".mp3"
        open(dst, "wb").write(data)
        meta[dst] = dict(id=sid, user=user, title=title, licence="CC0", url=f"https://freesound.org/people/{user}/sounds/{sid}/", query=q)
        print(cat, sid, title, flush=True); time.sleep(0.5)
json.dump(meta, open(f"{out}/meta.json", "w"), ensure_ascii=False, indent=1)
