#!/usr/bin/env python3
"""j18 «20 мың теңге ұтып ал» — giveaway reel. Positive, fast; money motion; whole chat as proof (phone numbers hidden).
All times here are EDIT times (build/edit.mov = segs.txt of the original Drive source, 107.45-142.75)."""
import json, os, random, shutil

HERE = os.path.dirname(os.path.abspath(__file__))
P = os.path.join(HERE, "hf"); B = os.path.join(HERE, "build")
os.makedirs(os.path.join(P, "assets", "fonts"), exist_ok=True)
FONTS = os.path.join(HERE, "..", "..", "assets", "fonts")
shutil.copy(os.path.join(FONTS, "Montserrat[wght].ttf"), os.path.join(P, "assets", "fonts", "montserrat.ttf"))
ed = os.path.join(P, "assets", "edit.mp4")
if not os.path.exists(ed) or os.path.getmtime(ed) < os.path.getmtime(os.path.join(B, "edit.mov")):
    os.system(f"ffmpeg -v error -y -i {B}/edit.mov -c:v libx264 -crf 12 -preset slow -pix_fmt yuv420p -c:a aac -b:a 320k {ed}")
SEGS = [tuple(map(float, p)) for p in zip(*[iter(open(os.path.join(B, "segs.txt")).read().split())] * 2)]
DUR = round(sum(e - s for s, e in SEGS), 3)

# captions: words as spoken (kk ASR on the cut, two passes agree)
CAPS = [
    (0.02, 1.15, "МАҒАН ТІРКЕЛ ДЕ", "", 1250),
    (1.15, 2.62, "20 МЫҢ ТЕҢГЕ", "ҰТЫП АЛ", 1250),
    (2.62, 4.85, "БҮГІНГІ КҮННІҢ", "ЖЕҢІМПАЗЫН АНЫҚТАЙМЫЗ", 1250),
    (4.85, 6.70, "ОЛ ҮШІН МАҒАН", "ТІРКЕЛГЕНДЕРДІҢ", 1250),
    (6.70, 8.50, "АРАСЫНАН", "ҚАЗІР ТАҢДАЙМЫН", 1250),
    (13.05, 14.90, "ЖЕКЕГЕ ЖАЗАМЫН", "ҚАЗІР", 1330),
    (19.10, 20.95, "СЕН ДЕ", "ДӘЛ ОСЫЛАЙ", 1220),
    (20.95, 23.45, "МАҒАН ТІРКЕЛГЕНІҢ ҮШІН", "АҚШАЛАЙ СЫЙЛЫҚ АЛАСЫҢ", 1220),
    (23.45, 24.70, "ОЛ ҮШІН", "ТЕК ҚАНА", 1220),
    (24.70, 26.20, "МАҒАН", "ТІРКЕЛСЕҢ БОЛДЫ", 1220),
]
# camera: (edit t, scale, origin x, origin y, kind)
FACE = (540, 600)
CAM = [(0.0, 1.06, *FACE, "snap"), (0.04, 1.1, *FACE, "push"), (1.15, 1.2, *FACE, "snap"), (1.19, 1.24, *FACE, "push"),
       (2.75, 1.0, *FACE, "snap"), (2.79, 1.06, *FACE, "push"), (4.85, 1.14, *FACE, "snap"), (4.89, 1.18, *FACE, "push"),
       (6.70, 1.04, *FACE, "snap"), (6.74, 1.08, *FACE, "push"),
       (8.55, 1.0, 540, 960, "snap"), (8.59, 1.12, 540, 960, "push"), (9.85, 1.08, 540, 960, "snap"), (9.89, 1.18, 540, 960, "push"),
       (11.15, 1.0, 540, 960, "snap"), (11.19, 1.1, 540, 960, "push"), (12.55, 1.0, 540, 960, "snap"), (12.59, 1.08, 540, 960, "push"),
       (19.30, 1.0, *FACE, "snap"), (19.34, 1.05, *FACE, "push"), (20.95, 1.12, *FACE, "snap"), (20.99, 1.15, *FACE, "push"),
       (22.20, 1.22, *FACE, "snap"), (22.24, 1.25, *FACE, "push"), (23.45, 1.04, *FACE, "snap"), (23.49, 1.08, *FACE, "push"),
       (25.70, 1.18, *FACE, "snap"), (25.74, 1.2, *FACE, "push")]
