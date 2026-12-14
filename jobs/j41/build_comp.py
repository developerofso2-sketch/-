#!/usr/bin/env python3
"""j41 — «5 жыл бұрын» (IMG_4024). The «күніне бес мың теңге» sentence and the income promises cut on the client's request."""
import os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "b6")); import lib6
HERE = os.path.dirname(os.path.abspath(__file__)); B = os.path.join(HERE, "build")
FIX = dict({"инстаграмм": "Инстаграм", "тикток": "ТикТок", "подробный": "«подробный»", "телеграмм": "телеграм", "шабық": "жабық"}, **{"ойлайыңыздаршы": "ойлаңыздаршы", "меймен": "мимен"})
TEXT = lib6.auto_text(B, fix=FIX, merge=[], accent={"торт", "мимен", "тегін", "куратор"})
BEATS = [
 dict(type="triad", at=0.05, until=("түнгі", 1), label="осыдан", big="5 ЖЫЛ", script="бұрын"),
 dict(type="pills", at=("қаншама", 1), until=("оның", 1), items=[dict(text="армандарыма қол жеткіздім", at=("армандарыма", 1)), dict(text="елге бардым", at=("елге", 1)), dict(text="үй алдым", at=("үй", 1)), dict(text="машина алдым", at=("машина", 1))]),
 dict(type="triad", at=("сигнал", 1), until=("және", 1), label="қазір менде", big="СИГНАЛ", script="канал"),
]
CTA = dict(at=("табыс", 1), label="күнделікті", big="СТРИМ", script="тегін сигнал", steps=[dict(text="Аккаунтқа жазылыңыз", at=("жазылып", 1)), dict(text="WhatsApp — жоғарыда", at=("ватсап", 1))])
lib6.build(HERE, TEXT, BEATS, CTA, DEFOCUS=[("қазір", 1), ("бұндай", 1)], END=dict(s="күнделікті", b="СТРИМ", p="тегін сигнал", go="Жазылыңыз ↑"))
