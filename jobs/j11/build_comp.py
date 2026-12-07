#!/usr/bin/env python3
"""HyperFrames composition for j11 («авторлық стратегиямды тегін беремін»).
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
    (3.78, 4.48, "ЖАЛПЫ ӨЗІМ ОСЫ", None),
    (4.48, 5.60, "*ТРЕЙДИНГ* САЛАСЫНДА ЖҮРГЕНІМЕ", Y),
    (5.76, 7.00, "*4-НШІ ЖЫЛҒА* ЖАҚЫН", Y),
    (2.40, 3.42, "МЕНІҢ ЕСІМІМ *ЖАУДІР*", Y),
    (7.54, 9.40, "ЖАЛПЫ МЕН ТРЕЙДИНГ САЛАСЫНДА", None),
    (9.40, 10.18, "КӨПТЕГЕН", None),
    (10.18, 11.28, "МЕНДЕ *МИНУСТАР* ДА", R),
    (11.28, 12.30, "*ПЛЮСТАР* ДА БОЛДЫ", G),
    (12.30, 13.54, "ӘРИНЕ *МИНУС* ЖАҒЫ", R),
    (13.54, 14.04, "*ӨТЕ АЗ*", G),
    (14.04, 14.85, "ДЕСЕМ БОЛАДЫ", None),
    (14.78, 15.96, "ӘРИНЕ ОЛ", None),
    (15.96, 16.78, "БАРЛЫҚ *БІЛІМНІҢ*", Y),
    (16.78, 17.86, "ТОЛЫҚ *ЖЕТКІЛІКТІ*", Y),
    (17.86, 18.90, "БОЛҒАНЫНАН ДЕП ОЙЛАЙМЫН", None),
    (19.52, 20.92, "ЖАЛПЫ СІЗДЕРГЕ ОСЫ ТРЕЙДИНГ", None),
    (20.92, 22.10, "САЛАСЫ *ҚЫЗЫҚ*", Y),
    (22.43, 23.77, "ЕГЕР ҮЙРЕНГІЛЕРІҢІЗ КЕП", None),
    (23.77, 24.64, "ЕГЕР *НОВИЧОК* БОЛЫП", Y),
    (24.64, 25.70, "ҚЫЗЫҒЫП ЖҮРГЕН БОЛСАҢЫЗДАР", None),
    (25.66, 27.14, "МЕНІҢ *TELEGRAM* КАНАЛЫМ БАР", B),
    (27.14, 27.60, "*ТЕГІН*", Y),
    (27.93, 29.10, "СОЛ КАНАЛҒА СІЗДЕРДІ ШАҚЫРАМЫН", None),
    (29.40, 30.93, "ЖАЛПЫ БІЗДЕ ОЛ КАНАЛДА", None),
    (30.93, 32.34, "НЕГІЗІ *НОВИЧОКТАРҒА*", Y),
    (32.34, 33.09, "АРНАЛҒАН КҮНДЕЛІКТІ", None),
    (33.09, 34.02, "ЯҒНИ *ТЕГІН САБАҚТАР*", G),
    (34.02, 35.00, "ҮЙРЕТІЛЕТІН БОЛАДЫ", None),
    (35.30, 36.24, "БАРЛЫҒЫ *ТЕГІН* ТҮРДЕ", Y),
    (36.24, 37.20, "БАРЛЫҒЫН *НӨЛДЕН* БАСТАП", Y),
    (37.20, 38.10, "ҮЙРЕТЕТІН БОЛАМЫЗ", None),
    (38.45, 39.52, "ЖӘНЕ ӘРИНЕ КҮНДЕЛІКТІ", None),
    (39.80, 40.99, "*ТЕГІН СИГНАЛДАР*", G),
    (40.99, 42.10, "БЕРЕТІН БОЛАМЫЗ СІЗДЕРГЕ", None),
    (42.45, 43.63, "ЯҒНИ СОЛ *СИГНАЛДЫ*", G),
    (43.63, 44.52, "*ҚАЙТАЛАП*", Y),
    (44.52, 45.80, "ЯҒНИ ӨЗДЕРІҢІЗДІҢ КҮНДЕЛІКТІ", None),
    (45.80, 46.98, "*ПАЙДАЛАРЫҢЫЗДЫ*", G),
    (46.98, 48.00, "ТАУЫП ОТЫРСАҢЫЗДАР БОЛАДЫ", None),
    (47.98, 49.15, "ЯҒНИ *САУДА* ЖАСАУ АРҚЫЛЫ", G),
    (49.65, 50.26, "БІЗДЕ БАРЛЫҒЫ", None),
    (50.26, 51.50, "*АЛТЫН* БОЙЫНША ЖҰМЫС", Y),
    (51.90, 53.10, "СІЗДЕРДІ ӨЗІМНІҢ КАНАЛЫМДА", None),
    (53.10, 53.90, "*КҮТЕТІН БОЛАМЫН*", Y),
]
HI = []
CAM = [K(3.77, 1.0), K(3.77, 1.08, "push"), K(5.76, 1.22), K(2.30, 1.06), K(7.54, 1.0), K(7.54, 1.06, "push"),
       K(10.18, 1.16), K(11.28, 1.06), K(13.54, 1.26), K(14.04, 1.08), K(15.96, 1.16), K(17.86, 1.06),
       K(19.52, 1.0), K(19.52, 1.06, "push"), K(22.43, 1.12), K(23.77, 1.22), K(24.64, 1.08), K(25.66, 1.06),
       K(27.14, 1.28), K(27.93, 1.08), K(29.40, 1.0), K(29.40, 1.06, "push"), K(33.09, 1.18), K(34.02, 1.06),
       K(36.24, 1.22), K(37.20, 1.06), K(39.80, 1.18), K(40.99, 1.06), K(43.63, 1.24), K(44.52, 1.06),
       K(45.80, 1.18), K(46.98, 1.06), K(50.26, 1.18), K(51.90, 1.04), K(51.90, 1.12, "push")]
T = {k: tm(v) for k, v in dict(
    yr=3.80, yrOut=7.05, nm=2.40, nmOut=3.45, mp=10.18, mpP=11.28, mpLow=13.54, mpOut=14.85,
    kn=15.96, knOut=18.90, nov=23.77, novOut=25.62, tg=25.66, tgFree=27.14, tgOut=29.10,
    l0=31.23, l1=33.09, l2=36.24, l3=39.80, lOut=42.20, sig=42.45, sigCopy=43.63, sigOut=44.50,
    up=45.80, upOut=48.00, gold=50.26, goldOut=51.55, tg2=51.90, tap2=53.20).items()}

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

#yr{{top:170px}}
#nm{{position:absolute;left:60px;top:1060px;opacity:0;padding:14px 30px 18px;border-radius:22px;background:rgba(8,11,18,.86);border-left:10px solid #FFD23F}}
#nm b{{display:block;font:800 60px "Golos KZ";color:#fff}}
#nm span{{font:700 34px "Golos KZ";color:#FFD23F}}
#mp{{left:50%;top:150px;width:720px;height:330px;margin-left:-360px;opacity:0}}
.br{{position:absolute;left:40px;height:90px;border-radius:18px;transform-origin:left;transform:scaleX(0);display:flex;align-items:center;padding-left:26px;font:800 44px "Golos KZ";color:#fff}}
#mpm{{top:60px;width:300px;background:#e5484d}}
#mpp{{top:180px;width:620px;background:#17b26a}}
#kn{{top:160px}}
#nv{{top:200px}}
#cl{{top:150px;height:460px}}
#sg{{left:50%;top:170px;width:620px;height:260px;margin-left:-310px;opacity:0}}
#sg .hd{{position:absolute;left:30px;top:26px;font:800 44px "Golos KZ";color:#fff}}
#sg .hd i{{font-style:normal;color:#3DFF8C}}
#sg .rw{{position:absolute;left:30px;right:30px;top:110px;height:110px;border-radius:20px;background:#1a2236;display:flex;align-items:center;justify-content:space-between;padding:0 26px;
  font:700 54px "Oswald KZ";color:#fff}}
#sg .cp{{position:absolute;right:-20px;top:-30px;background:#2AABEE;color:#fff;font:800 36px "Golos KZ";padding:10px 22px;border-radius:18px;opacity:0;box-shadow:0 0 30px rgba(42,171,238,.6)}}
#up{{left:50%;top:150px;width:660px;height:330px;margin-left:-330px;opacity:0}}
#up svg{{position:absolute;left:30px;top:30px;width:600px;height:270px;overflow:visible}}
#up .ln{{fill:none;stroke:#3DFF8C;stroke-width:10;stroke-linecap:round;stroke-linejoin:round;stroke-dasharray:1000;stroke-dashoffset:1000;filter:drop-shadow(0 0 12px rgba(61,255,140,.6))}}
#gd{{top:200px}}
#gd .bar{{display:inline-block;width:150px;height:90px;border-radius:14px;background:linear-gradient(135deg,#ffe38a,#d4a21c 60%,#a5780a);transform:skewX(-12deg);
  box-shadow:0 0 40px rgba(255,210,63,.5);vertical-align:middle;margin-right:24px}}

</style>
</head>
<body>
<div id="root" data-composition-id="main" data-start="0" data-duration="{DUR}" data-width="1080" data-height="1920">
  <div id="cam"><video id="src" class="clip" src="assets/edit.mp4" data-start="0" data-duration="{DUR}" data-track-index="0" data-has-audio="true"></video></div>
  <div class="layer clip" id="fx" data-start="0" data-duration="{DUR}" data-track-index="1"><div id="vig"></div><div id="flash"></div><div id="white"></div></div>
  <div class="layer clip" id="gfx" data-start="0" data-duration="{DUR}" data-track-index="2">
    <div class="big" id="yr">~4 ЖЫЛ<small>ТРЕЙДИНГТЕ</small></div>
    <div id="nm"><b>Жаудір</b><span>трейдер · алтын (XAU/USD)</span></div>
    <div class="panel" id="mp"><div class="br" id="mpm">− МИНУС</div><div class="br" id="mpp">+ ПЛЮС</div></div>
    <div class="chip" id="kn">БІЛІМ = <b>НӘТИЖЕ</b></div>
    <div class="chip" id="nv"><b>НОВИЧОК</b>&nbsp;БОЛСАҢЫЗ ДА</div>
    <div class="tg" id="tg1"><div class="row"><div class="av"></div><div><div class="nm">Жаудір</div><div class="sb"><svg viewBox="0 0 64 64"><circle cx="32" cy="32" r="32" fill="#2AABEE"/><path d="M14 31.5l31-12.4c1.5-.6 2.8.4 2.3 2.6l-5.3 25c-.4 1.8-1.5 2.2-3 1.4l-8.2-6-4 3.8c-.4.4-.8.8-1.7.8l.6-8.4 15.2-13.8c.7-.6-.1-.9-1-.3L21.1 37.6l-8.1-2.5c-1.8-.6-1.8-1.8.4-2.6z" fill="#fff"/></svg>Telegram канал</div></div></div><div class="tags"><span class="f">ТЕГІН</span><span class="">НОВИЧОКТАРҒА</span><span class="">КҮНДЕЛІКТІ</span></div><div class="bt">TELEGRAM-ҒА ӨТУ<div class="rip"></div></div></div>
    <div class="panel lst" id="cl"><div class="nx ok" id="k0" style="top:30px"><div class="xx"><svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7"/></svg></div><div>НОВИЧОКТАРҒА</div><div class="pz">0 ₸</div></div><div class="nx ok" id="k1" style="top:140px"><div class="xx"><svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7"/></svg></div><div>ТЕГІН САБАҚТАР</div><div class="pz">0 ₸</div></div><div class="nx ok" id="k2" style="top:250px"><div class="xx"><svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7"/></svg></div><div>НӨЛДЕН БАСТАП</div><div class="pz">0 ₸</div></div><div class="nx ok" id="k3" style="top:360px"><div class="xx"><svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7"/></svg></div><div>ТЕГІН СИГНАЛДАР</div><div class="pz">0 ₸</div></div></div>
    <div class="panel" id="sg"><div class="hd">СИГНАЛ · <i>XAU/USD</i></div><div class="rw"><span>▲ BUY</span><span>TP ✓</span></div><div class="cp">ҚАЙТАЛА ↻</div></div>
    <div class="panel" id="up"><svg viewBox="0 0 600 270"><path class="ln" d="M0 250 L80 220 L140 230 L210 170 L270 185 L340 120 L400 130 L470 60 L530 70 L600 10"/></svg></div>
    <div class="chip" id="gd"><span class="bar"></span>АЛТЫН&nbsp;<b>XAU/USD</b></div>
    <div class="tg" id="tg2"><div class="row"><div class="av"></div><div><div class="nm">Жаудір</div><div class="sb"><svg viewBox="0 0 64 64"><circle cx="32" cy="32" r="32" fill="#2AABEE"/><path d="M14 31.5l31-12.4c1.5-.6 2.8.4 2.3 2.6l-5.3 25c-.4 1.8-1.5 2.2-3 1.4l-8.2-6-4 3.8c-.4.4-.8.8-1.7.8l.6-8.4 15.2-13.8c.7-.6-.1-.9-1-.3L21.1 37.6l-8.1-2.5c-1.8-.6-1.8-1.8.4-2.6z" fill="#fff"/></svg>Telegram канал</div></div></div><div class="tags"><span class="f">ТЕГІН</span><span class="">САБАҚ</span><span class="">СИГНАЛ</span></div><div class="bt">КАНАЛДА КҮТЕМІН<div class="rip"></div></div></div>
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

pop("#yr", T.yr, {{ opacity: 0, scale: 0.5, y: 0 }}); out("#yr", T.yrOut);
tl.fromTo("#nm", {{ opacity: 0, x: -80 }}, {{ opacity: 1, x: 0, duration: 0.25, ease: "power3.out" }}, T.nm); out("#nm", T.nmOut);
pop("#mp", T.mp - 0.05);
tl.fromTo("#mpm", {{ scaleX: 0 }}, {{ scaleX: 1, duration: 0.35, ease: "power2.out", immediateRender: false }}, T.mp);
tl.fromTo("#mpp", {{ scaleX: 0 }}, {{ scaleX: 1, duration: 0.45, ease: "power2.out", immediateRender: false }}, T.mpP);
tl.to("#mpm", {{ scaleX: 0.35, duration: 0.3, ease: "power2.inOut" }}, T.mpLow);
out("#mp", T.mpOut);
pop("#kn", T.kn); out("#kn", T.knOut);
pop("#nv", T.nov); out("#nv", T.novOut);
pop("#tg1", T.tg, {{ opacity: 0, y: -80, scale: 0.9 }});
tl.fromTo("#tg1 .tags .f", {{ scale: 1 }}, {{ scale: 1.15, duration: 0.14, yoyo: true, repeat: 1, immediateRender: false }}, T.tgFree);
out("#tg1", T.tgOut);
pop("#cl", T.l0 - 0.15);
[T.l0, T.l1, T.l2, T.l3].forEach((t, i) => row("#k" + i, t));
out("#cl", T.lOut);
pop("#sg", T.sig);
tl.fromTo("#sg .cp", {{ opacity: 0, scale: 0.4 }}, {{ opacity: 1, scale: 1, duration: 0.2, ease: "back.out(3)" }}, T.sigCopy);
tl.to("#sg .cp", {{ rotation: 360, duration: 0.6, ease: "power2.inOut" }}, T.sigCopy + 0.25);
out("#sg", T.sigOut);
pop("#up", T.up - 0.05);
tl.fromTo("#up .ln", {{ strokeDashoffset: 1000 }}, {{ strokeDashoffset: 0, duration: 1.4, ease: "power2.out", immediateRender: false }}, T.up);
out("#up", T.upOut);
pop("#gd", T.gold); out("#gd", T.goldOut);
pop("#tg2", T.tg2, {{ opacity: 0, y: -80, scale: 0.9 }});
tap("#tg2", T.tap2);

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
