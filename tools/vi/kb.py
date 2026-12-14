#!/usr/bin/env python3
"""Visual-intelligence knowledge base: research/kb/techniques.json (+ TECHNIQUES.md, trends.json, seen.json).

  add FILE.json        techniques observed in one analysed work (list of objects, see SCHEMA) -> merged into the KB
  seen KEY ANALYSIS    mark a source as analysed (keeps url, licence, frames_analyzed)
  dedupe               merge near-duplicate techniques already in the KB
  digest [--for WORDS] [--n 12]   production brief: the most relevant techniques with their recipes
  render               rewrite TECHNIQUES.md + trends.json from techniques.json

SCHEMA of one observed technique (all text English or Russian, short):
 {"name": "...", "category": one of CATS, "description": "what it looks like, in motion",
  "recipe": "how to build it in HyperFrames/GSAP or Remotion (numbers: durations, eases, offsets)",
  "tags": ["..."], "evidence": {"key": "<source key>", "t0": 3.3, "t1": 4.1, "frames_seen": 6}}
Novelty at insert = 1 - similarity to the closest existing technique (1.0 = nothing like it yet)."""
import argparse, datetime, difflib, json, os, re, sys

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
K = os.path.join(ROOT, "research", "kb"); os.makedirs(K, exist_ok=True)
TF, SF = os.path.join(K, "techniques.json"), os.path.join(K, "seen.json")
CATS = ["motion_design", "kinetic_typography", "transitions", "camera_movement", "masking", "compositing", "color_grading",
        "sound_design", "timing", "visual_hierarchy"]
TODAY = datetime.date.today().isoformat()


def load(p, d):
    return json.load(open(p)) if os.path.exists(p) else d


def save(p, x):
    json.dump(x, open(p, "w"), ensure_ascii=False, indent=1)


def words(s):
    return set(re.findall(r"[a-zа-яёәғқңөұүһі0-9]{3,}", (s or "").lower()))


def sim(a, b):
    na, nb = a["name"].lower(), b["name"].lower()
    r1 = difflib.SequenceMatcher(None, na, nb).ratio()
    wa, wb = words(a["name"] + " " + a.get("description", "")), words(b["name"] + " " + b.get("description", ""))
    j = len(wa & wb) / max(1, len(wa | wb))
    same_cat = a.get("category") == b.get("category")
    return round((0.55 * r1 + 0.45 * j) * (1.0 if same_cat else 0.7), 3)


def add(path):
    kb = load(TF, []); new = json.load(open(path)); added = updated = 0
    for t in new:
        if t.get("category") not in CATS:
            sys.exit(f"bad category {t.get('category')!r} in {t.get('name')}; use one of {CATS}")
        best = max(kb, key=lambda k: sim(k, t), default=None); s = sim(best, t) if best else 0
        ev = dict(t.get("evidence", {}), date=TODAY)
        if best and s >= 0.62:
            best.setdefault("evidence", []).append(ev); best["times_seen"] = best.get("times_seen", 1) + 1; best["last_seen"] = TODAY
            if len(t.get("description", "")) > len(best.get("description", "")):
                best["description"] = t["description"]
            if t.get("recipe") and t["recipe"] not in best.get("recipe", ""):
                best["recipe"] = (best.get("recipe", "") + " | " + t["recipe"]).strip(" |")
            best["tags"] = sorted(set(best.get("tags", [])) | set(t.get("tags", [])))
            updated += 1
        else:
            kb.append(dict(id=f"T{len(kb) + 1:04d}", name=t["name"], category=t["category"], description=t.get("description", ""),
                           recipe=t.get("recipe", ""), tags=t.get("tags", []), novelty=round(1 - s, 2), first_seen=TODAY,
                           last_seen=TODAY, times_seen=1, evidence=[ev]))
            added += 1
    save(TF, kb); render(); print(f"added {added}, merged into existing {updated}, total {len(kb)}")


def seen(key, analysis):
    s = load(SF, {}); a = json.load(open(analysis))
    s[key] = dict(date=TODAY, url=a.get("url"), title=a.get("title"), source=a.get("source"), licence=a.get("licence"),
                  frames_analyzed=a.get("frames_analyzed"), duration=a.get("duration"), analysis=os.path.relpath(analysis, ROOT))
    save(SF, s); print("seen", key)


def dedupe():
    kb = load(TF, []); out = []
    for t in sorted(kb, key=lambda x: x["first_seen"]):
        best = max(out, key=lambda k: sim(k, t), default=None)
        if best and sim(best, t) >= 0.72:
            best["evidence"] += t["evidence"]; best["times_seen"] += t["times_seen"]; best["last_seen"] = max(best["last_seen"], t["last_seen"])
            best["tags"] = sorted(set(best["tags"]) | set(t["tags"]))
        else:
            out.append(t)
    save(TF, out); render(); print(f"dedupe: {len(kb)} -> {len(out)}")


def render():
    kb = load(TF, []); s = load(SF, {})
    trends = {}
    for t in kb:
        for e in t.get("evidence", []):
            m = (e.get("date") or TODAY)[:7]; trends.setdefault(m, {}).setdefault(t["category"], 0); trends[m][t["category"]] += 1
    save(os.path.join(K, "trends.json"), trends)
    L = [f"# Visual techniques library ({len(kb)} techniques from {len(s)} analysed works, updated {TODAY})", "",
         "Every entry was seen in motion (frame sequences), with its sources. Novelty = how unlike the library it was when found.", ""]
    for c in CATS:
        ts = sorted([t for t in kb if t["category"] == c], key=lambda t: (-t["times_seen"], t["id"]))
        if not ts:
            continue
        L += [f"## {c.replace('_', ' ').title()} ({len(ts)})", ""]
        for t in ts:
            src = ", ".join(sorted({(s.get(e.get("key"), {}).get("title") or e.get("key", "?"))[:40] for e in t["evidence"]}))
            L += [f"**{t['id']} {t['name']}** — seen {t['times_seen']}×, novelty {t['novelty']}, last {t['last_seen']}  ",
                  f"{t['description']}  ", f"*Recipe:* {t['recipe']}  ", f"*Sources:* {src}", ""]
    open(os.path.join(K, "TECHNIQUES.md"), "w").write("\n".join(L))


def digest(words_for, n):
    kb = load(TF, []); q = words(words_for or "")
    def score(t):
        w = words(" ".join([t["name"], t["description"], " ".join(t.get("tags", [])), t["category"]]))
        return (len(q & w) * 3 if q else 0) + min(t["times_seen"], 5) + t.get("novelty", 0)
    pick = sorted(kb, key=score, reverse=True)[:n]
    print(f"# Knowledge-base digest for: {words_for or 'any job'}\n")
    for t in pick:
        print(f"- **{t['id']} {t['name']}** [{t['category']}] — {t['description']}\n  Recipe: {t['recipe']}")


if __name__ == "__main__":
    ap = argparse.ArgumentParser(); sp = ap.add_subparsers(dest="cmd", required=True)
    sp.add_parser("add").add_argument("file")
    p = sp.add_parser("seen"); p.add_argument("key"); p.add_argument("analysis")
    sp.add_parser("dedupe"); sp.add_parser("render")
    p = sp.add_parser("digest"); p.add_argument("--for", dest="w", default=""); p.add_argument("--n", type=int, default=12)
    a = ap.parse_args()
    {"add": lambda: add(a.file), "seen": lambda: seen(a.key, a.analysis), "dedupe": dedupe, "render": render,
     "digest": lambda: digest(a.w, a.n)}[a.cmd]()