T = dict(money=1.15, moneyOut=3.1, pick=8.6, pickOut=12.5, proof=15.05, proofZoom=16.6, proofOut=19.2,
         gift=22.2, giftOut=23.6, btn=24.7, tap=25.75)


def esc(s):
    return s.replace("&", "&amp;").replace("<", "&lt;")


def cap_html(i, l1, l2, y):
    s1 = int(min(100, 790 / (len(l1) * 0.70)))
    s2 = int(min(80, s1 * 0.86, 790 / (max(1, len(l2)) * 0.70)))
    letters = "".join(f'<span class="ch">{esc(c) if c != " " else "&nbsp;"}</span>' for c in l2)
    return (f'<div class="cap" id="c{i}" style="top:{y}px"><div class="l1" style="font-size:{s1}px">{esc(l1)}</div>'
            f'<div class="l2" style="font-size:{s2}px">{letters}</div></div>')


rnd = random.Random(7)
BILLS = [(rnd.randint(-40, 980), rnd.uniform(-0.25, 0.9), rnd.randint(-40, 40), rnd.uniform(0.75, 1.15), rnd.choice([0, 1]))
         for _ in range(16)]
bills = "".join(f'<div class="bill b{k}" style="left:{x}px;transform:scale({sc:.2f})"><span>₸</span></div>'
                for i, (x, d, r, sc, k) in enumerate(BILLS))
GIFT = [(rnd.uniform(-1, 1), rnd.uniform(0.4, 1)) for _ in range(12)]
coins = "".join('<div class="coin">₸</div>' for _ in GIFT)
caps = "\n".join(cap_html(i, *c[2:]) for i, c in enumerate(CAPS))
CHK = '<svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7"/></svg>'

