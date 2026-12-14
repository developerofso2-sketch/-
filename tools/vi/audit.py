#!/usr/bin/env python3
"""Capability audit for the visual-research agent. Re-run every cycle: nothing is assumed connected.
python3 tools/vi/audit.py  -> research/audit.json + table on stdout

A source is USED only if (a) it answers, (b) it shows content without a login wall / captcha, and (c) its terms
allow automated access to what we fetch (official API or an explicit free licence). (c) is fixed knowledge below,
written down with the reason; (a) and (b) are measured now."""
import datetime, json, os, re, subprocess

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
UA = "KZReelsResearch/1.0 (motion-design study; low rate; contact via repository owner)"
WALL = re.compile(r"captcha|log in to continue|loginForm|login_and_signup|\"require_login\"|Sign up to see", re.I)

SOURCES = [
    # id, probe url, terms verdict (fixed), what we may take
    ("instagram", "https://www.instagram.com/popular/motiondesign/", False,
     "Instagram Terms forbid automated collection without permission; content sits behind a login wall + captcha. Graph API needs the owner's business account and app token."),
    ("tiktok", "https://www.tiktok.com/tag/motiondesign", False,
     "TikTok Terms forbid scraping; tag pages show a login wall + captcha. Research API is for approved academics only. oEmbed gives metadata and one thumbnail, not motion."),
    ("youtube", "https://www.youtube.com/results?search_query=kinetic+typography", False,
     "YouTube Terms forbid downloading except through YouTube's own features; links can be noted, motion cannot be analysed."),
    ("vimeo", "https://vimeo.com/search?q=motion+design", False, "Search refuses automated clients (403); API needs a token."),
    ("behance", "https://www.behance.net/search/projects?search=motion%20graphics", False, "Refuses automated clients (403)."),
    ("dribbble", "https://dribbble.com/search/motion-graphics", False, "No content for automated clients; terms forbid scraping."),
    ("reddit", "https://www.reddit.com/r/MotionDesign/.json", False, "Refuses automated clients (403); API needs OAuth app."),
    ("lottiefiles", "https://lottiefiles.com/", True,
     "Official public GraphQL API; free animations under the Lottie Simple License (use, copy, modify allowed). Rendered locally -> full motion."),
    ("internet_archive", "https://archive.org/advancedsearch.php?q=kinetic&fl[]=identifier&rows=1&output=json", True,
     "Official search + download API; only items whose licenseurl is Creative Commons / public domain are fetched."),
    ("wikimedia_commons", "https://commons.wikimedia.org/w/api.php?action=query&meta=siteinfo&format=json", True,
     "Official MediaWiki API; every file is free-licensed; rate-limited per IP (honour Retry-After)."),
    ("motionographer", "https://motionographer.com/", True,
     "Public editorial articles: read as TEXT (techniques, credits, trends). Embedded videos are not downloaded."),
    ("web_search", None, True, "Claude's WebSearch tool inside a session: text discovery of trends and articles; no media."),
    ("user_references", None, True, "Videos the user sent (refs/src): analysed fully, never redistributed."),
]


def probe(url):
    body = os.path.join(ROOT, "research_cache", "probe.html"); os.makedirs(os.path.dirname(body), exist_ok=True)
    r = subprocess.run(["curl", "-s", "-L", "--max-time", "25", "-A", UA, "-o", body, "-w", "%{http_code} %{size_download}", url],
                       capture_output=True, text=True)
    try:
        code, size = r.stdout.split()
    except ValueError:
        return dict(http=None, bytes=0, wall=None)
    txt = open(body, errors="ignore").read() if os.path.exists(body) else ""
    return dict(http=int(code), bytes=int(size), wall=bool(WALL.search(txt)))


def main():
    now = datetime.datetime.now(datetime.timezone.utc).strftime("%Y-%m-%dT%H:%MZ"); out = []
    for sid, url, terms_ok, why in SOURCES:
        m = probe(url) if url else dict(http=None, bytes=None, wall=None)
        reachable = m["http"] is None and url is None or (m["http"] is not None and 200 <= m["http"] < 300)
        usable = bool(terms_ok and reachable and not m["wall"])
        if sid == "wikimedia_commons" and m["http"] == 429:
            usable, reachable = True, True  # rate-limited, not closed: fetch slowly
        out.append(dict(id=sid, url=url, checked=now, **m, reachable=reachable, terms_allow=terms_ok, used=usable, why=why))
    os.makedirs(os.path.join(ROOT, "research"), exist_ok=True)
    json.dump(out, open(os.path.join(ROOT, "research", "audit.json"), "w"), ensure_ascii=False, indent=1)
    for o in out:
        print(f"{o['id']:18} http={o['http']!s:5} wall={o['wall']!s:5} terms={'ok' if o['terms_allow'] else 'NO':3} -> {'USED' if o['used'] else 'not used'}")


if __name__ == "__main__":
    main()
