#!/usr/bin/env python3
"""HyperFrames composition for j2 («авторлық стратегиямды тегін беремін»).
Times are ORIGINAL source times (word timings / guide subs / speech energy); tm() maps them onto the cut edit."""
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

SEGS = [(1.7333, 6.0), (6.1333, 9.0333), (9.1667, 10.1), (10.2667, 20.5667), (20.7667, 24.1667),
        (24.2667, 26.6667), (26.8667, 29.5333), (29.7667, 30.8333)]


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
Y, G, R, B = "y", "g", "r", "b"
CAPS = [
    (1.74, 2.68, "ОСЫНДАЙ *АҚШАНЫ*", G),
    (2.68, 3.50, "*КҮНІНЕ*", Y),
    (3.52, 4.15, "*АЙЫНА*", Y),
    (4.20, 5.10, "ТАБЫС ТАБУ", None),
    (5.14, 6.06, "СІЗДЕРДЕН БІРЕУДІҢ", None),
    (6.20, 6.74, "АРТЫНАН", None),
    (6.74, 7.48, "*ҚУАЛАП* ТҰРЫП", Y),
    (7.48, 8.32, "КУРС", None),
    (8.32, 8.78, "ЕЩЕ ОҒАН", None),
    (8.78, 9.80, "*АҚША ТӨЛЕП*", R),
    (9.92, 11.02, "А ОДАН БӨЛЕК", None),
    (11.10, 11.58, "ОНЫҢ АРТЫНАН", None),
    (11.58, 12.42, "МӘКЕ-СӘКЕ", None),
    (12.42, 13.32, "ЖҮГІРУДІҢ ЕШҚАНДАЙ", None),
    (13.32, 13.84, "*ҚАЖЕТІ ЖОҚ*", R),
    (13.84, 14.56, "НЕГЕ ДЕСЕҢІЗДЕР", None),
    (14.56, 15.38, "ӨЙТКЕНІ МЕН СІЗДЕРГЕ", None),
    (15.38, 16.76, "ӨЗІМНІҢ БІЛІМДІ", None),
    (16.80, 17.48, "ӨЗІМНІҢ *АВТОРЛЫҚ*", Y),
    (17.48, 18.12, "*СТРАТЕГИЯМДЫ*", Y),
    (18.12, 18.70, "СІЗДЕРГЕ", None),
    (18.70, 19.58, "*ТЕГІН* БЕРУГЕ", Y),
    (19.60, 20.45, "ДАЙЫНМЫН", None),
    (20.80, 21.55, "ЯҒНИ АСТЫНДА ТҰРҒАН", None),
    (21.55, 22.05, "*ПОДРОБНЕЕ*", Y),
    (22.05, 22.45, "КНОПКАСЫН БАСЫП", None),
    (22.55, 23.50, "МЕНІҢ *TELEGRAM*-ЫМА", B),
    (23.50, 24.05, "ӨТІП", None),
    (24.28, 25.55, "СІЗДЕР МЕНІҢ КУРСЫМДЫ", None),
    (25.55, 26.60, "БАРЛЫҒЫН ОБУЧЕНИЕНЫ", None),
    (26.88, 27.75, "*ТЕГІН* АЛСАҢЫЗДАР БОЛАДЫ", Y),
    (27.78, 28.38, "СІЗДЕРГЕ ТЕК ҚАНА", None),
    (28.40, 28.85, "АСТЫНА", None),
    (28.85, 29.48, "*ПОДРОБНЕЕ* КНОПКАСЫН БАСЫП", Y),
    (29.80, 30.80, "*TELEGRAM*-ҒА ӨТУ КЕРЕК", B),
]
# camera keyframes: (time, scale, originX, originY, kind)
FACE = (470, 640)
MONEY = (600, 1260)
CAM = [(1.74, 1.55, *MONEY, "snap"), (1.74, 1.40, *MONEY, "push"), (2.68, 1.12, *FACE, "snap"), (3.52, 1.22, *FACE, "snap"),
       (4.20, 1.12, *FACE, "snap"), (5.14, 1.12, *FACE, "push"), (6.74, 1.24, *FACE, "snap"), (7.48, 1.12, *FACE, "snap"),
       (8.78, 1.26, *FACE, "snap"), (9.92, 1.12, *FACE, "snap"), (11.58, 1.2, *FACE, "snap"), (12.42, 1.12, *FACE, "snap"),
       (13.32, 1.3, *FACE, "snap"), (13.84, 1.12, *FACE, "snap"), (15.38, 1.12, *FACE, "snap"), (15.38, 1.2, *FACE, "push"),
       (18.70, 1.32, *FACE, "snap"), (19.60, 1.12, *FACE, "snap"), (20.80, 1.12, *FACE, "snap"), (22.55, 1.22, *FACE, "snap"),
       (24.28, 1.12, *FACE, "snap"), (26.88, 1.26, *FACE, "snap"), (27.78, 1.12, *FACE, "snap"), (27.78, 1.18, *FACE, "push"),
       (29.80, 1.28, *FACE, "snap")]
