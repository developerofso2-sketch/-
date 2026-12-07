#!/usr/bin/env python3
"""HyperFrames composition for j16 («авторлық стратегиямды тегін беремін»).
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
    (1.17, 1.86, "МЫСАЛЫ СІЗ", None),
    (1.86, 2.56, "*БАЗАРҒА* БАРЫП", Y),
    (2.56, 3.68, "1 ЗАТТЫ САТЫП", None),
    (3.68, 4.60, "*АЛМАЙСЫЗ ҒОЙ СРАЗУ*", R),
    (4.90, 6.08, "СІЗ БАСҚА *ДҮКЕНДЕРДІ*", Y),
    (6.08, 7.10, "ҚАРАЙСЫЗ, АРАЛАЙСЫЗ", None),
    (7.10, 8.24, "ОНЫҢ *САПАСЫН* ҚАРАЙСЫЗ", Y),
    (8.75, 9.78, "СОДАН КЕЙІН ҒАНА ОЛ ЗАТТЫ", None),
    (9.78, 11.10, "СІЗ НЕ ІСТЕЙСІЗ? *САТЫП АЛАСЫЗ*", G),
    (11.54, 12.18, "ЖАЛПЫ ТРЕНДТЕ ДЕ", None),
    (12.18, 12.84, "*ТУРА СОЛАЙ*", Y),
    (12.84, 13.52, "БАҒА *ҚАТТЫ*", R),
    (13.52, 14.93, "ҰШЫП ЖАТҚАНДА СРАЗУ", None),
    (15.26, 16.11, "РЫНОККА *КІРМЕУ* КЕРЕК", R),
    (16.56, 18.40, "ЖАЛПЫ СІЗ", None),
    (18.77, 19.95, "РЫНОККА КІРЕТІН КЕЗДЕ", None),
    (20.23, 21.43, "НАҚТЫ ҚАЙ ЖЕРДЕН *КІРІП* ЖАТСЫЗ", G),
    (21.43, 22.46, "НАҚТЫ ҚАЙ ЖЕРДЕН *ШЫҒЫП* ЖАТСЫЗ", Y),
    (22.46, 23.70, "ОНЫ БІЛУ *ӨТЕ МАҢЫЗДЫ*", Y),
    (24.20, 25.64, "ЯҒНИ СІЗ ОНЫ БІЛМЕЙ", None),
    (25.64, 26.94, "РЫНОККА КІРУДІҢ *ҚАЖЕТІ ЖОҚ*", R),
    (27.38, 28.66, "СОЛ ҮШІН РЫНОККА КІРЕТІН КЕЗДЕ", None),
    (28.66, 29.94, "АЛДЫН АЛА *НАҚТЫЛАП*", Y),
    (30.10, 31.98, "ЖАҚСЫЛАП 1 *АНАЛИЗ* ЖАСАП АЛУ КЕРЕК", G),
    (31.98, 32.62, "СОДАН КЕЙІН ҒАНА", None),
    (32.62, 34.10, "*СДЕЛКА* АШУҒА БОЛАДЫ", G),
    (34.64, 35.28, "ЖАЛПЫ МЕНІҢ ӨЗІМНІҢ", None),
    (35.28, 36.10, "*TELEGRAM* КАНАЛЫМ БАР", B),
    (36.10, 37.37, "СОЛ ЖАҚТА БІЗ ТРЕЙДИНГКЕ ҚАТЫСТЫ", None),
    (37.37, 38.78, "*АҚПАРАТТАРМЕН* БӨЛІСЕТІН БОЛАМЫЗ", Y),
    (39.08, 39.87, "ЖӘНЕ ӘРИНЕ *ҮЛКЕН ПЛЮС*", G),
    (39.87, 40.81, "ОЛ БІЗДЕ КҮНДЕЛІКТІ", None),
    (40.98, 41.92, "*ТЕГІН СИГНАЛДАР*", G),
    (42.14, 43.37, "СОЛ КАНАЛҒА", None),
    (43.37, 44.28, "*ТІРКЕЛІП* ЖАЗЫЛЫП АЛЫҢЫЗДАР", Y),
    (44.28, 45.40, "СІЗДЕРДІ КАНАЛДА КҮТЕТІН БОЛАМЫЗ", None),
]
HI = []
CAM = [K(1.10, 1.06), K(1.86, 1.16), K(3.68, 1.26), K(4.90, 1.04), K(4.90, 1.1, "push"), K(7.10, 1.18), K(8.75, 1.04),
       K(9.78, 1.2), K(11.54, 1.04), K(12.18, 1.2), K(12.84, 1.06), K(15.26, 1.26), K(16.56, 1.04), K(16.56, 1.1, "push"),
       K(20.23, 1.16), K(21.43, 1.06), K(22.46, 1.22), K(24.20, 1.04), K(25.64, 1.24), K(27.38, 1.04), K(28.66, 1.14),
       K(30.10, 1.06), K(31.98, 1.04), K(32.62, 1.2), K(34.64, 1.04), K(34.64, 1.1, "push"), K(39.08, 1.2), K(39.87, 1.06),
       K(40.98, 1.2), K(42.14, 1.04), K(42.14, 1.1, "push")]
T = {k: tm(v) for k, v in dict(
    bz=1.86, no=3.68, bzOut=4.70, s1=5.30, s2=6.08, s3=6.48, q=7.24, buy=9.78, shOut=11.20,
    same=12.18, fly=13.22, stop=15.30, flyOut=16.20,
    inP=20.45, outP=21.64, imp=22.91, ioOut=23.75, no2=26.39, no2Out=27.00,
    an0=28.66, an1=30.17, an2=32.62, anOut=34.10,
    tg=35.28, sig=40.98, tap=43.37).items()}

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

.cap{{top:1300px}}
#bz{{left:50%;top:150px;width:800px;height:300px;margin-left:-400px;opacity:0}}
#bz .bag{{position:absolute;left:40px;top:60px;width:180px;height:180px;border-radius:30px;background:#FFD23F;display:flex;align-items:center;justify-content:center;font-size:0}}
#bz .bag svg{{width:120px;height:120px}}
#bz .t{{position:absolute;left:250px;top:56px;white-space:nowrap;font:800 48px/1.15 "Golos KZ";color:#fff}}
#bz .x{{position:absolute;left:250px;top:200px;background:#e5484d;color:#fff;font:800 40px "Golos KZ";padding:8px 22px;border-radius:16px;opacity:0}}
#sh{{position:absolute;left:50%;top:150px;margin-left:-360px;width:720px;height:330px;opacity:0;display:flex;gap:20px;justify-content:center}}
.shop{{width:220px;height:300px;border-radius:26px;background:rgba(9,13,22,.88);border:2px solid rgba(255,255,255,.16);text-align:center;opacity:0;padding-top:24px}}
.shop .aw{{height:40px;margin:0 20px;border-radius:12px;background:repeating-linear-gradient(90deg,#e5484d 0 30px,#fff 30px 60px)}}
.shop .nm{{font:800 40px "Golos KZ";color:#fff;margin-top:20px}}
.shop .st{{font:700 44px "Noto Sans",sans-serif;color:#FFD23F;margin-top:14px}}
.shop.best{{border:4px solid #3DFF8C;box-shadow:0 0 40px rgba(61,255,140,.5)}}
.shop .ok{{display:inline-block;margin-top:14px;background:#17b26a;color:#fff;font:800 32px "Golos KZ";padding:6px 16px;border-radius:14px;opacity:0}}
#sm{{top:200px}}
#fl{{left:50%;top:150px;width:700px;height:330px;margin-left:-350px;opacity:0}}
#fl svg{{position:absolute;left:30px;top:30px;width:640px;height:270px;overflow:visible}}
#fl .ln{{fill:none;stroke:#3DFF8C;stroke-width:9;stroke-linecap:round;stroke-linejoin:round;stroke-dasharray:1100;stroke-dashoffset:1100}}
#fl .stop{{position:absolute;left:30px;top:24px;background:#e5484d;color:#fff;font:800 44px "Golos KZ";padding:10px 24px;border-radius:18px;opacity:0;box-shadow:0 0 30px rgba(229,72,77,.6)}}
#io{{left:50%;top:150px;width:720px;height:340px;margin-left:-360px;opacity:0}}
#io svg{{position:absolute;left:30px;top:30px;width:660px;height:280px;overflow:visible}}
#io .ln{{fill:none;stroke:#e9eef8;stroke-width:6;stroke-linecap:round;stroke-linejoin:round}}
.mk{{position:absolute;opacity:0;font:800 38px "Golos KZ";color:#fff;padding:10px 18px;border-radius:14px;white-space:nowrap}}
#mi{{left:60px;top:150px;background:#17b26a}} #mo{{left:430px;top:40px;background:#2AABEE}}
#io .imp{{position:absolute;left:50%;top:18px;transform:translateX(-50%);background:#FFD23F;color:#111;font:800 36px "Golos KZ";padding:8px 20px;border-radius:14px;opacity:0;white-space:nowrap}}
#nk{{top:200px}}
#an{{top:150px;height:370px}}

</style>
</head>
<body>
<div id="root" data-composition-id="main" data-start="0" data-duration="{DUR}" data-width="1080" data-height="1920">
  <div id="cam"><video id="src" class="clip" src="assets/edit.mp4" data-start="0" data-duration="{DUR}" data-track-index="0" data-has-audio="true"></video></div>
  <div class="layer clip" id="fx" data-start="0" data-duration="{DUR}" data-track-index="1"><div id="vig"></div><div id="flash"></div><div id="white"></div></div>
  <div class="layer clip" id="gfx" data-start="0" data-duration="{DUR}" data-track-index="2">
    <div class="panel" id="bz"><div class="bag"><svg viewBox="0 0 24 24"><path d="M6 8h12l-1 12H7z" fill="#111"/><path d="M9 8V6a3 3 0 016 0v2" fill="none" stroke="#111" stroke-width="2"/></svg></div><div class="t">БАЗАРДА<br>СРАЗУ АЛАСЫЗ БА?</div><div class="x">ЖОҚ ✗</div></div>
    <div id="sh"><div class="shop" id="p1"><div class="aw"></div><div class="nm">ДҮКЕН 1</div><div class="st">★★☆</div></div>
      <div class="shop" id="p2"><div class="aw"></div><div class="nm">ДҮКЕН 2</div><div class="st">★☆☆</div></div>
      <div class="shop" id="p3"><div class="aw"></div><div class="nm">ДҮКЕН 3</div><div class="st">★★★</div><div class="ok">САТЫП АЛУ ✓</div></div></div>
    <div class="chip" id="sm">ТРЕЙДИНГТЕ ДЕ&nbsp;<b>ТУРА СОЛАЙ</b></div>
    <div class="panel" id="fl"><svg viewBox="0 0 640 270"><path class="ln" d="M0 250 L120 240 L220 225 L320 195 L400 150 L470 90 L530 40 L600 10"/></svg><div class="stop">СРАЗУ КІРМЕ ✗</div></div>
    <div class="panel" id="io"><svg viewBox="0 0 660 280"><path class="ln" d="M0 240 L60 220 L110 250 L170 200 L230 210 L300 150 L350 165 L420 90 L470 100 L540 40 L600 60 L660 30"/></svg>
      <div class="mk" id="mi">● КІРУ</div><div class="mk" id="mo">● ШЫҒУ</div><div class="imp">ӨТЕ МАҢЫЗДЫ</div></div>
    <div class="chip" id="nk">БІЛМЕЙ КІРУ =&nbsp;<b style="color:#ff6b6f">ҚАЖЕТІ ЖОҚ ✗</b></div>
    <div class="panel lst" id="an"><div class="nx ok" id="k0" style="top:30px"><div class="xx"><svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7"/></svg></div><div>АЛДЫН АЛА НАҚТЫЛАУ</div></div><div class="nx ok" id="k1" style="top:140px"><div class="xx"><svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7"/></svg></div><div>АНАЛИЗ ЖАСАУ</div></div><div class="nx ok" id="k2" style="top:250px"><div class="xx"><svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7"/></svg></div><div>СОДАН КЕЙІН СДЕЛКА</div></div></div>
    <div class="tg" id="tg1"><div class="row"><div class="av"></div><div><div class="nm">Жаудір</div><div class="sb"><svg viewBox="0 0 64 64"><circle cx="32" cy="32" r="32" fill="#2AABEE"/><path d="M14 31.5l31-12.4c1.5-.6 2.8.4 2.3 2.6l-5.3 25c-.4 1.8-1.5 2.2-3 1.4l-8.2-6-4 3.8c-.4.4-.8.8-1.7.8l.6-8.4 15.2-13.8c.7-.6-.1-.9-1-.3L21.1 37.6l-8.1-2.5c-1.8-.6-1.8-1.8.4-2.6z" fill="#fff"/></svg>Telegram канал</div></div></div><div class="tags"><span class="f">ТЕГІН СИГНАЛ</span><span class="">АҚПАРАТ</span><span class="">КҮНДЕЛІКТІ</span></div><div class="bt">КАНАЛҒА ЖАЗЫЛУ<div class="rip"></div></div></div>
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

pop("#bz", T.bz);
tl.fromTo("#bz .x", {{ opacity: 0, scale: 2 }}, {{ opacity: 1, scale: 1, duration: 0.15, ease: "power4.in" }}, T.no);
out("#bz", T.bzOut);
tl.set("#sh", {{ opacity: 1 }}, T.s1 - 0.05);
[T.s1, T.s2, T.s3].forEach((t, i) => tl.fromTo("#p" + (i + 1), {{ opacity: 0, y: 40, scale: 0.8 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.22, ease: "back.out(2.2)" }}, t));
tl.set("#p3", {{ className: "shop best" }}, T.q);
tl.fromTo("#p3", {{ scale: 1 }}, {{ scale: 1.08, duration: 0.15, yoyo: true, repeat: 1, immediateRender: false }}, T.q);
tl.fromTo("#p3 .ok", {{ opacity: 0, scale: 0.4 }}, {{ opacity: 1, scale: 1, duration: 0.2, ease: "back.out(3)" }}, T.buy);
out("#sh", T.shOut);
pop("#sm", T.same); out("#sm", T.fly - 0.25);
pop("#fl", T.fly);
tl.fromTo("#fl .ln", {{ strokeDashoffset: 1100 }}, {{ strokeDashoffset: 0, duration: 0.9, ease: "power2.in", immediateRender: false }}, T.fly);
tl.fromTo("#fl .stop", {{ opacity: 0, scale: 2 }}, {{ opacity: 1, scale: 1, duration: 0.15, ease: "power4.in" }}, T.stop);
out("#fl", T.flyOut);
pop("#io", T.inP - 0.25);
tl.fromTo("#mi", {{ opacity: 0, scale: 0.5 }}, {{ opacity: 1, scale: 1, duration: 0.2, ease: "back.out(3)" }}, T.inP);
tl.fromTo("#mo", {{ opacity: 0, scale: 0.5 }}, {{ opacity: 1, scale: 1, duration: 0.2, ease: "back.out(3)" }}, T.outP);
tl.fromTo("#io .imp", {{ opacity: 0, y: 20 }}, {{ opacity: 1, y: 0, duration: 0.2, ease: "back.out(2)" }}, T.imp);
out("#io", T.ioOut);
pop("#nk", T.no2 - 0.6); out("#nk", T.no2Out);
pop("#an", T.an0 - 0.1);
[T.an0, T.an1, T.an2].forEach((t, i) => row("#k" + i, t));
out("#an", T.anOut);
pop("#tg1", T.tg, {{ opacity: 0, y: -80, scale: 0.9 }});
tl.fromTo("#tg1 .tags span:nth-child(1)", {{ scale: 1 }}, {{ scale: 1.2, duration: 0.14, yoyo: true, repeat: 1, immediateRender: false }}, T.sig);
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
