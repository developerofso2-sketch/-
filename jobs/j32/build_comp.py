#!/usr/bin/env python3
"""j32 — «1200 адам, курссыз» (IMG_4015). Ref r6: condensed type behind the subject (cutout), neon-lime keywords,
word-by-word captions, dark patterned end. Close-ups 0–17.3 s carry numbers in the top band; the wide shot
17.3–34 s is punched in (1.28/1.4) and gets КУРС / 20:00 behind her head."""
import json, os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "b5")); import lib5

HERE = os.path.dirname(os.path.abspath(__file__)); P = os.path.join(HERE, "hf"); B = os.path.join(HERE, "build")
font_css = lib5.setup(P, B, ["golos", "oswald", "onest"])
M = {o["label"]: o for o in json.load(open(os.path.join(B, "map.json")))}
EDIT = round(M["F"]["t1"], 3); HOLD = 2.0; DUR = round(EDIT + HOLD, 3); WIDE = M["D"]["t0"]
TEXT = """ешқандай да | курсқа | ақша | төлемей-ақ{2} | !*1200*{3} адам | қазір | менің | сигналдарымды | қолдану арқылы | күніне |
!*50_мың*{2} | !*100_мың*{2} | табыс | тауып отыр |
мына жерде | менде | !*VIP* канал | ойлаңыздар | қаншама | !*1200*{3} адам | отыр | иә | бұл жерде | VIP каналда | мен | күнделікті |
сигнал | беріп отырмын | мынау | жаңалықтан | өте күшті | біз | қозғалыс | ұстадық |
ешқандай да | !*курс* | оқытпаймын | оны | сенбесең | давай | бір | кешкі сағат | !*сегізде* | бірге отырып | сауда | жасайық |
бүгін | кешкі сағат | !*сегізде* |
қатысу үшін | «подробный» | батырмасын | басып | форма ~ | сол формаға | атыңды | телефон | номеріңді | жазып | !*телеграм* | чатқа өт |
сол жерге | сілтемесін | жіберетін | боламын"""
caps, W = lib5.captions(B, TEXT)
def at(word, n=1):
    return [x for x in W if x["w"] == word][n - 1]["s"]
T = dict(zero=0.05, n1200=at("мың"), d50=at("елу"), d100=at("жүз", 2), topout=at("мына") - 0.05, vip=at("вип"),
         members=at("мың", 4), daily=at("күнделікті"), move=at("жаңалықтан"), caught=at("ұстадық"), wide=WIDE, kurs=at("курс"),
         strike=at("оқытпаймын") + 0.15, kursout=at("давай") - 0.1, t20=at("сегізде"), t20b=at("сегізде", 2), btn=at("подробный"),
         tap=at("басып"), form=at("форма"), f1=at("атыңды"), f2=at("телефон"), chat=at("телеграмм"), link=at("сілтемесін"), card=EDIT - 0.25)
LIME = "#D6FF3D"

def fs(c):
    n = len(c["text"].replace("*", ""))
    return min(130, int(860 / (n * 0.56))) if c["kind"] == "k" else min(66, int(900 / (n * 0.6)))

