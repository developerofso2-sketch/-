#!/usr/bin/env python3
"""j36 — «Осы телефон» (ftt1). Money sums cut on the client's request."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "b6")); import lib6
HERE = os.path.dirname(os.path.abspath(__file__)); B = os.path.join(HERE, "build")
FIX = dict({"инстаграмм": "Инстаграм", "тикток": "ТикТок", "подробный": "«подробный»", "телеграмм": "телеграм", "шабық": "жабық"}, **{})
TEXT = lib6.auto_text(B, fix=FIX, merge=[("жап", "жаңа", "жап-жаңа"), ("су", "жаңа", "су жаңа")], accent={"табыс", "трейдингтің", "тегін", "сегізде"})
BEATS = [
 dict(type="triad", at=0.05, until=("мысалы", 1), label="осы", big="ТЕЛЕФОН", script="табыс береді"),
 dict(type="pills", at=("тек", 1), until=("ал", 1), items=[dict(text="Инстаграм", at=("инстаграмм", 1), x=True), dict(text="ТикТок", at=("тикток", 1), x=True)]),
 dict(type="triad", at=("жап", 1), until=("оның", 1), label="дәл қазір", big="ЖАП-ЖАҢА", script="машинамда"),
 dict(type="triad", at=("бес", 1), until=("барлық", 1), label="трейдингпен", big="5 ЖЫЛ", script="айналысамын", sfx="stamp"),
 dict(type="strike", at=("ешқандай", 1), strike_at=("курс", 1), until=("көмектесе", 1), big="КУРС", script="тегін көмек"),
]
CTA = dict(at=("қатысу", 1), label="бүгін кешкі", big="20:00", script="бірге сауда", steps=[dict(text="«Подробнее» батырмасы", at=("подробный", 1)), dict(text="Жабық топқа өтіңіз", at=("жабық", 2))])
lib6.build(HERE, TEXT, BEATS, CTA, DEFOCUS=[("қалай", 1), ("трейдингпен", 1)])
