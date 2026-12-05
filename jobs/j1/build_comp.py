#!/usr/bin/env python3
"""Generates the HyperFrames composition for j1 from the timed transcript.
Times below are ORIGINAL source times (guide subs + word timings); tm() maps them to the cut edit."""
import json, os, shutil

HERE = os.path.dirname(os.path.abspath(__file__))
P = os.path.join(HERE, "hf")
os.makedirs(os.path.join(P, "assets", "fonts"), exist_ok=True)
FONTS = os.path.join(HERE, "..", "..", "assets", "fonts")
shutil.copy(os.path.join(FONTS, "Oswald[wght].ttf"), os.path.join(P, "assets", "fonts", "oswald.ttf"))
shutil.copy(os.path.join(FONTS, "GolosText[wght].ttf"), os.path.join(P, "assets", "fonts", "golos.ttf"))
if not os.path.exists(os.path.join(P, "assets", "edit.mp4")):
    os.system(f"ffmpeg -v error -y -i {HERE}/build/edit.mov -c:v libx264 -crf 12 -preset slow -pix_fmt yuv420p "
              f"-c:a aac -b:a 320k {P}/assets/edit.mp4")

# kept source ranges -> edit timeline
SEGS = [(0.3667, 8.9333), (9.0667, 12.4667), (12.6333, 29.0333), (29.2, 30.3333)]


def tm(t):
    acc = 0.0
    for s, e in SEGS:
        if t < s:
            return round(acc, 3)
        if t <= e:
            return round(acc + t - s, 3)
        acc += e - s
    return round(acc, 3)


DUR = tm(99)
CUTS = [tm(e) for s, e in SEGS[:-1]]

# captions: (start, end, text with *keyword* marks, colour of keyword)
Y, G, R = "y", "g", "r"
CAPS = [
    (0.42, 1.34, "САҒАН КҮНДЕЛІКТІ", None),
    (1.82, 2.50, "ТАБУ ҮШІН", None),
    (2.50, 2.96, "БІРЕУДЕН", None),
    (2.96, 3.88, "*1 КУРС* АЛЫП", Y),
    (3.88, 4.72, "ОНЫҢ ЕЩЕ ОНЫҢ", None),
    (4.72, 5.68, "АРТЫНАН *ЖҮГІРІП*", Y),
    (5.70, 6.56, "МӘКЕ-СӘКЕ ДЕП", None),
    (6.62, 7.46, "ЕЩЕ ОДАН", None),
    (7.46, 8.80, "*ТОҚТАМАЙ* ОҚЫП", Y),
    (9.12, 10.00, "ОДАН ЕШҚАНДАЙ САҒАН", None),
    (10.00, 10.52, "ЕЩЕ ОҒАН", None),
    (10.52, 11.32, "ЕЩЕ *АҚША ТӨЛЕЙСІҢ*", R),
    (11.32, 12.40, "МЕН САҒАН АЙТАЙЫН", None),
    (12.66, 13.32, "МЕН САҒАН ОНДАЙ", None),
    (13.32, 14.22, "АРТЫҚ СЕНЕН", None),
    (14.22, 14.66, "ЕШҚАНДАЙ", None),
    (14.66, 15.24, "*1 ТИЫНДЫ*", G),
    (15.24, 16.06, "АҚША *АЛМАЙМЫН*", R),
    (16.06, 16.78, "ӨЙТКЕНІ МЕН САҒАН", None),
    (16.78, 17.66, "*ПОЛНЫЙ КУРСТЫ*", Y),
    (17.66, 18.58, "ӨЗІМ САҒАН", None),
    (18.58, 19.20, "*ТЕГІН* БЕРЕМІН", Y),
    # 19.24-23.24: the checklist is the caption (same words)
    # 23.24-24.08 «барлығының санын» uncertain in the guide -> no on-screen words
    (24.08, 24.82, "ӨЗІМ АЙТЫП ТҰРЫП", None),
    (24.82, 25.56, "ҮЙРЕТЕТІН БОЛАМЫН", None),
    (25.56, 26.84, "СЕН *ТРЕЙДИНГ* САЛАСЫМЕН", Y),
    (26.84, 27.60, "*АҚША* ТАПҚЫҢ КЕЛСЕ", G),
    (27.60, 28.26, "ТӨМЕНДЕГІ ПОДРОБНЕЕ", None),
    (28.26, 28.95, "КНОПКАСЫН БАСЫП", None),
    (29.20, 30.30, "*ТРЕЙДИНГ* КАНАЛЫНА ӨТ", Y),
]
CHECK = [(19.24, "ҚАНДАЙ СТРАТЕГИЯ"), (20.38, "ҚАЛАЙ АЛУ КЕРЕК"), (21.64, "НЕНІ АЛУ КЕРЕК"), (22.40, "НЕНІ САТУ КЕРЕК")]

