#!/usr/bin/env python3
"""j38 — «Су жаңа салон» (ftt3). The «50 теңге болса бастап кете аласыз» line cut on the client's request."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "b6")); import lib6
HERE = os.path.dirname(os.path.abspath(__file__)); B = os.path.join(HERE, "build")
FIX = dict({"инстаграмм": "Инстаграм", "тикток": "ТикТок", "подробный": "«подробный»", "телеграмм": "телеграм", "шабық": "жабық"}, **{"көрселік": "көтереді"})
TEXT = lib6.auto_text(B, fix=FIX, merge=[("су", "жаңа", "су жаңа")], accent={"кредитсіз", "тегін", "сегізде"})
BEATS = [
 dict(type="triad", at=0.05, until=("қазір", 1), label="су жаңа", big="САЛОН", script="машинамның"),
 dict(type="triad", at=("ешқандай", 1), until=("оны", 1), label="ешқандай", big="КРЕДИТСІЗ", script="шүкір", sfx="stamp"),
 dict(type="chart", at=("алтын", 1), up_at=("көрселік", 1), down_at=("түседі", 1), until=("давайте", 1), up="көтеріледі", down="түседі"),
]
CTA = dict(at=("давайте", 1), label="бүгін кешкі", big="20:00", script="тікелей эфир", steps=[dict(text="«Подробнее» батырмасы", at=("подробный", 1)), dict(text="Жабық топқа өтіңіз", at=("жабық", 1))])
lib6.build(HERE, TEXT, BEATS, CTA, DEFOCUS=[("мысалы", 1)])
