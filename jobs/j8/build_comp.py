#!/usr/bin/env python3
"""HyperFrames composition for j8 («авторлық стратегиямды тегін беремін»).
Times are ORIGINAL source times (word timings / guide subs / speech energy); tm() maps them onto the cut edit."""
import json, os, shutil

HERE = os.path.dirname(os.path.abspath(__file__))
P = os.path.join(HERE, "hf")
os.makedirs(os.path.join(P, "assets", "fonts"), exist_ok=True)
FONTS = os.path.join(HERE, "..", "..", "assets", "fonts")
shutil.copy(os.path.join(FONTS, "Oswald[wght].ttf"), os.path.join(P, "assets", "fonts", "oswald.ttf"))
shutil.copy(os.path.join(FONTS, "GolosText[wght].ttf"), os.path.join(P, "assets", "fonts", "golos.ttf"))
if not os.path.exists(os.path.join(P, "assets", "edit.mp4")) or os.path.getmtime(os.path.join(P, "assets", "edit.mp4")) < os.path.getmtime(os.path.join(HERE, "build", "edit.mov")):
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
    (1.00, 2.10, "*КҮНДЕЛІКТІ* ОСЫЛАЙ", Y),
    (2.10, 3.38, "*ЭФИРДЕ* ОТЫРЫП", Y),
    (3.38, 4.20, "ПОНЕДЕЛЬНИКТЕН", None),
    (4.20, 4.60, "ПЯТНИЦАҒА", None),
    (4.60, 5.46, "ДЕЙІН СІЗДЕРМЕН БІРГЕ", None),
    (5.46, 5.80, "ОТЫРЫП", None),
    (5.80, 6.70, "*ТАБЫС* ТАУЫП ОТЫРАМЫЗ", G),
    (7.00, 7.90, "ЯҒНИ БҰЛ НӘРСЕНІ", None),
    (7.90, 8.49, "СІЗДЕРМЕН", None),
    (8.75, 9.90, "БІРГЕ ОТЫРЫП ЕШҚАШАН", None),
    (9.90, 10.56, "ЕШКІМ", None),
    (10.56, 11.42, "*ТЕГІН БЕРМЕЙДІ* ДА", R),
    (11.42, 12.02, "ДОСТАР", None),
    (12.40, 12.72, "ӨЙТКЕНІ ОЙЛАҢЫЗДАР", None),
    (12.72, 13.30, "КУРС АЛУ ҮШІН", None),
    (13.30, 13.92, "АДАМДАР ҚАНШАМА", None),
    (13.92, 14.62, "*АҚША ТӨЛЕЙДІ*", R),
    (14.62, 15.54, "ИӘ, *500 МЫҢДАП*", R),
    (15.54, 15.90, "*МИЛЛИОННАН*", R),
    (15.90, 16.57, "ТӨЛЕЙДІ", None),
    (16.84, 17.44, "АЛ МЕН СІЗДЕРГЕ ОСЫЛАЙ", None),
    (17.44, 17.90, "*ЭФИРДЕ* ОТЫРЫП", Y),
    (17.90, 18.40, "БАРЛЫҒЫН", None),
    (18.73, 19.46, "*ТЕГІН* БЕРЕТІН БОЛАМЫН", Y),
    (19.46, 20.24, "ЯҒНИ БІЗ НАРЫҚҚА", None),
    (20.24, 20.64, "БІРГЕ ОТЫРЫП", None),
    (20.64, 21.56, "*АНАЛИЗ* ЖАСАЙМЫЗ", G),
    (21.88, 22.48, "БІРГЕ *СДЕЛКАҒА* КІРЕМІЗ", G),
    (22.50, 23.14, "БІРГЕ *СТРАТЕГИЯМЕН*", G),
    (23.14, 23.86, "ЖҰМЫС ЖАСАЙМЫЗ", None),
    (24.20, 24.92, "СІЗДЕРГЕ ТЕК ҚАНА", None),
    (24.92, 25.48, "АСТЫНДА ТҰРҒАН", None),
    (25.48, 26.38, "*ПОДРОБНЕЕ* КНОПКАСЫН БАСЫП", Y),
    (26.71, 27.64, "*TELEGRAM* КАНАЛҒА ӨТІП", B),
    (28.06, 28.88, "БІЗБЕН БІРГЕ ЖҰМЫСТЫ", None),
    (28.88, 29.38, "БАСТАУ КЕРЕК", None),
]
HI = [(1.0, 4.45), (17.3, 19.5)]
_face = json.load(open(os.path.join(HERE, "build", "face.json")))


