#!/usr/bin/env python3
"""j42 — «Инвестиция» (IMG_4025). Sums and percentages cut on the client's request."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "b6")); import lib6
HERE = os.path.dirname(os.path.abspath(__file__)); B = os.path.join(HERE, "build")
FIX = dict({"инстаграмм": "Инстаграм", "тикток": "ТикТок", "подробный": "«подробный»", "телеграмм": "телеграм", "шабық": "жабық"}, **{"қайтармайатыр": "қайтармай_жатыр", "спокояна": "спокойно", "веб": "VIP", "курсы": "курс"})
TEXT = lib6.auto_text(B, fix=FIX, merge=[("ай", "ұлтпаймын", "айтпаймын")], accent={"инвестицияның", "сигналмен", "тегін"})
BEATS = [
 dict(type="strike", at=("инвестицияның", 1), strike_at=("дау", 1), until=("адамдар", 1), big="ИНВЕСТИЦИЯ", script="дау болып жатыр"),
 dict(type="strike", at=("курс", 1), strike_at=("ұлтпаймын", 1), until=("менің", 1), big="КУРС", script="айтпаймын"),
 dict(type="triad", at=("дайын", 1), until=("қазір", 2), label="тек", big="ДАЙЫН", script="сигналмен"),
]
CTA = dict(at=("ол", 3), label="күнделікті", big="СТРИМ", script="тегін сигнал", steps=[dict(text="Аккаунтқа жазылыңыз", at=("жазылып", 1)), dict(text="WhatsApp — жоғарыда", at=("ватсап", 1))])
lib6.build(HERE, TEXT, BEATS, CTA, DEFOCUS=[("сондықтан", 1)], END=dict(s="күнделікті", b="СТРИМ", p="тегін сигнал", go="Жазылыңыз ↑"))
