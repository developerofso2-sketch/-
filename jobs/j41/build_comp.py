#!/usr/bin/env python3
"""j41 — «5 жыл бұрын» (IMG_4024). Redo 2026-12-14 in the «type» language (ref r3): huge condensed white words and red serif
words in the free space above her, a red-ring card for «мимен», stacked colour boxes for what she achieved, whip cuts.
The «күніне бес мың теңге» sentence and income promises stay cut (client's request)."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "b6")); import lib7
HERE = os.path.dirname(os.path.abspath(__file__))
FIX = {"инстаграмм": "Инстаграм", "подробный": "«подробный»", "ойлайыңыздаршы": "ойлаңыздаршы", "меймен": "мимен"}
TA = dict(fix=FIX, merge=[], accent={"торт", "мимен", "тегін"})
W, H, P = "01_whoosh/", "04_hit/", "03_pop/"
M = [
 dict(t=0.0, type="punch", scale=1.15, until=0.9, sfx=[("12_camera/shutter-228.wav", -8)]),
 dict(t=1.0, type="big", y=50, parts=[("5 ЖЫЛ", "w", 1.0), ("бұрын", "r", 1.5)], until=2.4,
      sfx=[(H + "hit3.wav", -8, 1.0), (W + "es-medium-video-transition-motion-07.wav", -14, 0.5, 0.45)]),
 dict(t=2.46, type="big", y=50, parts=[("ҮЙДЕ", "w", 2.46)], until=3.9, sfx=[("02_click/click2.wav", -8)]),
 dict(t=4.6, type="big", y=50, parts=[("торт", "r", 4.6, 200)], until=5.4, sfx=[(P + "es-pops-wobble-bloop-pops.wav", -6)]),
 dict(t=8.12, type="big", y=50, parts=[("САТАМЫН", "w", 8.12, 180)], until=8.8, sfx=[(P + "pops1.wav", -8)]),
 dict(t=8.83, type="trans", kind="whip", sfx=[(W + "normal4.wav", -9, None, -0.12)]),
 dict(t=10.63, type="punch", scale=1.12, until=12.4, sfx=[(W + "whoosh.wav", -10)]),
 dict(t=13.25, type="big", y=50, parts=[("ЖҰМЫС", "w", 13.25), ("жасау керек", "r", 13.67, 130)], until=15.35, sfx=[("02_click/click4.wav", -8)]),
 dict(t=15.39, type="big", y=50, parts=[("ОНДАЙ ЕМЕС", "w", 15.39, 160)], strike=15.95, until=16.45, sfx=[(H + "punch.wav", -7, None, 0.56)]),
 dict(t=17.53, type="trans", kind="whip", sfx=[(W + "normal1.wav", -10, None, -0.12)]),
 dict(t=18.9, type="card", text="МИМЕН", sub="ақша табу", ty=830, sub_dy=230, until=20.05, sfx=[(W + "mixkit-metal-hit-woosh-1485.wav", -7)]),
 dict(t=23.0, type="stack", grid=True, y=60, items=[(23.47, "АРМАН", "#F2C14E"), (25.63, "ЕЛГЕ БАРДЫМ", "#7ED3A6"), (26.39, "ҮЙ АЛДЫМ", "#8EC5FF"), (26.91, "МАШИНА", "#FF6B6B")], until=28.2,
      sfx=[(P + "pops2.wav", -7, None, 0.47), (P + "pops4.wav", -7, None, 2.63), (P + "pops6.wav", -7, None, 3.39), (P + "pops7.wav", -6, None, 3.91)]),
 dict(t=29.37, type="big", y=50, parts=[("ТОҚТАМАЙ", "w", 29.37, 180), ("дамып", "r", 30.55)], until=31.6,
      sfx=[("02_click/click1.wav", -8), ("13_paper/paper2.wav", -12, None, 1.18)]),
 dict(t=33.83, type="big", y=50, parts=[("СИГНАЛ", "w", 33.83), ("канал", "r", 34.19)], until=34.6, sfx=[("08_notify/notification3.wav", -7)]),
 dict(t=34.6, type="trans", kind="whip", sfx=[(W + "short5.wav", -7, None, -0.1)]),
 dict(t=35.42, type="big", y=50, parts=[("5 ЖЫЛДЫҚ", "w", 35.42, 170)], until=36.2, sfx=[("10_digital/display-digits-3.wav", -14, 0.6)]),
 dict(t=36.54, type="big", y=50, parts=[("тегін", "r", 36.54, 220)], until=38.0, sfx=[("08_notify/correct-sfx.wav", -9)]),
]
CTA = dict(t=38.13, label="күнделікті", big="СТРИМ", script="тегін сигнал", steps_top=820, steps_gap=175, vpos="25% 30%",
           sfx_in=(W + "mixkit-fast-tape-rewind-cinematic-transition-1092.wav", -11, 0.8),
           steps=[dict(t=40.43, text="Аккаунтқа жазылыңыз", sfx=("02_click/app-click-12.wav", -6)),
                  dict(t=43.55, text="WhatsApp — жоғарыда", w=True, sfx=("02_click/app-click-7.wav", -6))],
           extra_sfx=[(44.81, "08_notify/ding.wav", -12)])
lib7.build(HERE, "type", TA, M, CTA, framing=[(1.0, "30% 35%"), (1.18, "25% 32%"), (1.08, "30% 35%"), (1.26, "22% 30%"), (1.12, "25% 32%"), (1.0, "30% 35%"), (1.2, "25% 32%"), (1.0, "30% 35%")])
