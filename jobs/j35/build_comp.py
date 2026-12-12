#!/usr/bin/env python3
"""j35 — best-of from all four sources. Ref r1: typographic triads (tiny sans label / huge condensed word / Playfair italic
accent) in the free space above her, small letter-spaced captions, numbered CTA #1–#3, cherry-red end card.
Every triad word is one she says in that beat."""
import json, os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "b5")); import lib5

HERE = os.path.dirname(os.path.abspath(__file__)); P = os.path.join(HERE, "hf"); B = os.path.join(HERE, "build")
font_css = lib5.setup(P, B, ["golos", "oswald", "onest", "playfair-i"])
M = {o["label"]: o for o in json.load(open(os.path.join(B, "map.json")))}
EDIT = round(M["E"]["t1"], 3); HOLD = 2.0; DUR = round(EDIT + HOLD, 3)
TEXT = """мен өзім | трейдингпен | айналысқаныма | бес жыл | болды | осы | бес жылдық | опытпен | қазір | сигналдарым | тоқсан, | тоқсан бес | пайыз | плюсте |
сигнал канал | деген | менде | осындай | сигнал бар | яғни | алтынның | қозғалысы | қай жерден | көтеріледі | қай жерден | түседі |
ешқандай да | курсқа | ақша | төлемей-ақ{2} | 1200{3} адам | қазір | менің | сигналдарымды | қолдану арқылы | күніне | 50_мың{2} | 100_мың{2} | табыс | тауып отыр |
ешқандай да | курс | оқытпаймын | оны | сенбесең | давай | бір | кешкі сағат | сегізде | бірге отырып | сауда | жасайық |
ол үшін | «подробный» | батырмасын | басып | сізге | форма | шығады | ол формаға | аты-жөніңізді{2} | және де | телефон | нөміріңізді | толтыру | арқылы |
телеграм | чатқа | өтесіз"""
caps, W = lib5.captions(B, TEXT)
def at(word, n=1):
    return [x for x in W if x["w"] == word][n - 1]["s"]
# triads: (start, end, small, big, script)  — all words from the line being spoken
TR = [
    (0.05, at("тоқсан") - 0.1, "трейдингте", "5 ЖЫЛ", "опыт"),
    (at("тоқсан"), M["B"]["t0"] - 0.05, "сигналдарым", "90–95%", "плюсте"),
    (at("алтынның"), at("қай", 2) - 0.05, "алтынның қозғалысы", "КӨТЕРІЛЕДІ", "қай жерден"),
    (at("қай", 2), M["C"]["t0"] - 0.05, "алтынның қозғалысы", "ТҮСЕДІ", "қай жерден"),
    (at("курсқа"), at("елу") - 0.1, "курсқа ақша төлемей-ақ", "1200", "адам"),
    (at("елу"), M["D"]["t0"] - 0.05, "күніне", "50–100 МЫҢ", "табыс"),
    (at("кешкі"), M["E"]["t0"] - 0.05, "сенбесең —", "20:00", "бірге сауда"),
]
NUM = [(at("подробный") - 0.25, at("сізге") - 0.05, "#1", "батырма", "«Подробнее»"), (at("сізге"), at("телеграмм") - 0.05, "#2", "форма", "аты-жөні · телефон"),
       (at("телеграмм"), EDIT - 0.3, "#3", "чат", "телеграм")]
T = dict(d=M["D"]["t0"], e=M["E"]["t0"], b=M["B"]["t0"], c=M["C"]["t0"], card=EDIT - 0.25, tap=at("басып"))
RED = "#B3122E"

