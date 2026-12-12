#!/usr/bin/env python3
"""j34 — «Тегін» (IMG_4019). Ref r2/r5: moody grade, white word captions with Playfair italic accents, a black-and-white
beat on the provocation (инфоцыгандар), serif+sans typographic pairs, full-screen dark number card, ring to 90–95 %."""
import json, os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "b5")); import lib5

HERE = os.path.dirname(os.path.abspath(__file__)); P = os.path.join(HERE, "hf"); B = os.path.join(HERE, "build")
font_css = lib5.setup(P, B, ["golos", "oswald", "onest", "playfair-i"])
M = {o["label"]: o for o in json.load(open(os.path.join(B, "map.json")))}
EDIT = round(M["G"]["t1"], 3); HOLD = 2.0; DUR = round(EDIT + HOLD, 3)
TEXT = """мен | барлығын | !*тегін* | бергеннен | бастап | көп | !*инфоцыгандардың* | курсы | өтпей | жатыр |
неге? | себебі | қазір | осындай | VIP | каналында | өзім | қаншама | адамға | !*тегін* | көмектесіп | отырмын |
бұл | тегін | сигнал | бергенмен | қатар | !*куратор* | беремін |
қолыңыздағы | оборотпен{2} | күнделікті | менің | сигналыммен | уже | күніне | !*20_мың*{2} | !*50_мың*{2} | !*100_мың*{2} | теңге |
оборотыңызға | қарай | табыс | тауып | кетесіз |
мен өзім | трейдингпен | айналысқаныма | !*5_жыл*{2} | болды | осы | бес жылдық | опытпен | қазір | сигналдарым | !*90–95_%*{4} | плюсте |
және де | сізде | осылай | күнделікті | табыс | тапқыңыз | келсе | «подробный» | батырмасын | басып | форма ~ | сол форманы | толтырып |
аты-жөніңіз{2} | жазып | телефон | нөмірді | жазып | !*телеграм* | топқа | өтіңіз"""
caps, W = lib5.captions(B, TEXT)
def at(word, n=1):
    return [x for x in W if x["w"] == word][n - 1]["s"]
T = dict(free=at("тегін"), bw=at("көп"), strike=at("өтпей"), why=at("неге"), vip=at("вип"), b=M["B"]["t0"], c=M["C"]["t0"],
         plus=at("куратор"), d=M["D"]["t0"], day=at("күніне"), r20=at("жиырма"), r50=at("елу"), r100=at("жүз"), dayout=at("оборотыңызға") - 0.05,
         e=M["E"]["t0"], y5=at("бес"), pct=at("тоқсан"), plus2=at("плюсте"), g=M["G"]["t0"], btn=at("подромный"), tap=at("басып"),
         form=at("форма"), f1=at("аты"), f2=at("телефон"), chat=at("телеграмм"), card=EDIT - 0.25)
CREAM = "#F1D9A0"

def fs(c):
    n = len(c["text"].replace("*", ""))
    return min(88, int(680 / (n * 0.6))) if c["kind"] == "k" else min(66, int(900 / (n * 0.6)))

