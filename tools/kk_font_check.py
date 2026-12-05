#!/usr/bin/env python3
"""Check that a font fully covers Kazakh Cyrillic (no fallback glyphs).

Usage: python3 tools/kk_font_check.py assets/fonts/*.ttf
Exit code 1 if any font misses a Kazakh letter.

Beyond "is the codepoint in the cmap" it also compares each Kazakh letter's
advance width to its base Russian letter (Ә~Э/А, Қ~К, Ң~Н, ...): a ratio far
from 1.0 is the "stretched letter" symptom seen in earlier reels.
"""
import sys
from fontTools.ttLib import TTFont

KAZ = "ӘәҒғҚқҢңӨөҰұҮүҺһІі"
RUS = "АБВГДЕЁЖЗИЙКЛМНОПРСТУФХЦЧШЩЪЫЬЭЮЯабвгдеёжзийклмнопрстуфхцчшщъыьэюя"
PAIRS = {"Ә": "Э", "ә": "э", "Ғ": "Г", "ғ": "г", "Қ": "К", "қ": "к", "Ң": "Н", "ң": "н",
         "Ө": "О", "ө": "о", "Ұ": "У", "ұ": "у", "Ү": "У", "ү": "у", "Һ": "Н", "һ": "п",
         "І": "I", "і": "i"}


def check(path):
    f = TTFont(path, fontNumber=0)
    cmap = f.getBestCmap()
    hmtx = f["hmtx"]
    missing = [c for c in KAZ + RUS if ord(c) not in cmap]
    odd = []
    for k, base in PAIRS.items():
        if ord(k) in cmap and ord(base) in cmap:
            wk = hmtx[cmap[ord(k)]][0]
            wb = hmtx[cmap[ord(base)]][0]
            r = wk / wb if wb else 0
            if not 0.6 <= r <= 1.6:
                odd.append(f"{k}/{base}={r:.2f}")
    name = f["name"].getDebugName(4) or path
    status = "OK " if not missing else "BAD"
    print(f"{status} {name:40s} missing: {''.join(missing) or '-'}"
          + (f"   width-outliers: {' '.join(odd)}" if odd else ""))
    return not missing


if __name__ == "__main__":
    ok = all([check(p) for p in sys.argv[1:]])
    sys.exit(0 if ok else 1)
