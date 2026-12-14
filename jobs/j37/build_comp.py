#!/usr/bin/env python3
"""j37 — «Осындай салоннан көлік» (ftt2). Money sums cut on the client's request."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "b6")); import lib6
HERE = os.path.dirname(os.path.abspath(__file__)); B = os.path.join(HERE, "build")
FIX = dict({"инстаграмм": "Инстаграм", "тикток": "ТикТок", "подробный": "«подробный»", "телеграмм": "телеграм", "шабық": "жабық"}, **{})
TEXT = lib6.auto_text(B, fix=FIX, merge=[], accent={"көлік", "тегін", "сегізде", "сделкаларымды"})
BEATS = [
 dict(type="triad", at=0.05, until=("мен", 1), label="осындай салоннан", big="КӨЛІК", script="сенесіз бе?"),
 dict(type="pills", at=("үй", 1), until=("оның", 1), items=[dict(text="үй", at=("үй", 1)), dict(text="машина", at=("машина", 1)), dict(text="шетел", at=("шетелге", 1))]),
 dict(type="triad", at=("төрт", 1), until=("сразу", 1), label="осыдан", big="4 ЖЫЛ", script="бұрын", sfx="stamp"),
 dict(type="strike", at=("ешқандай", 1), strike_at=("курс", 1), until=("оны", 1), big="КУРС", script="тегін көмек"),
]
CTA = dict(at=("давайте", 1), label="бүгін кешкі", big="20:00", script="бірге сауда", steps=[dict(text="«Подробнее» батырмасы", at=("подробный", 1)), dict(text="Жабық топқа өтіңіз", at=("шабық", 1))])
lib6.build(HERE, TEXT, BEATS, CTA, DEFOCUS=[("оның", 1), ("оны", 1)])
