#!/usr/bin/env python3
"""j40 — «Машинамның кілті» (ftt5)."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "b6")); import lib6
HERE = os.path.dirname(os.path.abspath(__file__)); B = os.path.join(HERE, "build")
FIX = dict({"инстаграмм": "Инстаграм", "тикток": "ТикТок", "подробный": "«подробный»", "телеграмм": "телеграм", "шабық": "жабық"}, **{"оқытымын": "оқытпаймын", "баймын": "~", "балаша": "бала-шаға"})
TEXT = lib6.auto_text(B, fix=FIX, merge=[("су", "жаңа", "су жаңа")], accent={"кілті", "тегін", "сегізде"})
BEATS = [
 dict(type="triad", at=0.05, until=("қазір", 1), label="су жаңа машинамның", big="КІЛТІ", script="қараңыздар"),
 dict(type="triad", at=("бес", 1), until=("сразу", 1), label="трейдингпен", big="5 ЖЫЛ", script="айналысамын", sfx="stamp"),
 dict(type="chart", at=("алтын", 1), up_at=("көтеріледі", 1), down_at=("түседі", 1), until=("давайте", 1), up="көтеріледі", down="түседі"),
]
CTA = dict(at=("кешкі", 1), label="бүгін кешкі", big="20:00", script="тегін эфир", steps=[dict(text="«Подробнее» батырмасы", at=("подробный", 1)), dict(text="Жабық топқа өтіңіз", at=("жабық", 1))])
lib6.build(HERE, TEXT, BEATS, CTA, DEFOCUS=[("аллаға", 1), ("қазір", 2)])
