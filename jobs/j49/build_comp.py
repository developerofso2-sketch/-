#!/usr/bin/env python3
"""j49 — «Курс ашамын» (IMG_6816, b10 2026-12-17). Language from the user's b10 refs: word-pop captions with a big gold
gradient keyword, Fluent 3D icons popping under the words, the «КУРС» title letter by letter, clean lists, zoom cuts and
punch-ins on a static wide shot. Every caption keyword and icon gets the soft bubble pop the user asked for."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "b6")); import lib7
HERE = os.path.dirname(os.path.abspath(__file__))
TA = dict(text=open(os.path.join(HERE, "text.txt")).read(), asr=os.path.join(HERE, "..", "b10asr"))
W, H = "01_whoosh/", "04_hit/"
E = 1190
M = [
 dict(t=0.0, type="punch", scale=1.2, until=1.6),
 dict(t=1.71, type="emoji", name="bell_3d", y=E, until=2.45),
 dict(t=3.01, type="emoji", name="wrapped_gift_3d", y=E, until=4.1),
 dict(t=5.75, type="punch", scale=1.15, until=8.4),
 dict(t=8.95, type="emoji", name="chart_increasing_3d", y=E, until=10.0),
 dict(t=14.23, type="emoji", name="light_bulb_3d", y=E, until=15.2),
 dict(t=16.90, type="trans", kind="zoom", sfx=[(W + "long3.wav", -15, 0.7, -0.3)]),
 dict(t=20.61, type="emoji", name="rocket_3d", y=E, until=21.6),
 dict(t=24.0, type="trans", kind="white", sfx=[(W + "es-classic-airy.wav", -15, 1.0, -0.3)]),
 dict(t=24.68, type="title", text="КУРС", sub="жақында", y=150, until=27.5, sfx=[(H + "hit2.wav", -11, 1.4)]),
 dict(t=27.91, type="punch", scale=1.18, until=30.3),
 dict(t=31.6, type="list", x=90, y=90, rows=[(31.84, "SNR", True), (32.57, "Smart Money", True)], until=35.6,
      sfx=[("02_click/app-click-2.wav", -12, None, 0.24), ("02_click/click2.wav", -12, None, 0.97)]),
 dict(t=36.39, type="trans", kind="zoom", sfx=[(W + "normal2.wav", -15, None, -0.15)]),
 dict(t=40.2, type="list", x=90, y=90, rows=[(40.41, "онлайн · 10 орын", "1"), (41.59, "оффлайн · 10 орын", "2")], until=43.1),
 dict(t=46.03, type="emoji", name="stopwatch_3d", y=E, until=47.2),
 dict(t=50.20, type="trans", kind="zoom", sfx=[(W + "whoosh.wav", -15, None, -0.1)]),
 dict(t=51.38, type="emoji", name="party_popper_3d", y=E, until=52.4),
 dict(t=56.32, type="punch", scale=1.18, until=57.0),
 dict(t=57.0, type="list", x=90, y=90, rows=[(57.04, "10 адам · оффлайн", "✓"), (58.60, "10 адам · онлайн", "✓")], until=60.2),
 dict(t=60.27, type="trans", kind="zoom", sfx=[(W + "normal3.wav", -15, None, -0.12)]),
 dict(t=61.27, type="emoji", name="backhand_index_pointing_down_3d_default", y=E, until=62.5),
]
CTA = dict(t=63.19, label="толық ақпарат", big="КУРС", script="менеджерге жазыңыз", steps_top=1060, steps_gap=150,
           sfx_in=(W + "tomas-herudek-cinematic-elements-cymbal-whoosh-riser-audio-i.wav", -14, 1.2),
           steps=[dict(t=63.74, text="Нөмір — видео астында", icon="tap", sfx=("03_pop/es-pops-wobble-bloop-pops.wav@0.97", -9))])
lib7.build(HERE, "pop", TA, M, CTA, framing=[(1.0, "50% 28%"), (1.28, "50% 24%"), (1.12, "50% 26%"), (1.35, "50% 24%")], cap_top=1430)