# camera: (time, scale, kind) kind: snap = cut-like jump, push = slow ease
CAM = [(0.37, 1.0, "snap"), (0.37, 1.06, "push"), (2.96, 1.16, "snap"), (3.88, 1.0, "snap"), (5.70, 1.12, "snap"),
       (6.62, 1.0, "snap"), (7.46, 1.12, "snap"), (9.07, 1.02, "snap"), (10.52, 1.2, "snap"), (11.32, 1.0, "snap"),
       (12.64, 1.1, "snap"), (14.22, 1.0, "snap"), (16.06, 1.0, "snap"), (16.06, 1.08, "push"), (18.58, 1.2, "snap"),
       (19.24, 1.0, "snap"), (23.24, 1.1, "snap"), (25.56, 1.0, "snap"), (27.60, 1.0, "snap"), (27.60, 1.08, "push"),
       (29.20, 1.16, "snap")]


def cap_html(i, text, col):
    parts = []
    for k, chunk in enumerate(text.split("*")):
        if not chunk:
            continue
        cls = f"kw {col}" if k % 2 == 1 else ""
        for w in chunk.split():
            parts.append(f'<span class="w {cls}">{w}</span>')
    n = len(text.replace("*", ""))
    size = max(76, min(104, int(880 / (n * 0.56))))
    hi = " hi" if CAPS[i][0] >= 27.5 else ""
    return f'<div class="cap{hi}" id="c{i}" style="font-size:{size}px">{"".join(parts)}</div>'


caps = "\n".join(cap_html(i, t, c) for i, (s, e, t, c) in enumerate(CAPS))
checks = "\n".join(f'<div class="ck" id="k{i}"><span class="box"><svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7"/></svg></span><span class="ct">{t}</span></div>'
                   for i, (s, t) in enumerate(CHECK))

js_caps = json.dumps([[tm(s), tm(e)] for s, e, _, _ in CAPS])
js_cam = json.dumps([[tm(t), sc, k] for t, sc, k in CAM])
T = {k: tm(v) for k, v in dict(
    m100=1.30, m100out=2.55, c1=2.96, c2=3.88, c3=4.30, cOut=4.85, pay=10.52, payOut=11.40,
    tiyn=14.66, tiynX=15.30, tiynOut=16.10, full=16.78, free=18.58, fullOut=19.22,
    ck=[s for s, _ in CHECK], ckOut=23.30, chart=25.80, chartOut=27.55, cta=27.60, tap=28.30, end=99).items()
     if k != "ck"}
T["ck"] = [tm(s) for s, _ in CHECK]