css = f"""
.cap{{top:1330px}}
.cap .in{{display:inline-block;font:700 66px/1.1 "Golos KZ";color:#fff;letter-spacing:-.015em;
  text-shadow:0 2px 3px rgba(0,0,0,.55),0 6px 26px rgba(0,0,0,.55)}}
.cap.k .in{{font:600 130px/1 "Oswald KZ";text-transform:uppercase;letter-spacing:-.005em}}
.cap .a{{color:{LIME}}}
.cap.k .a{{color:#111;background:{LIME};padding:6px 24px 10px;border-radius:16px;text-shadow:none;box-shadow:0 14px 40px rgba(0,0,0,.3)}}
.big{{position:absolute;left:0;right:0;text-align:center;opacity:0;font:600 250px/1 "Oswald KZ";color:{LIME};letter-spacing:-.02em;
  text-shadow:0 10px 50px rgba(0,0,0,.45)}}
.big small{{display:block;font:700 42px/1 "Golos KZ";letter-spacing:.28em;color:#fff;margin-top:14px;text-shadow:0 3px 14px rgba(0,0,0,.6)}}
#vip{{position:absolute;left:50%;top:170px;transform:translateX(-50%);opacity:0;display:flex;align-items:center;gap:20px;background:#111;
  border-radius:60px;padding:22px 42px 24px 26px;box-shadow:0 20px 60px rgba(0,0,0,.35)}}
#vip .ic{{width:74px;height:74px;border-radius:50%;background:{LIME};display:flex;align-items:center;justify-content:center}}
#vip b{{font:600 64px/1 "Oswald KZ";color:#fff;letter-spacing:.04em}}
#mem{{position:absolute;left:50%;top:170px;transform:translateX(-50%);opacity:0;background:rgba(17,17,17,.88);border-radius:60px;padding:20px 44px 24px;
  font:700 58px/1 "Golos KZ";color:#fff;white-space:nowrap}}
#mem i{{font-style:normal;color:{LIME}}}
#daily{{position:absolute;left:0;right:0;top:150px;text-align:center;opacity:0}}
#daily b{{font:600 150px/1 "Oswald KZ";color:#fff;letter-spacing:-.01em;text-shadow:0 8px 40px rgba(0,0,0,.4)}}
#daily .ul{{display:block;margin:10px auto 0;width:520px;height:16px;border-radius:8px;background:{LIME};transform-origin:0 50%}}
#chart{{position:absolute;left:140px;top:110px;width:800px;height:330px;opacity:0}}
#chart .lbl{{position:absolute;left:0;top:-6px;font:700 40px "Golos KZ";color:#fff;letter-spacing:.18em;text-shadow:0 3px 14px rgba(0,0,0,.6)}}
.behind{{position:absolute;left:0;right:0;text-align:center;opacity:0;font:600 250px/1 "Oswald KZ";color:#fff;letter-spacing:-.02em}}
.behind.l{{color:{LIME}}}
#kurs .st{{position:absolute;left:50%;top:34%;width:520px;height:24px;margin:-8px 0 0 -260px;background:{LIME};border-radius:17px;transform:scaleX(0) rotate(-6deg);
  transform-origin:0 50%}}
#cta{{position:absolute;left:50%;top:1520px;width:660px;margin-left:-330px;opacity:0;text-align:center}}
#cta .btn{{position:relative;overflow:hidden;background:{LIME};color:#111;border-radius:26px;padding:30px 0 34px;font:800 58px "Onest KZ";
  box-shadow:0 18px 50px rgba(0,0,0,.35)}}
#cta .rip{{position:absolute;left:50%;top:50%;width:160px;height:160px;margin:-80px;border-radius:50%;background:rgba(0,0,0,.16);opacity:0}}
#form{{position:absolute;left:50%;top:1480px;width:720px;margin-left:-360px;opacity:0;background:#111;border-radius:34px;padding:32px 36px 36px;
  box-shadow:0 30px 80px rgba(0,0,0,.4)}}
#form .row{{height:88px;border-radius:20px;background:#222;margin-top:18px;display:flex;align-items:center;padding:0 28px;font:600 42px "Onest KZ";color:#fff}}
#form .row:first-child{{margin-top:0}}
#form .fill{{white-space:nowrap;overflow:hidden;width:0}}
#form .ok{{margin-left:auto;width:50px;height:50px;border-radius:50%;background:{LIME};display:flex;align-items:center;justify-content:center;opacity:0}}
#chatp{{position:absolute;left:50%;top:1500px;transform:translateX(-50%);opacity:0;display:flex;align-items:center;gap:22px;background:#fff;border-radius:60px;
  padding:20px 46px 22px 22px;box-shadow:0 24px 60px rgba(0,0,0,.3);white-space:nowrap}}
#chatp .ic{{width:86px;height:86px;border-radius:50%;background:#2F9BE0;display:flex;align-items:center;justify-content:center}}
#chatp b{{font:700 50px "Onest KZ";color:#111}}
#chatp span{{display:block;font:600 34px "Golos KZ";color:#2F9BE0}}
#end{{position:absolute;inset:0;opacity:0;background:#0B0B0C}}
#end .pat{{position:absolute;inset:0;background-image:radial-gradient(rgba(255,255,255,.09) 2px,transparent 2.4px);background-size:44px 44px}}
#end .k{{position:absolute;left:0;right:0;top:520px;text-align:center;font:700 44px "Golos KZ";letter-spacing:.3em;color:#fff;opacity:.75}}
#end .t{{position:absolute;left:0;right:0;top:590px;text-align:center;font:600 380px/1 "Oswald KZ";color:{LIME};letter-spacing:-.02em}}
#end .s{{position:absolute;left:0;right:0;top:1010px;text-align:center;font:700 74px/1.15 "Golos KZ";color:#fff;letter-spacing:-.02em}}
#end .go{{position:absolute;left:50%;top:1260px;transform:translateX(-50%);background:{LIME};color:#111;border-radius:30px;padding:32px 76px 36px;
  font:800 58px "Onest KZ";white-space:nowrap}}
"""
PLANE = '<svg viewBox="0 0 24 24" width="{s}" height="{s}"><path d="M3.5 11.4l15.6-6.3c.8-.3 1.5.4 1.3 1.2l-2.7 12.6c-.2.9-1.2 1.2-1.9.7l-4.3-3.2-2.2 2.1c-.3.3-.8.1-.8-.3v-3l7-6.4-8.7 5.4-3.6-1.2c-.8-.3-.8-1.4.3-1.6z" fill="#fff"/></svg>'
CHECK = '<svg viewBox="0 0 24 24" width="32" height="32"><path d="M5 12.5l4.5 4.5L19 7" fill="none" stroke="#111" stroke-width="3.6" stroke-linecap="round" stroke-linejoin="round"/></svg>'
CROWN = '<svg viewBox="0 0 24 24" width="44" height="44"><path d="M3 8l4.5 4L12 5l4.5 7L21 8l-2 11H5z" fill="#111"/></svg>'
CHART = f"""<svg id="chart" viewBox="0 0 800 330"><text class="lbl" x="0" y="34" fill="#fff" font-family="Golos KZ" font-weight="700" font-size="40" letter-spacing="7">ЖАҢАЛЫҚ</text>
  <path id="cl1" d="M10 290 L150 270 L240 282 L330 250 L420 262 L470 240 L560 120 L640 80 L790 40" fill="none" stroke="#fff" stroke-width="12" stroke-linecap="round" stroke-linejoin="round"/>
  <circle id="cd" cx="470" cy="240" r="20" fill="{LIME}"/>
  <path id="ca" d="M700 40 L790 40 L790 130" fill="none" stroke="{LIME}" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/></svg>"""
