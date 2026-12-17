#!/usr/bin/env python3
"""j45 — «3 қадам» (IMG_4014, b9 2026-12-17). Restrained AE-style: 20:00 behind her, the three steps as a clean numbered
list, zoom-blur cuts, CTA over the blurred footage. Source colour (srcwb)."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "b6")); import lib7
HERE = os.path.dirname(os.path.abspath(__file__))
TA = dict(text=open(os.path.join(HERE, "text.txt")).read(), asr=os.path.join(HERE, "..", "b5asr"))
W, H = "01_whoosh/", "04_hit/"
M = [
 dict(t=0.4, type="behind", seg=("a", 0.0, 2.86), y=150, lines=[("20:00", "w", 260)], until=2.8, sfx=[(H + "hit1.wav", -10, 1.4)]),
 dict(t=2.86, type="trans", kind="zoom", sfx=[(W + "long5.wav", -14, 0.7, -0.3)]),
 dict(t=3.3, type="list", x=90, y=170, rows=[(3.37, "«Подробнее» батырмасы", "1"), (5.23, "форманы толтырыңыз", "2"), (9.77, "Telegram чат", "3")], until=13.1,
      sfx=[("02_click/app-click-2.wav", -10, None, 0.07), ("02_click/click2.wav", -11, None, 1.93), ("08_notify/notification3.wav", -11, None, 6.47)]),
 dict(t=13.18, type="trans", kind="zoom", sfx=[(W + "whoosh.wav", -15, None, -0.1)]),
]
CTA = dict(t=13.6, label="бүгін кешкі", big="20:00", script="бірге сауда", steps_top=1100, steps_gap=150,
           sfx_in=(W + "es-classic-airy.wav", -13, 1.2), steps=[], extra_sfx=[(14.45, "08_notify/correct-sfx.wav", -15)])
lib7.build(HERE, "pro", TA, M, CTA, framing=[(1.0, "50% 30%"), (1.12, "50% 30%"), (1.04, "50% 30%")])