css = f"""
.cap{{top:1440px}}
.cap .in{{display:inline-block;font:700 46px/1.1 "Golos KZ";color:#fff;letter-spacing:.07em;text-transform:uppercase;
  text-shadow:0 2px 3px rgba(0,0,0,.55),0 5px 20px rgba(0,0,0,.5)}}
.tri{{position:absolute;left:0;right:0;top:80px;text-align:center;opacity:0}}
.tri .s{{display:block;font:700 40px/1 "Golos KZ";color:#fff;letter-spacing:.06em;text-transform:uppercase;text-shadow:0 3px 14px rgba(0,0,0,.45)}}
.tri .b{{display:block;font:700 180px/0.92 "Oswald KZ";color:{RED};letter-spacing:-.015em;margin-top:6px;padding-bottom:.14em;white-space:nowrap}}
.tri .p{{display:block;font:italic 500 80px/1 "Playfair KZ";color:#fff;margin:-62px 0 0 260px;text-shadow:0 4px 20px rgba(0,0,0,.45)}}
.num{{position:absolute;left:0;right:0;top:70px;text-align:center;opacity:0}}
.num .h{{display:block;font:700 96px/1 "Oswald KZ";color:#fff;text-shadow:0 6px 24px rgba(0,0,0,.4)}}
.num .b{{display:block;font:700 160px/0.95 "Oswald KZ";color:{RED};text-transform:uppercase;letter-spacing:-.01em;padding-bottom:.12em}}
.num .p{{display:block;font:italic 500 70px/1 "Playfair KZ";color:#fff;margin-top:6px;text-shadow:0 4px 20px rgba(0,0,0,.45)}}
#tap{{position:absolute;left:50%;top:1560px;width:600px;margin-left:-300px;opacity:0;background:{RED};color:#fff;border-radius:24px;padding:26px 0 30px;
  text-align:center;font:700 52px "Onest KZ";overflow:hidden;box-shadow:0 18px 50px rgba(0,0,0,.35)}}
#tap .rip{{position:absolute;left:50%;top:50%;width:160px;height:160px;margin:-80px;border-radius:50%;background:rgba(255,255,255,.3);opacity:0}}
#end{{position:absolute;inset:0;background:{RED};opacity:0;overflow:hidden}}
#end .s{{position:absolute;left:0;right:0;top:560px;text-align:center;font:700 46px "Golos KZ";color:#fff;letter-spacing:.08em;text-transform:uppercase;opacity:.85}}
#end .b{{position:absolute;left:0;right:0;top:620px;text-align:center;font:700 360px/1 "Oswald KZ";color:#fff;letter-spacing:-.02em}}
#end .p{{position:absolute;left:0;right:0;top:960px;text-align:center;font:italic 500 120px/1 "Playfair KZ";color:#fff;padding-left:240px}}
#end .go{{position:absolute;left:50%;top:1200px;transform:translateX(-50%);background:#fff;color:{RED};border-radius:30px;padding:32px 76px 36px;font:700 58px "Onest KZ";white-space:nowrap}}
#end .ft{{position:absolute;left:0;right:0;top:1420px;text-align:center;font:600 40px "Golos KZ";color:#fff;opacity:.75;letter-spacing:.04em}}
"""
tri_html = "\n".join(f'<div class="tri" id="tr{i}"><span class="s">{s}</span><span class="b" style="font-size:{min(180, int(940 / (len(b) * 0.56)))}px">{b}</span>'
                     f'<span class="p">{p}</span></div>' for i, (a, e, s, b, p) in enumerate(TR))
num_html = "\n".join(f'<div class="num" id="nm{i}"><span class="h">{h}</span><span class="b">{b}</span><span class="p">{p}</span></div>' for i, (a, e, h, b, p) in enumerate(NUM))
layers = f"""
  <div class="layer clip" id="g" data-start="0" data-duration="{DUR}" data-track-index="2">
{tri_html}
{num_html}
    <div id="tap">Подробнее<div class="rip"></div></div>
  </div>
  <div class="layer clip" id="cl" data-start="0" data-duration="{DUR}" data-track-index="3">
{lib5.cap_html(caps)}
  </div>
  <div class="layer clip" id="en" data-start="0" data-duration="{DUR}" data-track-index="4">
    <div id="end"><div class="s">бүгін кешкі</div><div class="b">20:00</div><div class="p">бірге сауда</div><div class="go">Подробнее ↓</div>
      <div class="ft">5 жыл · 90–95 % плюсте · курссыз</div></div>
  </div>"""