T = {k: tm(v) for k, v in dict(
    day=2.68, month=3.52, grow=4.20, calOut=5.12,
    chase=6.20, chaseRun=6.74, chaseOut=8.30, pay=8.78, payOut=9.90,
    hustle=11.58, nope=13.32, nopeOut=13.86, q=13.84, qOut=14.56,
    doc=16.80, lockOpen=18.70, docOut=19.95,
    cta=21.55, tap=22.10, plane=22.55, ctaOut=24.10,
    pkg=24.28, pkg2=25.55, pkgFree=26.88, pkgOut=27.76,
    cta2=28.40, tap2=29.15, plane2=29.80).items()}


def cap_html(i, text, col):
    import re as _re
    # "*A B*" -> "*A* *B*" so each word is its own span; "*TELEGRAM*-ЫМА" stays one word
    t2 = _re.sub(r"\*([^*]+)\*", lambda m: " ".join(f"*{w}*" for w in m.group(1).split()), text)
    words = []
    for w in t2.split():
        inner = _re.sub(r"\*([^*]+)\*", lambda m: f'<span class="kw {col}">{m.group(1)}</span>', w)
        words.append(f'<span class="w">{inner}</span>')
    n = len(text.replace("*", ""))
    size = max(76, min(104, int(880 / (n * 0.56))))
    st = CAPS[i][0]
    cls = " top" if i == 0 else (" hi" if (21.5 <= st < 24.1 or st >= 28.4) else "")
    return f'<div class="cap{cls}" id="c{i}" style="font-size:{size}px">{"".join(words)}</div>'


caps = "\n".join(cap_html(i, t, c) for i, (s, e, t, c) in enumerate(CAPS))
js_caps = json.dumps([[tm(s), tm(e)] for s, e, _, _ in CAPS])
js_cam = json.dumps([[tm(t), s, x, y, k] for t, s, x, y, k in CAM])

PLANE = '<svg viewBox="0 0 64 64"><circle cx="32" cy="32" r="32" fill="#2AABEE"/><path d="M14 31.5l31-12.4c1.5-.6 2.8.4 2.3 2.6l-5.3 25c-.4 1.8-1.5 2.2-3 1.4l-8.2-6-4 3.8c-.4.4-.8.8-1.7.8l.6-8.4 15.2-13.8c.7-.6-.1-.9-1-.3L21.1 37.6l-8.1-2.5c-1.8-.6-1.8-1.8.4-2.6z" fill="#fff"/></svg>'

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
#cam{{position:absolute;inset:0;transform-origin:470px 640px}}
#cam video{{position:absolute;inset:0;width:1080px;height:1920px;object-fit:cover}}
#vig{{position:absolute;inset:0;background:radial-gradient(120% 75% at 45% 38%,rgba(0,0,0,0) 55%,rgba(0,0,0,.4) 100%)}}
#flash{{position:absolute;inset:0;background:#ff2a2a;mix-blend-mode:soft-light;opacity:0}}
#white{{position:absolute;inset:0;background:#fff;opacity:0}}
.layer{{position:absolute;inset:0;pointer-events:none}}
.cap{{position:absolute;left:80px;right:80px;top:1180px;text-align:center;color:#fff;font:700 104px/1.02 "Oswald KZ";
  text-transform:uppercase;opacity:0;text-shadow:0 6px 22px rgba(0,0,0,.55),0 2px 4px rgba(0,0,0,.6)}}
