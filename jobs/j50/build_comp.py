#!/usr/bin/env python3
"""j50 — «Курста не болады?» (IMG_6817, b10 2026-12-17). Same b10 language as j49: word-pop captions + gold gradient
keyword, Fluent 3D icons, a letter-by-letter title, clean lists, punch-ins every few seconds on the static wide shot."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "b6")); import lib7
HERE = os.path.dirname(os.path.abspath(__file__))
TA = dict(text=open(os.path.join(HERE, "text.txt")).read(), asr=os.path.join(HERE, "..", "b10asr"))
W, H = "01_whoosh/", "04_hit/"
E = 1190
M = [
 dict(t=0.05, type="title", text="КУРСТА", sub="не болады?", y=150, until=2.2, sfx=[(H + "hit2.wav", -11, 1.4)]),
 dict(t=2.3, type="punch", scale=1.25, until=5.2),
 dict(t=5.52, type="emoji", name="busts_in_silhouette_3d", y=E, until=6.6),
 dict(t=7.98, type="emoji", name="chart_increasing_3d", y=E, until=9.3),
 dict(t=9.92, type="punch", scale=1.18, until=12.4),
 dict(t=12.7, type="list", x=90, y=90, rows=[(12.88, "точка входа", True), (14.38, "сигналға кіру", True)], until=15.6,
      sfx=[("02_click/app-click-2.wav", -12, None, 0.18), ("02_click/click2.wav", -12, None, 1.68)]),
 dict(t=16.14, type="punch", scale=1.25, until=19.4),
 dict(t=19.66, type="emoji", name="graduation_cap_3d", y=E, until=20.8),
 dict(t=21.62, type="punch", scale=1.15, until=25.0),
 dict(t=25.80, type="emoji", name="money_bag_3d", y=E, until=27.2),
 dict(t=28.82, type="trans", kind="zoom", sfx=[(W + "long3.wav", -15, 0.7, -0.3)]),
 dict(t=30.06, type="emoji", name="speech_balloon_3d", y=E, until=31.4),
 dict(t=33.84, type="punch", scale=1.2, until=35.9),
 dict(t=36.02, type="emoji", name="wrapped_gift_3d", y=E, until=37.1),
 dict(t=37.6, type="list", x=90, y=90, rows=[(37.80, "точка входа", "1"), (39.29, "зонадан кіру", "2"), (40.25, "стратегия", "3")], until=43.3,
      sfx=[("02_click/app-click-5.wav", -13, None, 0.2)]),
 dict(t=43.43, type="punch", scale=1.18, until=45.0),
 dict(t=45.15, type="emoji", name="alarm_clock_3d", y=E, until=46.2),
]
CTA = dict(t=46.33, label="жылына бір-ақ рет", big="КУРС", script="нақты оқимын дегендерге", steps=[],
           sfx_in=(W + "es-classic-airy.wav", -14, 1.2))
lib7.build(HERE, "pop", TA, M, CTA, framing=[(1.0, "50% 28%"), (1.12, "50% 26%")], cap_top=1430)
