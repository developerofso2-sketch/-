#!/usr/bin/env python3
"""Discover new public motion-design works from sources the audit marked USED. No logins, no captchas, no scraping of
platforms whose terms forbid it. python3 tools/vi/discover.py [--per-source 6] -> research/queue.json

Every candidate keeps: source, source id, canonical URL, title, author, licence, media URL. Already-seen ids
(research/kb/seen.json) are skipped. Keywords rotate per run so the search keeps moving."""
import argparse, datetime, hashlib, json, os, random, subprocess, time, urllib.parse

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
R = os.path.join(ROOT, "research"); UA = "KZReelsResearch/1.0 (motion-design study; low rate)"
KEYWORDS = ["kinetic typography", "motion graphics", "text animation", "title sequence", "logo reveal", "transition",
            "infographic", "lower third", "glitch", "liquid", "morph", "ui animation", "counter", "mask reveal",
            "particles", "3d text", "brutalist", "swiss design", "collage", "data visualization", "loader", "isometric"]


def curl_json(url, data=None, tries=4):
    for k in range(tries):
        cmd = ["curl", "-s", "-L", "--max-time", "40", "-A", UA, "-w", "\n%{http_code}"]
        if data is not None:
            cmd += ["-X", "POST", "-H", "content-type: application/json", "-d", json.dumps(data)]
        r = subprocess.run(cmd + [url], capture_output=True, text=True)
        body, _, code = r.stdout.rpartition("\n")
        if code == "429":
            time.sleep(15 * (k + 1)); continue
        try:
            return json.loads(body)
        except ValueError:
            time.sleep(3)
    return None


def lottie(q, n):
    gql = "query($q:String!,$n:Int!){ searchPublicAnimations(query:$q, first:$n){ edges{ node{ id name jsonUrl url createdBy{ username } } } } }"
    d = curl_json("https://graphql.lottiefiles.com/2022-08", {"query": gql, "variables": {"q": q, "n": n}}) or {}
    for e in (((d.get("data") or {}).get("searchPublicAnimations") or {}).get("edges") or []):
        x = e["node"]
        yield dict(source="lottiefiles", sid=str(x["id"]), url=x["url"], title=x["name"], author=(x.get("createdBy") or {}).get("username"),
                   licence="Lottie Simple License", media=x["jsonUrl"], kind="lottie")


def archive(q, n):
    qq = (f'(title:({q}) OR subject:({q}) OR description:({q})) AND mediatype:movies AND licenseurl:*creativecommons* AND '
          '(subject:("motion graphics" OR "motion design" OR "after effects" OR "kinetic typography" OR animation OR template OR "title sequence"))')
    u = "https://archive.org/advancedsearch.php?" + urllib.parse.urlencode({"q": qq, "fl[]": ["identifier", "title", "licenseurl", "creator"], "rows": n * 3,
                                                                          "output": "json", "sort[]": "downloads desc"}, doseq=True)
    d = curl_json(u) or {}
    for x in (d.get("response") or {}).get("docs", []):
        ident = x["identifier"]; meta = curl_json(f"https://archive.org/metadata/{ident}") or {}
        files = [f for f in meta.get("files", []) if f.get("name", "").lower().endswith(".mp4") and int(f.get("size", 0) or 0) < 250e6]
        if not files:
            continue
        f = sorted(files, key=lambda f: int(f.get("size", 0)))[-1]
        yield dict(source="internet_archive", sid=ident, url=f"https://archive.org/details/{ident}", title=x.get("title"),
                   author=x.get("creator"), licence=x.get("licenseurl"), media=f"https://archive.org/download/{ident}/{urllib.parse.quote(f['name'])}",
                   kind="video")


def commons(q, n):
    u = "https://commons.wikimedia.org/w/api.php?" + urllib.parse.urlencode({
        "action": "query", "generator": "search", "gsrsearch": f"{q} filetype:video", "gsrnamespace": 6, "gsrlimit": n,
        "prop": "imageinfo", "iiprop": "url|size|mime|extmetadata", "format": "json"})
    d = curl_json(u) or {}
    for p in ((d.get("query") or {}).get("pages") or {}).values():
        ii = (p.get("imageinfo") or [{}])[0]; em = ii.get("extmetadata", {})
        if ii.get("size", 0) > 250e6:
            continue
        yield dict(source="wikimedia_commons", sid=p["title"], url=ii.get("descriptionurl"), title=p["title"][5:],
                   author=(em.get("Artist") or {}).get("value", "")[:120], licence=(em.get("LicenseShortName") or {}).get("value"),
                   media=ii.get("url"), kind="video")


def main():
    ap = argparse.ArgumentParser(); ap.add_argument("--per-source", type=int, default=6); a = ap.parse_args()
    audit = {x["id"]: x for x in json.load(open(os.path.join(R, "audit.json")))}
    seen = json.load(open(os.path.join(R, "kb", "seen.json"))) if os.path.exists(os.path.join(R, "kb", "seen.json")) else {}
    rnd = random.Random(datetime.date.today().toordinal()); kws = rnd.sample(KEYWORDS, 4)
    out, fns = [], {"lottiefiles": lottie, "internet_archive": archive, "wikimedia_commons": commons}
    for src, fn in fns.items():
        if not audit.get(src, {}).get("used"):
            print(f"skip {src}: audit says not usable"); continue
        got = 0
        for q in kws:
            try:
                for c in fn(q, a.per_source):
                    key = f"{c['source']}:{c['sid']}"
                    if key in seen or any(o["key"] == key for o in out):
                        continue
                    c["key"] = key; c["query"] = q; c["found"] = datetime.date.today().isoformat(); out.append(c); got += 1
                    if got >= a.per_source:
                        break
            except Exception as e:  # a source failing must not stop the cycle
                print(f"{src} '{q}': {e}")
            if got >= a.per_source:
                break
        print(f"{src}: {got} new candidates (keywords {kws})")
    json.dump(out, open(os.path.join(R, "queue.json"), "w"), ensure_ascii=False, indent=1)
    print("queue", len(out))


if __name__ == "__main__":
    main()
