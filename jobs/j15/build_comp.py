#!/usr/bin/env python3
"""HyperFrames composition for j15 («авторлық стратегиямды тегін беремін»).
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
    (26.57, 27.50, "ҚАРАСАҢЫЗДАР, МІНЕ БІЗДЕ", None),
    (27.50, 28.48, "*НӘТИЖЕ*, ЯҒНИ", Y),
    (28.74, 29.73, "ОБЩИЙ *168 ДОЛЛАР*", G),
    (29.73, 30.56, "АЛЫП КЕЛГЕН БОЛАТЫН", None),
    (2.64, 3.33, "МЕН СІЗДЕРГЕ ҚАЗІР", None),
    (3.33, 4.30, "НӘРСЕНІ КӨРСЕТЕЙІН ДЕП", None),
    (4.30, 5.44, "*МАҢЫЗДЫ*, ҚАРАП ЖІБЕРІҢІЗДЕРШІ", Y),
    (6.02, 7.04, "БІЗДЕ ҚАРАП ОТЫРҒАНДАРЫҢЫЗДАЙ", None),
    (7.04, 7.86, "*4-НШІ ДЕКАБРЬ*", Y),
    (7.86, 9.34, "БІЗДЕ СИГНАЛ БЕРІЛГЕН БОЛАТЫН", None),
    (9.34, 10.20, "*VIP* КАНАЛ БОЙЫНША", Y),
    (10.60, 11.28, "КӨРІП ТҰРҒАНДАРЫҢЫЗДАЙ", None),
    (11.28, 12.64, "БАРЛЫҚ *TAKE PROFIT* БЕРІЛДІ", G),
    (12.64, 13.74, "СИГНАЛДАР БЕРІЛДІ", None),
    (14.08, 15.38, "БІЗДЕ АЛҒАШҚЫ", None),
    (15.38, 16.34, "*TAKE PROFIT* ОРЫНДАЛДЫ", G),
    (16.34, 17.28, "КӨРІП ТҰРСЫЗДАР", None),
    (17.86, 18.47, "МІНЕ *2-НШІ*", Y),
    (18.77, 20.00, "БІЗДЕГІ БЕРІЛГЕН TAKE PROFIT", None),
    (20.00, 21.29, "БОЙЫНША ТОЖЕ *ОРЫНДАЛДЫ*", G),
    (21.80, 22.52, "МІНЕ КӨРІП ТҰРСЫЗДАР ҒОЙ", None),
    (22.63, 23.45, "*3-НШІ* БЕРІЛГЕН", Y),
    (23.45, 24.39, "СИГНАЛДА БОЙЫНША ДА", None),
    (24.39, 26.02, "*TAKE PROFIT* ОРЫНДАЛЫП ТҰР", G),
    (31.66, 32.80, "ЖӘНЕ БІЗДЕ КЕШЕ БІЛЕСІЗДЕР", None),
    (32.80, 33.85, "*МАҢЫЗДЫ ЖАҢАЛЫҚ*", Y),
    (33.85, 34.52, "*NFP*-ҒА БАЙЛАНЫСТЫ", Y),
    (34.52, 36.10, "СОЛ КЕЗДЕ ЯҒНИ БІЗДІҢ", None),
    (36.42, 37.35, "*ДЕГЕНІМІЗ* БОЛЫП, ЯҒНИ", G),
    (37.35, 38.45, "БАҒА *ЖОҒАРЫ ҚАРАЙ ҰШТЫ*", G),
    (39.50, 40.66, "ЖӘНЕ БІЗДЕ БҰЛ ЖЕРДЕ", None),
    (40.66, 41.98, "*ҮЛКЕН КӨЛЕМДЕ ПАЙДА*", G),
    (41.98, 42.26, "*ПИПС* ҰСТАДЫҚ", Y),
    (42.48, 43.05, "ДЕСЕМ БОЛАДЫ", None),
    (43.98, 45.02, "ЖӘНЕ БҰЛ ЖЕРДЕ ЖАЛҒЫЗ", None),
    (45.02, 45.67, "МЕН ҒАНА ЕМЕС", None),
    (46.40, 46.81, "БІЗДІҢ", None),
    (47.14, 48.34, "ЯҒНИ ОСЫ *VIP* КАНАЛДА", Y),
    (48.34, 49.30, "ОТЫРҒАН ҚАНШАМА", None),
    (49.30, 50.79, "*ОҚУШЫЛАР* БІРГЕ ПАЙДАҒА", G),
    (51.03, 52.17, "ШЫҚТЫҚ ДЕСЕМ БОЛАДЫ", None),
    (52.76, 53.98, "ЖАЛПЫ АЛДАҒЫ УАҚЫТТА", None),
    (53.98, 54.34, "СІЗДЕРГЕ ДЕ ОСЫНДАЙ", None),
    (54.34, 55.69, "*СИГНАЛДАР* КЕРЕК БОЛЫП ЖАТСА", G),
    (56.10, 56.85, "МЕНІҢ *VIP* КАНАЛЫМА", Y),
    (56.85, 57.47, "ТІРКЕЛІП АЛЫҢЫЗДАР", None),
    (57.65, 58.12, "БІЗДЕ ТІРКЕЛУ", None),
    (58.30, 58.63, "*БАРЛЫҒЫ ТЕГІН*", Y),
    (59.22, 60.66, "БАРЛЫҒЫН ЯҒНИ КАНАЛДА", None),
    (60.66, 61.41, "*ТОЛЫҒЫМЕН* ҮЙРЕТЕТІН", G),
    (61.73, 61.95, "БОЛАМЫЗ", None),
    (62.44, 63.36, "КАНАЛДА СІЗДЕРДІ КҮТЕТІН БОЛАМЫН", None),
]
HI = [(5.9, 47.0), (26.4, 31.0)]

_SCR = (540, 760)
def KS(t, s, kind="snap"):
    return (t, s, _SCR[0], _SCR[1], kind)

CAM = [KS(26.49, 1.0), KS(26.49, 1.08, "push"), KS(28.74, 1.14), K(2.60, 1.04), K(2.60, 1.1, "push"), K(4.30, 1.2),
       KS(5.94, 1.0), KS(5.94, 1.06, "push"), KS(10.60, 1.0), KS(10.60, 1.06, "push"), KS(14.08, 1.0), KS(14.08, 1.06, "push"),
       KS(17.86, 1.0), KS(17.86, 1.06, "push"), KS(21.80, 1.0), KS(21.80, 1.06, "push"), KS(31.58, 1.0), KS(31.58, 1.06, "push"),
       KS(36.42, 1.0), KS(36.42, 1.06, "push"), KS(39.50, 1.0), KS(39.50, 1.06, "push"), KS(43.98, 1.0), KS(43.98, 1.06, "push"),
       K(47.14, 1.04), K(49.30, 1.16), K(51.03, 1.04), K(52.76, 1.04), K(54.34, 1.16), K(56.10, 1.04), K(56.10, 1.1, "push"),
       K(58.30, 1.24), K(59.22, 1.04), K(59.22, 1.1, "push")]
T = {k: tm(v) for k, v in dict(
    pnl=28.74, pnlOut=30.50, dec=7.04, vip=9.34, decOut=10.30,
    tp1=15.38, tp2=20.30, tp3=24.39, tpOut=26.00,
    nfp=33.85, up=37.35, upOut=38.45, pip=41.98, pipOut=43.05,
    stu=48.34, stuOut=50.79, sig=54.34, sigOut=55.69,
    tg=56.10, free=58.30, tap=60.66).items()}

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

.cap{{top:1380px}}
.cap.hi{{top:1380px}}
.cap.hi .w{{background:rgba(8,11,18,.74);border-radius:14px;padding:2px 14px 6px;margin:0 .06em}}
#pnl{{position:absolute;left:50%;top:150px;margin-left:-330px;width:660px;text-align:center;opacity:0;padding:20px 0 26px;border-radius:34px;
  background:rgba(6,30,18,.9);border:3px solid #3DFF8C;box-shadow:0 0 60px rgba(61,255,140,.45)}}
#pnl .l{{font:800 40px "Golos KZ";color:#bff5d4;letter-spacing:.1em}}
#pnl .n{{font:700 150px/1 "Oswald KZ";color:#3DFF8C;text-shadow:0 0 40px rgba(61,255,140,.6)}}
#dc{{position:absolute;left:50%;top:150px;margin-left:-330px;width:660px;height:160px;opacity:0;display:flex;align-items:center;gap:26px;padding:0 30px;
  background:rgba(9,13,22,.9);border-radius:30px;border:2px solid rgba(255,255,255,.14)}}
#dc .pg{{width:110px;height:120px;border-radius:16px;background:#fff;overflow:hidden;text-align:center;flex:none}}
#dc .pg .t{{height:34px;background:#e5484d;font:800 20px/34px "Golos KZ";color:#fff}}
#dc .pg .n{{font:700 70px/1.2 "Oswald KZ";color:#111}}
#dc .tx{{font:800 50px "Golos KZ";color:#fff}}
#dc .vip{{margin-left:auto;background:#FFD23F;color:#111;font:700 56px "Oswald KZ";padding:4px 22px;border-radius:16px;opacity:0}}
#tp{{position:absolute;left:50%;top:140px;margin-left:-340px;width:680px;height:130px;opacity:0;display:flex;gap:16px;justify-content:center}}
.tpb{{width:210px;height:120px;border-radius:24px;background:rgba(9,13,22,.9);border:3px solid rgba(255,255,255,.2);text-align:center;opacity:.35}}
.tpb b{{display:block;font:700 58px/1.3 "Oswald KZ";color:#9fb3d1}}
.tpb span{{font:800 30px "Golos KZ";color:#9fb3d1}}
.tpb.on{{opacity:1;border-color:#3DFF8C;background:rgba(6,30,18,.92)}} .tpb.on b, .tpb.on span{{color:#3DFF8C}}
#nf{{position:absolute;left:50%;top:150px;margin-left:-330px;width:660px;height:170px;opacity:0;display:flex;align-items:center;gap:26px;padding:0 30px;
  background:rgba(9,13,22,.9);border-radius:30px;border:2px solid rgba(255,210,63,.5)}}
#nf .t{{font:700 90px "Oswald KZ";color:#FFD23F}}
#nf .s{{font:800 38px/1.15 "Golos KZ";color:#fff}}
#nf .ar{{margin-left:auto;width:110px;height:110px;opacity:0}}
#nf .ar svg{{width:110px;height:110px;fill:none;stroke:#3DFF8C;stroke-width:12;stroke-linecap:round;stroke-linejoin:round;filter:drop-shadow(0 0 14px rgba(61,255,140,.7))}}
#pp{{top:180px}}
#st{{top:160px}}
#st .ppl{{display:flex;gap:8px;margin-right:10px}}
#st .ppl i{{width:34px;height:34px;border-radius:50%;background:#3DFF8C;display:block}}
#sg{{top:180px}}

</style>
</head>
<body>
<div id="root" data-composition-id="main" data-start="0" data-duration="{DUR}" data-width="1080" data-height="1920">
  <div id="cam"><video id="src" class="clip" src="assets/edit.mp4" data-start="0" data-duration="{DUR}" data-track-index="0" data-has-audio="true"></video></div>
  <div class="layer clip" id="fx" data-start="0" data-duration="{DUR}" data-track-index="1"><div id="vig"></div><div id="flash"></div><div id="white"></div></div>
  <div class="layer clip" id="gfx" data-start="0" data-duration="{DUR}" data-track-index="2">
    <div id="pnl"><div class="l">ОБЩИЙ НӘТИЖЕ</div><div class="n">+$<span id="pn">0</span></div></div>
    <div id="dc"><div class="pg"><div class="t">ДЕКАБРЬ</div><div class="n">4</div></div><div class="tx">СИГНАЛ</div><div class="vip">VIP</div></div>
    <div id="tp"><div class="tpb" id="b1"><b>TP 1</b><span>✓ ОРЫНДАЛДЫ</span></div><div class="tpb" id="b2"><b>TP 2</b><span>✓ ОРЫНДАЛДЫ</span></div><div class="tpb" id="b3"><b>TP 3</b><span>✓ ОРЫНДАЛДЫ</span></div></div>
    <div id="nf"><div class="t">NFP</div><div class="s">МАҢЫЗДЫ<br>ЖАҢАЛЫҚ</div><div class="ar"><svg viewBox="0 0 110 110"><path d="M14 96 L96 14 M46 14 H96 V64"/></svg></div></div>
    <div class="chip" id="pp">ҮЛКЕН КӨЛЕМДЕ&nbsp;<b>ПИПС ✓</b></div>
    <div class="chip" id="st"><span class="ppl"><i></i><i></i><i></i><i></i></span>ОҚУШЫЛАР&nbsp;<b style="color:#3DFF8C">+ ПАЙДА</b></div>
    <div class="chip" id="sg">ОСЫНДАЙ&nbsp;<b>СИГНАЛДАР</b>&nbsp;КЕРЕК ПЕ?</div>
    <div class="tg" id="tg1"><div class="row"><div class="av"></div><div><div class="nm">Жаудір</div><div class="sb"><svg viewBox="0 0 64 64"><circle cx="32" cy="32" r="32" fill="#2AABEE"/><path d="M14 31.5l31-12.4c1.5-.6 2.8.4 2.3 2.6l-5.3 25c-.4 1.8-1.5 2.2-3 1.4l-8.2-6-4 3.8c-.4.4-.8.8-1.7.8l.6-8.4 15.2-13.8c.7-.6-.1-.9-1-.3L21.1 37.6l-8.1-2.5c-1.8-.6-1.8-1.8.4-2.6z" fill="#fff"/></svg>Telegram канал</div></div></div><div class="tags"><span class="f">ТІРКЕЛУ ТЕГІН</span><span class="">VIP КАНАЛ</span><span class="">СИГНАЛ</span></div><div class="bt">КАНАЛҒА ТІРКЕЛУ<div class="rip"></div></div></div>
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

pop("#pnl", T.pnl - 0.15, {{ opacity: 0, scale: 0.6, y: 0 }});
count("pn", 0, 168, T.pnl, 0.9, v => Math.round(v));
out("#pnl", T.pnlOut);
pop("#dc", T.dec);
tl.fromTo("#dc .vip", {{ opacity: 0, scale: 2 }}, {{ opacity: 1, scale: 1, duration: 0.16, ease: "power4.in" }}, T.vip);
out("#dc", T.decOut);
tl.fromTo("#tp", {{ opacity: 0, y: -30 }}, {{ opacity: 1, y: 0, duration: 0.25 }}, T.tp1 - 0.3);
[T.tp1, T.tp2, T.tp3].forEach((t, i) => {{
  tl.set("#b" + (i + 1), {{ className: "tpb on" }}, t);
  tl.fromTo("#b" + (i + 1), {{ scale: 1 }}, {{ scale: 1.12, duration: 0.14, yoyo: true, repeat: 1, immediateRender: false }}, t);
}});
out("#tp", T.tpOut);
pop("#nf", T.nfp);
tl.fromTo("#nf .ar", {{ opacity: 0, x: -30, y: 30 }}, {{ opacity: 1, x: 0, y: 0, duration: 0.25, ease: "back.out(2)" }}, T.up);
out("#nf", T.upOut);
pop("#pp", T.pip); out("#pp", T.pipOut);
pop("#st", T.stu);
tl.fromTo("#st .ppl i", {{ scale: 0 }}, {{ scale: 1, duration: 0.15, stagger: 0.12, ease: "back.out(3)", immediateRender: false }}, T.stu + 0.1);
out("#st", T.stuOut);
pop("#sg", T.sig); out("#sg", T.sigOut);
pop("#tg1", T.tg, {{ opacity: 0, y: -80, scale: 0.9 }});
tl.fromTo("#tg1 .tags span:nth-child(1)", {{ scale: 1 }}, {{ scale: 1.2, duration: 0.14, yoyo: true, repeat: 1, immediateRender: false }}, T.free);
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
