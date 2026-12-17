#!/usr/bin/env python3
"""j46 — «1200 адам» (IMG_4015, b9 2026-12-17). Restrained AE-style: КУРС struck, 1200 and VIP behind her, zoom-blur
cuts, a second struck КУРС, CTA over the blurred footage. Source colour (srcwb)."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "b6")); import lib7
HERE = os.path.dirname(os.path.abspath(__file__))
TA = dict(text=open(os.path.join(HERE, "text.txt")).read(), asr=os.path.join(HERE, "..", "b5asr"))
W, H = "01_whoosh/", "04_hit/"
M = [
 dict(t=0.84, type="big", y=150, parts=[("КУРС", "w", 0.84)], strike=1.52, until=2.0, sfx=[("13_paper/marker6.wav", -13, 0.5, 0.68)]),
 dict(t=2.06, type="behind", seg=("a", 1.95, 3.15), y=140, lines=[("1200", "w", 260), ("адам", "r", None)], until=3.12, sfx=[(H + "hit2.wav", -10, 1.2)]),
 dict(t=7.5, type="trans", kind="zoom", sfx=[(W + "long3.wav", -14, 0.7, -0.3)]),
 dict(t=8.66, type="behind", seg=("b", 8.5, 9.8), y=170, lines=[("VIP", "w", 260)], until=9.75, sfx=[(W + "small-whoosh-chimes-1.wav", -11)]),
 dict(t=10.30, type="punch", scale=1.1, until=11.3),
 dict(t=14.88, type="trans", kind="zoom", sfx=[(W + "normal2.wav", -15, None, -0.15)]),
 dict(t=17.34, type="trans", kind="zoom", sfx=[(W + "whoosh.wav", -15, None, -0.1)]),
 dict(t=17.80, type="big", y=150, parts=[("КУРС", "w", 17.80)], strike=18.11, until=18.8, sfx=[("13_paper/marker7.wav", -13, 0.5, 0.31)]),
]
CTA = dict(t=20.32, label="бүгін кешкі", big="20:00", script="бірге сауда", steps_top=1060, steps_gap=150,
           sfx_in=(W + "es-classic-airy.wav", -13, 1.2),
           steps=[dict(t=25.52, text="«Подробнее» батырмасы", icon="tap", sfx=("02_click/app-click-11.wav", -10)),
                  dict(t=30.71, text="Telegram чатқа өтіңіз", icon="signal", sfx=("02_click/app-click-13.wav", -10))],
           extra_sfx=[(20.91, "08_notify/correct-sfx.wav", -15)])
lib7.build(HERE, "pro", TA, M, CTA, framing=[(1.0, "50% 30%"), (1.1, "50% 30%"), (1.04, "50% 30%"), (1.14, "50% 28%")])