css = f"""
.cap{{top:1330px}}
.cap .in{{display:inline-block;font:600 66px/1.12 "Golos KZ";color:#fff;letter-spacing:-.02em;text-shadow:0 2px 3px rgba(0,0,0,.5),0 6px 26px rgba(0,0,0,.55)}}
.cap .a{{font:italic 500 1.18em/1 "Playfair KZ";color:{CREAM};letter-spacing:0;text-shadow:0 2px 4px rgba(0,0,0,.7),0 6px 30px rgba(0,0,0,.7)}}
.ty{{position:absolute;left:84px;opacity:0;color:#fff;text-shadow:0 6px 30px rgba(0,0,0,.45)}}
.ty .s{{display:block;font:600 52px/1.1 "Golos KZ";letter-spacing:-.02em}}
.ty .p{{display:block;font:italic 500 190px/0.95 "Playfair KZ";color:{CREAM};letter-spacing:-.01em}}
#t2 .st{{position:absolute;left:-10px;top:56%;height:12px;width:0;background:{CREAM};border-radius:6px}}
#t2 .s{{font-size:64px}}
#why{{position:absolute;left:0;right:0;top:190px;text-align:center;opacity:0;font:italic 500 230px/1 "Playfair KZ";color:#fff;text-shadow:0 8px 40px rgba(0,0,0,.4)}}
#pair{{position:absolute;left:0;right:0;top:160px;text-align:center;opacity:0}}
#pair span{{display:inline-block;vertical-align:middle;font:700 64px "Golos KZ";color:#111;background:#fff;border-radius:22px;padding:16px 34px 22px;box-shadow:0 20px 50px rgba(0,0,0,.35)}}
#pair i{{display:inline-block;vertical-align:middle;font:italic 500 120px/1 "Playfair KZ";color:{CREAM};margin:0 22px;text-shadow:0 6px 24px rgba(0,0,0,.4)}}
#dcard{{position:absolute;inset:0;background:#0D0D0E;opacity:0}}
#dcard .pat{{position:absolute;inset:0;background:radial-gradient(ellipse at 50% 40%,rgba(241,217,160,.10),transparent 60%)}}
#dcard .lab{{position:absolute;left:84px;top:430px;font:italic 500 110px/1 "Playfair KZ";color:{CREAM}}}
#dcard .v{{position:absolute;left:84px;font:300 200px/1 "Oswald KZ";color:#fff;letter-spacing:-.01em;opacity:0}}
#dcard .v b{{font-weight:500}}
#dcard .note{{position:absolute;left:84px;top:1270px;font:500 44px "Golos KZ";color:#9a9a9a}}
#ring{{position:absolute;left:50px;top:40px;width:420px;height:420px;opacity:0;transform-origin:0 0}}
#ring .n{{position:absolute;inset:0;display:flex;flex-direction:column;align-items:center;justify-content:center;color:#fff}}
#ring .n b{{font:500 88px/1 "Oswald KZ";letter-spacing:-.02em}}
#ring .n i{{font:italic 500 56px/1 "Playfair KZ";color:{CREAM};margin-top:4px}}
#cta{{position:absolute;left:50%;top:1530px;width:640px;margin-left:-320px;opacity:0}}
#cta .btn{{position:relative;overflow:hidden;background:rgba(255,255,255,.96);color:#111;border-radius:26px;padding:30px 0 34px;text-align:center;
  font:700 56px "Onest KZ";box-shadow:0 18px 50px rgba(0,0,0,.4)}}
#cta .rip{{position:absolute;left:50%;top:50%;width:160px;height:160px;margin:-80px;border-radius:50%;background:rgba(0,0,0,.14);opacity:0}}
#form{{position:absolute;left:50%;top:1480px;width:720px;margin-left:-360px;opacity:0;background:rgba(20,20,22,.92);border-radius:34px;padding:32px 36px 36px;
  box-shadow:0 30px 80px rgba(0,0,0,.45);border:1px solid rgba(255,255,255,.12)}}
#form .row{{height:88px;border-radius:20px;background:rgba(255,255,255,.08);margin-top:18px;display:flex;align-items:center;padding:0 28px;font:600 42px "Onest KZ";color:#fff}}
#form .row:first-child{{margin-top:0}}
#form .fill{{white-space:nowrap;overflow:hidden;width:0}}
#form .ok{{margin-left:auto;width:50px;height:50px;border-radius:50%;background:{CREAM};display:flex;align-items:center;justify-content:center;opacity:0}}
#chatp{{position:absolute;left:50%;top:1500px;transform:translateX(-50%);opacity:0;display:flex;align-items:center;gap:22px;background:rgba(255,255,255,.96);border-radius:60px;
  padding:20px 46px 22px 22px;box-shadow:0 24px 60px rgba(0,0,0,.4);white-space:nowrap}}
#chatp .ic{{width:86px;height:86px;border-radius:50%;background:#2F9BE0;display:flex;align-items:center;justify-content:center}}
#chatp b{{font:700 50px "Onest KZ";color:#111}}
#end{{position:absolute;inset:0;background:#0D0D0E;opacity:0}}
#end .pat{{position:absolute;inset:0;background:radial-gradient(ellipse at 50% 45%,rgba(241,217,160,.12),transparent 62%)}}
#end .p{{position:absolute;left:0;right:0;top:560px;text-align:center;font:italic 500 260px/1 "Playfair KZ";color:{CREAM}}}
#end .s{{position:absolute;left:0;right:0;top:850px;text-align:center;font:600 72px/1.2 "Golos KZ";color:#fff;letter-spacing:-.02em}}
#end .row{{position:absolute;left:0;right:0;top:1060px;text-align:center;font:500 44px "Golos KZ";color:#9a9a9a}}
#end .go{{position:absolute;left:50%;top:1200px;transform:translateX(-50%);background:#fff;color:#111;border-radius:30px;padding:32px 76px 36px;font:700 56px "Onest KZ";white-space:nowrap}}
"""
PLANE = '<svg viewBox="0 0 24 24" width="{s}" height="{s}"><path d="M3.5 11.4l15.6-6.3c.8-.3 1.5.4 1.3 1.2l-2.7 12.6c-.2.9-1.2 1.2-1.9.7l-4.3-3.2-2.2 2.1c-.3.3-.8.1-.8-.3v-3l7-6.4-8.7 5.4-3.6-1.2c-.8-.3-.8-1.4.3-1.6z" fill="#fff"/></svg>'
CK = lambda c, w: f'<svg viewBox="0 0 24 24" width="{w}" height="{w}"><path d="M5 12.5l4.5 4.5L19 7" fill="none" stroke="{c}" stroke-width="3.4" stroke-linecap="round" stroke-linejoin="round"/></svg>'
RING = f"""<div id="ring"><svg viewBox="0 0 420 420" width="420" height="420"><circle cx="210" cy="210" r="180" fill="rgba(0,0,0,.35)" stroke="rgba(255,255,255,.18)" stroke-width="22"/>
  <circle id="arc" cx="210" cy="210" r="180" fill="none" stroke="{CREAM}" stroke-width="22" stroke-linecap="round" transform="rotate(-90 210 210)"/></svg>
  <div class="n"><b id="pv">0%</b><i>плюсте</i></div></div>"""
