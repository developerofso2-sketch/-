#!/usr/bin/env python3
"""j42 — «Инвестиция» (IMG_4025). Redo 2026-12-14 in the «cards» language (refs r1/r4): lowercase captions with red serif
accents, full-screen white / blue / red word cards, a check-list panel, white-flash cuts. Sums and percentages stay cut."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "b6")); import lib7
HERE = os.path.dirname(os.path.abspath(__file__))
FIX = {"инстаграмм": "Инстаграм", "қайтармайатыр": "қайтармай_жатыр", "спокояна": "спокойно", "веб": "VIP", "курсы": "курс"}
TA = dict(fix=FIX, merge=[("ай", "ұлтпаймын", "айтпаймын")], accent={"инвестицияның", "сигналмен", "тегін"})
W, N = "01_whoosh/", "08_notify/"
M = [
 dict(t=0.0, type="punch", scale=1.12, until=1.0, sfx=[("10_digital/es-glitch-transition-05.wav", -12, 0.5)]),
 dict(t=3.6, type="card", text="инвестиция", until=4.45, sfx=[("13_paper/paper-flip-1.wav", -6)]),
 dict(t=5.0, type="card", theme="blue", text="ай сайын<br>осыншама сумма?", icon="question", icon_size=170, until=6.95, sfx=[("02_click/interface-app-6.wav", -6)]),
 dict(t=7.07, type="trans", kind="white", sfx=[("12_camera/camera-flash.wav", -9, None, -0.1)]),
 dict(t=8.46, type="card", theme="red", text="дау", icon="warning", icon_size=170, until=9.25, sfx=[("10_digital/es-mechanics-electronics-micro-glitch-x3-09.wav", -13, 0.5)]),
 dict(t=11.45, type="checks", rows=[(11.75, "ақшаны қайтармай жатыр", False)], until=13.0, sfx=[("02_click/click1.wav", -8, None, 0.3)]),
 dict(t=15.37, type="trans", kind="white", sfx=[("13_paper/paper2.wav", -10, None, -0.15)]),
 dict(t=17.77, type="card", text="курс", sub="алыңыз деп айтпаймын", sub_at=18.87, sub_dy=150, until=19.75, sfx=[("13_paper/marker7.wav", -12, 0.5, 1.1)]),
 dict(t=20.91, type="card", theme="blue", text="сигнал", icon="signal", icon_size=170, until=21.9, sfx=[(N + "notification3.wav", -6)]),
 dict(t=22.67, type="card", theme="gold", text="5 жыл", count=(0, 5), suffix=" жыл", sub="тәжірибе", sub_dy=150, until=23.65,
      sfx=[("10_digital/display-digits-3.wav", -14, 0.6)]),
 dict(t=24.55, type="punch", scale=1.12, until=25.3, sfx=[(W + "whoosh.wav", -10)]),
 dict(t=25.37, type="trans", kind="white", sfx=[(W + "normal2.wav", -10, None, -0.12)]),
 dict(t=26.46, type="checks", rows=[(27.14, "курс алмайсыз", False), (28.71, "оқымайсыз", False), (29.63, "дайын сигнал", True)], until=30.8,
      sfx=[("02_click/app-click-15.wav", -7, None, 0.68), ("02_click/app-click-3.wav", -9, None, 2.25), (N + "correct-sfx.wav", -9, None, 3.17)]),
 dict(t=30.9, type="trans", kind="white", sfx=[(W + "long3.wav", -12, 0.7, -0.2)]),
 dict(t=31.46, type="card", theme="gold", text="VIP", icon="crown", icon_size=170, until=32.25, sfx=[(W + "small-whoosh-chimes-1.wav", -9)]),
]
CTA = dict(t=33.09, label="күнделікті", big="СТРИМ", script="тегін сигнал", steps_top=1360, steps_gap=170, vpos="25% 30%",
           sfx_in=(W + "mixkit-fast-tape-rewind-cinematic-transition-1092.wav", -12, 0.8),
           steps=[dict(t=34.62, text="Аккаунтқа жазылыңыз", icon="tap", sfx=("02_click/app-click-8.wav", -6)),
                  dict(t=39.67, text="WhatsApp — жоғарыда", icon="signal", sfx=("02_click/app-click-5.wav", -6))],
           extra_sfx=[(37.39, N + "uvedomlenie-18-soobschenie.wav", -10)])
lib7.build(HERE, "cards", TA, M, CTA, framing=[(1.0, "30% 35%"), (1.16, "25% 32%"), (1.06, "30% 35%"), (1.22, "22% 30%")])