.cap.hi{{top:1040px}}
.cap.top{{top:700px}}
.kw{{display:inline-block}}
.cap .w{{display:inline-block;margin:0 .16em;opacity:0}}
.kw.y{{color:#FFD23F;text-shadow:0 0 26px rgba(255,210,63,.55),0 4px 14px rgba(0,0,0,.6)}}
.kw.g{{color:#3DFF8C;text-shadow:0 0 28px rgba(61,255,140,.55),0 4px 14px rgba(0,0,0,.6)}}
.kw.r{{color:#FF4545;text-shadow:0 0 26px rgba(255,69,69,.5),0 4px 14px rgba(0,0,0,.6)}}
.kw.b{{color:#4CC3FF;text-shadow:0 0 26px rgba(76,195,255,.55),0 4px 14px rgba(0,0,0,.6)}}
.panel{{position:absolute;background:rgba(9,13,22,.8);border:2px solid rgba(255,255,255,.14);border-radius:30px;box-shadow:0 20px 50px rgba(0,0,0,.45)}}
/* calendar chip + income line */
#cal{{left:50%;top:170px;width:620px;height:270px;margin-left:-310px;opacity:0}}
#cal .pg{{position:absolute;left:34px;top:34px;width:170px;height:200px;border-radius:22px;background:#fff;overflow:hidden;text-align:center}}
#cal .pg .bar{{height:52px;background:#FF4545}}
#cal .pg .n{{font:700 96px/1.4 "Oswald KZ";color:#111}}
#cal .lbl{{position:absolute;left:236px;top:44px;font:700 86px/1 "Oswald KZ";color:#FFD23F}}
#cal svg{{position:absolute;left:236px;top:140px;width:350px;height:100px;overflow:visible}}
#cal path{{fill:none;stroke:#3DFF8C;stroke-width:9;stroke-linecap:round;stroke-linejoin:round;stroke-dasharray:520;stroke-dashoffset:520;filter:drop-shadow(0 0 10px rgba(61,255,140,.7))}}
/* chase */
.card{{position:absolute;width:300px;height:170px;border-radius:24px;background:linear-gradient(160deg,#fff,#e6eaf1);box-shadow:0 18px 40px rgba(0,0,0,.45);
  display:flex;align-items:center;gap:18px;padding:0 26px;opacity:0}}
.card .pl{{width:66px;height:66px;border-radius:50%;background:#1f2a44;display:flex;align-items:center;justify-content:center}}
.card .pl:after{{content:"";border-left:24px solid #fff;border-top:15px solid transparent;border-bottom:15px solid transparent;margin-left:7px}}
.card .t{{font:800 52px "Golos KZ";color:#1f2a44}}
#course{{left:560px;top:240px}}
#runner{{position:absolute;left:300px;top:300px;width:130px;height:130px;opacity:0;filter:drop-shadow(0 8px 16px rgba(0,0,0,.5))}}
#bank{{position:absolute;left:50%;top:210px;width:420px;height:260px;margin-left:-210px;border-radius:28px;opacity:0;
  background:linear-gradient(135deg,#2b3a67,#121a33);box-shadow:0 22px 50px rgba(0,0,0,.5);border:2px solid rgba(255,255,255,.18)}}
#bank .chip{{position:absolute;left:40px;top:70px;width:72px;height:54px;border-radius:10px;background:linear-gradient(135deg,#f5d77a,#c79a2b)}}
#bank .num{{position:absolute;left:40px;bottom:40px;font:600 34px "Golos KZ";color:#cfd8ef;letter-spacing:.14em}}
#bank .minus{{position:absolute;right:-30px;top:-46px;background:#FF4545;color:#fff;font:700 70px/1 "Oswald KZ";padding:12px 24px;border-radius:22px;box-shadow:0 0 30px rgba(255,69,69,.6)}}
/* hustle: 3 small cards that jitter, then all crossed out */
.mini{{position:absolute;top:230px;width:200px;height:120px;border-radius:20px;background:#fff;opacity:0;box-shadow:0 14px 30px rgba(0,0,0,.4);
  font:800 34px/120px "Golos KZ";color:#1f2a44;text-align:center}}
#bigx{{position:absolute;left:50%;top:150px;width:560px;height:360px;margin-left:-280px;opacity:0}}
#bigx i{{position:absolute;left:-10px;right:-10px;top:50%;height:40px;margin-top:-20px;background:#FF3030;border-radius:22px;box-shadow:0 0 40px rgba(255,48,48,.7);transform-origin:left center}}
/* question */
#q{{position:absolute;left:50%;top:150px;margin-left:-110px;width:220px;height:300px;font:700 300px/300px "Oswald KZ";color:#FFD23F;text-align:center;opacity:0;
  text-shadow:0 0 40px rgba(255,210,63,.6),0 10px 30px rgba(0,0,0,.5)}}
/* strategy folder with lock */
#doc{{left:50%;top:150px;width:640px;height:300px;margin-left:-320px;opacity:0}}
#doc .ic{{position:absolute;left:36px;top:46px;width:170px;height:210px;border-radius:18px;background:#fff}}
#doc .ic b{{position:absolute;left:24px;right:24px;height:12px;border-radius:6px;background:#c9d1e3}}
#doc .tt{{position:absolute;left:236px;top:58px;font:800 46px/1.12 "Golos KZ";color:#fff}}
#doc .lock{{position:absolute;left:236px;top:186px;width:74px;height:74px}}
#doc .lock .body{{position:absolute;left:0;bottom:0;width:74px;height:50px;border-radius:12px;background:#FFD23F}}
#doc .lock .sh{{position:absolute;left:14px;top:0;width:46px;height:46px;border:9px solid #FFD23F;border-bottom:none;border-radius:26px 26px 0 0;transform-origin:85% 100%}}
#doc .free{{position:absolute;left:340px;top:176px;background:#FFD23F;color:#111;font:700 88px/1 "Oswald KZ";padding:6px 26px 12px;border-radius:18px;opacity:0;
  box-shadow:0 0 50px rgba(255,210,63,.6);overflow:hidden}}
#doc .free .shn{{position:absolute;top:-20%;bottom:-20%;width:80px;left:-120px;background:linear-gradient(90deg,transparent,rgba(255,255,255,.85),transparent);transform:skewX(-20deg)}}
/* CTA */
.cta{{position:absolute;left:50%;top:1410px;width:620px;margin-left:-310px;text-align:center;opacity:0}}
.cta .btn{{display:inline-block;background:#fff;color:#111;font:800 70px "Golos KZ";padding:22px 70px 26px;border-radius:999px;position:relative;box-shadow:0 18px 40px rgba(0,0,0,.5)}}
.cta .rip{{position:absolute;left:50%;top:50%;width:140px;height:140px;margin:-70px;border-radius:50%;border:6px solid #FFD23F;opacity:0}}
.cta .arr{{width:84px;height:84px;margin:18px auto 0}}
.cta .arr svg{{width:84px;height:84px;fill:none;stroke:#FFD23F;stroke-width:9;stroke-linecap:round;stroke-linejoin:round;filter:drop-shadow(0 0 16px rgba(255,210,63,.7))}}
.plane{{position:absolute;left:50%;top:1420px;width:150px;height:150px;margin-left:-75px;opacity:0;filter:drop-shadow(0 10px 30px rgba(42,171,238,.6))}}
.plane svg{{width:150px;height:150px}}
.tgchip{{position:absolute;left:50%;top:200px;margin-left:-250px;width:500px;height:150px;display:flex;align-items:center;gap:26px;justify-content:center;opacity:0}}
.tgchip svg{{width:120px;height:120px}}
.tgchip span{{font:800 70px "Golos KZ";color:#fff;text-shadow:0 4px 18px rgba(0,0,0,.6)}}
/* course + training package */
#pkg{{left:50%;top:170px;width:700px;height:270px;margin-left:-350px;opacity:0}}
#pkg .it{{position:absolute;top:40px;width:290px;height:190px;border-radius:24px;background:#fff;text-align:center;opacity:0}}
#pkg .it .e{{font-size:72px;line-height:110px}}
#pkg .it .t{{font:800 40px "Golos KZ";color:#1f2a44}}
#pkg .plus{{position:absolute;left:330px;top:90px;width:40px;font:700 90px/90px "Oswald KZ";color:#fff;text-align:center;opacity:0}}
#pkg .badge{{position:absolute;left:50%;top:-30px;margin-left:-140px;width:280px;background:#FFD23F;color:#111;text-align:center;font:700 80px/1.1 "Oswald KZ";
  border-radius:20px;opacity:0;box-shadow:0 0 50px rgba(255,210,63,.6)}}
</style>
</head>
<body>
<div id="root" data-composition-id="main" data-start="0" data-duration="{DUR}" data-width="1080" data-height="1920">
  <div id="cam"><video id="src" class="clip" src="assets/edit.mp4" data-start="0" data-duration="{DUR}" data-track-index="0" data-has-audio="true"></video></div>
  <div class="layer clip" id="fx" data-start="0" data-duration="{DUR}" data-track-index="1"><div id="vig"></div><div id="flash"></div><div id="white"></div></div>
  <div class="layer clip" id="gfx" data-start="0" data-duration="{DUR}" data-track-index="2">
    <div class="panel" id="cal"><div class="pg"><div class="bar"></div><div class="n" id="caln">1</div></div><div class="lbl" id="call">КҮНІНЕ</div>
      <svg viewBox="0 0 350 100"><path d="M5 92 L70 70 L120 78 L190 40 L240 52 L345 6"/></svg></div>
    <div id="runner"><svg viewBox="0 0 48 48" width="130" height="130"><path d="M10 4l28 20-12 3 7 14-6 3-7-14-10 8z" fill="#fff" stroke="#111" stroke-width="2.5" stroke-linejoin="round"/></svg></div>
    <div class="card" id="course"><div class="pl"></div><div class="t">КУРС</div></div>
    <div id="bank"><div class="chip"></div><div class="num">•••• •••• 4821</div><div class="minus">−$</div></div>
    <div class="mini" id="h0" style="left:120px">КУРС</div><div class="mini" id="h1" style="left:440px">ВЕБИНАР</div><div class="mini" id="h2" style="left:760px">ЧАТ</div>
    <div id="bigx"><i id="x1" style="transform:rotate(-24deg) scaleX(0)"></i><i id="x2" style="transform:rotate(24deg) scaleX(0)"></i></div>
    <div id="q">?</div>
    <div class="panel" id="doc"><div class="ic"><b style="top:40px"></b><b style="top:72px"></b><b style="top:104px;right:60px"></b><b style="top:136px"></b><b style="top:168px;right:80px"></b></div>
      <div class="tt">АВТОРЛЫҚ<br>СТРАТЕГИЯ</div><div class="lock"><div class="sh"></div><div class="body"></div></div><div class="free">ТЕГІН<div class="shn"></div></div></div>
    <div class="cta" id="cta1"><div class="btn">ПОДРОБНЕЕ<div class="rip"></div></div></div>
    <div class="plane" id="pl1">{PLANE}</div>
    <div class="tgchip" id="tg1">{PLANE}<span>TELEGRAM</span></div>
    <div class="panel" id="pkg"><div class="it" id="p1" style="left:30px"><div class="e">🎓</div><div class="t">КУРС</div></div><div class="plus" id="pplus">+</div>
      <div class="it" id="p2" style="left:380px"><div class="e">📚</div><div class="t">ОБУЧЕНИЕ</div></div><div class="badge" id="pbadge">ТЕГІН</div></div>
    <div class="cta" id="cta2"><div class="btn">ПОДРОБНЕЕ<div class="rip"></div></div><div class="arr"><svg viewBox="0 0 84 84"><path d="M42 10v54M18 42l24 24 24-24"/></svg></div></div>
    <div class="plane" id="pl2">{PLANE}</div>
    <div class="tgchip" id="tg2">{PLANE}<span>TELEGRAM</span></div>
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
  tl.fromTo(id + " .w", {{ opacity: 0, y: 26, scale: 0.86 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.16, stagger: 0.06, ease: "back.out(1.3)", immediateRender: false }}, s);
  tl.fromTo(id + " .kw", {{ scale: 1 }}, {{ scale: 1.05, duration: 0.12, yoyo: true, repeat: 1, ease: "power2.out", immediateRender: false }}, s + 0.18);
  tl.to(id, {{ opacity: 0, duration: 0.06 }}, out - 0.06);
}});
// calendar: day -> month, income line grows
tl.fromTo("#cal", {{ opacity: 0, y: -40, scale: 0.85 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.25, ease: "back.out(1.8)" }}, T.day);
tl.fromTo("#cal .pg", {{ rotationX: 0 }}, {{ rotationX: 360, duration: 0.35, ease: "power2.inOut", immediateRender: false }}, T.month - 0.05);
tl.call(() => {{}}, null, T.month);
tl.fromTo("#call", {{ opacity: 1 }}, {{ opacity: 0, duration: 0.08, immediateRender: false }}, T.month - 0.04);
tl.set("#call", {{ textContent: "АЙЫНА" }}, T.month + 0.05);
tl.set("#caln", {{ textContent: "30" }}, T.month + 0.12);
tl.fromTo("#call", {{ opacity: 0, x: 30 }}, {{ opacity: 1, x: 0, duration: 0.15, immediateRender: false }}, T.month + 0.05);
tl.fromTo("#cal path", {{ strokeDashoffset: 520 }}, {{ strokeDashoffset: 0, duration: 0.7, ease: "power2.out", immediateRender: false }}, T.grow);
tl.to("#cal", {{ opacity: 0, y: -30, duration: 0.2 }}, T.calOut);
// chase: course card runs away from the runner
tl.fromTo("#course", {{ opacity: 0, x: 200 }}, {{ opacity: 1, x: 0, duration: 0.25, ease: "power3.out" }}, T.chase);
tl.fromTo("#runner", {{ opacity: 0, x: -200 }}, {{ opacity: 1, x: 0, duration: 0.25 }}, T.chaseRun - 0.1);
tl.to("#course", {{ x: 120, rotation: 6, duration: 0.5, ease: "sine.inOut", yoyo: true, repeat: 1 }}, T.chaseRun);
tl.to("#runner", {{ x: 160, duration: 1.0, ease: "sine.inOut" }}, T.chaseRun);
tl.to(["#course", "#runner"], {{ x: "+=900", opacity: 0, duration: 0.35, ease: "power2.in" }}, T.chaseOut);
// paying: bank card + red minus + flash
tl.fromTo("#bank", {{ opacity: 0, rotationY: -70, scale: 0.8 }}, {{ opacity: 1, rotationY: 0, scale: 1, duration: 0.3, ease: "back.out(1.6)" }}, T.pay - 0.05);
tl.fromTo("#bank .minus", {{ scale: 0 }}, {{ scale: 1, duration: 0.2, ease: "back.out(3)", immediateRender: false }}, T.pay + 0.25);
tl.fromTo("#flash", {{ opacity: 0 }}, {{ opacity: 0.8, duration: 0.05 }}, T.pay + 0.25);
tl.to("#flash", {{ opacity: 0, duration: 0.45 }}, T.pay + 0.32);
tl.to("#bank", {{ opacity: 0, y: -40, duration: 0.2 }}, T.payOut);
// hustle -> crossed out
[0, 1, 2].forEach(i => {{
  tl.fromTo("#h" + i, {{ opacity: 0, y: -60, rotation: (i - 1) * 12 }}, {{ opacity: 1, y: 0, rotation: (i - 1) * 6, duration: 0.2, ease: "back.out(2)" }}, T.hustle + i * 0.22);
  tl.to("#h" + i, {{ x: (i % 2 ? 14 : -14), duration: 0.07, yoyo: true, repeat: 7, ease: "none" }}, T.hustle + 0.7);
}});
tl.set("#bigx", {{ opacity: 1 }}, T.nope);
tl.fromTo("#x1", {{ scaleX: 0 }}, {{ scaleX: 1, duration: 0.12, ease: "power3.out", immediateRender: false }}, T.nope);
tl.fromTo("#x2", {{ scaleX: 0 }}, {{ scaleX: 1, duration: 0.12, ease: "power3.out", immediateRender: false }}, T.nope + 0.1);
tl.to(["#h0", "#h1", "#h2", "#bigx"], {{ opacity: 0, scale: 0.85, duration: 0.18 }}, T.nopeOut);
// question
tl.fromTo("#q", {{ opacity: 0, scale: 0.3, rotation: -25 }}, {{ opacity: 1, scale: 1, rotation: 0, duration: 0.25, ease: "back.out(2.5)" }}, T.q);
tl.to("#q", {{ rotation: 8, duration: 0.15, yoyo: true, repeat: 3, ease: "sine.inOut" }}, T.q + 0.25);
tl.to("#q", {{ opacity: 0, scale: 0.6, duration: 0.15 }}, T.qOut);
// strategy folder: lock opens on «тегін»
tl.fromTo("#doc", {{ opacity: 0, y: -50 }}, {{ opacity: 1, y: 0, duration: 0.28, ease: "power3.out" }}, T.doc);
tl.fromTo("#doc .lock .sh", {{ rotation: 0, y: 0 }}, {{ rotation: -35, y: -10, duration: 0.18, ease: "back.out(3)", immediateRender: false }}, T.lockOpen - 0.05);
tl.fromTo("#doc .free", {{ opacity: 0, scale: 2.2, rotation: -12 }}, {{ opacity: 1, scale: 1, rotation: -5, duration: 0.16, ease: "power4.in" }}, T.lockOpen);
tl.fromTo("#white", {{ opacity: 0 }}, {{ opacity: 0.3, duration: 0.03 }}, T.lockOpen + 0.16);
tl.to("#white", {{ opacity: 0, duration: 0.25 }}, T.lockOpen + 0.2);
tl.fromTo("#doc .free .shn", {{ x: 0 }}, {{ x: 520, duration: 0.45, ease: "power2.inOut", immediateRender: false }}, T.lockOpen + 0.25);
tl.to("#doc", {{ opacity: 0, y: -30, duration: 0.2 }}, T.docOut);
// CTA 1: button, tap, plane flies up to a Telegram chip
function ctaSeq(n, tIn, tTap, tPlane, tOut) {{
  tl.fromTo("#cta" + n, {{ opacity: 0, y: 80, scale: 0.7 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.28, ease: "back.out(2)" }}, tIn);
  tl.fromTo("#cta" + n + " .btn", {{ scale: 1 }}, {{ scale: 0.9, duration: 0.08, yoyo: true, repeat: 1, immediateRender: false }}, tTap);
  tl.fromTo("#cta" + n + " .rip", {{ opacity: 0.9, scale: 0.3 }}, {{ opacity: 0, scale: 3.2, duration: 0.5, ease: "power2.out", immediateRender: false }}, tTap);
  tl.fromTo("#pl" + n, {{ opacity: 0, y: 0, x: 0, scale: 0.5, rotation: 0 }}, {{ opacity: 1, scale: 1, duration: 0.12, immediateRender: false }}, tPlane);
  tl.to("#pl" + n, {{ y: -1150, x: 120, rotation: -20, scale: 0.6, duration: 0.45, ease: "power2.in" }}, tPlane + 0.12);
  tl.set("#pl" + n, {{ opacity: 0 }}, tPlane + 0.58);
  tl.fromTo("#tg" + n, {{ opacity: 0, scale: 0.6 }}, {{ opacity: 1, scale: 1, duration: 0.22, ease: "back.out(2.4)" }}, tPlane + 0.52);
  if (tOut) {{ tl.to(["#cta" + n, "#tg" + n], {{ opacity: 0, duration: 0.2 }}, tOut); }}
}}
ctaSeq(1, T.cta, T.tap, T.plane, T.ctaOut);
// course + training, both free
tl.fromTo("#pkg", {{ opacity: 0, y: -40 }}, {{ opacity: 1, y: 0, duration: 0.25 }}, T.pkg);
tl.fromTo("#p1", {{ opacity: 0, scale: 0.6 }}, {{ opacity: 1, scale: 1, duration: 0.22, ease: "back.out(2)" }}, T.pkg + 0.05);
tl.fromTo("#pplus", {{ opacity: 0 }}, {{ opacity: 1, duration: 0.15 }}, T.pkg2 - 0.1);
tl.fromTo("#p2", {{ opacity: 0, scale: 0.6 }}, {{ opacity: 1, scale: 1, duration: 0.22, ease: "back.out(2)" }}, T.pkg2);
tl.fromTo("#pbadge", {{ opacity: 0, scale: 2.2, rotation: -10 }}, {{ opacity: 1, scale: 1, rotation: -4, duration: 0.16, ease: "power4.in" }}, T.pkgFree);
tl.to("#pkg", {{ opacity: 0, y: -30, duration: 0.2 }}, T.pkgOut);
ctaSeq(2, T.cta2, T.tap2, T.plane2, null);
tl.fromTo("#cta2 .arr", {{ y: 0 }}, {{ y: 20, duration: 0.3, yoyo: true, repeat: 3, ease: "sine.inOut", immediateRender: false }}, T.cta2 + 0.3);
window.__timelines = window.__timelines || {{}};
window.__timelines["main"] = tl;
tl.seek(0);
</script>
</body>
</html>
"""
open(os.path.join(P, "index.html"), "w", encoding="utf-8").write(html)
json.dump({"T": T, "caps": [[tm(s), tm(e), t] for s, e, t, _ in CAPS], "dur": DUR}, open(os.path.join(HERE, "build", "timing.json"), "w"),
          ensure_ascii=False, indent=1)
print("dur", DUR)