def face_at(te):
    good = [f for f in _face if 250 < f[1] < 830 and 850 < f[2] < 1200 and f[3] > 250]
    best = min(good, key=lambda f: abs(f[0] - te))
    return best[1], best[2]


def K(t, s, kind="snap", screen=False):
    if screen:
        return (t, s, 540, 800, kind)
    x, y = face_at(tm(t) + 0.1)
    return (t, s, x, y, kind)


CAM = [K(1.0, 1.0, screen=True), K(1.0, 1.1, "push", screen=True), K(4.45, 1.06), K(5.80, 1.18), K(7.00, 1.08),
       K(8.75, 1.14), K(10.56, 1.3), K(11.42, 1.1), K(12.40, 1.08), K(12.40, 1.16, "push"), K(14.62, 1.28), K(15.90, 1.12),
       K(16.84, 1.06), K(17.44, 1.0, screen=True), K(19.46, 1.1), K(20.64, 1.2), K(21.88, 1.1), K(22.50, 1.2),
       K(24.20, 1.08), K(24.20, 1.14, "push"), K(26.71, 1.22), K(28.06, 1.1)]
T = {k: tm(v) for k, v in dict(
    live=1.0, wk=3.38, wkEnd=4.60, wkOut=5.50, earn=5.80, earnOut=6.75,
    no=10.56, noOut=12.00, price=13.92, p5=14.62, p1m=15.54, priceOut=16.60,
    free=18.73, freeOut=19.45, k0=20.64, k1=21.88, k2=22.50, kOut=23.90,
    tg=24.20, tap=25.75).items()}

TOPCAP = []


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
    cls = " hi" if any(a <= st < b for a, b in HI) else (" tp" if any(a <= st < b for a, b in TOPCAP) else "")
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

