#!/usr/bin/env python3
"""j33 — «Сигнал каналы деген не?» (IMG_4016). Ref r4/r5 editorial explainer: question hook in big thin type, real phone
proof alternating with full-screen schematic cards (gold up/down, signal post with TP1/TP2 ticks), then her own
numbers beside her and the CTA. Palette: ink on warm white, gold accent (алтын), green ✓, red ▼. No invented prices."""
import json, os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "b5")); import lib5

HERE = os.path.dirname(os.path.abspath(__file__)); P = os.path.join(HERE, "hf"); B = os.path.join(HERE, "build")
font_css = lib5.setup(P, B, ["golos", "oswald", "onest"])
M = {o["label"]: o for o in json.load(open(os.path.join(B, "map.json")))}
EDIT = round(M["E"]["t1"], 3); HOLD = 2.0; DUR = round(EDIT + HOLD, 3)
TEXT = """сигнал каналы | деген не? | деп сұрап | жатады | көбісі |
сигнал канал | деген | менде | осындай | сигнал бар | яғни | !*алтынның* | қозғалысы | қай жерден | !*көтеріледі* | қай жерден | !*түседі* |
нақты саны | мен сізге | жазып | жіберемін |
және де | бірінші | !*тейкке* | жетті | екінші | !*тейкке* | жетті | оның | барлығын | қай кезде | жабасыздар | қай кезде | ашасыздар |
мен өзім | айтып | отырамын |
тура осы | қолыңыздағы | !*$100*{2} | !*$200*{3} | !*$1000*{2} | оборотпен | сіз | уже | күніне | !*20_мың*{2} | !*50_мың*{2} | !*100_мың*{2} |
табыс | тауып | кете аласыз |
ол үшін | давайте | кешкі сағат | !*сегізде* | бірге отырып | сауда | жасайық | қатысу үшін | «подробный» | батырмасын | басып | форма ~ |
сол формаға | атыңызды | жазып | телефон | нөміріңізді | жазып | !*телеграм* | каналға | өтіңіз"""
caps, W = lib5.captions(B, TEXT)
def at(word, n=1):
    return [x for x in W if x["w"] == word][n - 1]["s"]
T = dict(q=0.0, qout=at("сигнал", 2) - 0.05, up=at("көтеріледі"), down=at("түседі"), c1=at("яғни"), c1out=at("нақты") - 0.02,
         c2=at("және"), tp1=at("жетті"), tp2=at("жетті", 2), c2out=at("оның") - 0.02, close=at("жабасыздар"), open=at("ашасыздар"),
         chipsout=at("тура") - 0.1, d100=at("жүз"), d200=at("екі"), d1000=at("мың"), day=at("күніне"), r20=at("жиырма"), r50=at("елу"),
         r100=at("жүз", 3), numsout=at("ол") - 0.1, t20=at("сегізде"), btn=at("подробный"), tap=at("басып"), form=at("форма"),
         f1=at("атыңызды"), f2=at("телефон"), chat=at("телеграмм"), card=EDIT - 0.25, med=M["D"]["t0"])
GOLD = "#C9A227"

def fs(c):
    n = len(c["text"].replace("*", ""))
    return min(96, int(860 / (n * 0.6))) if c["kind"] == "k" else min(62, int(900 / (n * 0.6)))