cut = f'<video class="clip" id="cutW" src="assets/cutW.webm" data-start="{WIDE}" data-duration="{round(EDIT - WIDE, 3)}" data-track-index="2" muted></video>'
cam_extra = f"""    <div class="layer clip" id="bh" data-start="0" data-duration="{EDIT}" data-track-index="1">
      <div class="behind" id="kurs" style="top:300px">КУРС<span class="st"></span></div>
      <div class="behind l" id="b20" style="top:300px">20:00</div>
    </div>
    {cut}"""
layers = f"""
  <div class="layer clip" id="g" data-start="0" data-duration="{DUR}" data-track-index="3">
    <div class="big" id="n1" style="top:50px"><span id="n1v">0 ₸</span><small id="n1s">КУРСҚА</small></div>
    <div class="big" id="n2" style="top:50px"><span id="n2v">50 000 ₸</span><small>КҮНІНЕ</small></div>
    <div id="vip"><div class="ic">{CROWN}</div><b>VIP СИГНАЛ</b></div>
    <div id="mem"><i>1200</i> адам отыр</div>
    <div id="daily"><b>КҮН САЙЫН</b><span class="ul"></span></div>
    {CHART}
    <div id="cta"><div class="btn">Подробнее<div class="rip"></div></div></div>
    <div id="form"><div class="row"><span class="fill" id="f1">Атыңыз</span><span class="ok">{CHECK}</span></div>
      <div class="row"><span class="fill" id="f2">+7 ••• ••• •• ••</span><span class="ok">{CHECK}</span></div></div>
    <div id="chatp"><div class="ic">{PLANE.format(s=50)}</div><div><b>Телеграм чат</b><span>сілтеме келеді</span></div></div>
  </div>
  <div class="layer clip" id="cl" data-start="0" data-duration="{DUR}" data-track-index="4">
{lib5.cap_html(caps, fs)}
  </div>
  <div class="layer clip" id="en" data-start="0" data-duration="{DUR}" data-track-index="5">
    <div id="end"><div class="pat"></div><div class="k">БҮГІН КЕШКІ</div><div class="t">20:00</div>
      <div class="s">бірге сауда жасаймыз<br>VIP-каналда</div><div class="go">Подробнее ↓</div></div>
  </div>"""