layers = f"""
  <div class="layer clip" id="g" data-start="0" data-duration="{DUR}" data-track-index="2">
    <div class="ty" id="t1" style="top:150px"><span class="s">мен барлығын</span><span class="p">тегін</span><span class="s">беремін</span></div>
    <div class="ty" id="t2" style="top:170px"><span class="s" style="position:relative">инфоцыгандардың курсы<span class="st"></span></span><span class="p" style="font-size:118px;white-space:nowrap">өтпей жатыр</span></div>
    <div id="why">Неге?</div>
    <div id="pair"><span>тегін сигнал</span><i>+</i><span>куратор</span></div>
    {RING}
    <div id="cta"><div class="btn">Подробнее<div class="rip"></div></div></div>
    <div id="form"><div class="row"><span class="fill" id="f1">Аты-жөніңіз</span><span class="ok">{CK('#111', 32)}</span></div>
      <div class="row"><span class="fill" id="f2">+7 ••• ••• •• ••</span><span class="ok">{CK('#111', 32)}</span></div></div>
    <div id="chatp"><div class="ic">{PLANE.format(s=50)}</div><b>Телеграм топ</b></div>
  </div>
  <div class="layer clip" id="dc" data-start="0" data-duration="{DUR}" data-track-index="3">
    <div id="dcard"><div class="pat"></div><div class="lab">күніне</div>
      <div class="v" id="v1" style="top:600px"><b>20 000</b> ₸</div><div class="v" id="v2" style="top:820px"><b>50 000</b> ₸</div><div class="v" id="v3" style="top:1040px"><b>100 000</b> ₸</div>
      <div class="note">оборотыңызға қарай</div></div>
  </div>
  <div class="layer clip" id="cl" data-start="0" data-duration="{DUR}" data-track-index="4">
{lib5.cap_html(caps, fs)}
  </div>
  <div class="layer clip" id="en" data-start="0" data-duration="{DUR}" data-track-index="5">
    <div id="end"><div class="pat"></div><div class="p">тегін</div><div class="s">сигнал + куратор</div>
      <div class="row">5 жыл тәжірибе · 90–95 % плюсте</div><div class="go">Подробнее ↓</div></div>
  </div>"""
