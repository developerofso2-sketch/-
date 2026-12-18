#!/usr/bin/env python3
"""Cut Noto Sans CJK SC (SIL OFL) down to the Chinese characters STARLINK uses (data/i18n/zh.json + the
language button). Run after changing zh.json:
  python3 tools/cjk_subset.py /path/NotoSansCJK-Bold.ttc /path/NotoSansCJK-Regular.ttc"""
import sys, os, json
from fontTools import subset
from fontTools.ttLib import TTCollection
ROOT = os.path.join(os.path.dirname(__file__), "..")
zh = json.load(open(os.path.join(ROOT, "data/i18n/zh.json"), encoding="utf-8"))
text = "".join(zh.values()) + "中文简体，。：；！？（）“”《》、·…—0123456789"
chars = sorted(set(c for c in text if ord(c) > 0x2000))
for src, out in [(sys.argv[1], "NotoSansSC-Bold-subset.otf"), (sys.argv[2], "NotoSansSC-Regular-subset.otf")]:
    font = TTCollection(src).fonts[2]                      # index 2 = Simplified Chinese face
    opts = subset.Options(); opts.layout_features = ["*"]; opts.name_IDs = ["*"]; opts.notdef_outline = True
    s = subset.Subsetter(opts); s.populate(unicodes=[ord(c) for c in chars]); s.subset(font)
    font.save(os.path.join(ROOT, "assets", "fonts", out))
    print(out, len(chars), "chars", os.path.getsize(os.path.join(ROOT, "assets", "fonts", out)) // 1024, "KB")
