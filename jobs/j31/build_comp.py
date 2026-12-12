#!/usr/bin/env python3
"""j31 — «3 қадам» (IMG_4014). Ref r3/r4: editorial step cards. Static single shot -> the rhythm comes from
punch-ins on sentence turns and full-screen white step cards (#1 button, #2 form, #3 chat) while the voice runs on.
Captions: 1–3 words, white over her, ink on the cards."""
import json, os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "b5")); import lib5

HERE = os.path.dirname(os.path.abspath(__file__)); P = os.path.join(HERE, "hf"); B = os.path.join(HERE, "build")
font_css = lib5.setup(P, B, ["golos", "oswald", "onest"])
EDIT = 16.8; HOLD = 1.9; DUR = round(EDIT + HOLD, 3)
TEXT = """кешкі сағат | !*сегізде* | бірге отырып | сауда жасайтын | боламыз |
ол үшін | «подробный» | батырмасын | басып | сізге | форма шығады |
ол формаға | аты-жөніңізді{2} | және де | телефон | нөміріңізді | толтыру | арқылы |
!*телеграм* | чатқа өтесіз | сол жерде | мен | сілтемесін | жіберем |
алдын ала | кешкі сағат | !*сегізде* | бірге отырып | сауда жасайтын | боламыз"""
caps, W = lib5.captions(B, TEXT)
w = {f"{x['w']}@{i}": x for i, x in enumerate(W)}
def at(word, n=1):
    k = [x for x in W if x["w"] == word]; return k[n - 1]["s"]
T = dict(c1=at("ол"), tap=at("басып"), back1=at("сізге"), c2=at("ол", 2), f1=at("аты"), f2=at("телефон"), c3=at("телеграмм"),
         back3=at("сол"), link=at("сілтемесін"), fin=at("алдын"), t20=at("сегізде", 2), card=EDIT - 0.25)
# caption colour flips to ink while a white card is on screen
INK = [(T["c1"], T["back1"]), (T["c2"], T["back3"])]

def fs(c):
    n = len(c["text"].replace("*", ""))
    return min(118, int(880 / (n * 0.6))) if c["kind"] == "k" else min(74, int(900 / (n * 0.6)))

