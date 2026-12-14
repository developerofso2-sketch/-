#!/usr/bin/env python3
"""One research cycle of the visual-intelligence agent (see research/AGENT.md).

  python3 tools/vi/cycle.py run [--n 4]   audit -> discover -> fetch + analyse up to N new works -> research/pending.json
  python3 tools/vi/cycle.py pending       list works whose frame sequences still need a visual review (+ their sheets)
  python3 tools/vi/cycle.py done KEY      after its techniques were added with kb.py add: mark reviewed
  python3 tools/vi/cycle.py report [--notes FILE]   write research/reports/<date>.md (audit, works, KB changes, trends)
The script measures; recognising techniques needs eyes: the agent LOOKS at the sheets and writes the technique entries."""
import argparse, datetime, json, os, subprocess, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
R = os.path.join(ROOT, "research"); PF = os.path.join(R, "pending.json"); TODAY = datetime.date.today().isoformat()
PY = sys.executable


def load(p, d):
    return json.load(open(p)) if os.path.exists(p) else d


def sh(*a, **k):
    return subprocess.run(list(a), cwd=ROOT, capture_output=True, text=True, **k)


def run(n):
    print(sh(PY, "tools/vi/audit.py").stdout)
    print(sh(PY, "tools/vi/discover.py", "--per-source", str(max(2, n))).stdout)
    q = load(os.path.join(R, "queue.json"), []); pend = load(PF, [])
    # spread over sources: round-robin
    by = {}
    for x in q:
        by.setdefault(x["source"], []).append(x)
    order = []
    while any(by.values()) and len(order) < n:
        for s in list(by):
            if by[s] and len(order) < n:
                order.append(by[s].pop(0))
    for x in order:
        f = sh(PY, "tools/vi/fetch.py", x["key"], timeout=1800)
        if f.returncode:
            print("fetch failed", x["key"], f.stderr[-300:]); continue
        media = f.stdout.strip().splitlines()[-1]
        a = sh(PY, "tools/vi/analyze.py", media, x["key"], "--title", x.get("title") or "", "--url", x.get("url") or "",
               "--source", x["source"], "--licence", x.get("licence") or "", "--author", str(x.get("author") or "")[:120], timeout=3600)
        if a.returncode:
            print("analyse failed", x["key"], a.stderr[-300:]); continue
        import hashlib
        ap = os.path.join(R, "analyses", hashlib.sha1(x["key"].encode()).hexdigest()[:12] + ".json")
        sh(PY, "tools/vi/kb.py", "seen", x["key"], ap)
        pend.append(dict(key=x["key"], analysis=os.path.relpath(ap, ROOT), title=x.get("title"), url=x.get("url"), source=x["source"], date=TODAY))
        print("analysed", x["key"], "|", x.get("title"))
    # keep sheets of works still waiting for review in git, so the next (fresh) session can look at them
    import shutil
    os.makedirs(os.path.join(R, "sheets"), exist_ok=True)
    for p in pend:
        ap = os.path.join(ROOT, p["analysis"]); a = load(ap, {}); new = []
        for s in a.get("sheets", []):
            d = "research/sheets/" + os.path.basename(s)
            if os.path.exists(os.path.join(ROOT, s)) and s != d:
                shutil.copy(os.path.join(ROOT, s), os.path.join(ROOT, d))
            new.append(d)
        a["sheets"] = new; json.dump(a, open(ap, "w"), ensure_ascii=False, indent=1)
    json.dump(pend, open(PF, "w"), ensure_ascii=False, indent=1)
    pending()


def pending():
    for p in load(PF, []):
        a = load(os.path.join(ROOT, p["analysis"]), {})
        print(f"- {p['key']} | {p.get('title')} | {a.get('duration')} s, {a.get('frames_analyzed')} frames | sheets: {' '.join(a.get('sheets', []))}")


def done(key):
    for p in load(PF, []):
        if p["key"] == key:  # reviewed: the committed copies of its sheets are no longer needed
            for s in load(os.path.join(ROOT, p["analysis"]), {}).get("sheets", []):
                if s.startswith("research/sheets/") and os.path.exists(os.path.join(ROOT, s)):
                    os.remove(os.path.join(ROOT, s))
    pend = [p for p in load(PF, []) if p["key"] != key]; json.dump(pend, open(PF, "w"), ensure_ascii=False, indent=1)
    log = load(os.path.join(R, "reviewed.json"), []); log.append(dict(key=key, date=TODAY)); json.dump(log, open(os.path.join(R, "reviewed.json"), "w"), indent=1)
    print("reviewed", key)


def report(notes):
    os.makedirs(os.path.join(R, "reports"), exist_ok=True)
    audit = load(os.path.join(R, "audit.json"), []); kb = load(os.path.join(R, "kb", "techniques.json"), [])
    seen = load(os.path.join(R, "kb", "seen.json"), {}); rev = [r["key"] for r in load(os.path.join(R, "reviewed.json"), []) if r["date"] == TODAY]
    new = [t for t in kb if t["first_seen"] == TODAY]; upd = [t for t in kb if t["last_seen"] == TODAY and t["first_seen"] != TODAY]
    L = [f"# Visual research report — {TODAY}", "", "## Sources (audited this cycle)", "", "| source | http | login wall | terms | used |", "|---|---|---|---|---|"]
    L += [f"| {a['id']} | {a['http']} | {a['wall']} | {'ok' if a['terms_allow'] else 'forbid'} | {'yes' if a['used'] else 'no'} |" for a in audit]
    L += ["", "## Works analysed and reviewed today (frame sequences, not thumbnails)", ""]
    for k in rev:
        s = seen.get(k, {})
        L.append(f"- [{s.get('title') or k}]({s.get('url') or ''}) — {s.get('source')}, licence: {s.get('licence')}, {s.get('duration')} s, "
                 f"{s.get('frames_analyzed')} frames measured")
    L += ["", f"## New techniques ({len(new)})", ""] + [f"- **{t['id']} {t['name']}** [{t['category']}], novelty {t['novelty']}: {t['description']}" for t in new]
    L += ["", f"## Seen again / updated ({len(upd)})", ""] + [f"- {t['id']} {t['name']} — now seen {t['times_seen']}×" for t in upd]
    tr = load(os.path.join(R, "kb", "trends.json"), {})
    L += ["", "## Trend counts by month (observations per category)", "", "```", json.dumps(tr, indent=1), "```"]
    if notes and os.path.exists(notes):
        L += ["", "## Agent notes", "", open(notes).read()]
    f = os.path.join(R, "reports", f"{TODAY}.md"); open(f, "w").write("\n".join(L)); print(f)


if __name__ == "__main__":
    ap = argparse.ArgumentParser(); sp = ap.add_subparsers(dest="cmd", required=True)
    sp.add_parser("run").add_argument("--n", type=int, default=4); sp.add_parser("pending")
    sp.add_parser("done").add_argument("key"); sp.add_parser("report").add_argument("--notes", default="")
    a = ap.parse_args()
    {"run": lambda: run(a.n), "pending": pending, "done": lambda: done(a.key), "report": lambda: report(a.notes)}[a.cmd]()
