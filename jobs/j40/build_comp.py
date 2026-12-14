#!/usr/bin/env python3
"""j40 — «Машинамның кілті» (ftt5). Redo v3 2026-12-14: the user found the icon/glow version too busy («такой визуал не нужен»)
and asked for a professional After-Effects-style edit without AI-slop. Restraint: clean captions, two big words set behind
her (cutout depth), one clean strike, zoom-blur through the cuts, emphasis punch-ins, CTA over the blurred footage.
Few sounds, each owned by one of those beats."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "b6")); import lib7
HERE = os.path.dirname(os.path.abspath(__file__))
FIX = {"инстаграмм": "Инстаграм", "подробный": "«подробный»", "шабық": "жабық", "оқытымын": "оқытпаймын", "баймын": "~", "балаша": "бала-шаға"}
TA = dict(fix=FIX, merge=[("су", "жаңа", "су жаңа")], accent={"кілті", "тегін", "сегізде"})
W, H = "01_whoosh/", "04_hit/"
M = [
 dict(t=2.2, type="behind", seg=("a", 2.0, 4.7), y=470, align="right", lines=[("КІЛТІ", "w", 230)], until=4.65, sfx=[(H + "hit1.wav", -10, 1.4)]),
 dict(t=5.87, type="trans", kind="zoom", sfx=[(W + "long3.wav", -14, 0.7, -0.3)]),
 dict(t=9.19, type="punch", scale=1.1, until=11.2),
 dict(t=15.3, type="behind", seg=("b", 15.2, 18.4), y=440, align="right", lines=[("5 ЖЫЛ", "w", 230), ("трейдингпен", "r", None)], until=18.3,
      sfx=[(W + "normal3.wav", -12, None, -0.15), (H + "hit5.wav", -14, 1.2, 0.05)]),
 dict(t=18.4, type="trans", kind="zoom", sfx=[(W + "normal2.wav", -15, None, -0.15)]),
 dict(t=19.05, type="big", y=230, parts=[("КУРС", "w", 19.05)], strike=19.77, until=20.4, sfx=[("13_paper/marker6.wav", -13, 0.5, 0.72)]),
 dict(t=22.2, type="trans", kind="zoom", sfx=[(W + "whoosh.wav", -15, None, -0.1)]),
 dict(t=25.45, type="punch", scale=1.1, until=27.2),
 dict(t=30.27, type="punch", scale=1.08, until=33.4),
]
CTA = dict(t=33.51, label="бүгін кешкі", big="20:00", script="тегін эфир", steps_top=1060, steps_gap=150,
           sfx_in=(W + "es-classic-airy.wav", -13, 1.2),
           steps=[dict(t=38.77, text="«Подробнее» батырмасы", icon="tap", sfx=("02_click/app-click-11.wav", -10)),
                  dict(t=40.39, text="Жабық топқа өтіңіз", icon="lock", sfx=("02_click/app-click-13.wav", -10))],
           extra_sfx=[(34.37, "08_notify/correct-sfx.wav", -15)])
lib7.build(HERE, "pro", TA, M, CTA, framing=[(1.0, "40% 35%"), (1.12, "35% 35%"), (1.04, "40% 35%"), (1.16, "35% 32%")])