css = """
.cap{top:1270px}
.cap .in{display:inline-block;font:700 74px/1.1 "Golos KZ";color:#fff;letter-spacing:-.01em;text-shadow:0 4px 18px rgba(0,0,0,.45)}
.cap.k .in{font:600 118px/1 "Oswald KZ";letter-spacing:.01em;text-transform:uppercase}
.cap .a{color:#7FB2FF}
.cap.k .a{color:#fff;background:#2F6BFF;padding:4px 22px 8px;border-radius:14px;text-shadow:none;box-shadow:0 14px 40px rgba(47,107,255,.35)}
#cl.ink .cap .in{color:#111;text-shadow:none}
#cl.ink .cap .a{color:#2F6BFF}
#cl.ink .cap.k .a{color:#fff;background:#2F6BFF;box-shadow:none}
#top{position:absolute;left:84px;top:150px;opacity:0}
#top small{display:block;font:500 40px/1 "Golos KZ";color:#fff;letter-spacing:.02em;text-shadow:0 3px 14px rgba(0,0,0,.4)}
#top b{display:block;font:500 210px/1 "Oswald KZ";color:#fff;letter-spacing:-.01em;margin-top:6px;text-shadow:0 8px 40px rgba(0,0,0,.3)}
.card{position:absolute;inset:0;background:#F4F4F1;opacity:0;overflow:hidden}
.card .grid{position:absolute;inset:-2px;background-image:linear-gradient(rgba(0,0,0,.05) 1px,transparent 1px),linear-gradient(90deg,rgba(0,0,0,.05) 1px,transparent 1px);
  background-size:90px 90px}
.pill{position:absolute;left:84px;top:200px;display:flex;align-items:center;gap:22px}
.pill i{font:normal 700 40px/1 "Onest KZ";color:#fff;background:#2F6BFF;border-radius:40px;padding:14px 26px 16px}
.pill span{font:500 40px/1 "Golos KZ";color:#666}
.h{position:absolute;left:84px;top:300px;font:500 112px/1.02 "Golos KZ";color:#111;letter-spacing:-.035em}
.h em{font-style:normal;color:#2F6BFF}
.ui{position:absolute;left:50%;top:760px;transform:translateX(-50%)}
#btn{width:720px;background:#111;color:#fff;border-radius:34px;padding:44px 0 48px;text-align:center;font:700 66px "Onest KZ";position:relative;overflow:hidden;
  box-shadow:0 30px 70px rgba(0,0,0,.18)}
#btn .rip{position:absolute;left:50%;top:50%;width:200px;height:200px;margin:-100px;border-radius:50%;background:rgba(255,255,255,.28);opacity:0}
#hand{position:absolute;left:470px;top:880px;width:150px;opacity:0}
#form{width:800px;background:#fff;border-radius:40px;padding:46px 46px 50px;box-shadow:0 30px 80px rgba(0,0,0,.12)}
#form label{display:block;font:600 34px "Golos KZ";color:#888;margin:30px 0 14px 6px}
#form label:first-child{margin-top:0}
#form .row{height:100px;border-radius:22px;background:#F1F2F4;display:flex;align-items:center;padding:0 30px;font:600 46px "Onest KZ";color:#111}
#form .fill{white-space:nowrap;overflow:hidden;width:0}
#form .car{width:4px;height:52px;background:#2F6BFF;margin-left:4px;opacity:0}
#form .ok{margin-left:auto;width:58px;height:58px;border-radius:50%;background:#22C55E;display:flex;align-items:center;justify-content:center;opacity:0}
#chat{width:820px}
#chat .head{display:flex;align-items:center;gap:30px;background:#fff;border-radius:40px;padding:34px 40px;box-shadow:0 30px 80px rgba(0,0,0,.12)}
#chat .av{width:130px;height:130px;border-radius:50%;background:#2F9BE0;display:flex;align-items:center;justify-content:center;flex:none}
#chat .t b{display:block;font:700 54px "Onest KZ";color:#111}
#chat .t span{font:500 38px "Golos KZ";color:#22A04B}
#chat .msg{margin:36px 0 0 0;display:inline-block;background:#fff;border-radius:34px 34px 34px 10px;padding:28px 36px;font:600 44px "Golos KZ";color:#111;
  box-shadow:0 20px 50px rgba(0,0,0,.1);opacity:0}
#chat .msg u{color:#2F6BFF;text-decoration:none}
#bub{position:absolute;left:90px;top:220px;opacity:0;display:flex;align-items:center;gap:22px;background:rgba(255,255,255,.95);border-radius:36px;
  padding:24px 34px 26px 24px;box-shadow:0 24px 60px rgba(0,0,0,.25)}
#bub .ic{width:84px;height:84px;border-radius:50%;background:#2F9BE0;display:flex;align-items:center;justify-content:center}
#bub b{display:block;font:700 40px "Onest KZ";color:#111}
#bub span{font:500 34px "Golos KZ";color:#2F6BFF}
#end{position:absolute;inset:0;background:#F4F4F1;opacity:0}
#end .grid{position:absolute;inset:-2px;background-image:linear-gradient(rgba(0,0,0,.05) 1px,transparent 1px),linear-gradient(90deg,rgba(0,0,0,.05) 1px,transparent 1px);background-size:90px 90px}
#end .k{position:absolute;left:84px;top:430px;font:500 44px "Golos KZ";color:#666}
#end .big{position:absolute;left:72px;top:490px;font:500 330px/1 "Oswald KZ";color:#111;letter-spacing:-.02em}
#end .sub{position:absolute;left:84px;top:860px;font:500 92px/1.05 "Golos KZ";color:#111;letter-spacing:-.03em}
#end .sub em{font-style:normal;color:#2F6BFF}
#end .go{position:absolute;left:84px;top:1180px;background:#111;color:#fff;border-radius:30px;padding:34px 70px 38px;font:700 58px "Onest KZ";overflow:hidden}
#end .go .sh{position:absolute;top:-20%;bottom:-20%;width:120px;left:-160px;background:linear-gradient(90deg,transparent,rgba(255,255,255,.35),transparent);transform:skewX(-20deg)}
#end .steps{position:absolute;left:84px;top:1400px;font:500 40px/1.6 "Golos KZ";color:#666}
"""
PLANE = '<svg viewBox="0 0 24 24" width="{s}" height="{s}"><path d="M3.5 11.4l15.6-6.3c.8-.3 1.5.4 1.3 1.2l-2.7 12.6c-.2.9-1.2 1.2-1.9.7l-4.3-3.2-2.2 2.1c-.3.3-.8.1-.8-.3v-3l7-6.4-8.7 5.4-3.6-1.2c-.8-.3-.8-1.4.3-1.6z" fill="#fff"/></svg>'
CHECK = '<svg viewBox="0 0 24 24" width="36" height="36"><path d="M5 12.5l4.5 4.5L19 7" fill="none" stroke="#fff" stroke-width="3.4" stroke-linecap="round" stroke-linejoin="round"/></svg>'
HAND = ('<svg id="hand" viewBox="0 0 64 80"><path d="M24 6c3 0 5 2 5 5v22l3-1c3-1 6 1 6 4l1-1c3-1 6 1 6 4l1 0c3-1 6 1 6 4v17c0 10-8 17-18 17h-4c-7 0-12-4-15-10L7 49c-1-3 0-5 3-6 2-1 4 0 6 2l3 5V11c0-3 2-5 5-5z" '
        'fill="#fff" stroke="#111" stroke-width="3" stroke-linejoin="round"/></svg>')