#live{{position:absolute;left:60px;top:90px;opacity:0;display:flex;align-items:center;gap:14px;background:#e5484d;color:#fff;font:800 44px "Golos KZ";padding:10px 24px;border-radius:18px;box-shadow:0 0 30px rgba(229,72,77,.6)}}
#live i{{width:20px;height:20px;border-radius:50%;background:#fff;display:block}}
#wk{{position:absolute;left:50%;top:190px;margin-left:-380px;width:760px;height:130px;opacity:0;display:flex;gap:14px;justify-content:center}}
.dy{{width:134px;height:120px;border-radius:22px;background:rgba(9,13,22,.84);border:2px solid rgba(255,255,255,.18);font:700 54px/116px "Oswald KZ";color:#9fb3d1;text-align:center}}
.dy.on{{background:#17b26a;color:#fff;border-color:#3DFF8C;box-shadow:0 0 24px rgba(61,255,140,.5)}}
#earn{{position:absolute;left:50%;top:330px;margin-left:-230px;width:460px;text-align:center;opacity:0;font:700 110px/1 "Oswald KZ";color:#3DFF8C;text-shadow:0 0 40px rgba(61,255,140,.6),0 8px 24px rgba(0,0,0,.5)}}
#gift{{position:absolute;left:50%;top:250px;margin-left:-160px;width:320px;height:320px;opacity:0;border-radius:40px;background:rgba(9,13,22,.84);border:2px solid rgba(255,255,255,.14);display:flex;align-items:center;justify-content:center;font-size:170px}}
#gift .x{{position:absolute;inset:0;display:flex;align-items:center;justify-content:center;opacity:0}}
#gift .x svg{{width:260px;height:260px;fill:none;stroke:#FF3030;stroke-width:3;stroke-linecap:round;filter:drop-shadow(0 0 14px rgba(255,48,48,.7))}}
#pr{{left:50%;top:200px;width:680px;height:250px;margin-left:-340px;opacity:0}}
#pr .lb{{position:absolute;left:36px;top:26px;font:800 42px "Golos KZ";color:#9fb3d1}}
#pr .n{{position:absolute;left:36px;top:90px;font:700 130px/1 "Oswald KZ";color:#ff5a5f}}

.cap{{top:1300px}}
.cap.hi{{top:1380px}}
.cap.hi .w{{background:rgba(8,11,18,.72);border-radius:14px;padding:2px 14px 6px;margin:0 .06em}}
#chip{{position:absolute;left:50%;top:230px;margin-left:-300px;width:600px;height:110px;opacity:0;display:flex;align-items:center;justify-content:center;gap:16px;
  background:rgba(8,11,18,.84);border:2px solid rgba(255,210,63,.45);border-radius:30px;font:800 44px "Golos KZ";color:#fff}}
#chip b{{color:#FFD23F}}
#pnl{{position:absolute;left:50%;top:120px;margin-left:-330px;width:660px;text-align:center;opacity:0;padding:20px 0 26px;border-radius:34px;
  background:rgba(6,30,18,.88);border:3px solid #3DFF8C;box-shadow:0 0 60px rgba(61,255,140,.45)}}
#pnl .l{{font:800 40px "Golos KZ";color:#bff5d4;letter-spacing:.1em}}
#pnl .n{{font:700 150px/1 "Oswald KZ";color:#3DFF8C;text-shadow:0 0 40px rgba(61,255,140,.6)}}
/* days -> month */
#dy{{left:50%;top:180px;width:700px;height:250px;margin-left:-350px;opacity:0}}
.dd{{position:absolute;top:40px;width:180px;height:170px;border-radius:24px;background:#fff;text-align:center;opacity:0}}
.dd .t{{height:44px;background:#e5484d;border-radius:24px 24px 0 0}}
.dd .n{{font:700 80px/1.3 "Oswald KZ";color:#111}}
#dy .ar{{position:absolute;left:255px;top:90px;font:700 70px "Oswald KZ";color:#fff;opacity:0}}
#dy .x{{position:absolute;left:30px;right:250px;top:115px;height:20px;background:#FF3030;border-radius:10px;transform-origin:left;transform:scaleX(0);box-shadow:0 0 24px rgba(255,48,48,.7)}}
#mo{{position:absolute;left:50%;top:170px;margin-left:-280px;width:560px;height:240px;opacity:0;border-radius:30px;background:rgba(9,13,22,.86);border:2px solid rgba(255,210,63,.5);
  display:flex;align-items:center;justify-content:center;gap:24px}}
#mo .c{{width:150px;height:160px;border-radius:22px;background:#fff;text-align:center;overflow:hidden}}
#mo .c .t{{height:42px;background:#e5484d}}
#mo .c .n{{font:700 84px/1.35 "Oswald KZ";color:#111}}
#mo .tx{{font:700 90px/1 "Oswald KZ";color:#FFD23F}}
#mo .tx small{{display:block;font:800 36px "Golos KZ";color:#fff;margin-top:6px}}
/* gold crash */
#gd{{left:50%;top:140px;width:740px;height:420px;margin-left:-370px;opacity:0}}
#gd .hd{{position:absolute;left:30px;top:22px;display:flex;align-items:center;gap:16px;font:800 42px "Golos KZ";color:#fff}}
#gd .bar{{width:66px;height:42px;border-radius:8px;background:linear-gradient(135deg,#ffe38a,#d4a21c 60%,#a5780a);transform:skewX(-12deg)}}
#gd svg{{position:absolute;left:30px;top:100px;width:680px;height:290px;overflow:visible}}
#gd .ln{{fill:none;stroke:#ff5a5f;stroke-width:9;stroke-linejoin:round;stroke-linecap:round;stroke-dasharray:1300;stroke-dashoffset:1300;filter:drop-shadow(0 0 12px rgba(255,90,95,.6))}}
#gd .pc{{position:absolute;right:30px;top:18px;font:700 76px "Oswald KZ";color:#ff5a5f}}
/* experts */
.ex{{position:absolute;opacity:0;background:#fff;color:#1b2338;font:800 40px "Golos KZ";padding:18px 26px;border-radius:28px;box-shadow:0 14px 30px rgba(0,0,0,.4)}}
.ex:after{{content:"";position:absolute;left:40px;bottom:-16px;border-left:16px solid transparent;border-right:16px solid transparent;border-top:18px solid #fff}}
#mute{{position:absolute;left:50%;top:170px;margin-left:-90px;width:180px;height:180px;border-radius:50%;background:#e5484d;opacity:0;display:flex;align-items:center;justify-content:center;
  box-shadow:0 0 40px rgba(229,72,77,.6)}}
#mute svg{{width:110px;height:110px}}
/* avoid list + free list */
.lst{{left:50%;top:150px;width:720px;height:400px;margin-left:-360px;opacity:0}}
.nx{{position:absolute;left:30px;right:30px;height:96px;display:flex;align-items:center;gap:22px;opacity:0;font:800 46px "Golos KZ";color:#fff}}
.nx .xx{{width:62px;height:62px;border-radius:16px;display:flex;align-items:center;justify-content:center;flex:none}}
.nx .xx svg{{width:40px;height:40px;fill:none;stroke:#fff;stroke-width:4;stroke-linecap:round;stroke-linejoin:round}}
.nx.bad .xx{{background:#e5484d}} .nx.ok .xx{{background:#17b26a}}
.nx .pz{{margin-left:auto;font:700 46px "Oswald KZ";color:#3DFF8C}}
#fr{{position:absolute;left:50%;top:230px;margin-left:-260px;width:520px;text-align:center;background:#FFD23F;color:#111;font:700 150px/1.1 "Oswald KZ";
  border-radius:26px;opacity:0;box-shadow:0 0 70px rgba(255,210,63,.6);overflow:hidden}}
#fr .shn{{position:absolute;top:-20%;bottom:-20%;width:100px;left:-140px;background:linear-gradient(90deg,transparent,rgba(255,255,255,.85),transparent);transform:skewX(-20deg)}}
#tgc{{position:absolute;left:50%;top:80px;width:700px;margin-left:-350px;border-radius:40px;overflow:hidden;opacity:0;background:#17212b;box-shadow:0 30px 70px rgba(0,0,0,.6);border:2px solid rgba(255,255,255,.12)}}
#tgc .cv{{height:230px;background:url(assets/tg_cover.jpg) center/cover;position:relative}}
#tgc .cv:after{{content:"";position:absolute;inset:0;background:linear-gradient(rgba(0,0,0,0) 45%,rgba(23,33,43,1))}}
#tgc .av{{position:absolute;left:30px;top:170px;width:116px;height:116px;border-radius:50%;border:6px solid #17212b;background:url(assets/tg_avatar.jpg) center/cover;z-index:2}}
#tgc .bd{{padding:18px 30px 26px 170px}}
#tgc .nm{{font:800 50px "Golos KZ";color:#fff}}
#tgc .sb{{font:600 30px "Golos KZ";color:#8fa3b8;margin-top:2px}}
#tgc .ln{{font:700 30px "Golos KZ";color:#5fb8ff;margin-top:4px}}
#tgc .row2{{display:flex;align-items:center;gap:20px;margin:18px 0 0 -140px}}
#tgc .btn{{flex:1;text-align:center;background:#2AABEE;color:#fff;font:800 46px "Golos KZ";padding:14px 0 18px;border-radius:24px;position:relative}}
#tgc .rip{{position:absolute;left:50%;top:50%;width:140px;height:140px;margin:-70px;border-radius:50%;border:6px solid #fff;opacity:0}}
#tgc .arr{{width:76px;height:76px}}
#tgc .arr svg{{width:76px;height:76px;fill:none;stroke:#FFD23F;stroke-width:9;stroke-linecap:round;stroke-linejoin:round;filter:drop-shadow(0 0 14px rgba(255,210,63,.7))}}

</style>
</head>
<body>
<div id="root" data-composition-id="main" data-start="0" data-duration="{DUR}" data-width="1080" data-height="1920">
  <div id="cam"><video id="src" class="clip" src="assets/edit.mp4" data-start="0" data-duration="{DUR}" data-track-index="0" data-has-audio="true"></video></div>
  <div class="layer clip" id="fx" data-start="0" data-duration="{DUR}" data-track-index="1"><div id="vig"></div><div id="flash"></div><div id="white"></div></div>
  <div class="layer clip" id="gfx" data-start="0" data-duration="{DUR}" data-track-index="2">
    <div id="live"><i></i>LIVE ЭФИР</div>
    <div id="wk"><div class="dy" id="w0">ПН</div><div class="dy" id="w1">ВТ</div><div class="dy" id="w2">СР</div><div class="dy" id="w3">ЧТ</div><div class="dy" id="w4">ПТ</div></div>
    <div id="earn">+$</div>
    <div id="gift"><svg viewBox="0 0 24 24" width="190" height="190"><rect x="3" y="9" width="18" height="12" rx="2" fill="#FFD23F"/><rect x="2" y="6" width="20" height="4" rx="1.5" fill="#ffe38a"/><rect x="10.6" y="6" width="2.8" height="15" fill="#e5484d"/><path d="M12 6c-2-3.5-6-3-5 0M12 6c2-3.5 6-3 5 0" stroke="#e5484d" stroke-width="1.6" fill="none"/></svg><div class="x"><svg viewBox="0 0 24 24"><path d="M6 6l12 12M18 6L6 18"/></svg></div></div>
    <div class="panel" id="pr"><div class="lb">1 КУРС =</div><div class="n"><span id="prn">0</span> ₸</div></div>
    <div id="fr">ТЕГІН<div class="shn"></div></div>
    <div class="panel lst" id="kl"><div class="nx ok" id="k0" style="top:30px"><div class="xx"><svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7"/></svg></div><div>БІРГЕ АНАЛИЗ</div><div class="pz">0 ₸</div></div><div class="nx ok" id="k1" style="top:146px"><div class="xx"><svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7"/></svg></div><div>БІРГЕ СДЕЛКА</div><div class="pz">0 ₸</div></div><div class="nx ok" id="k2" style="top:262px"><div class="xx"><svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7"/></svg></div><div>БІРГЕ СТРАТЕГИЯ</div><div class="pz">0 ₸</div></div></div>
    <div id="tgc"><div class="cv"></div><div class="av"></div><div class="bd"><div class="nm">Едон трейдинг</div><div class="sb">1 001 подписчик</div>
      <div class="ln">t.me/edon_crypto</div>
      <div class="row2"><div class="btn">ПОДРОБНЕЕ<div class="rip"></div></div><div class="arr"><svg viewBox="0 0 76 76"><path d="M38 8v52M16 38l22 22 22-22"/></svg></div></div></div></div>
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

tl.fromTo("#live", {{ opacity: 0, x: -40 }}, {{ opacity: 1, x: 0, duration: 0.22, ease: "back.out(2)" }}, T.live);
tl.to("#live i", {{ opacity: 0.2, duration: 0.4, yoyo: true, repeat: 7, ease: "sine.inOut" }}, T.live + 0.3);
tl.fromTo("#wk", {{ opacity: 0, y: -30 }}, {{ opacity: 1, y: 0, duration: 0.2 }}, T.wk - 0.1);
[0, 1, 2, 3, 4].forEach(i => {{ tl.set("#w" + i, {{ className: "dy on" }}, T.wk + i * (T.wkEnd - T.wk) / 4); }});
tl.to(["#live", "#wk"], {{ opacity: 0, y: -30, duration: 0.2 }}, T.wkOut);
tl.fromTo("#earn", {{ opacity: 0, y: 40, scale: 0.6 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.25, ease: "back.out(2.4)" }}, T.earn);
tl.to("#earn", {{ opacity: 0, y: -60, duration: 0.3 }}, T.earnOut);
tl.fromTo("#gift", {{ opacity: 0, scale: 0.6 }}, {{ opacity: 1, scale: 1, duration: 0.25, ease: "back.out(2)" }}, T.no - 0.3);
tl.fromTo("#gift .x", {{ opacity: 0, scale: 1.6 }}, {{ opacity: 1, scale: 1, duration: 0.14, ease: "power4.in" }}, T.no);
tl.to("#gift", {{ opacity: 0, y: -30, duration: 0.2 }}, T.noOut);
const pr = {{ v: 0 }};
const fmt = v => (Math.round(v / 1000) * 1000).toLocaleString("ru-RU");
tl.fromTo("#pr", {{ opacity: 0, y: -40 }}, {{ opacity: 1, y: 0, duration: 0.22 }}, T.price);
tl.fromTo(pr, {{ v: 0 }}, {{ v: 500000, duration: 0.6, ease: "power2.out", onUpdate: () => {{ document.getElementById("prn").textContent = fmt(pr.v); }} }}, T.p5);
tl.fromTo(pr, {{ v: 500000 }}, {{ v: 1000000, duration: 0.5, ease: "power2.out", immediateRender: false, onUpdate: () => {{ document.getElementById("prn").textContent = fmt(pr.v); }} }}, T.p1m);
tl.fromTo("#flash", {{ opacity: 0 }}, {{ opacity: 0.6, duration: 0.05 }}, T.p1m);
tl.to("#flash", {{ opacity: 0, duration: 0.4 }}, T.p1m + 0.06);
tl.to("#pr", {{ opacity: 0, y: -30, duration: 0.2 }}, T.priceOut);
tl.fromTo("#fr", {{ opacity: 0, scale: 2.4, rotation: -14 }}, {{ opacity: 1, scale: 1, rotation: -6, duration: 0.16, ease: "power4.in" }}, T.free);
tl.fromTo("#white", {{ opacity: 0 }}, {{ opacity: 0.3, duration: 0.03 }}, T.free + 0.16);
tl.to("#white", {{ opacity: 0, duration: 0.25 }}, T.free + 0.2);
tl.fromTo("#fr .shn", {{ x: 0 }}, {{ x: 800, duration: 0.45, ease: "power2.inOut", immediateRender: false }}, T.free + 0.2);
tl.to("#fr", {{ opacity: 0, scale: 0.85, duration: 0.15 }}, T.freeOut);
tl.fromTo("#kl", {{ opacity: 0, y: -40 }}, {{ opacity: 1, y: 0, duration: 0.22 }}, T.k0 - 0.1);
[T.k0, T.k1, T.k2].forEach((t, i) => {{ tl.fromTo("#k" + i, {{ opacity: 0, x: -50 }}, {{ opacity: 1, x: 0, duration: 0.2, ease: "power3.out" }}, t); }});
tl.to("#kl", {{ opacity: 0, y: -30, duration: 0.2 }}, T.kOut);
tl.fromTo("#tgc", {{ opacity: 0, y: -80, scale: 0.9 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.35, ease: "back.out(1.6)" }}, T.tg);
tl.fromTo("#tgc .arr", {{ y: 0 }}, {{ y: 16, duration: 0.3, yoyo: true, repeat: 7, ease: "sine.inOut", immediateRender: false }}, T.tg + 0.5);
tl.fromTo("#tgc .btn", {{ scale: 1 }}, {{ scale: 0.92, duration: 0.08, yoyo: true, repeat: 1, immediateRender: false }}, T.tap);
tl.fromTo("#tgc .rip", {{ opacity: 0.9, scale: 0.3 }}, {{ opacity: 0, scale: 3.6, duration: 0.5, ease: "power2.out", immediateRender: false }}, T.tap);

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
