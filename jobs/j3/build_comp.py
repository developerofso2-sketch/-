#!/usr/bin/env python3
"""HyperFrames composition for j3 («авторлық стратегиямды тегін беремін»).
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


SEGS = [tuple(map(float, p)) for p in zip(*[iter(open(os.path.join(HERE, "build", "segs.txt")).read().split())] * 2)]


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
    (0.96, 2.14, "*МЫНАЯҚТАН* САТЫП АЛДЫҢ", G),
    (2.14, 3.05, "*МЫНАЯҚТАН* САТТЫҢ", R),
    (3.50, 4.58, "ОСЫНДАЙ БІЛІМ ҮШІН", None),
    (4.58, 5.14, "АДАМДАР", None),
    (5.14, 6.42, "*ҚАНШАМА АҚША*", G),
    (6.83, 7.66, "А ТРЕЙДЕРЛАРҒА", None),
    (7.66, 8.10, "*ТӨЛЕУГЕ* ДАЙЫН", R),
    (8.14, 8.62, "МЕН СОҒАН", None),
    (8.62, 9.22, "ӘЛІ КҮНГЕ ДЕЙІН", None),
    # 9.22-9.66: guide «қаламын», ASR «таңғалым» -> not captioned (asked the user)
    (9.66, 11.03, "ӨЙТКЕНІ ҚАЗІРГІ ЗАМАНДА", None),
    (11.33, 12.08, "СІЗДЕР ЕШҚАНДАЙ ДА", None),
    (12.08, 12.47, "КУРСҚА АҚША", None),
    (12.73, 13.40, "*ТӨЛЕМЕЙ-АҚ*", G),
    (13.48, 14.20, "ЕШКІМГЕ 1 ЛИЧНЫЙ", None),
    (14.60, 15.22, "РАЗ АҚША", None),
    (15.22, 15.70, "*ТӨЛЕМЕЙ*", G),
    (15.74, 16.52, "ОНЫҢ СТРАТЕГИЯ ЕЩЕ", None),
    (16.52, 16.96, "БІЛЕМІН ДЕП", None),
    (17.00, 17.62, "ҮЙРЕНБЕЙ", None),
    (17.96, 18.92, "ОДАН ЕРТЕҢ ҚАДАЛДЫ", None),
    (18.92, 19.32, "ДЕГЕН СИЯҚТЫ", None),
    (19.32, 19.72, "ОНДАЙ ДА ОСЫ", None),
    (19.72, 20.55, "НӘРСЕ *ҚАЖЕТІ ЖОҚ*", R),
    (20.95, 21.58, "МЕН СІЗДЕРГЕ ОСЫНДАЙ", None),
    (21.58, 22.06, "*АҚШАНЫ*", G),
    (22.36, 22.92, "ҚАЛАЙ *КҮНІНЕ*", Y),
    (22.92, 23.90, "*АЙЫНА* ТАПСА БОЛАДЫ", Y),
    (23.90, 24.80, "МЕН СІЗДЕРГЕ БАРЛЫҒЫН", None),
    (25.15, 25.60, "АСТЫНДА ТҰРҒАН", None),
    (25.60, 26.14, "*ПОДРОБНЕЕ*", Y),
    (26.14, 26.58, "КНОПКАСЫН БАССАҢЫЗДАР", None),
    (26.58, 27.34, "*TELEGRAM* КАНАЛЫМДА", B),
    (27.34, 27.91, "ӨЗІМНІҢ", None),
    (28.29, 28.96, "КУРСЫМДЫ СІЗДЕРГЕ", None),
    (28.96, 29.52, "*ТОЛЫҚТАЙ*", Y),
    (29.52, 29.96, "*ТЕГІН*", Y),
    (30.33, 31.16, "БЕРУГЕ ДАЙЫН ОТЫРМЫН", None),
    (31.20, 32.20, "СІЗДЕРГЕ ТЕК ҚАНА АСТЫНА", None),
    (32.49, 33.30, "*ПОДРОБНЕЕ*", Y),
    # 32.9-33.56 «кнопкасын басып» heard by ASR, absent from the guide -> not captioned
    (33.56, 34.32, "*ТЕЛЕГРАМ* КАНАЛЫМА ӨТУ", B),
    (34.65, 35.00, "КЕРЕК", None),
]
HI = [(25.1, 28.0), (32.4, 99)]
_face = json.load(open(os.path.join(HERE, "build", "face.json")))


def face_at(te):
    best = min(_face, key=lambda f: abs(f[0] - te))
    x, y = best[1], best[2]
    if not (150 < x < 930 and 600 < y < 1150):
        x, y = 560, 900
    return x, y


def K(t, s, kind="snap"):
    x, y = face_at(tm(t) + 0.1)
    return (t, s, x, y - 40, kind)


CAM = [K(0.33, 1.0), K(0.96, 1.08), K(1.54, 1.18), K(2.14, 1.08), K(2.54, 1.2), K(3.50, 1.06), K(3.50, 1.12, "push"),
       K(5.14, 1.22), K(6.83, 1.08), K(7.66, 1.2), K(8.14, 1.08), K(9.22, 1.3), K(9.66, 1.08), K(11.33, 1.12),
       K(12.73, 1.24), K(13.48, 1.08), K(15.22, 1.22), K(15.74, 1.08), K(17.96, 1.14), K(19.72, 1.28), K(20.95, 1.08),
       K(21.58, 1.2), K(22.36, 1.1), K(23.90, 1.08), K(23.90, 1.14, "push"), K(25.15, 1.08), K(26.58, 1.2),
       K(28.29, 1.1), K(29.52, 1.3), K(30.33, 1.1), K(31.20, 1.08), K(31.20, 1.15, "push"), K(33.56, 1.26)]
T = {k: tm(v) for k, v in dict(
    pan=0.80, buy=1.54, sell=2.54, chartOut=3.30,
    cash=5.14, pay=6.83, cashOut=8.12,
    tag=12.08, zero=12.73, zero2=15.22, tagOut=15.72,
    b1=15.74, b2=16.52, b3=17.00, b4=17.96, nope=19.72, nopeOut=20.70,
    grow=21.58, day=22.36, month=22.92, growOut=23.92,
    cta=25.15, tap=26.14, tg=26.58, ctaOut=27.95,
    bar=28.29, fill=28.96, free=29.52, barOut=31.18,
    cta2=31.20, tap2=32.49, tg2=33.56).items()}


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
    cls = " hi" if any(a <= st < b for a, b in HI) else ""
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

.cap{{top:1220px}}
.cap.hi{{top:1060px}}
/* buy / sell chart */
#bs{{left:50%;top:170px;width:760px;height:400px;margin-left:-380px;opacity:0}}
#bs svg{{position:absolute;left:30px;top:30px;width:700px;height:340px;overflow:visible}}
#bs .ln{{fill:none;stroke:#e9eef8;stroke-width:6;stroke-linejoin:round;stroke-linecap:round;stroke-dasharray:1400;stroke-dashoffset:1400}}
.mk{{position:absolute;opacity:0;text-align:center;font:800 40px/1 "Golos KZ";padding:12px 18px;border-radius:16px;color:#fff;white-space:nowrap}}
.mk.buy{{background:#17b26a;box-shadow:0 0 30px rgba(23,178,106,.6)}}
.mk.sell{{background:#e5484d;box-shadow:0 0 30px rgba(229,72,77,.6)}}
.dot{{position:absolute;width:30px;height:30px;margin:-15px 0 0 -15px;border-radius:50%;border:6px solid #fff;opacity:0}}
/* cash */
.bill{{position:absolute;width:210px;height:100px;border-radius:10px;background:linear-gradient(135deg,#d8f0d0,#9cc995);border:4px solid #6c9d63;
  box-shadow:0 10px 24px rgba(0,0,0,.4);opacity:0;font:800 50px/92px "Oswald KZ";color:#3f6b38;text-align:center}}
#trader{{left:50%;top:180px;width:420px;height:150px;margin-left:-210px;opacity:0;display:flex;align-items:center;justify-content:center;gap:20px}}
#trader .av{{width:96px;height:96px;border-radius:50%;background:#2b3550;display:flex;align-items:center;justify-content:center}}
#trader .av svg{{width:60px;height:60px}}
#trader span{{font:800 48px "Golos KZ";color:#fff}}
/* price tag -> 0 */
#tag{{position:absolute;left:50%;top:190px;margin-left:-230px;width:460px;height:250px;opacity:0}}
#tag .bd{{position:absolute;inset:0;background:#fff;border-radius:26px 90px 90px 26px;box-shadow:0 20px 44px rgba(0,0,0,.45)}}
#tag .hole{{position:absolute;right:46px;top:105px;width:40px;height:40px;border-radius:50%;background:#1b2338}}
#tag .lb{{position:absolute;left:40px;top:28px;font:800 40px "Golos KZ";color:#6b7590;letter-spacing:.1em}}
#tag .pr{{position:absolute;left:40px;top:70px;font:700 150px/1 "Oswald KZ";color:#e5484d}}
#tag .pr.z{{color:#17b26a;opacity:0}}
#tag .strike{{position:absolute;left:30px;top:140px;width:250px;height:16px;background:#e5484d;border-radius:8px;transform-origin:left;transform:scaleX(0)}}
/* guru bubbles */
.bub{{position:absolute;opacity:0;background:#fff;color:#1b2338;font:800 42px "Golos KZ";padding:20px 30px;border-radius:30px;box-shadow:0 14px 30px rgba(0,0,0,.4)}}
.bub:after{{content:"";position:absolute;left:40px;bottom:-18px;border-left:18px solid transparent;border-right:18px solid transparent;border-top:20px solid #fff}}
/* growth bars */
#grow{{left:50%;top:170px;width:700px;height:400px;margin-left:-350px;opacity:0}}
#grow .bar{{position:absolute;bottom:60px;width:90px;border-radius:14px 14px 4px 4px;background:linear-gradient(#3DFF8C,#17b26a);transform-origin:bottom;transform:scaleY(0)}}
#grow .lab{{position:absolute;bottom:14px;font:700 34px "Golos KZ";color:#cfd8ef;width:200px;text-align:center}}
#grow .arw{{position:absolute;right:40px;top:30px;width:120px;height:120px;opacity:0}}
#grow .arw svg{{width:120px;height:120px;fill:none;stroke:#3DFF8C;stroke-width:12;stroke-linecap:round;stroke-linejoin:round;filter:drop-shadow(0 0 14px rgba(61,255,140,.7))}}
/* progress bar */
#prog{{left:50%;top:230px;width:760px;height:260px;margin-left:-380px;opacity:0}}
#prog .t{{position:absolute;left:44px;top:36px;font:800 46px "Golos KZ";color:#fff}}
#prog .pc{{position:absolute;right:44px;top:30px;font:700 64px "Oswald KZ";color:#3DFF8C}}
#prog .tr{{position:absolute;left:44px;right:44px;top:140px;height:56px;border-radius:28px;background:#1f2840;overflow:hidden}}
#prog .fl{{position:absolute;left:0;top:0;bottom:0;width:100%;background:linear-gradient(90deg,#17b26a,#3DFF8C);transform-origin:left;transform:scaleX(0)}}
#prog .free{{position:absolute;left:50%;top:-58px;margin-left:-130px;width:260px;text-align:center;background:#FFD23F;color:#111;font:700 92px/1.1 "Oswald KZ";
  border-radius:20px;opacity:0;box-shadow:0 0 50px rgba(255,210,63,.6);overflow:hidden}}
#prog .free .shn{{position:absolute;top:-20%;bottom:-20%;width:80px;left:-120px;background:linear-gradient(90deg,transparent,rgba(255,255,255,.85),transparent);transform:skewX(-20deg)}}
/* CTA (shared with j2) */
.cta{{position:absolute;left:50%;top:1430px;width:620px;margin-left:-310px;text-align:center;opacity:0}}
.cta .btn{{display:inline-block;background:#fff;color:#111;font:800 70px "Golos KZ";padding:22px 70px 26px;border-radius:999px;position:relative;box-shadow:0 18px 40px rgba(0,0,0,.5)}}
.cta .rip{{position:absolute;left:50%;top:50%;width:140px;height:140px;margin:-70px;border-radius:50%;border:6px solid #FFD23F;opacity:0}}
.cta .arr{{width:84px;height:84px;margin:18px auto 0}}
.cta .arr svg{{width:84px;height:84px;fill:none;stroke:#FFD23F;stroke-width:9;stroke-linecap:round;stroke-linejoin:round;filter:drop-shadow(0 0 16px rgba(255,210,63,.7))}}
.tgchip{{position:absolute;left:50%;top:260px;margin-left:-290px;width:580px;height:170px;display:flex;align-items:center;gap:26px;justify-content:center;opacity:0;
  background:rgba(9,13,22,.8);border:2px solid rgba(76,195,255,.35);border-radius:34px;box-shadow:0 20px 50px rgba(0,0,0,.45)}}
.tgchip svg{{width:110px;height:110px}}
.tgchip span{{font:800 60px "Golos KZ";color:#fff}}

</style>
</head>
<body>
<div id="root" data-composition-id="main" data-start="0" data-duration="{DUR}" data-width="1080" data-height="1920">
  <div id="cam"><video id="src" class="clip" src="assets/edit.mp4" data-start="0" data-duration="{DUR}" data-track-index="0" data-has-audio="true"></video></div>
  <div class="layer clip" id="fx" data-start="0" data-duration="{DUR}" data-track-index="1"><div id="vig"></div><div id="flash"></div><div id="white"></div></div>
  <div class="layer clip" id="gfx" data-start="0" data-duration="{DUR}" data-track-index="2">
    <div class="panel" id="bs"><svg viewBox="0 0 700 340"><path class="ln" d="M0 240 L70 200 L120 250 L190 300 L250 260 L320 280 L380 190 L430 120 L470 150 L520 60 L580 40 L640 90 L700 70"/></svg>
      <div class="dot" id="dbuy" style="left:220px;top:330px;background:#17b26a"></div><div class="mk buy" id="mbuy" style="left:110px;top:250px">▲ САТЫП АЛДЫҢ</div>
      <div class="dot" id="dsell" style="left:610px;top:70px;background:#e5484d"></div><div class="mk sell" id="msell" style="left:440px;top:120px">▼ САТТЫҢ</div></div>
    <div class="bill" id="b0" style="left:160px;top:230px">$</div><div class="bill" id="b1" style="left:430px;top:200px">$</div><div class="bill" id="b2" style="left:700px;top:240px">$</div>
    <div class="panel" id="trader"><div class="av"><svg viewBox="0 0 24 24"><circle cx="12" cy="8" r="4.2" fill="#cfd8ef"/><path d="M3.5 21c.8-4.4 4.2-6.6 8.5-6.6s7.7 2.2 8.5 6.6" fill="#cfd8ef"/></svg></div><span>ТРЕЙДЕР</span></div>
    <div id="tag"><div class="bd"></div><div class="hole"></div><div class="lb">КУРС</div><div class="pr" id="prx">$$$</div><div class="strike"></div><div class="pr z" id="pr0">0</div></div>
    <div class="bub" id="u0" style="left:110px;top:210px">СТРАТЕГИЯ</div><div class="bub" id="u1" style="left:560px;top:180px">БІЛЕМІН</div>
    <div class="bub" id="u2" style="left:200px;top:400px">ҮЙРЕТЕМІН</div><div class="bub" id="u3" style="left:600px;top:390px">ЕРТЕҢ</div>
    <div class="panel" id="grow"><div class="bar" style="left:90px;height:110px"></div><div class="bar" style="left:230px;height:170px"></div>
      <div class="bar" style="left:370px;height:230px"></div><div class="bar" style="left:510px;height:300px"></div>
      <div class="lab" id="gl1" style="left:35px">КҮНІНЕ</div><div class="lab" id="gl2" style="left:455px">АЙЫНА</div>
      <div class="arw"><svg viewBox="0 0 120 120"><path d="M14 100 L100 14 M50 14 H100 V64"/></svg></div></div>
    <div class="cta" id="cta1"><div class="btn">ПОДРОБНЕЕ<div class="rip"></div></div></div>
    <div class="tgchip" id="tg1">{PLANE}<span>TELEGRAM</span></div>
    <div class="panel" id="prog"><div class="t">КУРС</div><div class="pc"><span id="pcn">0</span>%</div><div class="tr"><div class="fl"></div></div>
      <div class="free">ТЕГІН<div class="shn"></div></div></div>
    <div class="cta" id="cta2"><div class="btn">ПОДРОБНЕЕ<div class="rip"></div></div><div class="arr"><svg viewBox="0 0 84 84"><path d="M42 10v54M18 42l24 24 24-24"/></svg></div></div>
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

// buy / sell on a chart
tl.fromTo("#bs", {{ opacity: 0, y: -40 }}, {{ opacity: 1, y: 0, duration: 0.25, ease: "power3.out" }}, T.buy - 0.45);
tl.fromTo("#bs .ln", {{ strokeDashoffset: 1400 }}, {{ strokeDashoffset: 0, duration: 0.9, ease: "power1.inOut", immediateRender: false }}, T.buy - 0.4);
tl.fromTo("#dbuy", {{ opacity: 0, scale: 0 }}, {{ opacity: 1, scale: 1, duration: 0.18, ease: "back.out(3)" }}, T.buy);
tl.fromTo("#mbuy", {{ opacity: 0, y: 20 }}, {{ opacity: 1, y: 0, duration: 0.18, ease: "back.out(2)" }}, T.buy + 0.04);
tl.fromTo("#dsell", {{ opacity: 0, scale: 0 }}, {{ opacity: 1, scale: 1, duration: 0.18, ease: "back.out(3)" }}, T.sell);
tl.fromTo("#msell", {{ opacity: 0, y: -20 }}, {{ opacity: 1, y: 0, duration: 0.18, ease: "back.out(2)" }}, T.sell + 0.04);
tl.to("#bs", {{ opacity: 0, y: -30, duration: 0.2 }}, T.chartOut);
// cash appears, then flies to the trader
[0, 1, 2].forEach(i => {{
  tl.fromTo("#b" + i, {{ opacity: 0, y: 120, rotation: (i - 1) * 18 }}, {{ opacity: 1, y: 0, rotation: (i - 1) * 8, duration: 0.25, ease: "back.out(1.8)" }}, T.cash + i * 0.15);
}});
tl.fromTo("#trader", {{ opacity: 0, scale: 0.7 }}, {{ opacity: 1, scale: 1, duration: 0.22, ease: "back.out(2)" }}, T.pay);
[0, 1, 2].forEach(i => {{
  tl.to("#b" + i, {{ x: 380 - i * 270, y: -10, scale: 0.3, opacity: 0, duration: 0.35, ease: "power2.in" }}, T.pay + 0.35 + i * 0.12);
}});
tl.to("#trader", {{ opacity: 0, duration: 0.2 }}, T.cashOut);
// price tag: $$$ crossed -> 0
tl.fromTo("#tag", {{ opacity: 0, rotation: -12, y: -60 }}, {{ opacity: 1, rotation: -4, y: 0, duration: 0.3, ease: "back.out(1.6)" }}, T.tag);
tl.fromTo("#tag .strike", {{ scaleX: 0 }}, {{ scaleX: 1, duration: 0.12, ease: "power3.out", immediateRender: false }}, T.zero);
tl.to(["#prx", "#tag .strike"], {{ opacity: 0, duration: 0.1 }}, T.zero + 0.12);
tl.fromTo("#pr0", {{ opacity: 0, scale: 2, x: 0 }}, {{ opacity: 1, scale: 1, x: 0, duration: 0.18, ease: "power4.in" }}, T.zero + 0.15);
tl.fromTo("#pr0", {{ scale: 1 }}, {{ scale: 1.18, duration: 0.12, yoyo: true, repeat: 1, immediateRender: false }}, T.zero2);
tl.to("#tag", {{ opacity: 0, y: -30, duration: 0.2 }}, T.tagOut);
// guru promises, then they glitch out on «қажеті жоқ»
[T.b1, T.b2, T.b3, T.b4].forEach((t, i) => {{
  tl.fromTo("#u" + i, {{ opacity: 0, scale: 0.5 }}, {{ opacity: 1, scale: 1, duration: 0.2, ease: "back.out(2.4)" }}, t);
}});
["#u0", "#u1", "#u2", "#u3"].forEach((id, i) => {{
  tl.to(id, {{ x: (i % 2 ? 18 : -18), skewX: 20, filter: "hue-rotate(90deg)", duration: 0.04, yoyo: true, repeat: 3 }}, T.nope);
  tl.to(id, {{ opacity: 0, scaleY: 0.05, duration: 0.1 }}, T.nope + 0.18 + i * 0.03);
}});
tl.fromTo("#flash", {{ opacity: 0 }}, {{ opacity: 0.7, duration: 0.04 }}, T.nope);
tl.to("#flash", {{ opacity: 0, duration: 0.35 }}, T.nope + 0.05);
// growth bars: күніне / айына
tl.fromTo("#grow", {{ opacity: 0, y: -40 }}, {{ opacity: 1, y: 0, duration: 0.25 }}, T.grow);
tl.fromTo("#grow .bar", {{ scaleY: 0 }}, {{ scaleY: 1, duration: 0.25, stagger: 0.18, ease: "back.out(1.6)", immediateRender: false }}, T.grow + 0.1);
tl.fromTo("#gl1", {{ opacity: 0 }}, {{ opacity: 1, duration: 0.15, immediateRender: false }}, T.day);
tl.fromTo("#gl2", {{ opacity: 0 }}, {{ opacity: 1, duration: 0.15, immediateRender: false }}, T.month);
tl.fromTo("#grow .arw", {{ opacity: 0, x: -30, y: 30 }}, {{ opacity: 1, x: 0, y: 0, duration: 0.25, ease: "back.out(2)" }}, T.month + 0.1);
tl.to("#grow", {{ opacity: 0, y: -30, duration: 0.2 }}, T.growOut);
// CTA 1
function cta(n, tIn, tTap, tTg, tOut) {{
  tl.fromTo("#cta" + n, {{ opacity: 0, y: 80, scale: 0.7 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.28, ease: "back.out(2)" }}, tIn);
  tl.fromTo("#cta" + n + " .btn", {{ scale: 1 }}, {{ scale: 0.9, duration: 0.08, yoyo: true, repeat: 1, immediateRender: false }}, tTap);
  tl.fromTo("#cta" + n + " .rip", {{ opacity: 0.9, scale: 0.3 }}, {{ opacity: 0, scale: 3.2, duration: 0.5, ease: "power2.out", immediateRender: false }}, tTap);
  tl.fromTo("#tg" + n, {{ opacity: 0, y: -40, scale: 0.7 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.25, ease: "back.out(2.2)" }}, tTg);
  if (tOut) tl.to(["#cta" + n, "#tg" + n], {{ opacity: 0, duration: 0.2 }}, tOut);
}}
cta(1, T.cta, T.tap, T.tg, T.ctaOut);
// progress bar 0 -> 100 % (толықтай), ТЕГІН
const pc = {{ v: 0 }};
tl.fromTo("#prog", {{ opacity: 0, y: -40 }}, {{ opacity: 1, y: 0, duration: 0.25 }}, T.bar);
tl.fromTo("#prog .fl", {{ scaleX: 0 }}, {{ scaleX: 1, duration: 0.55, ease: "power2.inOut", immediateRender: false }}, T.fill);
tl.fromTo(pc, {{ v: 0 }}, {{ v: 100, duration: 0.55, ease: "power2.inOut", onUpdate: () => {{ document.getElementById("pcn").textContent = Math.round(pc.v); }} }}, T.fill);
tl.fromTo("#prog .free", {{ opacity: 0, scale: 2.2, rotation: -12 }}, {{ opacity: 1, scale: 1, rotation: -5, duration: 0.16, ease: "power4.in" }}, T.free);
tl.fromTo("#white", {{ opacity: 0 }}, {{ opacity: 0.3, duration: 0.03 }}, T.free + 0.16);
tl.to("#white", {{ opacity: 0, duration: 0.25 }}, T.free + 0.2);
tl.fromTo("#prog .free .shn", {{ x: 0 }}, {{ x: 420, duration: 0.45, ease: "power2.inOut", immediateRender: false }}, T.free + 0.25);
tl.to("#prog", {{ opacity: 0, y: -30, duration: 0.2 }}, T.barOut);
cta(2, T.cta2, T.tap2, T.tg2, null);
tl.fromTo("#cta2 .arr", {{ y: 0 }}, {{ y: 20, duration: 0.3, yoyo: true, repeat: 5, ease: "sine.inOut", immediateRender: false }}, T.cta2 + 0.3);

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