html = f"""<!doctype html>
<html lang="kk">
<head>
<meta charset="UTF-8" />
<meta name="viewport" content="width=1080, height=1920" />
<script src="https://cdn.jsdelivr.net/npm/gsap@3.15.0/dist/gsap.min.js"></script>
<style>
@font-face{{font-family:"Oswald KZ";src:url(assets/fonts/oswald.ttf) format("truetype");font-weight:200 700;font-display:block}}
@font-face{{font-family:"Golos KZ";src:url(assets/fonts/golos.ttf) format("truetype");font-weight:400 900;font-display:block}}
*{{margin:0;padding:0;box-sizing:border-box}}
html,body{{width:1080px;height:1920px;overflow:hidden;background:#000}}
#root{{position:relative;width:1080px;height:1920px;overflow:hidden;font-family:"Oswald KZ"}}
#cam{{position:absolute;inset:0;transform-origin:560px 760px}}
#cam video{{position:absolute;inset:0;width:1080px;height:1920px;object-fit:cover}}
#vig{{position:absolute;inset:0;pointer-events:none;background:radial-gradient(120% 75% at 52% 42%,rgba(0,0,0,0) 55%,rgba(0,0,0,.38) 100%)}}
#flash{{position:absolute;inset:0;background:#ff2a2a;mix-blend-mode:soft-light;opacity:0}}
#white{{position:absolute;inset:0;background:#fff;opacity:0}}
.layer{{position:absolute;inset:0;pointer-events:none}}
/* captions: chest zone, 1-3 words, Oswald caps */
.cap{{position:absolute;left:90px;right:90px;top:1190px;text-align:center;color:#fff;font:700 104px/1.02 "Oswald KZ";
  letter-spacing:.005em;text-transform:uppercase;opacity:0;
  text-shadow:0 6px 22px rgba(0,0,0,.55),0 2px 4px rgba(0,0,0,.6)}}
.cap.hi{{top:1050px}}
.cap .w{{display:inline-block;margin:0 .13em;opacity:0}}
.kw.y{{color:#FFD23F;text-shadow:0 0 26px rgba(255,210,63,.55),0 4px 14px rgba(0,0,0,.6)}}
.kw.g{{color:#3DFF8C;text-shadow:0 0 28px rgba(61,255,140,.55),0 4px 14px rgba(0,0,0,.6)}}
.kw.r{{color:#FF4545;text-shadow:0 0 26px rgba(255,69,69,.5),0 4px 14px rgba(0,0,0,.6)}}
/* $100 */
#m100{{position:absolute;left:0;right:0;top:215px;text-align:center;opacity:0}}
#m100 .lb{{font:600 44px "Golos KZ";color:#e9f7ee;letter-spacing:.18em}}
#m100 .num{{font:700 230px/1 "Oswald KZ";color:#3DFF8C;text-shadow:0 0 40px rgba(61,255,140,.7),0 0 90px rgba(61,255,140,.35),0 8px 24px rgba(0,0,0,.5)}}
/* course cards */
.card{{position:absolute;left:50%;top:250px;width:330px;height:190px;margin-left:-165px;border-radius:26px;
  background:linear-gradient(160deg,#ffffff,#e7ebf2);box-shadow:0 18px 40px rgba(0,0,0,.45);opacity:0;
  display:flex;align-items:center;gap:20px;padding:0 28px}}
.card .pl{{width:74px;height:74px;border-radius:50%;background:#1f2a44;display:flex;align-items:center;justify-content:center}}
.card .pl:after{{content:"";border-left:26px solid #fff;border-top:16px solid transparent;border-bottom:16px solid transparent;margin-left:8px}}
.card .t{{font:800 58px "Golos KZ";color:#1f2a44}}
.card .p{{position:absolute;right:-18px;top:-22px;background:#FF4545;color:#fff;font:800 34px "Golos KZ";padding:6px 16px;border-radius:40px}}
/* minus money */
.minus{{position:absolute;top:330px;font:700 120px "Oswald KZ";color:#FF4545;opacity:0;text-shadow:0 0 30px rgba(255,69,69,.55),0 6px 18px rgba(0,0,0,.5)}}
/* 1 tiyn */
#tiyn{{position:absolute;left:50%;top:190px;width:300px;height:300px;margin-left:-150px;opacity:0}}
#tiyn .coin{{position:absolute;inset:0;border-radius:50%;background:radial-gradient(circle at 35% 30%,#fff3b8,#f2c230 45%,#b98a12 100%);
  box-shadow:inset 0 0 0 14px rgba(255,255,255,.25),0 18px 40px rgba(0,0,0,.5);display:flex;flex-direction:column;align-items:center;justify-content:center}}
#tiyn .n{{font:700 130px/0.9 "Oswald KZ";color:#5b4106}}
#tiyn .u{{font:800 40px "Golos KZ";color:#5b4106;letter-spacing:.12em}}
#tiyn .x{{position:absolute;left:-40px;right:-40px;top:50%;height:30px;margin-top:-15px;background:#FF3030;border-radius:16px;
  box-shadow:0 0 30px rgba(255,48,48,.7);transform:rotate(-28deg) scaleX(0);transform-origin:left center}}
#tiyn .x2{{transform:rotate(28deg) scaleX(0)}}
/* full course / free */
#full{{position:absolute;left:50%;top:150px;width:620px;margin-left:-310px;opacity:0}}
#full .box{{background:linear-gradient(160deg,#1d2740,#0e1424);border:3px solid rgba(255,255,255,.15);border-radius:34px;padding:34px 40px;
  box-shadow:0 24px 60px rgba(0,0,0,.55);text-align:center}}
#full .h{{font:800 62px "Golos KZ";color:#fff;letter-spacing:.01em}}
#full .s{{font:600 34px "Golos KZ";color:#9fb3d1;margin-top:8px;letter-spacing:.12em}}
#free{{position:absolute;left:50%;top:335px;margin-left:-220px;width:440px;text-align:center;opacity:0;
  font:700 150px/1 "Oswald KZ";color:#111;background:#FFD23F;border-radius:26px;padding:10px 0 18px;
  box-shadow:0 0 60px rgba(255,210,63,.6),0 18px 40px rgba(0,0,0,.5);overflow:hidden}}
#free .sh{{position:absolute;top:-20%;bottom:-20%;width:120px;left:-160px;background:linear-gradient(90deg,transparent,rgba(255,255,255,.85),transparent);transform:skewX(-20deg)}}
/* checklist (caption zone) */
#cl{{position:absolute;left:120px;right:120px;top:1060px}}
.ck{{display:flex;align-items:center;gap:26px;background:rgba(10,14,24,.78);border:2px solid rgba(255,255,255,.12);border-radius:26px;
  padding:16px 26px;margin-bottom:18px;opacity:0}}
.ck .box{{width:64px;height:64px;border-radius:16px;background:#2b3550;display:flex;align-items:center;justify-content:center;flex:none}}
.ck svg{{width:46px;height:46px;fill:none;stroke:#3DFF8C;stroke-width:3.2;stroke-linecap:round;stroke-linejoin:round;stroke-dasharray:24;stroke-dashoffset:24}}
.ck .ct{{font:700 62px/1.05 "Oswald KZ";color:#fff}}
/* trading chart */
#chart{{position:absolute;left:120px;right:120px;top:190px;height:330px;opacity:0}}
#chart .bg{{position:absolute;inset:0;border-radius:28px;background:rgba(8,12,20,.72);border:2px solid rgba(255,255,255,.12)}}
#chart .cdl{{position:absolute;bottom:40px;width:46px;border-radius:6px;transform-origin:bottom;transform:scaleY(0)}}
#chart .wick{{position:absolute;left:21px;width:4px;top:-26px;bottom:-26px;background:inherit;opacity:.7;border-radius:2px}}
/* CTA */
#cta{{position:absolute;left:50%;top:1420px;width:600px;margin-left:-300px;text-align:center;opacity:0}}
#cta .btn{{display:inline-block;background:#fff;color:#111;font:800 70px "Golos KZ";padding:22px 70px 26px;border-radius:999px;
  box-shadow:0 0 0 0 rgba(255,255,255,.55),0 18px 40px rgba(0,0,0,.5);position:relative}}
#cta .arr{{width:90px;height:90px;margin:22px auto 0}}
#cta .arr svg{{width:90px;height:90px;fill:none;stroke:#FFD23F;stroke-width:9;stroke-linecap:round;stroke-linejoin:round;filter:drop-shadow(0 0 16px rgba(255,210,63,.7))}}
#cta .rip{{position:absolute;left:50%;top:50%;width:140px;height:140px;margin:-70px;border-radius:50%;border:6px solid #FFD23F;opacity:0}}
</style>
</head>
<body>
<div id="root" data-composition-id="main" data-start="0" data-duration="{DUR}" data-width="1080" data-height="1920">
  <div id="cam"><video id="src" class="clip" src="assets/edit.mp4" data-start="0" data-duration="{DUR}" data-track-index="0" data-has-audio="true"></video></div>
  <div class="layer clip" id="fx" data-start="0" data-duration="{DUR}" data-track-index="1"><div id="vig"></div><div id="flash"></div><div id="white"></div></div>
  <div class="layer clip" id="gfx" data-start="0" data-duration="{DUR}" data-track-index="2">
    <div id="m100"><div class="lb">КҮНДЕЛІКТІ</div><div class="num">$<span id="cnt">0</span></div></div>
    <div class="card" id="cd0"><div class="pl"></div><div class="t">КУРС</div><div class="p">$</div></div>
    <div class="card" id="cd1"><div class="pl"></div><div class="t">КУРС</div><div class="p">$</div></div>
    <div class="card" id="cd2"><div class="pl"></div><div class="t">КУРС</div><div class="p">$</div></div>
    <div class="minus" id="mi0" style="left:170px">−$</div><div class="minus" id="mi1" style="left:445px">−$</div><div class="minus" id="mi2" style="left:720px">−$</div>
    <div id="tiyn"><div class="coin"><div class="n">1</div><div class="u">ТИЫН</div></div><div class="x"></div><div class="x x2"></div></div>
    <div id="full"><div class="box"><div class="h">ПОЛНЫЙ КУРС</div></div></div>
    <div id="free"><span>ТЕГІН</span><div class="sh"></div></div>
    <div id="chart"><div class="bg"></div></div>
    <div id="cl">{checks}</div>
    <div id="cta"><div class="btn">ПОДРОБНЕЕ<div class="rip"></div></div><div class="arr"><svg viewBox="0 0 90 90"><path d="M45 12v58M20 46l25 25 25-25"/></svg></div></div>
  </div>
  <div class="layer clip" id="caps" data-start="0" data-duration="{DUR}" data-track-index="3">
{caps}
  </div>
</div>
<script>
const tl = gsap.timeline({{ paused: true }});
const T = {json.dumps(T)};
const CAPS = {js_caps};
const CAM = {js_cam};
const DUR = {DUR};
// --- camera: snaps (cut-like) and slow pushes
let prev = 1.0;
CAM.forEach(([t, s, k], i) => {{
  const next = CAM[i + 1] ? CAM[i + 1][0] : DUR;
  if (k === "snap") tl.set("#cam", {{ scale: s }}, t);
  else tl.fromTo("#cam", {{ scale: prev }}, {{ scale: s, duration: Math.max(0.3, next - t), ease: "sine.inOut", immediateRender: false }}, t);
  prev = s;
}});
// --- captions: whole line in, words pop in a quick stagger, out on the next line
CAPS.forEach(([s, e], i) => {{
  const id = "#c" + i;
  const next = CAPS[i + 1] ? CAPS[i + 1][0] : DUR;
  const out = Math.min(e + 0.25, next);
  tl.fromTo(id, {{ opacity: 0 }}, {{ opacity: 1, duration: 0.01 }}, s);
  tl.fromTo(id + " .w", {{ opacity: 0, y: 26, scale: 0.86 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.16, stagger: 0.06, ease: "back.out(2.4)", immediateRender: false }}, s);
  tl.fromTo(id + " .kw", {{ scale: 1 }}, {{ scale: 1.05, duration: 0.12, yoyo: true, repeat: 1, ease: "power2.out", immediateRender: false }}, s + 0.18);
  tl.to(id, {{ opacity: 0, duration: 0.06 }}, out - 0.06);
}});
// --- $100 counter (hook)
const cnt = {{ v: 0 }};
tl.fromTo("#m100", {{ opacity: 0, y: -40, scale: 0.7 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.25, ease: "back.out(2)" }}, T.m100);
tl.fromTo(cnt, {{ v: 0 }}, {{ v: 100, duration: 0.45, ease: "power2.out", onUpdate: () => {{ document.getElementById("cnt").textContent = Math.round(cnt.v); }} }}, T.m100);
tl.to("#m100", {{ opacity: 0, scale: 1.25, filter: "blur(10px)", duration: 0.2, ease: "power2.in" }}, T.m100out);
// --- course cards pile up, then fly away
[T.c1, T.c2, T.c3].forEach((t, i) => {{
  tl.fromTo("#cd" + i, {{ opacity: 0, y: -260, rotation: (i - 1) * 9 - 6, x: (i - 1) * 60 }},
            {{ opacity: 1, y: i * 26, rotation: (i - 1) * 7, x: (i - 1) * 70, duration: 0.26, ease: "back.out(1.6)" }}, t);
}});
tl.to(["#cd0", "#cd1", "#cd2"], {{ x: "+=900", rotation: "+=25", opacity: 0, duration: 0.35, stagger: 0.05, ease: "power2.in" }}, T.cOut);
// --- paying again: red flash + three −$
tl.fromTo("#flash", {{ opacity: 0 }}, {{ opacity: 0.85, duration: 0.06 }}, T.pay);
tl.to("#flash", {{ opacity: 0, duration: 0.5 }}, T.pay + 0.08);
[0, 1, 2].forEach(i => {{
  tl.fromTo("#mi" + i, {{ opacity: 0, y: 80, scale: 0.6 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.18, ease: "back.out(2)" }}, T.pay + i * 0.14);
  tl.to("#mi" + i, {{ opacity: 0, y: -40, duration: 0.2 }}, T.payOut + i * 0.04);
}});
// --- 1 tiyn coin, crossed out on «алмаймын»
tl.fromTo("#tiyn", {{ opacity: 0, scale: 0.4, rotation: -40 }}, {{ opacity: 1, scale: 1, rotation: 0, duration: 0.3, ease: "back.out(1.8)" }}, T.tiyn);
tl.fromTo("#tiyn .x", {{ scaleX: 0 }}, {{ scaleX: 1, duration: 0.12, ease: "power3.out", immediateRender: false }}, T.tiynX);
tl.fromTo("#tiyn .x2", {{ scaleX: 0 }}, {{ scaleX: 1, duration: 0.12, ease: "power3.out", immediateRender: false }}, T.tiynX + 0.12);
tl.to("#tiyn", {{ opacity: 0, scale: 0.8, duration: 0.18 }}, T.tiynOut);
// --- full course card, then ТЕГІН stamp with shine
tl.fromTo("#full", {{ opacity: 0, y: -50 }}, {{ opacity: 1, y: 0, duration: 0.25, ease: "power3.out" }}, T.full);
tl.fromTo("#free", {{ opacity: 0, scale: 2.4, rotation: -14 }}, {{ opacity: 1, scale: 1, rotation: -7, duration: 0.16, ease: "power4.in" }}, T.free - 0.12);
tl.fromTo("#white", {{ opacity: 0 }}, {{ opacity: 0.35, duration: 0.03 }}, T.free + 0.04);
tl.to("#white", {{ opacity: 0, duration: 0.25 }}, T.free + 0.08);
tl.fromTo("#free .sh", {{ x: 0 }}, {{ x: 820, duration: 0.45, ease: "power2.inOut", immediateRender: false }}, T.free + 0.15);
tl.to(["#full", "#free"], {{ opacity: 0, y: -30, duration: 0.18 }}, T.fullOut);
// --- checklist: one row per spoken item, tick draws in
T.ck.forEach((t, i) => {{
  tl.fromTo("#k" + i, {{ opacity: 0, x: -60 }}, {{ opacity: 1, x: 0, duration: 0.2, ease: "power3.out" }}, t);
  tl.fromTo("#k" + i + " svg", {{ strokeDashoffset: 24 }}, {{ strokeDashoffset: 0, duration: 0.18, ease: "power2.out", immediateRender: false }}, t + 0.12);
}});
tl.to(".ck", {{ opacity: 0, x: 60, duration: 0.2, stagger: 0.04 }}, T.ckOut);
// --- trading chart: candles grow left to right
const ch = document.getElementById("chart");
const H = [70, 110, 90, 150, 130, 190, 170, 240];
H.forEach((h, i) => {{
  const c = document.createElement("div"); c.className = "cdl"; c.style.left = (50 + i * 92) + "px"; c.style.height = h + "px";
  c.style.background = (i === 2 || i === 4 || i === 6) ? "#FF4545" : "#3DFF8C"; c.innerHTML = '<div class="wick"></div>'; ch.appendChild(c);
}});
tl.fromTo("#chart", {{ opacity: 0, y: -30 }}, {{ opacity: 1, y: 0, duration: 0.22 }}, T.chart);
tl.fromTo("#chart .cdl", {{ scaleY: 0 }}, {{ scaleY: 1, duration: 0.16, stagger: 0.11, ease: "power2.out", immediateRender: false }}, T.chart + 0.1);
tl.to("#chart", {{ opacity: 0, y: -30, duration: 0.2 }}, T.chartOut);
// --- CTA: button bounces in, arrow pulses, tap on «кнопкасын басып»
tl.fromTo("#cta", {{ opacity: 0, y: 80, scale: 0.7 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.3, ease: "back.out(2)" }}, T.cta);
tl.fromTo("#cta .arr", {{ y: 0 }}, {{ y: 22, duration: 0.3, yoyo: true, repeat: 5, ease: "sine.inOut", immediateRender: false }}, T.cta + 0.3);
tl.fromTo("#cta .btn", {{ scale: 1 }}, {{ scale: 0.9, duration: 0.08, yoyo: true, repeat: 1, ease: "power2.out", immediateRender: false }}, T.tap);
tl.fromTo("#cta .rip", {{ opacity: 0.9, scale: 0.3 }}, {{ opacity: 0, scale: 3.2, duration: 0.5, ease: "power2.out", immediateRender: false }}, T.tap);
window.__timelines = window.__timelines || {{}};
window.__timelines["main"] = tl;
tl.seek(0);
</script>
</body>
</html>
"""
open(os.path.join(P, "index.html"), "w", encoding="utf-8").write(html)
json.dump({"T": T, "caps": [[tm(s), tm(e), t] for s, e, t, _ in CAPS], "cuts": CUTS, "dur": DUR},
          open(os.path.join(HERE, "build", "timing.json"), "w"), ensure_ascii=False, indent=1)
print("dur", DUR, "cuts", CUTS)
