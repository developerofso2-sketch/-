#!/usr/bin/env python3
"""j47 — «Сигнал деген не?» (IMG_4016, b9 2026-12-17). Restrained AE-style: «СИГНАЛ деген не?» behind her, gold up/down
as a clean text list, TP1/TP2 ticks, $100/$200/$1000 turnover with the last one behind her, zoom-blur cuts, CTA over the
blurred footage. Source colour (srcwb)."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "b6")); import lib7
HERE = os.path.dirname(os.path.abspath(__file__))
TA = dict(text=open(os.path.join(HERE, "text.txt")).read(), asr=os.path.join(HERE, "..", "b5asr"))
W, H = "01_whoosh/", "04_hit/"
M = [
 dict(t=0.1, type="behind", seg=("a", 0.0, 2.43), y=140, lines=[("СИГНАЛ", "w", 220), ("деген не?", "r", None)], until=2.38, sfx=[(H + "hit1.wav", -10, 1.4)]),
 dict(t=2.43, type="trans", kind="zoom", sfx=[(W + "long3.wav", -14, 0.7, -0.3)]),
 dict(t=5.9, type="list", x=90, y=170, rows=[(6.17, "көтеріледі", "↑"), (7.07, "түседі", "↓")], until=9.1,
      sfx=[("02_click/app-click-3.wav", -11, None, 0.27), ("02_click/app-click-7.wav", -11, None, 1.17)]),
 dict(t=9.30, type="trans", kind="zoom", sfx=[(W + "normal2.wav", -15, None, -0.15)]),
 dict(t=10.2, type="list", x=90, y=170, rows=[(10.29, "1-тейк", True), (11.45, "2-тейк", True)], until=12.6,
      sfx=[("08_notify/ding.wav", -14, None, 0.09), ("08_notify/correct-sfx.wav", -14, None, 1.25)]),
 dict(t=13.09, type="punch", scale=1.1, until=15.0),
 dict(t=16.27, type="trans", kind="zoom", sfx=[(W + "whoosh.wav", -15, None, -0.1)]),
 dict(t=17.41, type="big", y=150, parts=[("$100", "w", 17.41)], until=17.82, sfx=[("02_click/app-click-15.wav", -10)]),
 dict(t=17.83, type="big", y=150, parts=[("$200", "w", 17.83)], until=18.38, sfx=[("02_click/app-click-5.wav", -10)]),
 dict(t=18.41, type="behind", seg=("b", 18.3, 19.6), y=140, lines=[("$1000", "w", 240), ("оборотпен", "r", None)], until=19.55, sfx=[(H + "hit5.wav", -12, 1.2)]),
 dict(t=22.37, type="trans", kind="zoom", sfx=[(W + "normal3.wav", -15, None, -0.12)]),
]
CTA = dict(t=22.91, label="бүгін кешкі", big="20:00", script="бірге сауда", steps_top=1060, steps_gap=150,
           sfx_in=(W + "es-classic-airy.wav", -13, 1.2),
           steps=[dict(t=27.11, text="«Подробнее» батырмасы", icon="tap", sfx=("02_click/app-click-11.wav", -10)),
                  dict(t=32.39, text="Telegram каналға өтіңіз", icon="signal", sfx=("02_click/app-click-13.wav", -10))],
           extra_sfx=[(23.85, "08_notify/uvedomlenie-15-soobschenie.wav", -15)])
lib7.build(HERE, "pro", TA, M, CTA, framing=[(1.0, "50% 30%"), (1.1, "50% 30%"), (1.04, "50% 30%"), (1.14, "50% 28%")])
