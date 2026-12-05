#!/usr/bin/env python3
"""HyperFrames composition for j10 («авторлық стратегиямды тегін беремін»).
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
    (1.34, 1.96, "МЫНАНЫ ҚАРАҢЫЗДАРШЫ", None),
    (2.33, 2.98, "МЕН ДӘЛ ҚАЗІР", None),
    (2.98, 4.14, "*31 000* ПОЧТИ ДОЛЛАР", G),
    (4.14, 4.97, "ПАЙДА ТҰРМЫН", None),
    (5.18, 6.22, "БҰЛ АҚШАНЫ ТАБУ", None),
    (6.22, 6.82, "ҮШІН МЕН", None),
    # 6.8-8.6 guide «1 күн / 2 күнніңше таба / салған жоқпын» unclear -> graphic only
    (8.62, 9.28, "ЯҒНИ *1 АЙ*", Y),
    (9.28, 9.92, "БҰРЫН, *2 АЙ*", Y),
    (9.92, 10.59, "БҰРЫН, *3 АЙ* БҰРЫН", Y),
    (11.00, 11.94, "ОЛ БАРЛЫҒЫ *ПЛАНДАЛЫП*", G),
    (11.94, 12.44, "КЕЛАТҚАН НӘРСЕ", None),
    (12.52, 13.50, "ЯҒНИ *АЛТЫН* БАҒАСЫ", Y),
    (13.83, 14.40, "ТОҚТАМАЙ ӨСТІ", None),
    (14.40, 15.14, "*5400*", G),
    (15.53, 16.04, "ДОЛЛАРҒА ДЕЙІН", None),
    (16.04, 16.62, "И СОСЫН ҚҰЛАДЫ", None),
    (16.98, 18.48, "*30 ПРОЦЕНТКЕ* ҚҰЛАДЫ", R),
    # 18.48-19.18 guide «мен алдым да», ASR «мен алдында» -> not captioned
    (19.67, 20.96, "КЕЛГЕН ЗОНАМЫЗДАН", None),
    (21.27, 21.82, "*БАЙҒА* СДЕЛКАҒА", G),
    (21.82, 22.84, "КІРГЕН БОЛАТЫНМЫЗ", None),
    (23.16, 24.12, "ЕНДІ ДОСТАР, БҰНДАЙ АҚШАНЫ", None),
    (24.12, 25.04, "*ТАБЫС* ТАБУ ҮШІН", G),
    (25.43, 26.18, "БҰНДАЙ СІЗДЕРГЕ НӘТИЖЕ", None),
    (26.18, 27.14, "ҮШІН ЕШКІМНЕН 1", None),
    (27.14, 27.81, "КУРС АЛМАЙ", None),
    (28.18, 29.20, "ОҒАН ЕЩЕ *АҚША ТӨЛЕП*", R),
    (29.32, 30.60, "БӘЛЕНБАЙ *МИЛЛИОНДАП* ТӨЛЕП", R),
    (31.02, 31.42, "*ҚАЖЕТІ ЖОҚ*", R),
    (31.42, 32.90, "НЕГЕ? ӨЙТКЕНІ ҚАЗІРГІ ЗАМАНДА", None),
    (33.25, 34.52, "БАРЛЫҒЫН МЕН ӨЗІМ СІЗДЕРГЕ", None),
    (34.52, 35.60, "*АВТОРСКИЙ* СТРАТЕГИЯМДЫ", Y),
    (35.60, 36.67, "*ТЕГІН* БЕРІВАТЫРМЫН", Y),
    (37.21, 38.32, "*СИГНАЛ* КАНАЛҒА КІРЕСІЗДЕР", G),
    (38.44, 39.04, "ҚАЛАЙ *КУРАТОР*", Y),
    (39.04, 39.74, "ЖҰМЫС ЖАСАУ КЕРЕК", None),
    (39.74, 40.50, "ҚАЛАЙ ТАБЫС ТАБУ КЕРЕК", None),
    (40.86, 41.60, "БАРЛЫҒЫН *ТЕГІН* БЕРЕМІН", Y),
    (41.60, 42.19, "ОЛ САБАҚТЫ ДА", None),
    (42.56, 43.82, "*КУРАТОРДЫҢ* НОМЕРІН ДЕ", Y),
    (43.82, 44.74, "АЛУ ҮШІН ТӨМЕНДЕГІ", None),
    (45.09, 46.50, "*TELEGRAM* КАНАЛҒА ӨТІП", B),
    (47.01, 47.98, "І *ТЕГІН* ТІРКЕЛІП", Y),
    (47.98, 48.70, "АЛСАҢЫЗДАР БОЛАДЫ", None),
]
HI = [(1.3, 5.6)]
_face = json.load(open(os.path.join(HERE, "build", "face.json")))


def face_at(te):
    good = [f for f in _face if 250 < f[1] < 830 and 800 < f[2] < 1150 and f[3] > 250]
    best = min(good, key=lambda f: abs(f[0] - te))
    return best[1], best[2]


def K(t, s, kind="snap", screen=False):
    if screen:
        return (t, s, 540, 800, kind)
    x, y = face_at(tm(t) + 0.1)
    return (t, s, x, y, kind)


CAM = [K(1.30, 1.06), K(2.33, 1.0, screen=True), K(2.98, 1.08, screen=True), K(5.18, 1.06), K(6.22, 1.18),
       K(8.62, 1.08), K(9.92, 1.2), K(11.00, 1.08), K(11.00, 1.16, "push"), K(12.52, 1.1), K(14.40, 1.26), K(15.53, 1.1),
       K(16.98, 1.3), K(19.67, 1.1), K(21.27, 1.22), K(23.16, 1.08), K(24.12, 1.18), K(25.43, 1.08), K(28.18, 1.18),
       K(29.32, 1.1), K(31.02, 1.32), K(31.42, 1.08), K(33.25, 1.06), K(33.25, 1.14, "push"), K(35.60, 1.26),
       K(37.21, 1.1), K(38.44, 1.18), K(39.74, 1.08), K(40.86, 1.24), K(41.60, 1.08), K(42.56, 1.16), K(45.09, 1.1),
       K(47.01, 1.22), K(47.98, 1.1)]
T = {k: tm(v) for k, v in dict(
    chip=1.34, pnl=2.98, pnlOut=5.0, d1=6.82, d2=7.40, dX=8.20, dOut=8.60,
    m1=8.62, mOut=12.44, gold=12.52, g30=16.98, g40=17.90, goldOut=18.48,
    exp=19.67, e1=21.27, e2=21.82, eX=21.0, expOut=22.84,
    x0=27.14, x1=28.58, x2=29.68, xOut=31.40,
    k0=34.52, k1=37.21, k2=38.44, kOut=40.60, free=41.20, freeOut=41.62,
    tg=42.56, tap=47.10).items()}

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

.cap{{top:1200px}}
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
    <div id="chip">МЫНАНЫ&nbsp;<b>ҚАРАҢЫЗ 👇</b></div>
    <div id="pnl"><div class="l">ПАЙДА</div><div class="n">+$<span id="pn">0</span></div></div>
    <div class="panel" id="dy"><div class="dd" id="dd1" style="left:40px"><div class="t"></div><div class="n">1</div></div><div class="ar">→</div>
      <div class="dd" id="dd2" style="left:340px"><div class="t"></div><div class="n">2</div></div><div class="x"></div></div>
    <div id="mo"><div class="c"><div class="t"></div><div class="n" id="mn">1</div></div><div class="tx"><span id="mt">АЙ</span><small>БҰРЫН · ПЛАН</small></div></div>
    <div class="panel" id="gd"><div class="hd"><div class="bar"></div>АЛТЫН</div><div class="pc" id="gpc">$5400</div>
      <svg viewBox="0 0 680 290"><path class="ln" d="M0 260 L60 230 L110 240 L170 180 L220 190 L280 120 L330 130 L380 40 L420 20 L470 90 L520 80 L580 190 L640 210 L680 250"/></svg></div>
    <div class="ex" id="e0" style="left:120px;top:220px">ЗОНА ✓</div>
    <div class="ex" id="e1" style="left:480px;top:330px">▲ BUY · КІРДІК</div>
    <div id="mute" style="display:none"><svg viewBox="0 0 24 24"><path d="M4 9h4l5-4v14l-5-4H4z" fill="#fff"/><path d="M16 9l5 6M21 9l-5 6" stroke="#fff" stroke-width="2.4" stroke-linecap="round"/></svg></div>
    <div class="panel lst" id="nl"><div class="nx bad" id="n0" style="top:30px"><div class="xx"><svg viewBox="0 0 24 24"><path d="M6 6l12 12M18 6L6 18"/></svg></div><div>1 КУРС АЛУ</div></div><div class="nx bad" id="n1" style="top:146px"><div class="xx"><svg viewBox="0 0 24 24"><path d="M6 6l12 12M18 6L6 18"/></svg></div><div>АҚША ТӨЛЕУ</div></div><div class="nx bad" id="n2" style="top:262px"><div class="xx"><svg viewBox="0 0 24 24"><path d="M6 6l12 12M18 6L6 18"/></svg></div><div>МИЛЛИОНДАП ТӨЛЕУ</div></div></div>
    <div class="panel lst" id="kl"><div class="nx ok" id="k0" style="top:30px"><div class="xx"><svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7"/></svg></div><div>АВТОР СТРАТЕГИЯ</div><div class="pz">0 ₸</div></div><div class="nx ok" id="k1" style="top:146px"><div class="xx"><svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7"/></svg></div><div>СИГНАЛ КАНАЛ</div><div class="pz">0 ₸</div></div><div class="nx ok" id="k2" style="top:262px"><div class="xx"><svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7"/></svg></div><div>КУРАТОР</div><div class="pz">0 ₸</div></div></div>
    <div id="fr">ТЕГІН<div class="shn"></div></div>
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

tl.fromTo("#chip", {{ opacity: 0, y: -40 }}, {{ opacity: 1, y: 0, duration: 0.25, ease: "back.out(2)" }}, T.chip);
tl.to("#chip", {{ opacity: 0, y: -30, duration: 0.2 }}, T.pnl - 0.3);
const pn = {{ v: 0 }};
tl.fromTo("#pnl", {{ opacity: 0, scale: 0.7 }}, {{ opacity: 1, scale: 1, duration: 0.25, ease: "back.out(2)" }}, T.pnl - 0.1);
tl.fromTo(pn, {{ v: 0 }}, {{ v: 31000, duration: 0.9, ease: "power2.out", onUpdate: () => {{ document.getElementById("pn").textContent = Math.round(pn.v / 100) * 100 === 0 ? "0" : (Math.round(pn.v / 100) * 100).toLocaleString("ru-RU"); }} }}, T.pnl);
tl.to("#pnl", {{ opacity: 0, y: -30, duration: 0.2 }}, T.pnlOut);
// "1 day, 2 days" -> crossed -> "over 1 month"
tl.fromTo("#dy", {{ opacity: 0, y: -40 }}, {{ opacity: 1, y: 0, duration: 0.22 }}, T.d1 - 0.05);
tl.fromTo("#dd1", {{ opacity: 0, scale: 0.6 }}, {{ opacity: 1, scale: 1, duration: 0.2, ease: "back.out(2)" }}, T.d1);
tl.fromTo("#dy .ar", {{ opacity: 0, x: -20 }}, {{ opacity: 1, x: 0, duration: 0.2 }}, T.d2 - 0.15);
tl.fromTo("#dd2", {{ opacity: 0, scale: 0.6 }}, {{ opacity: 1, scale: 1, duration: 0.2, ease: "back.out(2)" }}, T.d2);
tl.fromTo("#dy .x", {{ scaleX: 0 }}, {{ scaleX: 1, duration: 0.14, ease: "power3.out", immediateRender: false }}, T.dX);
tl.to("#dy", {{ opacity: 0, y: -30, duration: 0.2 }}, T.dOut);
tl.fromTo("#mo", {{ opacity: 0, scale: 0.7 }}, {{ opacity: 1, scale: 1, duration: 0.25, ease: "back.out(2)" }}, T.m1);
tl.set("#mn", {{ textContent: "2" }}, T.m1 + 0.66);
tl.set("#mn", {{ textContent: "3" }}, T.m1 + 1.30);
tl.fromTo("#mo .c", {{ rotationX: 0 }}, {{ rotationX: 360, duration: 0.3, immediateRender: false }}, T.m1 + 0.55);
tl.fromTo("#mo .c", {{ rotationX: 0 }}, {{ rotationX: 360, duration: 0.3, immediateRender: false }}, T.m1 + 1.2);
tl.to("#mo", {{ opacity: 0, y: -30, duration: 0.2 }}, T.mOut);
// gold crash
tl.fromTo("#gd", {{ opacity: 0, y: -40 }}, {{ opacity: 1, y: 0, duration: 0.25 }}, T.gold);
tl.fromTo("#gd .ln", {{ strokeDashoffset: 1300 }}, {{ strokeDashoffset: 0, duration: 4.0, ease: "none", immediateRender: false }}, T.gold + 0.2);
tl.set("#gpc", {{ textContent: "−30%" }}, T.g30);
tl.fromTo("#flash", {{ opacity: 0 }}, {{ opacity: 0.6, duration: 0.05 }}, T.g30);
tl.to("#flash", {{ opacity: 0, duration: 0.4 }}, T.g30 + 0.06);
tl.to("#gd", {{ opacity: 0, y: -30, duration: 0.2 }}, T.goldOut);
// experts said nothing
tl.fromTo("#mute", {{ opacity: 0, scale: 0.4 }}, {{ opacity: 1, scale: 1, duration: 0.22, ease: "back.out(2.6)" }}, T.exp);
tl.to("#mute", {{ opacity: 0, scale: 0.7, duration: 0.18 }}, T.eX + 0.3);
tl.fromTo("#e0", {{ opacity: 0, scale: 0.5 }}, {{ opacity: 1, scale: 1, duration: 0.2, ease: "back.out(2.4)" }}, T.e1);
tl.fromTo("#e1", {{ opacity: 0, scale: 0.5 }}, {{ opacity: 1, scale: 1, duration: 0.2, ease: "back.out(2.4)" }}, T.e2);
tl.to(["#e0", "#e1"], {{ opacity: 0, scaleY: 0.05, duration: 0.12 }}, T.expOut);
// what you avoid
tl.fromTo("#nl", {{ opacity: 0, y: -40 }}, {{ opacity: 1, y: 0, duration: 0.22 }}, T.x0 - 0.1);
[T.x0, T.x1, T.x2].forEach((t, i) => {{ tl.fromTo("#n" + i, {{ opacity: 0, x: -50 }}, {{ opacity: 1, x: 0, duration: 0.2, ease: "power3.out" }}, t); }});
tl.to("#nl", {{ opacity: 0, y: -30, duration: 0.2 }}, T.xOut);
// what you get free
tl.fromTo("#kl", {{ opacity: 0, y: -40 }}, {{ opacity: 1, y: 0, duration: 0.22 }}, T.k0 - 0.1);
[T.k0, T.k1, T.k2].forEach((t, i) => {{ tl.fromTo("#k" + i, {{ opacity: 0, x: -50 }}, {{ opacity: 1, x: 0, duration: 0.2, ease: "power3.out" }}, t); }});
tl.to("#kl", {{ opacity: 0, y: -30, duration: 0.2 }}, T.kOut);
tl.fromTo("#fr", {{ opacity: 0, scale: 2.4, rotation: -14 }}, {{ opacity: 1, scale: 1, rotation: -6, duration: 0.16, ease: "power4.in" }}, T.free);
tl.fromTo("#white", {{ opacity: 0 }}, {{ opacity: 0.3, duration: 0.03 }}, T.free + 0.16);
tl.to("#white", {{ opacity: 0, duration: 0.25 }}, T.free + 0.2);
tl.fromTo("#fr .shn", {{ x: 0 }}, {{ x: 800, duration: 0.45, ease: "power2.inOut", immediateRender: false }}, T.free + 0.2);
tl.to("#fr", {{ opacity: 0, scale: 0.85, duration: 0.15 }}, T.freeOut);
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