layers = f"""
  <div class="layer clip" id="g" data-start="0" data-duration="{DUR}" data-track-index="2">
    <div id="top"><small>бүгін кешкі</small><b>20:00</b></div>
    <div id="bub"><div class="ic">{PLANE.format(s=46)}</div><div><b>Жабық чат</b><span>сілтеме жіберілді</span></div></div>
    <div class="card" id="k1"><div class="grid"></div>
      <div class="pill"><i>#1</i><span>қадам</span></div><div class="h">Батырманы<br><em>басыңыз</em></div>
      <div class="ui"><div id="btn">Подробнее<div class="rip"></div></div></div>{HAND}</div>
    <div class="card" id="k2"><div class="grid"></div>
      <div class="pill"><i>#2</i><span>қадам</span></div><div class="h">Форманы<br><em>толтырыңыз</em></div>
      <div class="ui"><div id="form"><label>Аты-жөні</label><div class="row"><span class="fill" id="f1">Сіздің атыңыз</span><span class="car" id="car1"></span><span class="ok" id="ok1">{CHECK}</span></div>
        <label>Телефон</label><div class="row"><span class="fill" id="f2">+7 ••• ••• •• ••</span><span class="car" id="car2"></span><span class="ok" id="ok2">{CHECK}</span></div></div></div></div>
    <div class="card" id="k3"><div class="grid"></div>
      <div class="pill"><i>#3</i><span>қадам</span></div><div class="h">Чатқа<br><em>өтіңіз</em></div>
      <div class="ui"><div id="chat"><div class="head"><div class="av">{PLANE.format(s=70)}</div><div class="t"><b>Жабық чат</b><span>● онлайн</span></div></div>
        <div class="msg" id="m1">Сағат <u>20:00</u> — бірге сауда</div></div></div></div>
  </div>
  <div class="layer clip" id="cl" data-start="0" data-duration="{DUR}" data-track-index="3">
{lib5.cap_html(caps, fs)}
  </div>
  <div class="layer clip" id="en" data-start="0" data-duration="{DUR}" data-track-index="4">
    <div id="end"><div class="grid"></div><div class="k">бүгін кешкі</div><div class="big">20:00</div>
      <div class="sub">бірге<br><em>сауда жасаймыз</em></div><div class="go">Подробнее ↓<div class="sh"></div></div>
      <div class="steps">батырма → форма → чат</div></div>
  </div>"""