js = f"""const T = {json.dumps(T)}; const DUR = {DUR}; const EDIT = {EDIT};
const TR = {json.dumps([[a, e] for a, e, *_ in TR])}; const NUM = {json.dumps([[a, e] for a, e, *_ in NUM])};
tl.set("#cam", {{ transformOrigin: "540px 700px" }}, 0);
const PUNCH = [[0, 1.1], [TR[1][0], 1.2], [T.b, 1.0], [T.c, 1.0], [T.d, 1.3], [TR[6][0] - 0.2, 1.42], [T.e, 1.0], [NUM[1][0], 1.1], [NUM[2][0], 1.18]];
PUNCH.forEach(([t, s], i) => {{
  const nx = i + 1 < PUNCH.length ? PUNCH[i + 1][0] : EDIT;
  tl.set("#cam", {{ scale: s }}, t);
  tl.fromTo("#cam", {{ scale: s }}, {{ scale: s + 0.025, duration: nx - t, ease: "none", immediateRender: false }}, t);
}});
{lib5.caps_js(caps, '(k) => [{ opacity: 0, y: 8 }, { opacity: 1, y: 0, duration: 0.14, ease: "power3.out" }]')}
// triads: small label first, the big word wipes up from a mask, the script lands last
TR.forEach(([a, e], i) => {{
  const id = "#tr" + i;
  tl.set(id, {{ opacity: 1 }}, a);
  tl.fromTo(id + " .s", {{ opacity: 0, y: 12 }}, {{ opacity: 1, y: 0, duration: 0.22, ease: "power3.out", immediateRender: false }}, a);
  tl.fromTo(id + " .b", {{ clipPath: "inset(100% 0 0 0)", y: 40 }}, {{ clipPath: "inset(0% 0 0 0)", y: 0, duration: 0.38, ease: "expo.out", immediateRender: false }}, a + 0.08);
  tl.fromTo(id + " .p", {{ opacity: 0, x: -30, rotate: -4 }}, {{ opacity: 1, x: 0, rotate: 0, duration: 0.35, ease: "power3.out", immediateRender: false }}, a + 0.3);
  tl.to(id, {{ opacity: 0, duration: 0.12 }}, e - 0.12);
}});
NUM.forEach(([a, e], i) => {{
  const id = "#nm" + i;
  tl.set(id, {{ opacity: 1 }}, a);
  tl.fromTo(id + " .h", {{ opacity: 0, scale: 0.6 }}, {{ opacity: 1, scale: 1, duration: 0.3, ease: "back.out(2.2)", immediateRender: false }}, a);
  tl.fromTo(id + " .b", {{ clipPath: "inset(100% 0 0 0)", y: 40 }}, {{ clipPath: "inset(0% 0 0 0)", y: 0, duration: 0.38, ease: "expo.out", immediateRender: false }}, a + 0.1);
  tl.fromTo(id + " .p", {{ opacity: 0, y: 14 }}, {{ opacity: 1, y: 0, duration: 0.3, ease: "power3.out", immediateRender: false }}, a + 0.3);
  tl.to(id, {{ opacity: 0, duration: 0.12 }}, e - 0.12);
}});
tl.fromTo("#tap", {{ opacity: 0, y: 40 }}, {{ opacity: 1, y: 0, duration: 0.3, ease: "power3.out" }}, NUM[0][0] + 0.2);
tl.fromTo("#tap", {{ scale: 1 }}, {{ scale: 0.94, duration: 0.09, yoyo: true, repeat: 1, immediateRender: false }}, T.tap);
tl.fromTo("#tap .rip", {{ opacity: 1, scale: 0.2 }}, {{ opacity: 0, scale: 4.5, duration: 0.5, ease: "power2.out", immediateRender: false }}, T.tap);
tl.to("#tap", {{ opacity: 0, y: 20, duration: 0.2 }}, NUM[0][1] - 0.1);
// end card: red curtain from the bottom
tl.fromTo("#end", {{ opacity: 1, clipPath: "inset(100% 0 0 0)" }}, {{ clipPath: "inset(0% 0 0 0)", duration: 0.5, ease: "expo.inOut", immediateRender: false }}, T.card);
tl.set("#end", {{ opacity: 0 }}, 0);
tl.from("#end .s", {{ opacity: 0, y: 12, duration: 0.3 }}, T.card + 0.3);
tl.from("#end .b", {{ clipPath: "inset(100% 0 0 0)", y: 60, duration: 0.5, ease: "expo.out" }}, T.card + 0.35);
tl.from("#end .p", {{ opacity: 0, x: -30, rotate: -4, duration: 0.4, ease: "power3.out" }}, T.card + 0.6);
tl.from("#end .go", {{ opacity: 0, y: 30, duration: 0.4, ease: "power3.out" }}, T.card + 0.75);
tl.from("#end .ft", {{ opacity: 0, duration: 0.4 }}, T.card + 0.9);
tl.fromTo("#end .b", {{ scale: 1 }}, {{ scale: 1.04, duration: DUR - T.card - 0.9, ease: "sine.inOut", immediateRender: false }}, T.card + 0.9);
"""
html = lib5.page("j35", DUR, EDIT, font_css, css, "", layers, js)
open(os.path.join(P, "index.html"), "w", encoding="utf-8").write(html)
open(os.path.join(P, "meta.json"), "w").write('{"name":"j35"}')
EV = [(TR[0][0] + 0.08, "whoosh", 0.4, "5 ЖЫЛ", 0.35), (TR[1][0] + 0.08, "slap", 0.5, "90–95%"), (TR[2][0] + 0.08, "whoosh", 0.4, "КӨТЕРІЛЕДІ", 0.35),
      (TR[3][0] + 0.08, "blip", 0.45, "ТҮСЕДІ"), (TR[4][0] + 0.08, "stamp", 0.45, "1200"), (TR[5][0] + 0.08, "cash", 0.5, "50–100 мың"),
      (TR[6][0] + 0.08, "whoosh", 0.45, "20:00", 0.35), (NUM[0][0], "pop", 0.55, "#1"), (T["tap"], "tap", 0.65, "tap"), (NUM[1][0], "pop2", 0.55, "#2"),
      (NUM[2][0], "pop4", 0.55, "#3"), (NUM[2][0] + 0.4, "notif", 0.4, "chat"), (T["card"], "whoosh", 0.5, "end card", 0.45),
      (T["b"], "sw", 0.35, "cut to 4016"), (T["d"], "sw", 0.35, "cut to wide")]
lib5.write_sfx(B, EV)
json.dump({"T": T, "dur": DUR, "caps": caps}, open(os.path.join(B, "timing.json"), "w"), ensure_ascii=False, indent=1)
print("dur", DUR, "caps", len(caps))
