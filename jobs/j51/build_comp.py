#!/usr/bin/env python3
"""j51 — «Неге тегін емес?» (IMG_6818, b10 2026-12-17). b10 language: word-pop captions + gold gradient keyword, Fluent
3D icons, letter-by-letter titles («НЕГЕ ТЕГІН?» hook, «АҚЫЛЫ» payoff), list, zoom cuts."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "b6")); import lib7
HERE = os.path.dirname(os.path.abspath(__file__))
TA = dict(text=open(os.path.join(HERE, "text.txt")).read(), asr=os.path.join(HERE, "..", "b10asr"))
W, H = "01_whoosh/", "04_hit/"
E = 1190
M = [
 dict(t=0.05, type="title", text="НЕГЕ ТЕГІН?", y=150, until=2.6, sfx=[(H + "hit2.wav", -11, 1.4)]),
 dict(t=3.38, type="punch", scale=1.22, until=6.4),
 dict(t=4.94, type="emoji", name="stopwatch_3d", y=E, until=5.9),
 dict(t=7.38, type="emoji", name="graduation_cap_3d", y=E, until=8.6),
 dict(t=10.44, type="emoji", name="money_bag_3d", y=E, until=12.0),
 dict(t=13.12, type="punch", scale=1.18, until=16.5),
 dict(t=20.72, type="emoji", name="fire_3d", y=E, until=21.7),
 dict(t=21.83, type="trans", kind="zoom", sfx=[(W + "long3.wav", -15, 0.7, -0.3)]),
 dict(t=24.51, type="emoji", name="rocket_3d", y=E, until=25.4),
 dict(t=25.43, type="trans", kind="zoom", sfx=[(W + "normal2.wav", -15, None, -0.15)]),
 dict(t=27.8, type="list", x=90, y=90, rows=[(27.95, "уақыт", "✓"), (29.13, "энергия", "✓")], until=31.0),
 dict(t=30.01, type="punch", scale=1.2, until=33.3),
]
CTA = dict(t=33.47, label="ондай білім", big="АҚЫЛЫ", script="жарты жыл · нөлден бастап", steps=[],
           sfx_in=(H + "hit5.wav", -12, 1.2))
lib7.build(HERE, "pop", TA, M, CTA, framing=[(1.0, "50% 28%"), (1.18, "50% 26%"), (1.08, "50% 27%")], cap_top=1430)
