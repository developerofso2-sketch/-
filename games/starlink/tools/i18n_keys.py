#!/usr/bin/env python3
"""Collect every English UI string of STARLINK (the keys of data/i18n/*.json).
Static scan: string literals passed to Loc.t / UIK.label / button / title / page / section / toast and the
text data tables (ships, ultimates, traits, ranks, arenas, events, cosmetics, achievements, bots).
Usage: python3 tools/i18n_keys.py [--missing LANG]  -> prints keys (or the keys LANG.json lacks)."""
import re, os, sys, json, glob
ROOT = os.path.join(os.path.dirname(__file__), "..")
keys = set()
CALL = re.compile(r'(?:Loc\.t|UIK\.label|UIK\.button|UIK\.title|UIK\.play_button|UIK\.page|_section|toast|UIK\.check|_toggle|UIK\.big_button|_card|_row)\(\s*"((?:[^"\\]|\\.)+)"')
STR = re.compile(r'"((?:[^"\\]|\\.)*)"')
def add(s):
    s = s.replace('\\"', '"').replace("\\n", "\n")
    if re.search(r"[A-Za-z]", s) and not s.startswith("res://") and not s.startswith("user://"):
        keys.add(s)
for path in glob.glob(os.path.join(ROOT, "scripts", "**", "*.gd"), recursive=True):
    src = open(path, encoding="utf-8").read()
    for m in CALL.finditer(src): add(m.group(1))
# text tables: every string value in these files' tables
TABLES = {
    "scripts/sim/ship_text.gd": None,
    "scripts/sim/ship_db3.gd": "NEW",
}
def strings_in(block):
    return [m.group(1) for m in STR.finditer(block)]
src = open(os.path.join(ROOT, "scripts/sim/ship_text.gd"), encoding="utf-8").read()
for blk in re.findall(r'const (?:ULTS|TRAITS|WEAPONS|CLASSES) := (\{.*?\n\}|\[.*?\])', src, re.S):
    for i, s in enumerate(strings_in(blk)):
        if not re.fullmatch(r"[a-z_]+", s): add(s)
src = open(os.path.join(ROOT, "scripts/sim/ship_db3.gd"), encoding="utf-8").read()
for row in re.findall(r'^\t\["([A-Z0-9 -]+)", \d, "[a-z_]+", "[a-z_]+", "[a-z]+", "(.*)"\],$', src, re.M):
    add(row[0]); add(row[1])
for f in ["scripts/sim/ship_db.gd", "scripts/sim/ship_db2.gd"]:
    src = open(os.path.join(ROOT, f), encoding="utf-8").read()
    for m in re.finditer(r'"name": "([A-Z0-9 -]+)", "cls": \d, "desc": "((?:[^"\\]|\\.)*)"', src):
        add(m.group(1)); add(m.group(2))
src = open(os.path.join(ROOT, "scripts/sim/rank.gd"), encoding="utf-8").read()
for blk in re.findall(r'const FAMILY_NAMES := \[(.*?)\]', src, re.S):
    for s in strings_in(blk): add(s)
for f, pat in [("scripts/sim/arena_db.gd", r'"(?:name|desc)": "([^"]+)"'), ("scripts/sim/match_events.gd", r'const NAMES := \{(.*?)\}'),
               ("scripts/sim/ai.gd", r'"name": "([A-Z]+)"'), ("scripts/sim/cosmetics.gd", r'const (?:TITLES|CATALOG|NAMES) := \{(.*?)\n\}')]:
    p = os.path.join(ROOT, f)
    if not os.path.exists(p): continue
    src = open(p, encoding="utf-8").read()
    for m in re.finditer(pat, src, re.S):
        for s in (strings_in(m.group(1)) if "{" in pat else [m.group(1)]): add(s)
for f in glob.glob(os.path.join(ROOT, "scripts", "autoload", "*.gd")):
    src = open(f, encoding="utf-8").read()
    for m in re.finditer(r'"(?:title|name|desc|text)": "([^"]+)"', src): add(m.group(1))
# achievements, chaos modifiers, runtime-collected texts
src = open(os.path.join(ROOT, "scripts/autoload/game.gd"), encoding="utf-8").read()
for blk in re.findall(r'const ACHIEVEMENTS := \{(.*?)\n\}', src, re.S):
    for s_ in strings_in(blk):
        if not re.fullmatch(r"[a-z_0-9]+", s_): add(s_)
src = open(os.path.join(ROOT, "scripts/ui/screens/match.gd"), encoding="utf-8").read()
for blk in re.findall(r'const CHAOS_NAMES := \{(.*?)\}', src, re.S):
    for s_ in strings_in(blk):
        if not re.fullmatch(r"[a-z_0-9]+", s_): add(s_)
extra = os.path.join(ROOT, "data/i18n/_runtime_keys.json")
if os.path.exists(extra):
    for s_ in json.load(open(extra, encoding="utf-8")): add(s_)
keys = sorted(k for k in keys if k not in ("SELECT SHIP_BIG", "LANGUAGE_AUTO"))
if len(sys.argv) > 2 and sys.argv[1] == "--missing":
    have = json.load(open(os.path.join(ROOT, "data/i18n/%s.json" % sys.argv[2]), encoding="utf-8"))
    keys = [k for k in keys if k not in have]
for k in keys: print(json.dumps(k, ensure_ascii=False))
