#!/usr/bin/env python3
"""HyperFrames composition for j12 («авторлық стратегиямды тегін беремін»).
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
    starts = []
    for s, e in SEGS:
        if s - 0.06 <= t <= e + 0.06:
            return round(acc + min(max(t - s, 0), e - s), 3)
        starts.append((s, acc))
        acc += e - s
    nxt = [(s, a) for s, a in starts if s > t]
    return round(min(nxt)[1] if nxt else acc, 3)


DUR = round(sum(e - s for s, e in SEGS), 3)
Y, G, R, B = "y", "g", "r", "b"
_face = json.load(open(os.path.join(HERE, "build", "face.json")))


def face_at(te):
    good = [f for f in _face if 200 < f[1] < 880 and 450 < f[2] < 1100 and f[3] > 300] or [[0, 540, 760, 500]]
    best = min(good, key=lambda f: abs(f[0] - te))
    return best[1], best[2]


def K(t, s, kind="snap"):
    x, y = face_at(tm(t) + 0.1)
    return (t, s, x, y, kind)

CAPS = [
    (0.83, 1.74, "СІЗДЕРГЕ *1 СҰРАҚ* ҚОЯЙЫНШЫ", Y),
    (2.10, 3.24, "ЖАЛПЫ *ТРЕЙДИНГТІ* СІЗДЕР", Y),
    (3.72, 4.28, "ӨЗДЕРІҢІЗДІҢ ЯҒНИ", None),
    (4.28, 5.72, "*ТҰРАҚТЫ ТАБЫС* ТАБУ ҮШІН", G),
    (5.72, 6.44, "ПАЙДАЛАНАСЫЗДАР МА?", None),
    (6.44, 7.40, "ӘЛДЕ *ЖҰМЫСТАН ШАРШАП*", R),
    (7.40, 8.46, "КЕЛГЕНДІКТЕН", None),
    (8.89, 10.38, "ЯҒНИ *ТЕЗ АҚША*", R),
    (10.38, 11.25, "ТАПҚЫЛАРЫҢЫЗ КЕЛІП", None),
    (11.72, 12.52, "СОЛ СЕБЕПТІ СІЗДЕР", None),
    (12.52, 13.24, "*РЫНОККА* КІРЕСІЗДЕР МЕ?", Y),
    (13.66, 14.16, "НЕГІЗІ БҰЛ", None),
    (14.16, 15.10, "*ӨТЕ ҚАТЕ* ПІКІР", R),
    (15.10, 15.92, "СЕБЕБІ СІЗДЕР ЖҰМЫСТАН", None),
    (15.92, 16.57, "ШАРШАП КЕЛІП", None),
    (16.98, 17.96, "РЫНОККА КІРЕТІН БОЛСАҢЫЗДАР", None),
    (17.96, 19.14, "ӨТЕ *АСЫҒЫС* ШЕШІМ", R),
    (19.14, 19.98, "ҚАБЫЛДАП", None),
    (20.22, 20.98, "СДЕЛКА АШАСЫЗДАР", None),
    (21.38, 22.60, "ЯҒНИ СДЕЛКА СІЗГЕ", None),
    (22.60, 24.22, "*КЕРІ ӘСЕРІН* АЛЫП КЕЛУІ МҮМКІН", R),
    (24.64, 25.04, "НЕ БОЛМАСА", None),
    (25.04, 26.77, "*АҚШАҢЫЗДЫ ЖОҒАЛТУҒА* ӨЗІНІҢ", R),
    (27.16, 28.24, "БІР СЕПТІГІН ТИГІЗУІ МҮМКІН", None),
    (28.67, 29.70, "СОЛ ҮШІН НАҚТЫ", None),
    (29.70, 30.68, "ӨЗІҢІЗДІҢ *ТҰРАҚТЫ ЖҰМЫС*", G),
    (30.68, 31.50, "РЕТІНДЕ ҚАРАСАҢЫЗ", None),
    (31.50, 32.41, "ӘРИНЕ ОЛ *ӨТЕ ДҰРЫС*", G),
    (32.41, 33.23, "СЕБЕБІ ЯҒНИ ӨЗІҢІЗДІҢ", None),
    (33.23, 34.09, "*ҚАТЕЛІКТЕРІҢІЗБЕН*", Y),
    (34.09, 34.95, "ЖҰМЫС ЖАСАУҒА", None),
    (35.38, 36.17, "УАҚЫТ БЕРЕСІЗ", None),
    (36.58, 37.40, "ЖӘНЕ ДЕ ҚАЙ ЖЕР СІЗГЕ", None),
    (37.40, 38.22, "*ҚИЫНДЫҚ* ТУДЫРЫП ЖАТЫР", R),
    (38.22, 38.72, "ОСЫ ТРЕЙДИНГТЕ", None),
    (38.72, 39.81, "ЖАЛПЫ ҚАНДАЙ ЖЕРІ *ДҰРЫС*", G),
    (40.22, 40.90, "*ҚАТЕЛЕСІП* ЖАТСЫЗ", R),
    (41.26, 41.80, "СОНЫҢ БАРЛЫҒЫМЕН", None),
    (41.80, 42.48, "ЖҰМЫС ЖАСАУ ҮШІН", None),
    (42.48, 43.79, "СІЗ ҮШІН ҮЛКЕН 1", None),
    (44.34, 45.63, "ӨЗІНДІК *УАҚЫТЫ* БОЛАДЫ", Y),
    (46.13, 46.88, "ЖАЛПЫ *ТРЕЙДИНГТІ*", Y),
    (46.88, 48.02, "БАСТАМАС БҰРЫН, ӘРИНЕ", None),
    (48.50, 49.44, "*СРАЗУ* ҮЙРЕНІП", R),
    (49.44, 50.15, "КЕТЕ АЛМАЙСЫЗ ДА", None),
    (50.37, 51.27, "ОҒАН ДА *УАҚЫТ* КЕРЕК", Y),
    (51.27, 52.62, "ОҒАН ДА ҮЛКЕН ЖАҢАҒЫНДАЙ", None),
    (53.14, 53.55, "*КӨҢІЛ* КЕРЕК", Y),
    (54.16, 55.20, "КӨҢІЛ БӨЛІНУ КЕРЕК", None),
    (55.20, 56.20, "ТРЕЙДИНГТІ ДА", None),
    (56.27, 57.82, "СОЛ СЕБЕПТІ ЖАЛПЫ", None),
    (58.20, 59.51, "НЕ НӘРСЕНІ БАСТАМАС БҰРЫН", None),
    (59.51, 60.42, "КІШКЕНЕ *АҚЫЛМЕН*", Y),
    (60.42, 61.27, "*САБЫРМЕН* ОЙЛАНЫП", Y),
    (61.27, 61.77, "АЛҒАН ДҰРЫС", None),
    (62.25, 63.56, "МЕН ӨЗІМНІҢ *TELEGRAM* КАНАЛЫМДА", B),
    (63.56, 64.39, "ОСЫНДАЙ *АҚПАРАТТАРМЕН*", Y),
    (64.39, 65.31, "БӨЛІСЕТІН БОЛАМЫН", None),
    (65.31, 65.89, "ТРЕЙДИНГКЕ ҚАТЫСТЫ", None),
    (66.10, 67.25, "КАНАЛЫМА *ТІРКЕЛІП*", Y),
    (67.25, 67.93, "ЖАЗЫЛЫП АЛЫҢЫЗДАР", None),
]
HI = []
CAM = [K(0.83, 1.06), K(0.83, 1.14, "push"), K(4.28, 1.06), K(6.44, 1.18), K(8.89, 1.06), K(9.14, 1.2), K(11.72, 1.06),
       K(14.16, 1.28), K(15.10, 1.06), K(17.96, 1.2), K(20.22, 1.06), K(22.60, 1.22), K(24.64, 1.06), K(25.04, 1.2),
       K(27.16, 1.06), K(28.67, 1.0), K(28.67, 1.08, "push"), K(31.50, 1.22), K(32.41, 1.06), K(33.23, 1.18),
       K(35.38, 1.06), K(37.40, 1.2), K(38.72, 1.06), K(40.22, 1.2), K(41.26, 1.06), K(44.34, 1.18), K(46.13, 1.04),
       K(46.13, 1.12, "push"), K(48.50, 1.26), K(50.37, 1.06), K(53.14, 1.24), K(54.16, 1.06), K(56.27, 1.0),
       K(56.27, 1.08, "push"), K(59.51, 1.18), K(60.42, 1.26), K(62.25, 1.04), K(62.25, 1.12, "push")]
T = {k: tm(v) for k, v in dict(
    q=0.85, a=4.28, b=8.89, bX=14.16, qOut=15.05,
    rush=17.96, down=22.60, lose=25.04, lossOut=28.20,
    job=29.70, jobOk=31.50, jobOut=33.10, c0=33.23, c1=37.40, c2=38.72, c3=40.22, cOut=43.70,
    own=44.34, ownOut=45.63, fast=48.50, fastOut=50.15, n0=50.37, n1=53.14, nOut=56.25, calm=59.51, calm2=60.42, calmOut=61.75,
    tg=62.25, tap=66.30).items()}

TOPCAP = []


def _split(caps, limit=33):
    out_ = []
    for s0, e0, t0, c0 in caps:
        if len(t0.replace("*", "")) <= limit:
            out_.append((s0, e0, t0, c0)); continue
        w = t0.split(); h = len(w) // 2
        while "*" in " ".join(w[:h]) and " ".join(w[:h]).count("*") % 2: h += 1
        a_, b_ = " ".join(w[:h]), " ".join(w[h:])
        m = s0 + (e0 - s0) * len(a_) / max(1, len(a_) + len(b_))
        out_ += [(s0, m, a_, c0), (m, e0, b_, c0)]
    return out_
CAPS[:] = _split(CAPS)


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
_cc = [[tm(s), tm(e)] for s, e, _, _ in CAPS]
for (a_, b_), c_ in zip(_cc, CAPS):
    assert b_ - a_ > 0.15, f"caption maps badly: {c_} -> {a_}..{b_}"
for (a_, b_), (c_, d_) in zip(_cc, _cc[1:]):
    assert c_ >= a_, f"captions out of order at {a_} / {c_}"
js_caps = json.dumps(_cc)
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

.cap{{top:1250px}}
.cap.hi{{top:1250px}}
.panel{{position:absolute;background:rgba(9,13,22,.84);border:2px solid rgba(255,255,255,.14);border-radius:30px;box-shadow:0 20px 50px rgba(0,0,0,.45)}}
.chip{{position:absolute;left:50%;opacity:0;display:flex;align-items:center;justify-content:center;gap:16px;transform:translateX(-50%);white-space:nowrap;
  background:rgba(8,11,18,.86);border:2px solid rgba(255,210,63,.5);border-radius:30px;font:800 46px "Golos KZ";color:#fff;padding:18px 34px}}
.chip b{{color:#FFD23F}}
.big{{position:absolute;left:0;right:0;text-align:center;opacity:0;font:700 190px/1 "Oswald KZ";color:#FFD23F;text-shadow:0 0 50px rgba(255,210,63,.55),0 10px 30px rgba(0,0,0,.5)}}
.big small{{display:block;font:800 52px "Golos KZ";color:#fff;letter-spacing:.06em;margin-top:6px;text-shadow:0 4px 18px rgba(0,0,0,.7)}}
.lst{{left:50%;width:740px;margin-left:-370px;opacity:0}}
.nx{{position:absolute;left:30px;right:30px;height:96px;display:flex;align-items:center;gap:22px;opacity:0;font:800 46px "Golos KZ";color:#fff}}
.nx .xx{{width:62px;height:62px;border-radius:16px;display:flex;align-items:center;justify-content:center;flex:none}}
.nx .xx svg{{width:40px;height:40px;fill:none;stroke:#fff;stroke-width:4;stroke-linecap:round;stroke-linejoin:round}}
.nx.bad .xx{{background:#e5484d}} .nx.ok .xx{{background:#17b26a}}
.nx .pz{{margin-left:auto;font:700 46px "Oswald KZ";color:#3DFF8C}}
.stamp{{position:absolute;left:50%;text-align:center;background:#FFD23F;color:#111;font:700 130px/1.1 "Oswald KZ";border-radius:26px;opacity:0;
  box-shadow:0 0 70px rgba(255,210,63,.6);overflow:hidden;padding:0 50px;transform:translateX(-50%)}}
.stamp .shn{{position:absolute;top:-20%;bottom:-20%;width:100px;left:-140px;background:linear-gradient(90deg,transparent,rgba(255,255,255,.85),transparent);transform:skewX(-20deg)}}
/* Telegram CTA card (speaker's own channel; no invented stats) */
.tg{{position:absolute;left:50%;top:70px;width:700px;margin-left:-350px;border-radius:36px;opacity:0;background:#17212b;box-shadow:0 30px 70px rgba(0,0,0,.6);
  border:2px solid rgba(76,195,255,.4);padding:28px 30px 30px}}
.tg .row{{display:flex;align-items:center;gap:24px}}
.tg .av{{width:120px;height:120px;border-radius:50%;background:url(assets/av.jpg) center/cover;border:4px solid #2AABEE;flex:none}}
.tg .nm{{font:800 54px "Golos KZ";color:#fff}}
.tg .sb{{font:700 32px "Golos KZ";color:#5fb8ff;margin-top:4px;display:flex;align-items:center;gap:10px}}
.tg .sb svg{{width:40px;height:40px}}
.tg .tags{{display:flex;gap:12px;margin-top:22px;flex-wrap:wrap}}
.tg .tags span{{background:#22303f;color:#dfe7ef;font:700 32px "Golos KZ";padding:8px 18px;border-radius:14px}}
.tg .tags span.f{{background:#FFD23F;color:#111}}
.tg .bt{{margin-top:24px;text-align:center;background:#2AABEE;color:#fff;font:800 50px "Golos KZ";padding:16px 0 20px;border-radius:24px;position:relative}}
.tg .rip{{position:absolute;left:50%;top:50%;width:140px;height:140px;margin:-70px;border-radius:50%;border:6px solid #fff;opacity:0}}

#qq{{top:150px}}
.opt{{position:absolute;top:290px;width:460px;height:240px;border-radius:30px;opacity:0;padding:26px 30px;background:rgba(9,13,22,.86);box-shadow:0 20px 50px rgba(0,0,0,.45)}}
.opt .l{{font:700 70px/1 "Oswald KZ"}}
.opt .t{{font:800 44px/1.1 "Golos KZ";color:#fff;margin-top:12px}}
#oa{{left:50px;border:4px solid #17b26a}} #oa .l{{color:#3DFF8C}}
#ob{{left:570px;border:4px solid #e5484d}} #ob .l{{color:#ff6b6f}}
#ob .x{{position:absolute;inset:0;display:flex;align-items:center;justify-content:center;opacity:0}}
#ob .x svg{{width:200px;height:200px;fill:none;stroke:#FF3030;stroke-width:3;stroke-linecap:round;filter:drop-shadow(0 0 12px rgba(255,48,48,.8))}}
#oa .ok{{position:absolute;right:22px;top:22px;width:64px;height:64px;border-radius:18px;background:#17b26a;opacity:0;display:flex;align-items:center;justify-content:center}}
#oa .ok svg{{width:44px;height:44px;fill:none;stroke:#fff;stroke-width:3.4;stroke-linecap:round;stroke-linejoin:round}}
#ls{{left:50%;top:150px;width:720px;height:360px;margin-left:-360px;opacity:0}}
#ls .hd{{position:absolute;left:30px;top:24px;font:800 42px "Golos KZ";color:#ff6b6f}}
#ls svg{{position:absolute;left:30px;top:90px;width:660px;height:240px;overflow:visible}}
#ls .ln{{fill:none;stroke:#ff5a5f;stroke-width:9;stroke-linecap:round;stroke-linejoin:round;stroke-dasharray:1200;stroke-dashoffset:1200;filter:drop-shadow(0 0 12px rgba(255,90,95,.6))}}
#ls .bal{{position:absolute;right:30px;top:18px;font:700 64px "Oswald KZ";color:#ff6b6f}}
#jb{{top:200px}}
#cl{{top:150px;height:470px}}
#ow{{top:200px}}
#ft{{top:200px;border-color:#e5484d}}
#nl{{top:170px;height:250px}}
#cm{{top:200px}}

</style>
</head>
<body>
<div id="root" data-composition-id="main" data-start="0" data-duration="{DUR}" data-width="1080" data-height="1920">
  <div id="cam"><video id="src" class="clip" src="assets/edit.mp4" data-start="0" data-duration="{DUR}" data-track-index="0" data-has-audio="true"></video></div>
  <div class="layer clip" id="fx" data-start="0" data-duration="{DUR}" data-track-index="1"><div id="vig"></div><div id="flash"></div><div id="white"></div></div>
  <div class="layer clip" id="gfx" data-start="0" data-duration="{DUR}" data-track-index="2">
    <div class="chip" id="qq"><b>1 СҰРАҚ:</b>&nbsp;НЕ ҮШІН ТРЕЙДИНГ?</div>
    <div class="opt" id="oa"><div class="l">A</div><div class="t">ТҰРАҚТЫ<br>ТАБЫС</div><div class="ok"><svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7"/></svg></div></div>
    <div class="opt" id="ob"><div class="l">B</div><div class="t">ТЕЗ АҚША</div><div class="x"><svg viewBox="0 0 24 24"><path d="M6 6l12 12M18 6L6 18"/></svg></div></div>
    <div class="panel" id="ls"><div class="hd">АСЫҒЫС ШЕШІМ</div><div class="bal" id="bal">$1 000</div>
      <svg viewBox="0 0 660 240"><path class="ln" d="M0 20 L70 40 L120 30 L190 90 L240 80 L310 140 L360 130 L430 180 L480 170 L560 215 L660 235"/></svg></div>
    <div class="chip" id="jb">ТРЕЙДИНГ =&nbsp;<b>ТҰРАҚТЫ ЖҰМЫС ✓</b></div>
    <div class="panel lst" id="cl"><div class="nx ok" id="k0" style="top:30px"><div class="xx"><svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7"/></svg></div><div>ҚАТЕЛІКТЕРІҢІЗ</div></div><div class="nx ok" id="k1" style="top:140px"><div class="xx"><svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7"/></svg></div><div>ҚИЫН ЖЕРЛЕРІ</div></div><div class="nx ok" id="k2" style="top:250px"><div class="xx"><svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7"/></svg></div><div>ДҰРЫС ЖЕРЛЕРІ</div></div><div class="nx ok" id="k3" style="top:360px"><div class="xx"><svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7"/></svg></div><div>ҚАТЕЛЕСКЕН ЖЕРЛЕР</div></div></div>
    <div class="chip" id="ow">ӨЗІНДІК&nbsp;<b>УАҚЫТ</b></div>
    <div class="chip" id="ft"><b style="color:#ff6b6f">СРАЗУ ✗</b>&nbsp;ҮЙРЕНУ МҮМКІН ЕМЕС</div>
    <div class="panel lst" id="nl"><div class="nx ok" id="q0" style="top:30px"><div class="xx"><svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7"/></svg></div><div>УАҚЫТ</div><div class="pz">КЕРЕК</div></div><div class="nx ok" id="q1" style="top:140px"><div class="xx"><svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7"/></svg></div><div>КӨҢІЛ БӨЛУ</div><div class="pz">КЕРЕК</div></div></div>
    <div class="chip" id="cm"><b>АҚЫЛ</b>&nbsp;+&nbsp;<b>САБЫР</b></div>
    <div class="tg" id="tg1"><div class="row"><div class="av"></div><div><div class="nm">Жаудір</div><div class="sb"><svg viewBox="0 0 64 64"><circle cx="32" cy="32" r="32" fill="#2AABEE"/><path d="M14 31.5l31-12.4c1.5-.6 2.8.4 2.3 2.6l-5.3 25c-.4 1.8-1.5 2.2-3 1.4l-8.2-6-4 3.8c-.4.4-.8.8-1.7.8l.6-8.4 15.2-13.8c.7-.6-.1-.9-1-.3L21.1 37.6l-8.1-2.5c-1.8-.6-1.8-1.8.4-2.6z" fill="#fff"/></svg>Telegram канал</div></div></div><div class="tags"><span class="f">ТЕГІН</span><span class="">ТРЕЙДИНГ АҚПАРАТЫ</span></div><div class="bt">КАНАЛҒА ЖАЗЫЛУ<div class="rip"></div></div></div>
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

const pop = (sel, t, from) => tl.fromTo(sel, from || {{ opacity: 0, y: -40, scale: 0.85 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.25, ease: "back.out(2)" }}, t);
const out = (sel, t) => tl.to(sel, {{ opacity: 0, y: -30, duration: 0.2 }}, t);
const row = (sel, t) => tl.fromTo(sel, {{ opacity: 0, x: -50 }}, {{ opacity: 1, x: 0, duration: 0.2, ease: "power3.out" }}, t);
const stamp = (sel, t) => {{
  tl.fromTo(sel, {{ opacity: 0, scale: 2.4, rotation: -14 }}, {{ opacity: 1, scale: 1, rotation: -6, duration: 0.16, ease: "power4.in" }}, t);
  tl.fromTo("#white", {{ opacity: 0 }}, {{ opacity: 0.3, duration: 0.03 }}, t + 0.16);
  tl.to("#white", {{ opacity: 0, duration: 0.25 }}, t + 0.2);
  tl.fromTo(sel + " .shn", {{ x: 0 }}, {{ x: 900, duration: 0.45, ease: "power2.inOut", immediateRender: false }}, t + 0.22);
}};
const tap = (sel, t) => {{
  tl.fromTo(sel + " .bt", {{ scale: 1 }}, {{ scale: 0.92, duration: 0.08, yoyo: true, repeat: 1, immediateRender: false }}, t);
  tl.fromTo(sel + " .rip", {{ opacity: 0.9, scale: 0.3 }}, {{ opacity: 0, scale: 3.6, duration: 0.5, ease: "power2.out", immediateRender: false }}, t);
}};
const count = (id, from, to, t, d, fmt) => {{ const o = {{ v: from }}; tl.fromTo(o, {{ v: from }}, {{ v: to, duration: d, ease: "power2.out", immediateRender: false,
  onUpdate: () => {{ document.getElementById(id).textContent = fmt(o.v); }} }}, t); }};

pop("#qq", T.q);
pop("#oa", T.a, {{ opacity: 0, y: 40, scale: 0.8 }});
pop("#ob", T.b, {{ opacity: 0, y: 40, scale: 0.8 }});
tl.fromTo("#ob .x", {{ opacity: 0, scale: 1.8 }}, {{ opacity: 1, scale: 1, duration: 0.14, ease: "power4.in" }}, T.bX);
tl.to("#ob", {{ opacity: 0.55, duration: 0.2 }}, T.bX + 0.2);
tl.fromTo("#oa .ok", {{ opacity: 0, scale: 0 }}, {{ opacity: 1, scale: 1, duration: 0.18, ease: "back.out(3)" }}, T.bX + 0.35);
out(["#qq", "#oa", "#ob"], T.qOut);
pop("#ls", T.rush);
tl.fromTo("#ls .ln", {{ strokeDashoffset: 1200 }}, {{ strokeDashoffset: 0, duration: 2.6, ease: "power1.in", immediateRender: false }}, T.down - 1.2);
count("bal", 1000, 180, T.lose, 1.2, v => "$" + Math.round(v));
tl.fromTo("#flash", {{ opacity: 0 }}, {{ opacity: 0.55, duration: 0.05 }}, T.lose);
tl.to("#flash", {{ opacity: 0, duration: 0.4 }}, T.lose + 0.06);
out("#ls", T.lossOut);
pop("#jb", T.job);
tl.fromTo("#jb b", {{ scale: 1 }}, {{ scale: 1.12, duration: 0.14, yoyo: true, repeat: 1, immediateRender: false }}, T.jobOk);
out("#jb", T.jobOut);
pop("#cl", T.c0 - 0.1);
[T.c0, T.c1, T.c2, T.c3].forEach((t, i) => row("#k" + i, t));
out("#cl", T.cOut);
pop("#ow", T.own); out("#ow", T.ownOut);
pop("#ft", T.fast); out("#ft", T.fastOut);
pop("#nl", T.n0 - 0.1); row("#q0", T.n0); row("#q1", T.n1); out("#nl", T.nOut);
pop("#cm", T.calm);
tl.fromTo("#cm b", {{ scale: 1 }}, {{ scale: 1.15, duration: 0.14, yoyo: true, repeat: 1, stagger: 0.9, immediateRender: false }}, T.calm + 0.05);
out("#cm", T.calmOut);
pop("#tg1", T.tg, {{ opacity: 0, y: -80, scale: 0.9 }});
tap("#tg1", T.tap);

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