js = f"""const T = {json.dumps(T)}; const DUR = {DUR};
// camera: hard punch on the sentence turns (1.0 <-> 1.12), a slow drift between them
const PUNCH = [[0, 1.12], [T.back1, 1.0], [T.back3, 1.12], [T.fin, 1.0], [T.t20, 1.14]];
PUNCH.forEach(([t, s], i) => {{
  const nx = i + 1 < PUNCH.length ? PUNCH[i + 1][0] : {EDIT};
  tl.set("#cam", {{ scale: s }}, t);
  tl.fromTo("#cam", {{ scale: s }}, {{ scale: s + 0.025, duration: nx - t, ease: "none", immediateRender: false }}, t);
}});
{lib5.caps_js(caps, '(k) => k === "k" ? [{ opacity: 0, y: 30, scale: 0.9 }, { opacity: 1, y: 0, scale: 1, duration: 0.24, ease: "back.out(1.6)" }] : [{ opacity: 0, y: 16 }, { opacity: 1, y: 0, duration: 0.16, ease: "power3.out" }]')}
tl.set("#cl", {{ attr: {{ class: "layer clip" }} }}, 0);
{json.dumps(INK)}.forEach(([a, b]) => {{ tl.set("#cl", {{ attr: {{ class: "layer clip ink" }} }}, a); tl.set("#cl", {{ attr: {{ class: "layer clip" }} }}, b); }});
// hook label
tl.fromTo("#top", {{ opacity: 0, y: -20 }}, {{ opacity: 1, y: 0, duration: 0.35, ease: "power3.out" }}, 0.05);
tl.fromTo("#top b", {{ letterSpacing: "0.06em" }}, {{ letterSpacing: "-0.01em", duration: 0.8, ease: "power3.out", immediateRender: false }}, 0.05);
tl.to("#top", {{ opacity: 0, y: -20, duration: 0.2 }}, T.c1 - 0.2);
// cards: slide up in, cut out
function card(id, a, b) {{
  tl.fromTo(id, {{ opacity: 1, yPercent: 100 }}, {{ yPercent: 0, duration: 0.42, ease: "expo.out", immediateRender: false }}, a);
  tl.from(id + " .pill", {{ x: -40, opacity: 0, duration: 0.3, ease: "power3.out" }}, a + 0.15);
  tl.from(id + " .h", {{ y: 40, opacity: 0, duration: 0.4, ease: "power3.out" }}, a + 0.2);
  tl.from(id + " .ui", {{ y: 80, opacity: 0, duration: 0.45, ease: "power3.out" }}, a + 0.28);
  tl.to(id, {{ yPercent: -100, duration: 0.36, ease: "expo.in" }}, b - 0.36);
  tl.set(id, {{ opacity: 0 }}, b);
}}
tl.set(".card", {{ opacity: 0 }}, 0);
card("#k1", T.c1, T.back1); card("#k2", T.c2, T.c3); card("#k3", T.c3, T.back3);
// #1 tap
tl.fromTo("#hand", {{ opacity: 0, x: 120, y: 160 }}, {{ opacity: 1, x: 0, y: 0, duration: 0.45, ease: "power3.out", immediateRender: false }}, T.c1 + 0.55);
tl.to("#hand", {{ scale: 0.9, duration: 0.08, yoyo: true, repeat: 1, transformOrigin: "30% 10%" }}, T.tap);
tl.fromTo("#btn", {{ scale: 1 }}, {{ scale: 0.95, duration: 0.08, yoyo: true, repeat: 1, immediateRender: false }}, T.tap);
tl.fromTo("#btn .rip", {{ opacity: 1, scale: 0.2 }}, {{ opacity: 0, scale: 5, duration: 0.55, ease: "power2.out", immediateRender: false }}, T.tap);
// #2 form typing
tl.set("#car1", {{ opacity: 1 }}, T.c2 + 0.5); tl.fromTo("#f1", {{ width: 0 }}, {{ width: 380, duration: 0.7, ease: "steps(13)", immediateRender: false }}, T.f1);
tl.fromTo("#ok1", {{ opacity: 0, scale: 0 }}, {{ opacity: 1, scale: 1, duration: 0.25, ease: "back.out(3)", immediateRender: false }}, T.f1 + 0.75);
tl.set("#car1", {{ opacity: 0 }}, T.f1 + 0.75); tl.set("#car2", {{ opacity: 1 }}, T.f1 + 0.8);
tl.fromTo("#f2", {{ width: 0 }}, {{ width: 420, duration: 0.8, ease: "steps(16)", immediateRender: false }}, T.f2);
tl.fromTo("#ok2", {{ opacity: 0, scale: 0 }}, {{ opacity: 1, scale: 1, duration: 0.25, ease: "back.out(3)", immediateRender: false }}, T.f2 + 0.85);
tl.set("#car2", {{ opacity: 0 }}, T.f2 + 0.85);
// #3 chat message
tl.fromTo("#m1", {{ opacity: 0, y: 30, scale: 0.9 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.3, ease: "back.out(2)", immediateRender: false }}, T.c3 + 0.8);
// link bubble over her
tl.fromTo("#bub", {{ opacity: 0, y: -30, scale: 0.94 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.35, ease: "back.out(1.8)", immediateRender: false }}, T.link);
tl.to("#bub", {{ opacity: 0, y: -20, duration: 0.2 }}, T.fin - 0.05);
// payoff 20:00 returns
tl.fromTo("#top", {{ opacity: 0, y: -20 }}, {{ opacity: 1, y: 0, duration: 0.35, ease: "power3.out", immediateRender: false }}, T.t20 - 0.1);
// end card
tl.fromTo("#end", {{ opacity: 0, clipPath: "inset(100% 0 0 0)" }}, {{ opacity: 1, clipPath: "inset(0% 0 0 0)", duration: 0.55, ease: "expo.inOut", immediateRender: false }}, T.card);
tl.from("#end .k", {{ y: 20, opacity: 0, duration: 0.3 }}, T.card + 0.3);
tl.from("#end .big", {{ y: 60, opacity: 0, duration: 0.5, ease: "power3.out" }}, T.card + 0.3);
tl.from("#end .sub", {{ y: 40, opacity: 0, duration: 0.45, ease: "power3.out" }}, T.card + 0.45);
tl.from("#end .go", {{ y: 30, opacity: 0, duration: 0.4, ease: "power3.out" }}, T.card + 0.6);
tl.from("#end .steps", {{ opacity: 0, duration: 0.4 }}, T.card + 0.8);
tl.fromTo("#end .big", {{ scale: 1 }}, {{ scale: 1.04, transformOrigin: "0% 50%", duration: DUR - T.card - 0.8, ease: "sine.inOut", immediateRender: false }}, T.card + 0.8);
tl.fromTo("#end .go .sh", {{ x: 0 }}, {{ x: 900, duration: 0.9, ease: "power2.inOut", immediateRender: false }}, T.card + 1.0);
"""
html = lib5.page("j31", DUR, EDIT, font_css, css, "", layers, js)
open(os.path.join(P, "index.html"), "w", encoding="utf-8").write(html)
open(os.path.join(P, "meta.json"), "w").write('{"name":"j31"}')
EV = [(0.05, "whoosh", 0.35, "20:00 in", 0.4), (T["c1"], "whoosh", 0.5, "card #1 up", 0.35), (T["c1"] + 0.15, "pop2", 0.6, "pill #1"),
      (T["tap"], "tap", 0.65, "button tap"), (T["back1"] - 0.36, "sw", 0.35, "card out"), (T["c2"], "whoosh", 0.5, "card #2 up", 0.35),
      (T["c2"] + 0.15, "pop4", 0.6, "pill #2"), (T["f1"] + 0.75, "t1", 0.65, "name ok"), (T["f2"] + 0.85, "t2", 0.65, "phone ok"),
      (T["c3"], "whoosh", 0.5, "card #3 up", 0.35), (T["c3"] + 0.15, "pop3", 0.6, "pill #3"), (T["c3"] + 0.8, "notif", 0.45, "chat message"),
      (T["link"], "drop2", 0.45, "link bubble"), (T["t20"] - 0.1, "pop", 0.45, "20:00 returns"), (T["card"], "whoosh", 0.5, "end card", 0.45),
      (T["card"] + 1.0, "glass", 0.35, "button shine")]
lib5.write_sfx(B, EV)
json.dump({"T": T, "dur": DUR, "caps": caps}, open(os.path.join(B, "timing.json"), "w"), ensure_ascii=False, indent=1)
print("dur", DUR, "caps", len(caps))