js = f"""const T = {json.dumps(T)}; const DUR = {DUR}; const EDIT = {EDIT};
tl.set("#cam", {{ transformOrigin: "540px 700px" }}, 0);
const PUNCH = [[0, 1.12], [T.bw, 1.22], [T.why, 1.0], [T.vip, 1.1], [T.c, 1.0], [T.d, 1.12], [T.e, 1.0], [T.pct - 0.1, 1.14], [T.g, 1.0], [T.btn - 0.2, 1.1], [T.chat - 0.2, 1.18]];
PUNCH.forEach(([t, s], i) => {{
  const nx = i + 1 < PUNCH.length ? PUNCH[i + 1][0] : EDIT;
  tl.set("#cam", {{ scale: s }}, t);
  tl.fromTo("#cam", {{ scale: s }}, {{ scale: s + 0.025, duration: nx - t, ease: "none", immediateRender: false }}, t);
}});
// black-and-white beat on the provocation, colour returns on «Неге?»
tl.set("#cam", {{ filter: "grayscale(0) contrast(1)" }}, 0);
tl.set("#cam", {{ filter: "grayscale(1) contrast(1.12)" }}, T.bw);
tl.set("#cam", {{ filter: "grayscale(0) contrast(1)" }}, T.why);
{lib5.caps_js(caps, '(k) => k === "k" ? [{ opacity: 0, y: 14, filter: "blur(6px)" }, { opacity: 1, y: 0, filter: "blur(0px)", duration: 0.26, ease: "power3.out" }] : [{ opacity: 0, y: 10 }, { opacity: 1, y: 0, duration: 0.14, ease: "power3.out" }]')}
// hook pair: sans + serif italic
tl.fromTo("#t1 .s", {{ opacity: 0, y: 16 }}, {{ opacity: 1, y: 0, duration: 0.3, stagger: 1.1, ease: "power3.out" }}, 0.05);
tl.set("#t1", {{ opacity: 1 }}, 0);
tl.fromTo("#t1 .p", {{ opacity: 0, y: 30, filter: "blur(10px)" }}, {{ opacity: 1, y: 0, filter: "blur(0px)", duration: 0.45, ease: "power3.out", immediateRender: false }}, T.free);
tl.to("#t1", {{ opacity: 0, duration: 0.15 }}, T.bw - 0.05);
tl.fromTo("#t2", {{ opacity: 0 }}, {{ opacity: 1, duration: 0.2 }}, T.bw);
tl.fromTo("#t2 .p", {{ opacity: 0, y: 24 }}, {{ opacity: 1, y: 0, duration: 0.35, ease: "power3.out", immediateRender: false }}, T.strike);
tl.to("#t2 .st", {{ width: "104%", duration: 0.35, ease: "power3.inOut" }}, T.strike - 0.1);
tl.to("#t2", {{ opacity: 0, duration: 0.15 }}, T.why - 0.05);
tl.fromTo("#why", {{ opacity: 0, scale: 1.15, filter: "blur(10px)" }}, {{ opacity: 1, scale: 1, filter: "blur(0px)", duration: 0.35, ease: "power3.out" }}, T.why);
tl.to("#why", {{ opacity: 0, y: -20, duration: 0.2 }}, T.why + 1.0);
// free signal + curator (over the real phone)
tl.fromTo("#pair span:first-child", {{ opacity: 0, x: -40 }}, {{ opacity: 1, x: 0, duration: 0.3, ease: "power3.out" }}, T.c + 0.3);
tl.set("#pair", {{ opacity: 1 }}, T.c + 0.3);
tl.fromTo("#pair i", {{ opacity: 0, scale: 0.4 }}, {{ opacity: 1, scale: 1, duration: 0.3, ease: "back.out(2.4)", immediateRender: false }}, T.plus - 0.2);
tl.fromTo("#pair span:last-child", {{ opacity: 0, x: 40 }}, {{ opacity: 1, x: 0, duration: 0.3, ease: "power3.out", immediateRender: false }}, T.plus);
tl.to("#pair", {{ opacity: 0, y: -20, duration: 0.2 }}, T.d - 0.1);
// full-screen dark number card while she lists the amounts
tl.fromTo("#dcard", {{ opacity: 0 }}, {{ opacity: 1, duration: 0.25, ease: "power2.out" }}, T.day - 0.15);
tl.from("#dcard .lab", {{ opacity: 0, y: 30, duration: 0.35, ease: "power3.out" }}, T.day - 0.05);
[["#v1", T.r20], ["#v2", T.r50], ["#v3", T.r100]].forEach(([id, t]) => {{
  tl.fromTo(id, {{ opacity: 0, y: 40, filter: "blur(8px)" }}, {{ opacity: 1, y: 0, filter: "blur(0px)", duration: 0.28, ease: "power3.out", immediateRender: false }}, t);
}});
tl.from("#dcard .note", {{ opacity: 0, duration: 0.3 }}, T.r100 + 0.35);
tl.to("#dcard", {{ opacity: 0, duration: 0.25 }}, T.dayout);
// 5 years -> ring to 95
tl.fromTo("#ring", {{ opacity: 0, scale: 0.75 }}, {{ opacity: 1, scale: 0.85, duration: 0.35, ease: "power3.out" }}, T.pct - 0.25);
tl.set("#arc", {{ strokeDasharray: 1131, strokeDashoffset: 1131 }}, 0);
const pc = {{ v: 0 }};
tl.fromTo(pc, {{ v: 0 }}, {{ v: 95, duration: 1.0, ease: "power2.out", immediateRender: false,
  onUpdate: () => {{ document.getElementById("pv").textContent = (pc.v < 90 ? Math.round(pc.v) : "90–" + Math.round(pc.v)) + "%"; }} }}, T.pct);
tl.set("#pv", {{ textContent: "0%" }}, 0);
tl.to("#arc", {{ strokeDashoffset: 1131 * 0.05, duration: 1.0, ease: "power2.out" }}, T.pct);
tl.to("#ring", {{ opacity: 0, y: -20, duration: 0.25 }}, T.g - 0.1);
// CTA
tl.fromTo("#cta", {{ opacity: 0, y: 60 }}, {{ opacity: 1, y: 0, duration: 0.3, ease: "power3.out" }}, T.btn);
tl.fromTo("#cta .btn", {{ scale: 1 }}, {{ scale: 0.94, duration: 0.09, yoyo: true, repeat: 1, immediateRender: false }}, T.tap);
tl.fromTo("#cta .rip", {{ opacity: 1, scale: 0.2 }}, {{ opacity: 0, scale: 4.5, duration: 0.5, ease: "power2.out", immediateRender: false }}, T.tap);
tl.to("#cta", {{ opacity: 0, y: 30, duration: 0.2 }}, T.form - 0.1);
tl.fromTo("#form", {{ opacity: 0, y: 60 }}, {{ opacity: 1, y: 0, duration: 0.3, ease: "power3.out" }}, T.form);
tl.fromTo("#f1", {{ width: 0 }}, {{ width: 330, duration: 0.5, ease: "steps(11)", immediateRender: false }}, T.f1);
tl.fromTo("#form .row:nth-child(1) .ok", {{ opacity: 0, scale: 0 }}, {{ opacity: 1, scale: 1, duration: 0.2, ease: "back.out(3)", immediateRender: false }}, T.f1 + 0.55);
tl.fromTo("#f2", {{ width: 0 }}, {{ width: 420, duration: 0.6, ease: "steps(16)", immediateRender: false }}, T.f2);
tl.fromTo("#form .row:nth-child(2) .ok", {{ opacity: 0, scale: 0 }}, {{ opacity: 1, scale: 1, duration: 0.2, ease: "back.out(3)", immediateRender: false }}, T.f2 + 0.65);
tl.to("#form", {{ opacity: 0, y: 30, duration: 0.2 }}, T.chat - 0.1);
tl.fromTo("#chatp", {{ opacity: 0, y: 50, scale: 0.92 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.35, ease: "back.out(1.8)" }}, T.chat);
// end
tl.fromTo("#end", {{ opacity: 0 }}, {{ opacity: 1, duration: 0.4, ease: "power2.out", immediateRender: false }}, T.card);
tl.from("#end .p", {{ opacity: 0, y: 40, filter: "blur(10px)", duration: 0.55, ease: "power3.out" }}, T.card + 0.2);
tl.from("#end .s", {{ opacity: 0, y: 30, duration: 0.4, ease: "power3.out" }}, T.card + 0.45);
tl.from("#end .row", {{ opacity: 0, duration: 0.4 }}, T.card + 0.6);
tl.from("#end .go", {{ opacity: 0, y: 30, duration: 0.4, ease: "power3.out" }}, T.card + 0.7);
tl.fromTo("#end .p", {{ scale: 1 }}, {{ scale: 1.05, duration: DUR - T.card - 0.75, ease: "sine.inOut", immediateRender: false }}, T.card + 0.75);
"""
html = lib5.page("j34", DUR, EDIT, font_css, css, "", layers, js)
open(os.path.join(P, "index.html"), "w", encoding="utf-8").write(html)
open(os.path.join(P, "meta.json"), "w").write('{"name":"j34"}')
EV = [(0.05, "whoosh", 0.35, "hook type", 0.4), (T["free"], "pop", 0.5, "тегін"), (T["bw"], "stamp", 0.5, "black & white"),
      (T["strike"] - 0.1, "slap", 0.5, "course struck"), (T["why"], "drop2", 0.45, "Неге?"), (T["c"] + 0.3, "pop2", 0.45, "free signal"),
      (T["plus"], "pop3", 0.5, "+ куратор"), (T["day"] - 0.15, "whoosh", 0.5, "number card", 0.4), (T["r20"], "coin", 0.45, "20 000"),
      (T["r50"], "k1", 0.45, "50 000"), (T["r100"], "cash", 0.5, "100 000"), (T["dayout"], "sw", 0.35, "card out"),
      (T["pct"], "riser", 0.3, "ring fills", 1.0), (T["pct"] + 1.0, "t1", 0.6, "95"), (T["btn"], "pop4", 0.45, "button"), (T["tap"], "tap", 0.65, "tap"),
      (T["f1"] + 0.55, "t2", 0.55, "name ok"), (T["f2"] + 0.65, "t3", 0.55, "phone ok"), (T["chat"], "notif", 0.5, "chat pill"),
      (T["card"], "whoosh", 0.5, "end card", 0.45)]
lib5.write_sfx(B, EV)
json.dump({"T": T, "dur": DUR, "caps": caps}, open(os.path.join(B, "timing.json"), "w"), ensure_ascii=False, indent=1)
print("dur", DUR, "caps", len(caps))
