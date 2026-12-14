#!/usr/bin/env python3
"""j40 — «Машинамның кілті» (ftt5). Redo 2026-12-14 in the «glow» language (ref r2): warm glowing caps, a line icon drawn on
for each thing she names, light-leak cuts, dark grid cards. Every graphic has its own sound, no file repeats."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "b6")); import lib7
HERE = os.path.dirname(os.path.abspath(__file__))
FIX = {"инстаграмм": "Инстаграм", "подробный": "«подробный»", "шабық": "жабық", "оқытымын": "оқытпаймын", "баймын": "~", "балаша": "бала-шаға"}
TA = dict(fix=FIX, merge=[("су", "жаңа", "су жаңа")], accent={"кілті", "тегін", "сегізде"})
W, H = "01_whoosh/", "04_hit/"
M = [
 dict(t=0.0, type="punch", scale=1.14, until=1.0, sfx=[(H + "hit2.wav", -7, 1.2)]),
 dict(t=2.24, type="icon", name="key", until=4.4, sfx=[("02_click/app-click-2.wav", -6)]),
 dict(t=4.72, type="icon", name="package", until=5.75, sfx=[("13_paper/paper-flip-1.wav", -6)]),
 dict(t=5.87, type="trans", kind="leak", sfx=[(W + "es-classic-airy.wav", -10, 1.0, -0.3)]),
 dict(t=6.35, type="icon", name="sparkle", until=7.6, sfx=[(W + "small-whoosh-chimes-1.wav", -9)]),
 dict(t=9.19, type="icon", name="home", until=10.4, sfx=[("03_pop/pops6.wav", -6)]),
 dict(t=11.31, type="icon", name="users", until=12.9, sfx=[("03_pop/pops7.wav", -6)]),
 dict(t=13.49, type="icon", name="chartup", until=15.2, sfx=[("02_click/interface-app-4.wav", -6)]),
 dict(t=16.15, type="card", text="5 ЖЫЛ", count=(0, 5), suffix=" ЖЫЛ", sub="трейдингпен", icon="calendar", until=18.25,
      sfx=[(W + "normal3.wav", -7), ("10_digital/display-digits-3.wav", -14, 0.7, 0.1)]),
 dict(t=18.4, type="trans", kind="leak", sfx=[(W + "long5.wav", -10, 0.8, -0.25)]),
 dict(t=19.47, type="icon", name="bookx", until=20.35, sfx=[("13_paper/marker6.wav", -12, 0.6)]),
 dict(t=20.99, type="icon", name="gift", until=22.1, sfx=[("08_notify/uvedomlenie-15-soobschenie.wav", -9)]),
 dict(t=22.2, type="trans", kind="leak", sfx=[(W + "normal2.wav", -10, None, -0.15)]),
 dict(t=23.13, type="icon", name="signal", until=24.6, sfx=[("08_notify/notification3.wav", -6)]),
 dict(t=25.45, type="punch", scale=1.13, until=26.7, sfx=[(W + "whoosh.wav", -9)]),
 dict(t=27.95, type="icon", name="chartup", until=28.9, color="#B9FFC8", sfx=[("06_riser/es-crawling-riser.wav", -12, 0.6, -0.55)]),
 dict(t=28.97, type="icon", name="chartdown", until=29.9, color="#FFB4A8", sfx=[(W + "normal5.wav", -9)]),
 dict(t=30.27, type="punch", scale=1.1, until=31.6, sfx=[(W + "mixkit-metal-hit-woosh-1485.wav", -12)]),
]
CTA = dict(t=33.51, label="бүгін кешкі", big="20:00", script="тегін эфир", icon="clock", icon_top=150, steps_top=900, steps_gap=180, vpos="30% 30%",
           sfx_in=(W + "tomas-herudek-cinematic-elements-cymbal-whoosh-riser-audio-i.wav", -10, 1.2),
           steps=[dict(t=38.77, text="«Подробнее» батырмасы", icon="tap", sfx=("02_click/app-click-11.wav", -6)),
                  dict(t=40.39, text="Жабық топқа өтіңіз", icon="lock", sfx=("02_click/app-click-13.wav", -6))],
           extra_sfx=[(34.37, "08_notify/correct-sfx.wav", -12)])
lib7.build(HERE, "glow", TA, M, CTA, framing=[(1.0, "40% 35%"), (1.14, "35% 35%"), (1.06, "40% 35%"), (1.2, "35% 32%")])
