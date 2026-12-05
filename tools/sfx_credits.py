#!/usr/bin/env python3
"""List the library sounds a finished mix used and print the credit lines that CC BY requires.

  python3 tools/sfx_credits.py RESOLVED_CUES.json [-o CREDITS.txt]
Prints nothing to credit when every used sound is CC0 / PDM / own (earshot) / Mixkit.
"""
import argparse, csv, json, os

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), ".."))
ap = argparse.ArgumentParser()
ap.add_argument("cues")
ap.add_argument("-o", "--out")
a = ap.parse_args()
rows = {r["file"]: r for r in csv.DictReader(open(os.path.join(ROOT, "sfx_library", "catalog.csv"), encoding="utf-8"))}
d = json.load(open(a.cues))
blob = json.dumps(d["cues"] if isinstance(d, dict) else d, ensure_ascii=False)
used = sorted(k for k in rows if k.split("/")[-1] in blob)
need = [rows[k] for k in used if rows[k]["license"] == "by"]
lines = ["Sound effects:"] + [f"- {r['attribution']}" for r in need] if need else []
txt = "\n".join(lines)
print(f"{len(used)} library sounds used, {len(need)} need credit")
if txt:
    print(txt)
if a.out:
    open(a.out, "w", encoding="utf-8").write(txt + ("\n" if txt else ""))
