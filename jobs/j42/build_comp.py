#!/usr/bin/env python3
"""j42 — «Инвестиция» (IMG_4025). Redo v3 2026-12-14: the card-heavy version was «слишком много эффектов». Restraint:
lowercase captions with a red serif accent, «ИНВЕСТИЦИЯ» and «КУРС» set behind her (cutout depth, «КУРС» gets struck),
one clean text list, zoom-blur cuts, CTA over the blurred footage. Sums and percentages stay cut."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "b6")); import lib7
HERE = os.path.dirname(os.path.abspath(__file__))
FIX = {"инстаграмм": "Инстаграм", "қайтармайатыр": "қайтармай_жатыр", "спокояна": "спокойно", "веб": "VIP", "курсы": "курс"}
TA = dict(fix=FIX, merge=[("ай", "ұлтпаймын", "айтпаймын")], accent={"инвестицияның", "сигналмен", "тегін"})
W, H = "01_whoosh/", "04_hit/"
M = [
 dict(t=3.6, type="behind", seg=("a", 3.4, 7.07), y=150, lines=[("ИНВЕСТИЦИЯ", "w", 150)], until=7.0, sfx=[(H + "hit2.wav", -11, 1.4)]),
 dict(t=7.07, type="trans", kind="zoom", sfx=[(W + "long5.wav", -14, 0.7, -0.3)]),
 dict(t=11.45, type="punch", scale=1.1, until=13.0),
 dict(t=15.37, type="trans", kind="zoom", sfx=[(W + "normal2.wav", -15, None, -0.15)]),
 dict(t=17.7, type="behind", seg=("b", 17.5, 19.85), y=120, lines=[("КУРС", "w", 240)], strike=19.05, until=19.8,
      sfx=[(H + "punch.wav", -13), ("13_paper/marker7.wav", -13, 0.5, 1.35)]),
 dict(t=22.67, type="punch", scale=1.08, until=24.5),
 dict(t=25.37, type="trans", kind="zoom", sfx=[(W + "whoosh.wav", -15, None, -0.1)]),
 dict(t=27.1, type="list", x=470, y=330, rows=[(27.14, "курс алмайсыз", False), (28.71, "оқымайсыз", False), (29.63, "дайын сигнал", True)], until=30.8,
      sfx=[("02_click/click1.wav", -12), ("02_click/click2.wav", -12, None, 1.57), ("08_notify/correct-sfx.wav", -14, None, 2.49)]),
 dict(t=30.9, type="trans", kind="zoom", sfx=[(W + "long3.wav", -15, 0.6, -0.25)]),
]
CTA = dict(t=33.09, label="күнделікті", big="СТРИМ", script="тегін сигнал", steps_top=1060, steps_gap=150,
           sfx_in=(W + "es-classic-airy.wav", -13, 1.2),
           steps=[dict(t=34.62, text="Аккаунтқа жазылыңыз", icon="tap", sfx=("02_click/app-click-8.wav", -10)),
                  dict(t=39.67, text="WhatsApp — жоғарыда", icon="signal", sfx=("02_click/app-click-5.wav", -10))],
           extra_sfx=[(37.39, "08_notify/uvedomlenie-18-soobschenie.wav", -15)])
lib7.build(HERE, "cards", TA, M, CTA, framing=[(1.0, "30% 35%"), (1.12, "25% 32%"), (1.04, "30% 35%"), (1.16, "22% 30%")], cta_style="pro")