js = f"""const T = {json.dumps(T)}; const DUR = {DUR}; const EDIT = {EDIT};
// camera: handheld close-ups stay 1.0 (they move already); the wide shot is punched in on her, alternating on sentence turns
const PUNCH = [[T.wide, 1.3], [T.t20 - 0.25, 1.42], [T.btn - 0.4, 1.3], [T.chat - 0.2, 1.4]];
tl.set("#cam", {{ scale: 1, transformOrigin: "540px 700px" }}, 0);
PUNCH.forEach(([t, s], i) => {{
  const nx = i + 1 < PUNCH.length ? PUNCH[i + 1][0] : EDIT;
  tl.set("#cam", {{ scale: s }}, t);
  tl.fromTo("#cam", {{ scale: s }}, {{ scale: s + 0.03, duration: nx - t, ease: "none", immediateRender: false }}, t);
}});
{lib5.caps_js(caps, '(k) => k === "k" ? [{ opacity: 0, y: 40, scaleY: 0.6 }, { opacity: 1, y: 0, scaleY: 1, duration: 0.22, ease: "back.out(1.8)" }] : [{ opacity: 0, y: 12 }, { opacity: 1, y: 0, duration: 0.14, ease: "power3.out" }]')}
// hook numbers: 0 ₸ for the course -> 1200 people -> 50 000 / 100 000 a day
tl.fromTo("#n1", {{ opacity: 0, y: 40, filter: "blur(12px)" }}, {{ opacity: 1, y: 0, filter: "blur(0px)", duration: 0.3, ease: "power3.out" }}, T.zero);
const c1 = {{ v: 0 }};
tl.set("#n1s", {{ textContent: "АДАМ" }}, T.n1200);
tl.fromTo(c1, {{ v: 0 }}, {{ v: 1200, duration: 0.8, ease: "power3.out", immediateRender: false,
  onUpdate: () => {{ document.getElementById("n1v").textContent = Math.round(c1.v); }} }}, T.n1200);
tl.set("#n1v", {{ textContent: "0 ₸" }}, 0);
tl.to("#n1", {{ opacity: 0, y: -30, filter: "blur(8px)", duration: 0.22, ease: "power2.in" }}, T.d50 - 0.24);
tl.fromTo("#n2", {{ opacity: 0, y: 40, filter: "blur(12px)" }}, {{ opacity: 1, y: 0, filter: "blur(0px)", duration: 0.28, ease: "power3.out" }}, T.d50);
tl.set("#n2v", {{ textContent: "50 000 ₸" }}, 0);
tl.set("#n2v", {{ textContent: "100 000 ₸" }}, T.d100);
tl.fromTo("#n2", {{ scale: 1 }}, {{ scale: 1.07, duration: 0.12, yoyo: true, repeat: 1, immediateRender: false }}, T.d100);
tl.to("#n2", {{ opacity: 0, y: -30, filter: "blur(8px)", duration: 0.25, ease: "power2.in" }}, T.topout);
// VIP channel pill, then 1200 members chip
tl.fromTo("#vip", {{ opacity: 0, y: -30, scale: 0.9 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.35, ease: "back.out(1.8)" }}, T.vip);
tl.to("#vip", {{ opacity: 0, y: -20, duration: 0.2 }}, T.members - 0.22);
tl.fromTo("#mem", {{ opacity: 0, y: -30, scale: 0.9 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.35, ease: "back.out(1.8)", immediateRender: false }}, T.members);
tl.to("#mem", {{ opacity: 0, y: -20, duration: 0.2 }}, T.daily - 0.22);
tl.fromTo("#daily", {{ opacity: 0, y: 30 }}, {{ opacity: 1, y: 0, duration: 0.3, ease: "power3.out" }}, T.daily);
tl.fromTo("#daily .ul", {{ scaleX: 0 }}, {{ scaleX: 1, duration: 0.45, ease: "power3.inOut", immediateRender: false }}, T.daily + 0.25);
tl.to("#daily", {{ opacity: 0, y: -20, duration: 0.2 }}, T.move - 0.22);
// the news move: line draws, the breakout dot pulses, arrow lands on «ұстадық»
const L = 1300; tl.set("#cl1", {{ strokeDasharray: L, strokeDashoffset: L }}, 0);
tl.set("#ca", {{ strokeDasharray: 200, strokeDashoffset: 200 }}, 0); tl.set("#cd", {{ scale: 0, transformOrigin: "470px 240px" }}, 0);
tl.fromTo("#chart", {{ opacity: 0 }}, {{ opacity: 1, duration: 0.2, immediateRender: false }}, T.move);
tl.to("#cl1", {{ strokeDashoffset: 0, duration: 1.3, ease: "power2.inOut" }}, T.move);
tl.to("#cd", {{ scale: 1, duration: 0.25, ease: "back.out(3)" }}, T.move + 0.75);
tl.to("#ca", {{ strokeDashoffset: 0, duration: 0.3, ease: "power3.out" }}, T.caught);
tl.to("#chart", {{ opacity: 0, duration: 0.2 }}, T.wide - 0.2);
// behind her: КУРС (struck) -> 20:00
tl.fromTo("#kurs", {{ opacity: 0, y: 80 }}, {{ opacity: 1, y: 0, duration: 0.4, ease: "power3.out" }}, T.kurs);
tl.to("#kurs .st", {{ scaleX: 1, rotate: -6, duration: 0.3, ease: "power3.inOut" }}, T.strike);
tl.to("#kurs", {{ opacity: 0, y: -60, duration: 0.3, ease: "power2.in" }}, T.kursout);
tl.fromTo("#b20", {{ opacity: 0, y: 80 }}, {{ opacity: 1, y: 0, duration: 0.45, ease: "power3.out" }}, T.t20);
tl.fromTo("#b20", {{ scale: 1 }}, {{ scale: 1.06, duration: 0.14, yoyo: true, repeat: 1, immediateRender: false }}, T.t20b);
tl.to("#b20", {{ opacity: 0, y: -60, duration: 0.3, ease: "power2.in" }}, T.btn - 0.3);
// CTA: lime button + tap, dark form, chat pill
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
tl.to("#chatp span", {{ color: "#22A04B", duration: 0.2 }}, T.link);
tl.fromTo("#chatp", {{ scale: 1 }}, {{ scale: 1.05, duration: 0.12, yoyo: true, repeat: 1, immediateRender: false }}, T.link);
// end
tl.fromTo("#end", {{ opacity: 0 }}, {{ opacity: 1, duration: 0.35, ease: "power2.out", immediateRender: false }}, T.card);
tl.from("#end .k", {{ y: 20, opacity: 0, duration: 0.3 }}, T.card + 0.2);
tl.from("#end .t", {{ y: 80, opacity: 0, duration: 0.5, ease: "power3.out" }}, T.card + 0.2);
tl.from("#end .s", {{ y: 40, opacity: 0, duration: 0.4, ease: "power3.out" }}, T.card + 0.4);
tl.from("#end .go", {{ y: 30, opacity: 0, duration: 0.4, ease: "power3.out" }}, T.card + 0.55);
tl.fromTo("#end .pat", {{ y: 0 }}, {{ y: -44, duration: DUR - T.card, ease: "none", immediateRender: false }}, T.card);
tl.fromTo("#end .t", {{ scale: 1 }}, {{ scale: 1.04, duration: DUR - T.card - 0.7, ease: "sine.inOut", immediateRender: false }}, T.card + 0.7);
"""
html = lib5.page("j32", DUR, EDIT, font_css, css, cam_extra, layers, js)
open(os.path.join(P, "index.html"), "w", encoding="utf-8").write(html)
open(os.path.join(P, "meta.json"), "w").write('{"name":"j32"}')
EV = [(T["zero"], "pop", 0.5, "0 ₸"), (T["n1200"], "riser", 0.3, "count to 1200", 0.8), (T["n1200"] + 0.8, "coin", 0.55, "1200 lands"),
      (T["d50"], "cash", 0.55, "50 000"), (T["d100"], "coin", 0.5, "100 000"), (T["vip"], "pop2", 0.5, "VIP pill"),
      (T["members"], "pop3", 0.45, "1200 chip"), (T["daily"] + 0.25, "sw", 0.4, "underline"), (T["move"], "whoosh", 0.35, "chart draws", 0.8),
      (T["caught"], "k3", 0.5, "arrow lands"), (T["kurs"], "whoosh", 0.45, "КУРС rises", 0.4), (T["strike"], "slap", 0.55, "КУРС struck"),
      (T["t20"], "whoosh", 0.45, "20:00 rises", 0.45), (T["t20b"], "pop", 0.4, "20:00 pulse"), (T["btn"], "pop2", 0.45, "button"),
      (T["tap"], "tap", 0.65, "tap"), (T["f1"] + 0.5, "t1", 0.5, "name ok"), (T["f2"] + 0.65, "t2", 0.5, "phone ok"),
      (T["chat"], "notif", 0.5, "chat pill"), (T["link"], "drop2", 0.4, "link"), (T["card"], "whoosh", 0.5, "end card", 0.45)]
lib5.write_sfx(B, EV)
json.dump({"T": T, "dur": DUR, "caps": caps}, open(os.path.join(B, "timing.json"), "w"), ensure_ascii=False, indent=1)
print("dur", DUR, "caps", len(caps))
