#!/usr/bin/env python3
"""j39 — «Су жаңа машинамда» (ftt4). The «елу мың теңге» hook and amounts cut on the client's request."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "b6")); import lib6
HERE = os.path.dirname(os.path.abspath(__file__)); B = os.path.join(HERE, "build")
FIX = dict({"инстаграмм": "Инстаграм", "тикток": "ТикТок", "подробный": "«подробный»", "телеграмм": "телеграм", "шабық": "жабық"}, **{"күнделіктен": "күнделікті"})
TEXT = lib6.auto_text(B, fix=FIX, merge=[("су", "жаңа", "су жаңа")], accent={"тегін", "сегізде"})
BEATS = [
 dict(type="triad", at=0.05, until=("мен", 1), label="өзімнің су жаңа", big="МАШИНАМ", script="қарасаңыздар"),
 dict(type="triad", at=("бес", 1), until=("және", 1), label="трейдингпен", big="5 ЖЫЛ", script="айналысамын", sfx="stamp"),
 dict(type="pills", at=("алтынға", 1), until=("ешқандай", 1), items=[dict(text="сатып аламын", at=("сатып", 1)), dict(text="сатамын", at=("сатамын", 1))]),
]
CTA = dict(at=("ол", 1), label="бүгін кешкі", big="20:00", script="тікелей эфир", steps=[dict(text="«Подробнее» батырмасы", at=("подробный", 1)), dict(text="Жабық топқа өтіңіз", at=("жабық", 1))])
lib6.build(HERE, TEXT, BEATS, CTA, DEFOCUS=[("мен", 1)])
