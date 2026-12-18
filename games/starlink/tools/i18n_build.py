#!/usr/bin/env python3
"""Build data/i18n/{ru,kk,zh}.json from data/i18n/src/*.tsv (columns: English key, ru, kk, zh; "=" in the ru
column keeps the Russian text already in ru.json). Prints what is still missing for every language."""
import os, sys, json, glob, re, subprocess
ROOT = os.path.join(os.path.dirname(__file__), "..")
D = os.path.join(ROOT, "data", "i18n")
ru = json.load(open(os.path.join(D, "ru.json"), encoding="utf-8"))
kk, zh = {}, {}
for p in sorted(glob.glob(os.path.join(D, "src", "*.tsv"))):
    for n, line in enumerate(open(p, encoding="utf-8"), 1):
        line = line.rstrip("\n")
        if not line.strip(): continue
        cols = line.split("\t")
        if len(cols) != 4:
            sys.exit("%s:%d: expected 4 columns, got %d: %r" % (p, n, len(cols), line[:60]))
        en, r, k, z = [c.replace("\\n", "\n") for c in cols]
        if r != "=": ru[en] = r
        elif en not in ru: sys.exit("%s:%d: '=' but no Russian text yet for %r" % (p, n, en))
        kk[en] = k; zh[en] = z
# sanity: placeholders must survive translation, no CJK in kk/ru, no stray Cyrillic in zh
def ph(s): return sorted(re.findall(r"%[+\d.]*[dsf]", s))
problems = []
for lang, tab in [("ru", ru), ("kk", kk), ("zh", zh)]:
    for en, tr in tab.items():
        if ph(en) != ph(tr): problems.append("%s: placeholders differ: %r -> %r" % (lang, en, tr))
        if lang != "zh" and re.search(r"[\u3000-\u9fff\uff00-\uffef]", tr): problems.append("%s: CJK character in %r" % (lang, tr))
        if lang == "zh" and re.search(r"[А-Яа-яӘәҒғҚқҢңӨөҰұҮүҺһІі]", tr): problems.append("zh: Cyrillic in %r" % tr)
for x in problems: print("PROBLEM", x)
for name, tab in [("ru", ru), ("kk", kk), ("zh", zh)]:
    json.dump(dict(sorted(tab.items())), open(os.path.join(D, name + ".json"), "w", encoding="utf-8"), ensure_ascii=False, indent="\t")
keys = [json.loads(l) for l in subprocess.run([sys.executable, os.path.join(ROOT, "tools", "i18n_keys.py")], capture_output=True, text=True).stdout.splitlines()]
keys = [k for k in keys if not re.fullmatch(r"[a-z_]+", k)]          # internal ids, never shown
allk = set(keys) | set(ru.keys())
for name, tab in [("ru", ru), ("kk", kk), ("zh", zh)]:
    miss = sorted(k for k in allk if k not in tab)
    print("%s: %d texts, %d missing" % (name, len(tab), len(miss)))
    for k in miss[:400]: print("   ", json.dumps(k, ensure_ascii=False))
sys.exit(1 if problems else 0)