css = f"""
.cap{{top:1350px}}
.cap .in{{display:inline-block;font:500 62px/1.1 "Golos KZ";color:#fff;letter-spacing:-.02em;text-shadow:0 2px 3px rgba(0,0,0,.5),0 6px 24px rgba(0,0,0,.5)}}
.cap.k .in{{font-weight:700}}
#cl.ink .cap .in{{color:#111;text-shadow:none}}
.cap .a{{color:#111;background:#F3D774;padding:2px 22px 8px;border-radius:14px;text-shadow:none;box-shadow:0 12px 36px rgba(0,0,0,.25)}}
#q{{position:absolute;left:84px;top:150px;opacity:0}}
#q div{{font:300 132px/1.0 "Golos KZ";color:#fff;letter-spacing:-.045em;text-shadow:0 6px 34px rgba(0,0,0,.35)}}
#q div b{{font-weight:700}}
#q small{{display:block;font:500 40px "Golos KZ";color:#fff;opacity:.85;margin-top:24px;text-shadow:0 3px 14px rgba(0,0,0,.5)}}
.card{{position:absolute;inset:0;background:#F7F5EF;opacity:0;overflow:hidden}}
.card .grid{{position:absolute;inset:-2px;background-image:linear-gradient(rgba(0,0,0,.045) 1px,transparent 1px),linear-gradient(90deg,rgba(0,0,0,.045) 1px,transparent 1px);background-size:90px 90px}}
.card .lab{{position:absolute;left:84px;top:200px;font:600 38px "Golos KZ";color:#8a8a8a;letter-spacing:.14em}}
.card .h{{position:absolute;left:84px;top:260px;font:300 108px/1.02 "Golos KZ";color:#111;letter-spacing:-.045em}}
.card .h b{{font-weight:700}}
#chart{{position:absolute;left:60px;top:560px;width:960px;height:640px}}
.tag{{position:absolute;opacity:0;font:700 46px "Onest KZ";border-radius:20px;padding:14px 26px 18px;color:#fff}}
#post{{position:absolute;left:90px;top:560px;width:900px;background:#fff;border-radius:40px;padding:44px 50px 30px;box-shadow:0 30px 80px rgba(0,0,0,.1)}}
#post .t{{display:flex;align-items:center;gap:20px;font:700 50px "Onest KZ";color:#111}}
#post .t i{{font-style:normal;background:{GOLD};color:#fff;border-radius:14px;padding:6px 18px 10px;font-size:40px}}
#post .r{{display:flex;align-items:center;height:110px;border-top:2px solid #EEE;margin-top:14px;font:600 46px "Golos KZ";color:#111}}
#post .r .ln{{flex:1;height:18px;margin:0 30px;border-radius:9px;background:repeating-linear-gradient(90deg,#DDD 0 22px,transparent 22px 34px)}}
#post .r .ok{{width:66px;height:66px;border-radius:50%;background:#1FA75A;display:flex;align-items:center;justify-content:center;opacity:0}}
#post .r .st{{font:600 36px "Golos KZ";color:#1FA75A;margin-left:16px;opacity:0;width:150px}}
#chips{{position:absolute;left:0;right:0;top:170px;display:flex;justify-content:center;gap:30px;opacity:0}}
#chips div{{font:700 64px "Onest KZ";border-radius:26px;padding:22px 46px 28px;background:rgba(255,255,255,.95);color:#111;box-shadow:0 20px 50px rgba(0,0,0,.25)}}
#nums{{position:absolute;left:70px;top:150px;opacity:0}}
#nums .col{{display:inline-block;vertical-align:top}}
#nums .v{{font:600 92px/1.08 "Oswald KZ";color:#fff;text-shadow:0 6px 30px rgba(0,0,0,.4);opacity:0}}
#nums .ar{{display:inline-block;vertical-align:top;margin:110px 30px 0;width:90px;opacity:0}}
#nums .g{{color:#F3D774}}
#nums small{{display:block;font:600 34px "Golos KZ";color:#fff;letter-spacing:.14em;margin-bottom:10px;opacity:.9;text-shadow:0 3px 12px rgba(0,0,0,.5)}}
#t20{{position:absolute;left:84px;top:150px;opacity:0}}
#t20 small{{display:block;font:500 40px "Golos KZ";color:#fff;text-shadow:0 3px 14px rgba(0,0,0,.4)}}
#t20 b{{display:block;font:500 210px/1 "Oswald KZ";color:#fff;text-shadow:0 8px 40px rgba(0,0,0,.3)}}
#cta{{position:absolute;left:50%;top:1530px;width:640px;margin-left:-320px;opacity:0}}
#cta .btn{{position:relative;overflow:hidden;background:#111;color:#fff;border-radius:26px;padding:30px 0 34px;text-align:center;font:700 56px "Onest KZ";
  box-shadow:0 18px 50px rgba(0,0,0,.3)}}
#cta .rip{{position:absolute;left:50%;top:50%;width:160px;height:160px;margin:-80px;border-radius:50%;background:rgba(255,255,255,.25);opacity:0}}
#form{{position:absolute;left:50%;top:1480px;width:720px;margin-left:-360px;opacity:0;background:#fff;border-radius:34px;padding:32px 36px 36px;box-shadow:0 30px 80px rgba(0,0,0,.3)}}
#form .row{{height:88px;border-radius:20px;background:#F1F2F4;margin-top:18px;display:flex;align-items:center;padding:0 28px;font:600 42px "Onest KZ";color:#111}}
#form .row:first-child{{margin-top:0}}
#form .fill{{white-space:nowrap;overflow:hidden;width:0}}
#form .ok{{margin-left:auto;width:50px;height:50px;border-radius:50%;background:#1FA75A;display:flex;align-items:center;justify-content:center;opacity:0}}
#chatp{{position:absolute;left:50%;top:1500px;transform:translateX(-50%);opacity:0;display:flex;align-items:center;gap:22px;background:#fff;border-radius:60px;
  padding:20px 46px 22px 22px;box-shadow:0 24px 60px rgba(0,0,0,.3);white-space:nowrap}}
#chatp .ic{{width:86px;height:86px;border-radius:50%;background:#2F9BE0;display:flex;align-items:center;justify-content:center}}
#chatp b{{font:700 50px "Onest KZ";color:#111}}
#end{{position:absolute;inset:0;background:#F7F5EF;opacity:0}}
#end .grid{{position:absolute;inset:-2px;background-image:linear-gradient(rgba(0,0,0,.045) 1px,transparent 1px),linear-gradient(90deg,rgba(0,0,0,.045) 1px,transparent 1px);background-size:90px 90px}}
#end .h{{position:absolute;left:84px;top:520px;font:300 120px/1.0 "Golos KZ";color:#111;letter-spacing:-.045em}}
#end .h b{{font-weight:700}}
#end .eq{{position:absolute;left:84px;top:820px;display:flex;gap:18px}}
#end .eq div{{font:700 44px "Onest KZ";border:3px solid #111;border-radius:20px;padding:14px 24px 18px;color:#111}}
#end .eq div.g{{background:{GOLD};border-color:{GOLD};color:#fff}}
#end .t{{position:absolute;left:84px;top:1030px;font:500 44px "Golos KZ";color:#777}}
#end .tt{{position:absolute;left:72px;top:1090px;font:500 250px/1 "Oswald KZ";color:#111}}
#end .go{{position:absolute;left:84px;top:1400px;background:#111;color:#fff;border-radius:30px;padding:32px 70px 36px;font:700 56px "Onest KZ"}}
"""
PLANE = '<svg viewBox="0 0 24 24" width="{s}" height="{s}"><path d="M3.5 11.4l15.6-6.3c.8-.3 1.5.4 1.3 1.2l-2.7 12.6c-.2.9-1.2 1.2-1.9.7l-4.3-3.2-2.2 2.1c-.3.3-.8.1-.8-.3v-3l7-6.4-8.7 5.4-3.6-1.2c-.8-.3-.8-1.4.3-1.6z" fill="#fff"/></svg>'
CK = lambda c, w: f'<svg viewBox="0 0 24 24" width="{w}" height="{w}"><path d="M5 12.5l4.5 4.5L19 7" fill="none" stroke="{c}" stroke-width="3.4" stroke-linecap="round" stroke-linejoin="round"/></svg>'
ARROW = '<svg viewBox="0 0 90 40" width="90"><path d="M4 20h76M62 6l16 14-16 14" fill="none" stroke="#fff" stroke-width="6" stroke-linecap="round" stroke-linejoin="round"/></svg>'
CHART = f"""<svg id="chart" viewBox="0 0 960 640">
  <line x1="0" y1="600" x2="960" y2="600" stroke="#111" stroke-opacity=".15" stroke-width="3"/>
  <path id="up" d="M20 520 L120 480 L190 500 L280 400 L350 430 L450 250 L520 290 L600 140" fill="none" stroke="#1FA75A" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/>
  <path id="dn" d="M600 140 L670 220 L730 190 L810 360 L870 330 L940 480" fill="none" stroke="#E5484D" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/>
  <circle id="pu" cx="600" cy="140" r="22" fill="#1FA75A"/><circle id="pd" cx="940" cy="480" r="22" fill="#E5484D"/></svg>"""
