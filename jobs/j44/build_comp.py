#!/usr/bin/env python3
"""j44 — «Тегін сабақ» (IMG_4012, b9 2026-12-17). Restrained After-Effects-style edit (user: «без нейрослопа»):
course prices set behind her and struck when she says «тегін», VIP and 100% behind her, zoom-blur cuts, CTA over the
blurred footage. Source colour (srcwb). Spoken time is «жетіде» (19:00) in this clip."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "b6")); import lib7
HERE = os.path.dirname(os.path.abspath(__file__))
TA = dict(text=open(os.path.join(HERE, "text.txt")).read(), asr=os.path.join(HERE, "..", "b5asr"))
W, H = "01_whoosh/", "04_hit/"
M = [
 dict(t=0.91, type="behind", seg=("a", 0.85, 4.25), y=150, lines=[("500 000 ₸", "w", 170)], until=1.72, sfx=[(H + "hit2.wav", -10, 1.2)]),
 dict(t=1.77, type="behind", seg=("a", 0.85, 4.25), y=150, lines=[("1 000 000 ₸", "w", 150)], strike=3.97, until=4.7,
      sfx=[("02_click/click4.wav", -10), ("13_paper/marker6.wav", -12, 0.5, 2.2)]),
 dict(t=4.77, type="trans", kind="zoom", sfx=[(W + "long3.wav", -14, 0.7, -0.3)]),
 dict(t=7.85, type="behind", seg=("b", 7.7, 9.27), y=170, lines=[("VIP", "w", 260)], until=9.2, sfx=[(W + "small-whoosh-chimes-1.wav", -11)]),
 dict(t=9.27, type="trans", kind="zoom", sfx=[(W + "normal2.wav", -15, None, -0.15)]),
 dict(t=12.30, type="trans", kind="zoom", sfx=[(W + "whoosh.wav", -15, None, -0.1)]),
 dict(t=14.59, type="behind", seg=("c", 14.4, 16.0), y=150, lines=[("100%", "w", 260)], until=15.95, sfx=[(H + "hit5.wav", -12, 1.2)]),
 dict(t=16.73, type="punch", scale=1.1, until=18.0),
 dict(t=19.03, type="big", y=1110, parts=[("КУРС", "w", 19.03, 150)], strike=19.73, until=20.5, sfx=[("13_paper/marker7.wav", -13, 0.5, 0.7)]),
 dict(t=23.30, type="trans", kind="zoom", sfx=[(W + "normal3.wav", -15, None, -0.12)]),
 dict(t=24.53, type="punch", scale=1.08, until=26.6),
]
CTA = dict(t=29.01, label="бүгін кешкі", big="19:00", script="бірге сауда", steps_top=1060, steps_gap=150,
           sfx_in=(W + "es-classic-airy.wav", -13, 1.2),
           steps=[dict(t=33.65, text="«Подробнее» батырмасы", icon="tap", sfx=("02_click/app-click-11.wav", -10)),
                  dict(t=34.69, text="Жабық чатқа өтіңіз", icon="lock", sfx=("02_click/app-click-13.wav", -10))],
           extra_sfx=[(30.07, "08_notify/correct-sfx.wav", -15)])
lib7.build(HERE, "pro", TA, M, CTA, framing=[(1.0, "50% 30%"), (1.1, "50% 30%"), (1.04, "50% 30%"), (1.14, "50% 28%")])
