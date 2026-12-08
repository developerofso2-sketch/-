#!/usr/bin/env python3
"""HyperFrames composition for j13 («авторлық стратегиямды тегін беремін»).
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
    (0.80, 1.86, "ТРЕЙДИНГТЕ НЕГІЗІ", None),
    (1.86, 3.10, "ЕҢ *ҚИЫН* НӘРСЕ", R),
    (3.10, 4.50, "ОЛ *ГРАФИКТІ* ТҮСІНУ ЕМЕС", Y),
    (4.50, 5.42, "ЖАЛПЫ *ӨЗІҢДІ ТОҚТАТА*", G),
    (5.42, 6.05, "*БІЛУ*", G),
    (6.20, 7.28, "СЕБЕБІ СЕН", None),
    (7.28, 8.04, "*1* СДЕЛКА АШТЫҢ", Y),
    (8.04, 8.56, "*ПАЙДА* КӨРДІҢ", G),
    (8.56, 9.44, "*2-НШІ* СДЕЛКА АШТЫҢ", Y),
    (9.44, 10.16, "ТАҒЫ *ПАЙДА* КӨРДІҢ", G),
    (10.16, 10.86, "*ҮШІНШІСІН*", Y),
    (10.86, 11.64, "ТАҒЫ *ПАЙДА* КӨРДІҢ", G),
    (11.64, 12.52, "ЯҒНИ СЕНДЕ", None),
    (12.52, 13.54, "*ОЙ* ҚАЛЫПТАСАДЫ", Y),
    (13.54, 14.40, "ИӘ, МЕН ҚАЗІР", None),
    (14.40, 15.20, "*КӨП СДЕЛКА* АШҚАН САЙЫН", Y),
    (16.30, 18.02, "ДЕГЕН ОЙЫНДА ҚАЛУЫ МҮМКІН", None),
    (18.02, 18.89, "СОЛАЙЫНАН СЕН", None),
    (18.89, 19.79, "КЕЛЕСІ СДЕЛКАҢДЫ", None),
    (19.79, 20.85, "*ТҮНГЕ* ҚАЛДЫРЫП", Y),
    (21.13, 22.25, "КЕЛЕСІ КҮНДІ КҮТЕСІҢ", None),
    (22.25, 22.96, "*ҰЙЫҚТАП* ҚАЛАСЫҢ", Y),
    (22.96, 24.77, "ПОТОМ КЕЛЕСІ КҮНІ ҚАРАЙСЫҢ", None),
    (24.77, 26.12, "БОЛМАСА ТҮНДЕ ҚАРАУЫ МҮМКІН", None),
    (26.40, 27.82, "ЯҒНИ СЕН КӨРУІ МҮМКІН", None),
    (28.09, 29.11, "ОЛ ЖЕРДЕ ОСЫҒАН", None),
    (29.11, 30.25, "ДЕЙІНГІ ТАПҚАН БАРЛЫҚ", None),
    (30.25, 31.00, "*ДЕПОЗИТІҢДІ*", R),
    (31.00, 31.77, "*ЖОҒАЛТУЫ* МҮМКІН", R),
    (32.07, 33.27, "СЕНДЕ *ҮЛКЕН МИНУС* БОЛУЫ МҮМКІН", R),
    (33.27, 34.62, "СОЛ СЕБЕПТІ ЖАЛПЫ", None),
    (34.62, 36.38, "НЕГІЗІ *МАҢЫЗДЫСЫ*", Y),
    (36.38, 37.23, "ЖАЛПЫ ТРЕЙДИНГКЕ", None),
    (37.23, 38.69, "ҚАНША РЕТ КІРІП ШЫҒУДЫҢ", None),
    (38.69, 40.50, "*ПАЙДАСЫ ЖОҚ*", R),
    (40.91, 41.90, "ТЕК ҚАНА НАҚТЫ ҚАЙ ЖЕРДЕН", None),
    (41.90, 42.76, "*КІРІП*, НАҚТЫ ҚАЙ ЖЕРДЕН", G),
    (42.76, 43.59, "*ШЫҒУ* КЕРЕКТІГІН БІЛСЕҢ", G),
    (43.59, 44.42, "БОЛДЫ", None),
    (44.70, 45.58, "ТЕК *ӨЗ-ӨЗІҢДІ*", Y),
    (45.58, 46.41, "*ҰСТАЙ БІЛУ* КЕРЕКСІҢ", G),
    (46.41, 47.41, "*КӨП ОТПЕН*", R),
    (47.41, 48.63, "КІРМЕУ КЕРЕКСІҢ", None),
    (48.85, 49.76, "ӘРИНЕ СОЛ ҮШІН", None),
    (50.07, 51.31, "*1 КҮН* БОЛСА ДА", Y),
    (51.31, 52.58, "ТРЕНДКЕ КІРМЕЙ ҚАЛУ", None),
    (52.58, 53.62, "ЖАЛПЫ ОЛ ЕШҚАНДАЙ", None),
    (53.62, 54.30, "*ЗИЯНЫ ЖОҚ*", G),
    (54.55, 55.41, "*НАОБОРОТ* ОЛ СЕН ҮШІН", Y),
    (55.41, 56.26, "*ПАЙДАЛЫ* БОЛУЫ МҮМКІН", G),
    (56.26, 58.20, "ЖАЛПЫ ӨЗІМНІҢ *TELEGRAM* КАНАЛЫМ", B),
    (58.20, 59.13, "БАР, ТРЕЙДИНГКЕ ҚАТЫСТЫ", None),
    (59.13, 60.23, "ЯҒНИ *АЛТЫНҒА* ҚАТЫСТЫ", Y),
    (60.52, 61.31, "СОЛ ЖАҚТА БІЗ КӨПТЕГЕН", None),
    (61.31, 61.72, "*АҚПАРАТТАРМЕН*", Y),
    (61.72, 62.48, "БӨЛІСЕТІН БОЛАМЫЗ", None),
    (62.48, 63.23, "ЖӘНЕ ӘРИНЕ", None),
    (63.23, 64.18, "*ҮЛКЕН ПЛЮС*", G),
    (64.47, 65.19, "ОЛ БІЗДЕ КҮНДЕЛІКТІ", None),
    (65.19, 65.80, "*ТҰРАҚТЫ*", G),
    (65.80, 67.28, "ӨЗІМНІҢ *СИГНАЛДАРЫМДЫ*", G),
    (67.28, 68.28, "БЕРЕТІН БОЛАМЫН", None),
    (68.61, 69.28, "МЕНІҢ КАНАЛЫМА", None),
    (69.28, 70.30, "*ТІРКЕЛІП* ЖАЗЫЛЫП АЛЫҢЫЗДАР", Y),
    (70.30, 71.64, "МЕН СІЗДЕРДІ КАНАЛДА КҮТЕТІН БОЛАМЫН", None),
]
HI = []
CAM = [K(0.72, 1.06), K(1.86, 1.2), K(3.10, 1.06), K(4.50, 1.22), K(6.20, 1.04), K(6.20, 1.1, "push"), K(10.16, 1.2),
       K(11.64, 1.06), K(12.52, 1.18), K(13.54, 1.06), K(14.40, 1.2), K(16.30, 1.06), K(18.02, 1.0), K(18.02, 1.08, "push"),
       K(22.25, 1.22), K(22.96, 1.06), K(26.40, 1.1), K(28.09, 1.04), K(30.25, 1.26), K(32.07, 1.12), K(33.27, 1.04),
       K(34.62, 1.18), K(36.38, 1.06), K(38.69, 1.24), K(40.91, 1.06), K(42.76, 1.16), K(44.70, 1.06), K(45.58, 1.2),
       K(46.41, 1.06), K(48.85, 1.04), K(50.07, 1.16), K(51.31, 1.06), K(53.62, 1.24), K(54.55, 1.06), K(55.41, 1.18),
       K(56.26, 1.04), K(56.26, 1.12, "push"), K(63.23, 1.22), K(64.47, 1.06), K(68.61, 1.04), K(68.61, 1.12, "push")]
T = {k: tm(v) for k, v in dict(
    hk=0.80, hX=3.10, hOk=4.50, hOut=6.10,
    s1=7.28, s2=8.56, s3=10.16, think=14.40, sOut=18.00,
    night=19.79, sleep=22.25, look=24.77, see=26.40, crash=30.25, minus=32.07, crashOut=33.25,
    mz=36.38, mzX=38.69, mzOut=40.55, inout=41.00, inP=41.90, outP=42.76, ioOut=44.45, stop=45.58, lot=46.41, stopOut=48.60,
    day=50.07, ok=53.62, plus=55.41, dayOut=56.20,
    tg=56.26, gt=59.13, inf=61.31, plus2=63.23, sig=65.80, tap=69.28).items()}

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

.cap{{top:1390px}}
.cap.hi{{top:1390px}}
#hk{{left:50%;top:150px;width:760px;height:330px;margin-left:-380px;opacity:0}}
#hk .q{{position:absolute;left:30px;top:24px;font:800 44px "Golos KZ";color:#fff}}
#hk .q b{{color:#ff6b6f}}
.hr{{position:absolute;left:30px;right:30px;height:100px;display:flex;align-items:center;gap:22px;opacity:0;font:800 50px "Golos KZ";color:#fff;padding:0 20px;border-radius:20px;background:#1a2236}}
.hr .ic{{width:66px;height:66px;border-radius:16px;display:flex;align-items:center;justify-content:center;flex:none}}
.hr .ic svg{{width:44px;height:44px;fill:none;stroke:#fff;stroke-width:4;stroke-linecap:round;stroke-linejoin:round}}
#h1{{top:100px}} #h1 .ic{{background:#e5484d}} #h1 span{{text-decoration:line-through;text-decoration-color:#ff5a5f;text-decoration-thickness:6px}}
#h2{{top:212px;border:3px solid #17b26a}} #h2 .ic{{background:#17b26a}}
#tr{{position:absolute;left:50%;top:160px;width:740px;height:220px;margin-left:-370px;opacity:0;display:flex;gap:18px;justify-content:center;align-items:center}}
.td{{width:210px;height:160px;border-radius:24px;background:#0f3a26;border:3px solid #3DFF8C;opacity:0;text-align:center;padding-top:14px}}
.td b{{display:block;font:700 70px/1 "Oswald KZ";color:#3DFF8C}}
.td span{{font:800 34px "Golos KZ";color:#fff}}
#th{{position:absolute;left:50%;top:400px;margin-left:-330px;width:660px;opacity:0;text-align:center;background:#fff;color:#1b2338;font:800 46px "Golos KZ";padding:22px 0;border-radius:40px;
  box-shadow:0 14px 30px rgba(0,0,0,.4)}}
#th:after{{content:"";position:absolute;left:50%;bottom:-24px;margin-left:-20px;border-left:20px solid transparent;border-right:20px solid transparent;border-top:26px solid #fff}}
#nt{{left:50%;top:150px;width:700px;height:380px;margin-left:-350px;opacity:0;background:linear-gradient(180deg,#0b1230,#121a40)}}
#nt .moon{{position:absolute;left:40px;top:40px;width:120px;height:120px;border-radius:50%;box-shadow:-26px 14px 0 0 #FFD23F;transform:rotate(-20deg)}}
#nt .tx{{position:absolute;left:190px;top:56px;width:340px;font:800 50px "Golos KZ";color:#fff}}
#nt .zz{{position:absolute;right:40px;top:40px;font:700 56px "Oswald KZ";color:#9fb3d1;opacity:0}}
#nt .dep{{position:absolute;left:40px;right:40px;bottom:40px;height:120px;border-radius:22px;background:#1a2236;display:flex;align-items:center;justify-content:space-between;padding:0 30px}}
#nt .dep span{{font:800 40px "Golos KZ";color:#9fb3d1}}
#nt .dep b{{font:700 84px "Oswald KZ";color:#3DFF8C}}
#io{{left:50%;top:150px;width:720px;height:340px;margin-left:-360px;opacity:0}}
#io svg{{position:absolute;left:30px;top:30px;width:660px;height:280px;overflow:visible}}
#io .ln{{fill:none;stroke:#e9eef8;stroke-width:6;stroke-linecap:round;stroke-linejoin:round}}
.mk{{position:absolute;opacity:0;font:800 38px "Golos KZ";color:#fff;padding:10px 18px;border-radius:14px;white-space:nowrap}}
#mi{{left:90px;top:250px;background:#17b26a}} #mo{{left:440px;top:40px;background:#2AABEE}}
#st{{top:190px}}
#mz{{top:190px}}
#dy{{top:190px}}

</style>
</head>
<body>
<div id="root" data-composition-id="main" data-start="0" data-duration="{DUR}" data-width="1080" data-height="1920">
  <div id="cam"><video id="src" class="clip" src="assets/edit.mp4" data-start="0" data-duration="{DUR}" data-track-index="0" data-has-audio="true"></video></div>
  <div class="layer clip" id="fx" data-start="0" data-duration="{DUR}" data-track-index="1"><div id="vig"></div><div id="flash"></div><div id="white"></div></div>
  <div class="layer clip" id="gfx" data-start="0" data-duration="{DUR}" data-track-index="2">
    <div class="panel" id="hk"><div class="q">ТРЕЙДИНГТЕ <b>ЕҢ ҚИЫН</b>:</div>
      <div class="hr" id="h1"><div class="ic"><svg viewBox="0 0 24 24"><path d="M6 6l12 12M18 6L6 18"/></svg></div><span>ГРАФИКТІ ТҮСІНУ</span></div>
      <div class="hr" id="h2"><div class="ic"><svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7"/></svg></div>ӨЗІҢДІ ТОҚТАТА БІЛУ</div></div>
    <div id="tr"><div class="td" id="d1"><b>1</b><span>+ ПАЙДА</span></div><div class="td" id="d2"><b>2</b><span>+ ПАЙДА</span></div><div class="td" id="d3"><b>3</b><span>+ ПАЙДА</span></div></div>
    <div id="th">КӨП СДЕЛКА = КӨП АҚША?</div>
    <div class="panel" id="nt"><div class="moon"></div><div class="tx">СДЕЛКА ТҮНГЕ ҚАЛДЫ</div><div class="zz" id="zz">z z z</div>
      <div class="dep"><span>ДЕПОЗИТ</span><b id="dep">$1 000</b></div></div>
    <div class="panel" id="io"><svg viewBox="0 0 660 280"><path class="ln" d="M0 240 L60 220 L110 250 L170 200 L230 210 L300 150 L350 165 L420 90 L470 100 L540 40 L600 60 L660 30"/></svg>
      <div class="mk" id="mi">● КІРУ</div><div class="mk" id="mo">● ШЫҒУ</div></div>
    <div class="chip" id="mz">КӨП СДЕЛКА&nbsp;<b id="mzb">= КӨП ПАЙДА?</b></div>
    <div class="chip" id="st"><b style="color:#ff6b6f">STOP</b>&nbsp;· ӨЗІҢДІ ҰСТА</div>
    <div class="chip" id="dy">1 КҮН ДЕМАЛУ =&nbsp;<b id="dyb">ЗИЯНЫ ЖОҚ</b></div>
    <div class="tg" id="tg1"><div class="row"><div class="av"></div><div><div class="nm">Жаудір</div><div class="sb"><svg viewBox="0 0 64 64"><circle cx="32" cy="32" r="32" fill="#2AABEE"/><path d="M14 31.5l31-12.4c1.5-.6 2.8.4 2.3 2.6l-5.3 25c-.4 1.8-1.5 2.2-3 1.4l-8.2-6-4 3.8c-.4.4-.8.8-1.7.8l.6-8.4 15.2-13.8c.7-.6-.1-.9-1-.3L21.1 37.6l-8.1-2.5c-1.8-.6-1.8-1.8.4-2.6z" fill="#fff"/></svg>Telegram канал</div></div></div><div class="tags"><span class="f">ТЕГІН</span><span class="">АЛТЫН</span><span class="">АҚПАРАТ</span><span class="">КҮНДЕЛІКТІ СИГНАЛ</span></div><div class="bt">КАНАЛҒА ЖАЗЫЛУ<div class="rip"></div></div></div>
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

pop("#hk", T.hk);
row("#h1", T.hk + 0.25); row("#h2", T.hOk);
tl.fromTo("#h1", {{ opacity: 1 }}, {{ opacity: 0.6, duration: 0.2, immediateRender: false }}, T.hX + 0.5);
tl.fromTo("#h2", {{ scale: 1 }}, {{ scale: 1.05, duration: 0.15, yoyo: true, repeat: 1, immediateRender: false }}, T.hOk + 0.3);
out("#hk", T.hOut);
tl.set("#tr", {{ opacity: 1 }}, T.s1 - 0.05);
[T.s1, T.s2, T.s3].forEach((t, i) => tl.fromTo("#d" + (i + 1), {{ opacity: 0, y: 40, scale: 0.7 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.22, ease: "back.out(2.4)" }}, t));
pop("#th", T.think, {{ opacity: 0, scale: 0.6, y: 0 }});
tl.to(["#tr", "#th"], {{ opacity: 0, y: -30, duration: 0.2 }}, T.sOut);
pop("#nt", T.night);
tl.fromTo("#zz", {{ opacity: 0, x: 0 }}, {{ opacity: 1, x: 30, duration: 0.6, yoyo: true, repeat: 3, immediateRender: false }}, T.sleep);
tl.fromTo("#nt .dep", {{ x: -12 }}, {{ x: 12, duration: 0.05, yoyo: true, repeat: 7, immediateRender: false }}, T.see);
tl.fromTo("#nt .moon", {{ scale: 1 }}, {{ scale: 1.15, duration: 0.2, yoyo: true, repeat: 1, immediateRender: false }}, T.look);
count("dep", 1000, 0, T.crash, 1.0, v => "$" + Math.round(v));
tl.to("#dep", {{ color: "#ff5a5f", duration: 0.1 }}, T.crash);
tl.fromTo("#flash", {{ opacity: 0 }}, {{ opacity: 0.6, duration: 0.05 }}, T.minus);
tl.to("#flash", {{ opacity: 0, duration: 0.4 }}, T.minus + 0.06);
out("#nt", T.crashOut);
pop("#mz", T.mz);
tl.set("#mzb", {{ textContent: "≠ ПАЙДА ✗", color: "#ff6b6f" }}, T.mzX);
tl.fromTo("#mz", {{ x: -10 }}, {{ x: 10, duration: 0.05, yoyo: true, repeat: 5, immediateRender: false }}, T.mzX);
out("#mz", T.mzOut);
pop("#io", T.inout);
tl.fromTo("#mi", {{ opacity: 0, scale: 0.5 }}, {{ opacity: 1, scale: 1, duration: 0.2, ease: "back.out(3)" }}, T.inP);
tl.fromTo("#mo", {{ opacity: 0, scale: 0.5 }}, {{ opacity: 1, scale: 1, duration: 0.2, ease: "back.out(3)" }}, T.outP);
out("#io", T.ioOut);
pop("#st", T.stop);
tl.fromTo("#st", {{ x: -10 }}, {{ x: 10, duration: 0.05, yoyo: true, repeat: 5, immediateRender: false }}, T.lot);
out("#st", T.stopOut);
pop("#dy", T.day);
tl.fromTo("#dyb", {{ scale: 1 }}, {{ scale: 1.15, duration: 0.14, yoyo: true, repeat: 1, immediateRender: false }}, T.ok);
tl.set("#dyb", {{ textContent: "ПАЙДАЛЫ ✓" }}, T.plus);
tl.fromTo("#dyb", {{ scale: 1 }}, {{ scale: 1.15, duration: 0.14, yoyo: true, repeat: 1, immediateRender: false }}, T.plus);
out("#dy", T.dayOut);
pop("#tg1", T.tg, {{ opacity: 0, y: -80, scale: 0.9 }});
[[2, T.gt], [3, T.inf], [4, T.sig]].forEach(([n, t]) => tl.fromTo("#tg1 .tags span:nth-child(" + n + ")", {{ opacity: 0, scale: 0.4 }}, {{ opacity: 1, scale: 1, duration: 0.2, ease: "back.out(3)" }}, t));
tl.fromTo("#tg1 .tags span:nth-child(1)", {{ scale: 1 }}, {{ scale: 1.2, duration: 0.14, yoyo: true, repeat: 1, immediateRender: false }}, T.plus2);
tl.fromTo("#tg1 .bt", {{ scale: 1 }}, {{ scale: 1.05, duration: 0.3, yoyo: true, repeat: 3, ease: "sine.inOut", immediateRender: false }}, T.plus2 + 0.5);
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