layers = f"""
  <div class="layer clip" id="g" data-start="0" data-duration="{DUR}" data-track-index="2">
    <div id="q"><div>Сигнал каналы<br><b>деген не?</b></div><small>көбісі сұрайды</small></div>
    <div id="chips"><div id="ch1">ЖАБУ</div><div id="ch2">АШУ</div></div>
    <div id="nums"><div class="col"><small>ОБОРОТ</small><div class="v" id="v1">$100</div><div class="v" id="v2">$200</div><div class="v" id="v3">$1000</div></div><span class="ar">{ARROW}</span><div class="col"><small>КҮНІНЕ</small><div class="v g" id="r1">20 000 ₸</div><div class="v g" id="r2">50 000 ₸</div><div class="v g" id="r3">100 000 ₸</div></div></div>
    <div id="t20"><small>бүгін кешкі</small><b>20:00</b></div>
    <div class="card" id="k1"><div class="grid"></div><div class="lab">XAU · АЛТЫН</div><div class="h">Қай жерден<br><b>көтеріледі,</b> қай<br>жерден <b>түседі</b></div>{CHART}
      <div class="tag" id="tu" style="left:520px;top:600px;background:#1FA75A">▲ көтеріледі</div><div class="tag" id="td" style="left:640px;top:1150px;background:#E5484D">▼ түседі</div></div>
    <div class="card" id="k2"><div class="grid"></div><div class="lab">СИГНАЛ</div><div class="h">Бірінші, екінші<br><b>тейкке жетті</b></div>
      <div id="post"><div class="t"><i>XAUUSD</i>BUY</div>
        <div class="r">TP1<span class="ln"></span><span class="ok" id="o1">{CK('#fff', 40)}</span><span class="st" id="s1">жетті</span></div>
        <div class="r">TP2<span class="ln"></span><span class="ok" id="o2">{CK('#fff', 40)}</span><span class="st" id="s2">жетті</span></div>
        <div class="r" style="color:#999">SL<span class="ln"></span><span style="width:216px"></span></div></div></div>
    <div id="cta"><div class="btn">Подробнее<div class="rip"></div></div></div>
    <div id="form"><div class="row"><span class="fill" id="f1">Атыңыз</span><span class="ok">{CK('#fff', 32)}</span></div>
      <div class="row"><span class="fill" id="f2">+7 ••• ••• •• ••</span><span class="ok">{CK('#fff', 32)}</span></div></div>
    <div id="chatp"><div class="ic">{PLANE.format(s=50)}</div><b>Телеграм канал</b></div>
  </div>
  <div class="layer clip" id="cl" data-start="0" data-duration="{DUR}" data-track-index="3">
{lib5.cap_html(caps, fs)}
  </div>
  <div class="layer clip" id="en" data-start="0" data-duration="{DUR}" data-track-index="4">
    <div id="end"><div class="grid"></div><div class="h">Сигнал —<br><b>нақты нүкте</b></div>
      <div class="eq"><div class="g">кіру</div><div>TP1</div><div>TP2</div><div>шығу</div></div>
      <div class="t">бүгін кешкі — бірге сауда</div><div class="tt">20:00</div><div class="go">Подробнее ↓</div></div>
  </div>"""
