#!/usr/bin/env python3
"""j48 — «Тегін» (IMG_4019, b9 2026-12-17). Restrained AE-style: ТЕГІН behind her, КУРС struck on the chest line,
a two-line check list (signal + curator), 5 ЖЫЛ and 90–95 % behind her, zoom-blur cuts, CTA over the blurred footage.
Source colour (srcwb)."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "b6")); import lib7
HERE = os.path.dirname(os.path.abspath(__file__))
TA = dict(text=open(os.path.join(HERE, "text.txt")).read(), asr=os.path.join(HERE, "..", "b5asr"))
W, H = "01_whoosh/", "04_hit/"
M = [
 dict(t=0.99, type="behind", seg=("a", 0.8, 2.2), y=150, lines=[("ТЕГІН", "w", 240)], until=2.15, sfx=[(H + "hit2.wav", -10, 1.2)]),
 dict(t=2.65, type="big", y=1110, parts=[("КУРС", "w", 2.65, 150)], strike=3.97, until=4.5, sfx=[("13_paper/marker6.wav", -13, 0.5, 1.32)]),
 dict(t=4.53, type="trans", kind="zoom", sfx=[(W + "long3.wav", -14, 0.7, -0.3)]),
 dict(t=6.17, type="punch", scale=1.1, until=7.8),
 dict(t=10.33, type="trans", kind="zoom", sfx=[(W + "normal2.wav", -15, None, -0.15)]),
 dict(t=11.0, type="list", x=90, y=170, rows=[(11.13, "тегін сигнал", True), (12.35, "куратор", True)], until=13.25,
      sfx=[("02_click/click1.wav", -11, None, 0.13), ("08_notify/ding.wav", -14, None, 1.35)]),
 dict(t=13.30, type="trans", kind="zoom", sfx=[(W + "whoosh.wav", -15, None, -0.1)]),
 dict(t=20.80, type="trans", kind="zoom", sfx=[(W + "normal3.wav", -15, None, -0.12)]),
 dict(t=22.54, type="behind", seg=("b", 22.4, 23.8), y=150, lines=[("5 ЖЫЛ", "w", 240)], until=23.75, sfx=[(H + "hit5.wav", -12, 1.2)]),
 dict(t=25.46, type="behind", seg=("c", 25.3, 27.28), y=150, lines=[("90–95%", "w", 220), ("плюсте", "r", None)], until=27.25,
      sfx=[("06_riser/riser-7.wav", -15, 0.5, -0.45), ("02_click/app-click-2.wav", -11)]),
 dict(t=27.30, type="trans", kind="zoom", sfx=[(W + "long5.wav", -15, 0.6, -0.25)]),
]
CTA = dict(t=30.28, label="тегін сигнал", big="VIP", script="канал", steps_top=1000, steps_gap=145,
           sfx_in=(W + "es-classic-airy.wav", -13, 1.2),
           steps=[dict(t=30.82, text="«Подробнее» батырмасы", icon="tap", sfx=("02_click/app-click-11.wav", -10)),
                  dict(t=33.40, text="Форманы толтырыңыз", icon="check", sfx=("02_click/app-click-5.wav", -10)),
                  dict(t=35.98, text="Telegram топқа өтіңіз", icon="signal", sfx=("02_click/app-click-13.wav", -10))])
lib7.build(HERE, "pro", TA, M, CTA, framing=[(1.0, "50% 30%"), (1.1, "50% 30%"), (1.04, "50% 30%"), (1.14, "50% 28%")])