html = f"""<!doctype html>
<html lang="kk">
<head>
<meta charset="UTF-8" />
<meta name="viewport" content="width=1080, height=1920" />
<script src="https://cdn.jsdelivr.net/npm/gsap@3.15.0/dist/gsap.min.js"></script>
<style>
@font-face{{font-family:"Montserrat KZ";src:url(assets/fonts/montserrat.ttf) format("truetype");font-weight:100 900;font-display:block}}
*{{margin:0;padding:0;box-sizing:border-box}}
html,body{{width:1080px;height:1920px;overflow:hidden;background:#000}}
#root{{position:relative;width:1080px;height:1920px;overflow:hidden;font-family:"Montserrat KZ"}}
#cam{{position:absolute;inset:0}}
#cam video{{position:absolute;inset:0;width:1080px;height:1920px;object-fit:cover}}
.layer{{position:absolute;inset:0;pointer-events:none}}
.cap{{position:absolute;left:60px;right:60px;text-align:center;opacity:0;white-space:nowrap}}
.l1,.l2{{font-weight:900;text-transform:uppercase;line-height:1.08;-webkit-text-stroke:9px #111;paint-order:stroke fill;text-shadow:0 6px 18px rgba(0,0,0,.55)}}
.l1{{color:#FFE680}} .l2{{color:#fff;margin-top:4px}} .ch{{opacity:0}}
/* money */
#money{{position:absolute;inset:0;opacity:0}}
#sum{{position:absolute;left:0;right:0;top:170px;text-align:center;font:900 168px/1 "Montserrat KZ";color:#3DFF8C;-webkit-text-stroke:10px #0b2a17;paint-order:stroke fill;
  text-shadow:0 0 60px rgba(61,255,140,.65),0 10px 30px rgba(0,0,0,.5)}}
#sum small{{display:block;font:900 54px "Montserrat KZ";color:#fff;-webkit-text-stroke:7px #111;margin-top:10px;letter-spacing:.04em}}
.bill{{position:absolute;top:-200px;width:190px;height:92px;border-radius:12px;background:linear-gradient(135deg,#7fd99a,#2f9e5a 55%,#1f7a43);
  border:4px solid #d9f7e2;box-shadow:0 10px 24px rgba(0,0,0,.35);display:flex;align-items:center;justify-content:center}}
.bill.b1{{background:linear-gradient(135deg,#ffe08a,#e8a93b 55%,#b97a16);border-color:#fff3cf}}
.bill span{{width:58px;height:58px;border-radius:50%;background:rgba(255,255,255,.85);color:#1f7a43;font:900 40px/58px "Montserrat KZ";text-align:center}}
/* random pick */
#pick{{position:absolute;left:50%;top:150px;width:760px;margin-left:-380px;opacity:0;background:rgba(10,12,20,.86);border:3px solid rgba(255,230,128,.6);
  border-radius:34px;padding:28px 36px 34px;box-shadow:0 24px 60px rgba(0,0,0,.5)}}
#pick .t{{font:900 50px "Montserrat KZ";color:#fff;text-align:center}}
#pick .t b{{color:#FFE680}}
#pick .bar{{margin-top:22px;height:30px;border-radius:15px;background:#2a2f3c;overflow:hidden}}
#pick .fill{{height:100%;width:100%;border-radius:15px;background:linear-gradient(90deg,#FFE680,#3DFF8C);transform-origin:0 50%;transform:scaleX(0)}}
#pick .pc{{margin-top:14px;text-align:center;font:900 44px "Montserrat KZ";color:#3DFF8C}}
/* proof */
#proof{{position:absolute;inset:0;opacity:0;background:radial-gradient(90% 60% at 50% 45%,rgba(40,20,70,.92),rgba(5,6,12,.96))}}
#proof .lbl{{position:absolute;left:0;right:0;top:120px;text-align:center;font:900 62px/1.1 "Montserrat KZ";color:#FFE680;-webkit-text-stroke:8px #111;paint-order:stroke fill}}
#proof .lbl b{{color:#3DFF8C}}
#ph{{position:absolute;left:50%;top:300px;width:600px;height:1304px;margin-left:-300px;border-radius:64px;background:#111;padding:14px;
  box-shadow:0 40px 90px rgba(0,0,0,.7),0 0 0 3px #3a3a44;transform-origin:50% 50%}}
#ph .scr{{width:100%;height:100%;border-radius:52px;overflow:hidden;position:relative;background:#fff}}
#ph img{{position:absolute;left:0;top:0;width:572px;transform-origin:450px 640px}}
#ring{{position:absolute;left:258px;top:411px;width:320px;height:110px;border:7px solid #3DFF8C;border-radius:26px;opacity:0;box-shadow:0 0 40px rgba(61,255,140,.8)}}
#ok{{position:absolute;left:50%;top:1640px;transform:translateX(-50%);opacity:0;display:flex;align-items:center;gap:18px;background:#17b26a;color:#fff;
  font:900 56px "Montserrat KZ";padding:18px 40px;border-radius:40px;white-space:nowrap;box-shadow:0 16px 40px rgba(23,178,106,.5)}}
#ok svg{{width:56px;height:56px;fill:none;stroke:#fff;stroke-width:4;stroke-linecap:round;stroke-linejoin:round}}
/* gift burst + follow button */
.coin{{position:absolute;left:498px;top:1780px;width:84px;height:84px;border-radius:50%;opacity:0;background:radial-gradient(circle at 35% 30%,#fff6c4,#ffd23f 45%,#c98a10);
  border:4px solid #fff0a8;color:#8a5a00;font:900 44px/76px "Montserrat KZ";text-align:center;box-shadow:0 8px 20px rgba(0,0,0,.35)}}
#btn{{position:absolute;left:50%;top:1500px;width:520px;margin-left:-260px;opacity:0;background:#0095F6;color:#fff;font:900 60px "Montserrat KZ";
  text-align:center;padding:22px 0 26px;border-radius:30px;box-shadow:0 18px 40px rgba(0,149,246,.5)}}
#rip{{position:absolute;left:50%;top:50%;width:160px;height:160px;margin:-80px;border-radius:50%;border:7px solid #fff;opacity:0}}
</style>
</head>
<body>
<div id="root" data-composition-id="main" data-start="0" data-duration="{DUR}" data-width="1080" data-height="1920">
  <div id="cam"><video id="src" class="clip" src="assets/edit.mp4" data-start="0" data-duration="{DUR}" data-track-index="0" data-has-audio="true"></video></div>
  <div class="layer clip" id="gfx" data-start="0" data-duration="{DUR}" data-track-index="1">
    <div id="money">{bills}<div id="sum"><span id="num">0</span> ₸<small>ҰТЫС</small></div></div>
    <div id="pick"><div class="t">ЖЕҢІМПАЗДЫ <b>ТАҢДАУ</b></div><div class="bar"><div class="fill"></div></div><div class="pc"><span id="pcn">0</span>%</div></div>
    <div id="proof"><div class="lbl">ЖЕҢІМПАЗҒА <b>20 000 ₸</b><br>ЖІБЕРІЛДІ</div>
      <div id="ph"><div class="scr"><img id="chat" src="assets/chat.jpg" alt="переписка с победителем"><div id="ring"></div></div></div>
      <div id="ok">{CHK}ДӘЛЕЛ</div></div>
    {coins}
    <div id="btn">+ ТІРКЕЛУ<div id="rip"></div></div>
  </div>
  <div class="layer clip" id="caps" data-start="0" data-duration="{DUR}" data-track-index="2">
{caps}
  </div>
</div>
<script>
const tl = gsap.timeline({{ paused: true }});
const T = {json.dumps(T)};
const CAPS = {json.dumps([[s, e] for s, e, *_ in CAPS])};
const CAM = {json.dumps(CAM)};
const BILLS = {json.dumps(BILLS)};
const GIFT = {json.dumps(GIFT)};
const DUR = {DUR};
let prev = 1.0;
CAM.forEach(([t, s, x, y, k], i) => {{
  const next = CAM[i + 1] ? CAM[i + 1][0] : DUR;
  const o = x + "px " + y + "px";
  if (k === "snap") tl.set("#cam", {{ scale: s, transformOrigin: o }}, t);
  else tl.fromTo("#cam", {{ scale: prev, transformOrigin: o }}, {{ scale: s, duration: Math.max(0.3, next - t), ease: "sine.inOut", immediateRender: false }}, t);
  prev = s;
}});
CAPS.forEach(([s, e], i) => {{
  const id = "#c" + i;
  const next = CAPS[i + 1] ? CAPS[i + 1][0] : DUR;
  const out = Math.min(e + 0.25, next);
  tl.fromTo(id, {{ opacity: 0 }}, {{ opacity: 1, duration: 0.01 }}, s);
  tl.fromTo(id + " .l1", {{ scale: 0.7, y: 20 }}, {{ scale: 1, y: 0, duration: 0.18, ease: "back.out(2.2)", immediateRender: false }}, s);
  const n = Math.max(1, document.querySelectorAll(id + " .ch").length);
  const st = Math.min(0.03, Math.max(0.01, (e - s - 0.3) * 0.55 / n));
  tl.fromTo(id + " .ch", {{ opacity: 0 }}, {{ opacity: 1, duration: 0.01, stagger: st, immediateRender: false }}, s + 0.12);
  tl.to(id, {{ opacity: 0, duration: 0.07 }}, out - 0.07);
}});
// money: counter + bills rain
tl.fromTo("#money", {{ opacity: 0 }}, {{ opacity: 1, duration: 0.05 }}, T.money);
tl.fromTo("#sum", {{ scale: 0.4, y: -60 }}, {{ scale: 1, y: 0, duration: 0.35, ease: "back.out(2)", immediateRender: false }}, T.money);
const cnt = {{ v: 0 }};
tl.fromTo(cnt, {{ v: 0 }}, {{ v: 20000, duration: 0.8, ease: "power2.out", immediateRender: false,
  onUpdate: () => {{ document.getElementById("num").textContent = Math.round(cnt.v / 100) * 100 === 20000 ? "20 000" : (Math.round(cnt.v / 100) * 100).toLocaleString("ru-RU").replace(/\\u00a0/g, " "); }} }}, T.money);
tl.fromTo("#sum", {{ scale: 1 }}, {{ scale: 1.08, duration: 0.12, yoyo: true, repeat: 1, ease: "power2.out", immediateRender: false }}, T.money + 0.8);
document.querySelectorAll("#money .bill").forEach((el, i) => {{
  const [x, d, r] = BILLS[i];
  tl.fromTo(el, {{ y: 0, rotation: r }}, {{ y: 2350, rotation: r + (i % 2 ? 160 : -160), duration: 1.7, ease: "power1.in", immediateRender: false }}, T.money + 0.05 + Math.max(0, d) * 0.6);
}});
tl.to("#money", {{ opacity: 0, duration: 0.2 }}, T.moneyOut - 0.2);
// random pick
tl.fromTo("#pick", {{ opacity: 0, y: -60, scale: 0.9 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.3, ease: "back.out(2)" }}, T.pick);
const pc = {{ v: 0 }};
tl.fromTo("#pick .fill", {{ scaleX: 0 }}, {{ scaleX: 1, duration: T.pickOut - T.pick - 0.5, ease: "power1.inOut", immediateRender: false }}, T.pick + 0.2);
tl.fromTo(pc, {{ v: 0 }}, {{ v: 100, duration: T.pickOut - T.pick - 0.5, ease: "power1.inOut", immediateRender: false,
  onUpdate: () => {{ document.getElementById("pcn").textContent = Math.round(pc.v); }} }}, T.pick + 0.2);
tl.to("#pick", {{ opacity: 0, y: -40, duration: 0.2 }}, T.pickOut - 0.2);
// proof: whole chat, then zoom to the Kaspi receipt
tl.fromTo("#proof", {{ opacity: 0 }}, {{ opacity: 1, duration: 0.15 }}, T.proof);
tl.fromTo("#proof .lbl", {{ opacity: 0, scale: 0.6 }}, {{ opacity: 1, scale: 1, duration: 0.3, ease: "back.out(2)", immediateRender: false }}, T.proof + 0.1);
tl.fromTo("#ph", {{ y: 1500, rotation: 6 }}, {{ y: 0, rotation: 0, duration: 0.5, ease: "power3.out", immediateRender: false }}, T.proof);
tl.fromTo("#chat", {{ scale: 1 }}, {{ scale: 2.0, x: -40, y: -60, duration: 0.6, ease: "power2.inOut", immediateRender: false }}, T.proofZoom);
tl.fromTo("#ring", {{ opacity: 0, scale: 1.4 }}, {{ opacity: 1, scale: 1, duration: 0.25, ease: "back.out(2)", immediateRender: false }}, T.proofZoom + 0.6);
tl.fromTo("#ok", {{ opacity: 0, scale: 0.5 }}, {{ opacity: 1, scale: 1, duration: 0.25, ease: "back.out(2.4)", immediateRender: false }}, T.proofZoom + 0.75);
tl.to("#chat", {{ scale: 2.12, x: -50, y: -75, duration: T.proofOut - T.proofZoom - 0.6, ease: "none" }}, T.proofZoom + 0.6);
tl.fromTo("#ph", {{ rotation: 0 }}, {{ rotation: -1.5, duration: T.proofOut - T.proofZoom - 0.6, ease: "sine.inOut", immediateRender: false }}, T.proofZoom + 0.6);
tl.to("#proof", {{ opacity: 0, duration: 0.15 }}, T.proofOut - 0.15);
// gift: coin burst on «ақшалай сыйлық»
document.querySelectorAll(".coin").forEach((el, i) => {{
  const [dx, h] = GIFT[i];
  tl.fromTo(el, {{ opacity: 1, x: 0, y: 0, scale: 0.4, rotation: 0 }}, {{ x: dx * 470, y: -420 - 160 * h, scale: 1, rotation: dx * 200, duration: 0.55, ease: "power2.out", immediateRender: false }}, T.gift + i * 0.02);
  tl.to(el, {{ y: 900, opacity: 0, duration: 0.7, ease: "power2.in" }}, T.gift + 0.57 + i * 0.02);
}});
// follow button + tap
tl.fromTo("#btn", {{ opacity: 0, y: 80, scale: 0.8 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.3, ease: "back.out(2)" }}, T.btn);
tl.fromTo("#btn", {{ scale: 1 }}, {{ scale: 0.92, duration: 0.08, yoyo: true, repeat: 1, immediateRender: false }}, T.tap);
tl.fromTo("#rip", {{ opacity: 0.9, scale: 0.3 }}, {{ opacity: 0, scale: 2.2, duration: 0.45, ease: "power2.out", immediateRender: false }}, T.tap);
tl.set("#btn", {{ backgroundColor: "#17b26a" }}, T.tap + 0.08);
window.__timelines = window.__timelines || {{}};
window.__timelines["main"] = tl;
tl.seek(0);
</script>
</body>
</html>
"""
open(os.path.join(P, "index.html"), "w", encoding="utf-8").write(html)
open(os.path.join(P, "meta.json"), "w").write('{"name":"j18"}')
json.dump({"T": T, "dur": DUR}, open(os.path.join(B, "timing.json"), "w"), indent=1)
print("dur", DUR)