js = f"""const T = {json.dumps(T)}; const DUR = {DUR}; const EDIT = {EDIT};
// camera: punch-in on the wide opening and on the medium shot; the phone push is the operator's own move
const PUNCH = [[0, 1.28], [T.qout, 1.0], [T.med, 1.2], [T.r20 - 0.2, 1.3], [T.t20 - 0.3, 1.2], [T.chat - 0.2, 1.3]];
tl.set("#cam", {{ transformOrigin: "540px 760px" }}, 0);
PUNCH.forEach(([t, s], i) => {{
  const nx = i + 1 < PUNCH.length ? PUNCH[i + 1][0] : EDIT;
  tl.set("#cam", {{ scale: s }}, t);
  tl.fromTo("#cam", {{ scale: s }}, {{ scale: s + 0.03, duration: nx - t, ease: "none", immediateRender: false }}, t);
}});
{lib5.caps_js(caps, '(k) => k === "k" ? [{ opacity: 0, y: 20, scale: 0.92 }, { opacity: 1, y: 0, scale: 1, duration: 0.22, ease: "back.out(1.8)" }] : [{ opacity: 0, y: 10 }, { opacity: 1, y: 0, duration: 0.14, ease: "power3.out" }]')}
// hook question, line by line
tl.fromTo("#q div", {{ opacity: 0, y: 30, clipPath: "inset(0 0 100% 0)" }}, {{ opacity: 1, y: 0, clipPath: "inset(0 0 0% 0)", duration: 0.5, ease: "power3.out" }}, 0.02);
tl.set("#q", {{ opacity: 1 }}, 0);
tl.fromTo("#q small", {{ opacity: 0 }}, {{ opacity: 0.85, duration: 0.3, immediateRender: false }}, 1.6);
tl.to("#q", {{ opacity: 0, y: -20, duration: 0.2 }}, T.qout - 0.2);
tl.set("#cl", {{ attr: {{ class: "layer clip" }} }}, 0);
[[T.c1, T.c1out], [T.c2, T.c2out]].forEach(([a, b]) => {{ tl.set("#cl", {{ attr: {{ class: "layer clip ink" }} }}, a + 0.12); tl.set("#cl", {{ attr: {{ class: "layer clip" }} }}, b - 0.2); }});
function card(id, a, b) {{
  tl.fromTo(id, {{ opacity: 1, clipPath: "inset(100% 0 0 0)" }}, {{ clipPath: "inset(0% 0 0 0)", duration: 0.45, ease: "expo.out", immediateRender: false }}, a);
  tl.from(id + " .lab", {{ opacity: 0, x: -30, duration: 0.3 }}, a + 0.12);
  tl.from(id + " .h", {{ opacity: 0, y: 40, duration: 0.4, ease: "power3.out" }}, a + 0.15);
  tl.to(id, {{ clipPath: "inset(0 0 100% 0)", duration: 0.35, ease: "expo.in" }}, b - 0.35);
  tl.set(id, {{ opacity: 0 }}, b);
}}
tl.set(".card", {{ opacity: 0 }}, 0);
card("#k1", T.c1, T.c1out); card("#k2", T.c2, T.c2out);
// up / down drawing on her words
tl.set("#up", {{ strokeDasharray: 900, strokeDashoffset: 900 }}, 0); tl.set("#dn", {{ strokeDasharray: 600, strokeDashoffset: 600 }}, 0);
tl.set(["#pu", "#pd"], {{ scale: 0, transformOrigin: "50% 50%" }}, 0);
tl.to("#up", {{ strokeDashoffset: 0, duration: 0.8, ease: "power2.inOut" }}, T.up - 0.35);
tl.to("#pu", {{ scale: 1, duration: 0.25, ease: "back.out(3)" }}, T.up + 0.4);
tl.fromTo("#tu", {{ opacity: 0, y: 20 }}, {{ opacity: 1, y: 0, duration: 0.25, ease: "power3.out", immediateRender: false }}, T.up + 0.4);
tl.to("#dn", {{ strokeDashoffset: 0, duration: 0.6, ease: "power2.inOut" }}, T.down - 0.2);
tl.to("#pd", {{ scale: 1, duration: 0.25, ease: "back.out(3)" }}, T.down + 0.35);
tl.fromTo("#td", {{ opacity: 0, y: -20 }}, {{ opacity: 1, y: 0, duration: 0.25, ease: "power3.out", immediateRender: false }}, T.down + 0.35);
// signal post: TP ticks on «жетті»
tl.from("#post", {{ y: 60, opacity: 0, duration: 0.45, ease: "power3.out" }}, T.c2 + 0.2);
[["#o1", "#s1", T.tp1], ["#o2", "#s2", T.tp2]].forEach(([o, s, t]) => {{
  tl.fromTo(o, {{ opacity: 0, scale: 0 }}, {{ opacity: 1, scale: 1, duration: 0.25, ease: "back.out(3)", immediateRender: false }}, t);
  tl.fromTo(s, {{ opacity: 0, x: -10 }}, {{ opacity: 1, x: 0, duration: 0.2, immediateRender: false }}, t + 0.05);
}});
// close / open chips over the real phone
tl.fromTo("#chips", {{ opacity: 0, y: -20 }}, {{ opacity: 1, y: 0, duration: 0.3, ease: "power3.out" }}, T.close - 0.35);
tl.to("#ch1", {{ background: "#E5484D", color: "#fff", scale: 1.08, duration: 0.18 }}, T.close);
tl.to("#ch1", {{ scale: 1, duration: 0.2 }}, T.close + 0.2);
tl.to("#ch2", {{ background: "#1FA75A", color: "#fff", scale: 1.08, duration: 0.18 }}, T.open);
tl.to("#ch2", {{ scale: 1, duration: 0.2 }}, T.open + 0.2);
tl.to("#chips", {{ opacity: 0, y: -20, duration: 0.22 }}, T.chipsout);
// her numbers: turnover -> per day
tl.set("#nums", {{ opacity: 1 }}, T.d100 - 0.3);
tl.fromTo("#nums small", {{ opacity: 0 }}, {{ opacity: 0.9, duration: 0.3, stagger: 1.2, immediateRender: false }}, T.d100 - 0.3);
[["#v1", T.d100], ["#v2", T.d200], ["#v3", T.d1000], ["#r1", T.r20], ["#r2", T.r50], ["#r3", T.r100]].forEach(([id, t]) => {{
  tl.fromTo(id, {{ opacity: 0, x: -24 }}, {{ opacity: 1, x: 0, duration: 0.22, ease: "power3.out", immediateRender: false }}, t);
}});
tl.fromTo("#nums .ar", {{ opacity: 0, x: -20 }}, {{ opacity: 1, x: 0, duration: 0.25, immediateRender: false }}, T.day);
tl.to("#nums", {{ opacity: 0, y: -20, duration: 0.25 }}, T.numsout);
// 20:00 + CTA
tl.fromTo("#t20", {{ opacity: 0, y: -20 }}, {{ opacity: 1, y: 0, duration: 0.35, ease: "power3.out" }}, T.t20 - 0.1);
tl.to("#t20", {{ opacity: 0, duration: 0.2 }}, T.btn - 0.2);
tl.fromTo("#cta", {{ opacity: 0, y: 60 }}, {{ opacity: 1, y: 0, duration: 0.3, ease: "power3.out" }}, T.btn);
tl.fromTo("#cta .btn", {{ scale: 1 }}, {{ scale: 0.94, duration: 0.09, yoyo: true, repeat: 1, immediateRender: false }}, T.tap);
tl.fromTo("#cta .rip", {{ opacity: 1, scale: 0.2 }}, {{ opacity: 0, scale: 4.5, duration: 0.5, ease: "power2.out", immediateRender: false }}, T.tap);
tl.to("#cta", {{ opacity: 0, y: 30, duration: 0.2 }}, T.form - 0.1);
tl.fromTo("#form", {{ opacity: 0, y: 60 }}, {{ opacity: 1, y: 0, duration: 0.3, ease: "power3.out" }}, T.form);
tl.fromTo("#f1", {{ width: 0 }}, {{ width: 260, duration: 0.45, ease: "steps(7)", immediateRender: false }}, T.f1);
tl.fromTo("#form .row:nth-child(1) .ok", {{ opacity: 0, scale: 0 }}, {{ opacity: 1, scale: 1, duration: 0.2, ease: "back.out(3)", immediateRender: false }}, T.f1 + 0.5);
tl.fromTo("#f2", {{ width: 0 }}, {{ width: 420, duration: 0.6, ease: "steps(16)", immediateRender: false }}, T.f2);
tl.fromTo("#form .row:nth-child(2) .ok", {{ opacity: 0, scale: 0 }}, {{ opacity: 1, scale: 1, duration: 0.2, ease: "back.out(3)", immediateRender: false }}, T.f2 + 0.65);
tl.to("#form", {{ opacity: 0, y: 30, duration: 0.2 }}, T.chat - 0.1);
tl.fromTo("#chatp", {{ opacity: 0, y: 50, scale: 0.92 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.35, ease: "back.out(1.8)" }}, T.chat);
// end card
tl.fromTo("#end", {{ opacity: 1, clipPath: "inset(100% 0 0 0)" }}, {{ clipPath: "inset(0% 0 0 0)", duration: 0.55, ease: "expo.inOut", immediateRender: false }}, T.card);
tl.set("#end", {{ opacity: 0 }}, 0);
tl.from("#end .h", {{ y: 40, opacity: 0, duration: 0.45, ease: "power3.out" }}, T.card + 0.3);
tl.from("#end .eq div", {{ y: 20, opacity: 0, duration: 0.3, stagger: 0.08, ease: "power3.out" }}, T.card + 0.5);
tl.from(["#end .t", "#end .tt"], {{ y: 40, opacity: 0, duration: 0.4, stagger: 0.08, ease: "power3.out" }}, T.card + 0.7);
tl.from("#end .go", {{ y: 30, opacity: 0, duration: 0.35, ease: "power3.out" }}, T.card + 0.9);
tl.fromTo("#end .tt", {{ scale: 1 }}, {{ scale: 1.04, transformOrigin: "0% 50%", duration: DUR - T.card - 1.1, ease: "sine.inOut", immediateRender: false }}, T.card + 1.1);
"""
html = lib5.page("j33", DUR, EDIT, font_css, css, "", layers, js)
open(os.path.join(P, "index.html"), "w", encoding="utf-8").write(html)
open(os.path.join(P, "meta.json"), "w").write('{"name":"j33"}')
EV = [(0.02, "whoosh", 0.4, "question in", 0.45), (T["c1"], "whoosh", 0.5, "chart card up", 0.4), (T["up"] - 0.35, "riser", 0.3, "line rises", 0.75),
      (T["up"] + 0.4, "pop", 0.55, "▲"), (T["down"] - 0.2, "blip", 0.45, "line falls"), (T["down"] + 0.35, "pop4", 0.55, "▼"),
      (T["c1out"] - 0.35, "sw", 0.4, "card out"), (T["c2"], "whoosh", 0.5, "signal card up", 0.4), (T["tp1"], "t1", 0.65, "TP1 ✓"),
      (T["tp2"], "t3", 0.65, "TP2 ✓"), (T["close"], "k3", 0.55, "ЖАБУ"), (T["open"], "k4", 0.5, "АШУ"), (T["d100"], "pop3", 0.45, "$100"),
      (T["day"], "sw", 0.4, "arrow"), (T["r20"], "coin", 0.45, "20 000"), (T["r100"], "cash", 0.5, "100 000"), (T["t20"] - 0.1, "pop2", 0.45, "20:00"),
      (T["tap"], "tap", 0.65, "tap"), (T["f1"] + 0.5, "t2", 0.55, "name ok"), (T["f2"] + 0.65, "t4", 0.55, "phone ok"),
      (T["chat"], "notif", 0.5, "chat pill"), (T["card"], "whoosh", 0.5, "end card", 0.45)]
lib5.write_sfx(B, EV)
json.dump({"T": T, "dur": DUR, "caps": caps}, open(os.path.join(B, "timing.json"), "w"), ensure_ascii=False, indent=1)
print("dur", DUR, "caps", len(caps))
