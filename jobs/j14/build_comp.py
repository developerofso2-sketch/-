#!/usr/bin/env python3
"""HyperFrames composition for j14 («авторлық стратегиямды тегін беремін»).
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
    (0.90, 1.98, "ДОСТАР, БІЛЕСІЗДЕР", None),
    (1.98, 2.54, "БІЗДЕ КЕШЕ", None),
    (2.54, 3.54, "*4-НШІ ДЕКАБРЬ* КҮНІ", Y),
    (3.54, 4.64, "ЯҒНИ РЫНОКТА ӨТЕ", None),
    (4.64, 5.36, "*ҮЛКЕН МАҢЫЗДЫ*", Y),
    (5.36, 5.94, "ЖАҢАЛЫҚ ШЫҚТЫ", None),
    (5.94, 7.30, "ЯҒНИ *NFP*-ҒА БАЙЛАНЫСТЫ", Y),
    (7.70, 8.34, "СОЛ СЕБЕПТІ", None),
    (8.34, 9.26, "РЫНОК *ЖАҚСЫ*", G),
    (9.26, 10.45, "*КӨТЕРІЛІП* БЕРГЕН БОЛАТЫН", G),
    (11.00, 12.26, "НЕГІЗІ АЙТАЙЫН ДЕГЕНІМ", None),
    (12.60, 13.58, "КЕЙБІР АДАМДАР БОЛАДЫ", None),
    (13.58, 15.04, "МЫСАЛЫ *КҮНДЕЛІКТІ* ТРЕЙД ЖАСАП", Y),
    (15.04, 16.58, "ЯҒНИ КҮНДЕЛІКТІ *ТАБЫСЫН*", G),
    (16.58, 16.94, "ТАУЫП ОТЫРАДЫ", None),
    (17.22, 18.00, "АЛ ЕНДІ КЕЛЕСІ", None),
    (18.00, 18.70, "*1 КІСІ* БОЛАДЫ", Y),
    (18.82, 19.78, "ОЛ АДАМ ЯҒНИ МЫСАЛЫ", None),
    (21.44, 22.43, "ЕНДІ *ЕКІ-ҮШ*", Y),
    (22.43, 23.27, "КҮНДЕ 1 МАҢЫЗДЫ", None),
    (23.27, 24.16, "*ЖАҢАЛЫҚ* ШЫҒАДЫ ҒОЙ", Y),
    (24.16, 25.62, "СОЛ КЕЗДЕ ЯҒНИ РЫНОККА КІРЕДІ", None),
    (25.62, 26.61, "ЖАҢАЛЫҚ ШЫҚҚАН КЕЗДЕ", None),
    (26.61, 27.37, "РЫНОККА КІРЕДІ", None),
    (27.74, 28.84, "СОЛАЙЫНАН АРЫ ҚАРАЙ ОЛ", None),
    (28.84, 29.98, "ӨЗ *ПАЙДАСЫН* АЛЫП ОТЫРАДЫ", G),
    (30.38, 31.50, "*ЕКІ ТҮРЛІ* НЕГІЗІ", Y),
    (32.00, 33.59, "СОЛ ҮШІН АЙТАЙЫН ДЕГЕНІМ", None),
    (33.59, 34.45, "ЖАЛПЫ БҰЛ ЕКЕУІ", None),
    (34.45, 35.10, "*ЖАМАН ЕМЕС*", G),
    (35.42, 36.12, "ЖАЛПЫ ӨЗІҢІЗГЕ", None),
    (36.12, 36.56, "*ҚАЙСЫСЫ ЖАҚЫН*", Y),
    (36.56, 37.97, "ӨЗІҢІЗ ҚАЙСЫСЫМЕН", None),
    (37.97, 39.47, "ЖАҚСЫ ЖҰМЫС ІСТЕЙТІНІҢІЗ КЕЛЕДІ", None),
    (39.47, 40.65, "СОНЫ АЛДЫН АЛА БІЛІП АЛҒАНЫҢЫЗ", None),
    (40.65, 41.00, "*ДҰРЫС*", G),
    (41.23, 42.34, "АРЫ ҚАРАЙ УЖЕ СОЛ БОЙЫНША", None),
    (42.34, 43.48, "ӨЗ *СДЕЛКАЛАРЫҢЫЗДЫ* АШЫП", Y),
    (43.60, 45.25, "САУДАЛАРЫҢЫЗДЫ ЖАСАЙ БЕРЕТІН БОЛАСЫЗДАР", None),
    (45.64, 46.27, "МЫСАЛЫ МАҒАН", None),
    (46.27, 47.12, "*ЕКЕУІ ДЕ* ЖАҚСЫ КЕЛЕДІ", G),
    (47.12, 48.84, "СЕБЕБІ ЕКЕУІН ДЕ ЖАҚСЫ ҰСТАЙМЫН", None),
    (49.24, 50.02, "КЕШЕ БІЗДЕ ЖАҚСЫ", None),
    (50.02, 50.77, "*ЖАҢАЛЫҚ* ШЫҚТЫ ҒОЙ", Y),
    (51.02, 52.12, "СОЛ КЕЗДЕ НОРМАЛЬНО ЖАҚСЫ", None),
    (52.12, 52.72, "*ПАЙДАҒА* ШЫҚҚАН", G),
    (52.72, 54.08, "БОЛАТЫНБЫЗ ОҚУШЫЛАРМЕН БІРГЕ", None),
    (54.69, 55.85, "ЖӘНЕ ДЕ ӘРИНЕ ОЛ", None),
    (55.85, 56.85, "*КҮНДЕЛІКТІ* ӨЗІМНІҢ", Y),
    (56.85, 58.31, "ТРЕЙДИНГІМДІ ЯҒНИ ЖАСАП", None),
    (58.67, 60.00, "ЯҒНИ СДЕЛКАМДЫ АШЫП", None),
    (60.39, 61.13, "КҮНДЕЛІКТІ САУДАМДЫ", None),
    (61.13, 61.92, "ЖАСАП ОТЫРАМЫН", None),
    (62.31, 63.15, "БҰЛ ДА МЕН ҮШІН *ЫҢҒАЙЛЫ*", G),
    (63.48, 64.30, "ӨЗІМЕ", None),
    (64.92, 66.64, "СОЛ ҮШІН СІЗДЕРГЕ АЙТАЙЫН ДЕГЕНІМ", None),
    (67.02, 67.94, "ЕГЕР СІЗ", None),
    (67.94, 69.05, "*НОВИЧОК* БОЛСАҢЫЗ ЖАЛПЫ", R),
    (69.38, 70.39, "ЖАҢАЛЫҚ ШЫҚҚАН КҮНІ", None),
    (70.39, 71.44, "РЫНОККА *КІРІП КЕРЕК ЕМЕС*", R),
    (71.44, 72.44, "СЕБЕБІ РЫНОКТА ҚАТТЫ", None),
    (72.44, 73.00, "*ВОЛАТИЛЬНОСТЬ*", R),
    (73.00, 73.78, "ЖОҒАРЫ БОЛАДЫ", None),
    (74.12, 75.17, "ҚАТТЫ *МАНИПУЛЯЦИЯ*", R),
    (75.17, 75.91, "БОЛУЫ МҮМКІН", None),
    (75.91, 76.89, "БАҒА *ТЕЗ ҚҰЛАУЫ* МҮМКІН", R),
    (76.89, 77.81, "НЕМЕСЕ *ИМПУЛЬСПЕН*", Y),
    (77.81, 78.70, "ҚАТТЫ *ҰШУЫ* МҮМКІН", G),
    (79.13, 80.44, "СОЛ СЕБЕПТІ МЕН *КЕҢЕС*", Y),
    (80.44, 81.47, "БЕРЕМІН СІЗДЕРГЕ НОВИЧОК", None),
    (81.47, 82.57, "БОЛСАҢЫЗДАР РЫНОККА *КІРМЕУГЕ*", R),
    (83.16, 84.34, "ЖАЛПЫ МЕНІҢ ӨЗІМНІҢ", None),
    (84.34, 85.39, "*TELEGRAM* КАНАЛЫМ БАР", B),
    (85.39, 86.56, "ОСЫ ТРЕЙДИНГКЕ ҚАТЫСТЫ", None),
    (86.56, 87.52, "*АЛТЫНҒА* ҚАТЫСТЫ", Y),
    (87.94, 89.34, "СОЛ ЖАҚТА БІЗ БАРЛЫҒЫН ҮЙРЕТЕТІН БОЛАМЫЗ", None),
    (89.34, 90.72, "ӘРИНЕ *ТЕГІН* ТҮРДЕ", Y),
    (90.98, 91.92, "МЕНІҢ КАНАЛЫМА *ТІРКЕЛІП*", Y),
    (91.92, 92.53, "ЖАЗЫЛЫП АЛЫҢЫЗДАР", None),
    (92.53, 93.80, "СОЛ ЖАҚТА СІЗДЕРДІ КҮТЕТІН БОЛАМЫН", None),
]
HI = []
CAM = [K(0.90, 1.06), K(2.54, 1.18), K(3.54, 1.06), K(4.64, 1.2), K(5.94, 1.08), K(7.70, 1.0), K(7.70, 1.08, "push"),
       K(11.00, 1.04), K(13.58, 1.14), K(15.04, 1.06), K(17.22, 1.04), K(18.00, 1.18), K(18.82, 1.06), K(21.44, 1.16),
       K(23.27, 1.06), K(24.16, 1.04), K(24.16, 1.1, "push"), K(28.84, 1.2), K(30.38, 1.06), K(32.00, 1.04),
       K(34.45, 1.22), K(35.42, 1.06), K(36.12, 1.16), K(36.56, 1.04), K(39.47, 1.08), K(40.65, 1.24), K(41.23, 1.06),
       K(42.34, 1.16), K(43.60, 1.04), K(45.64, 1.06), K(46.27, 1.18), K(47.12, 1.06), K(49.24, 1.04), K(50.02, 1.14),
       K(52.12, 1.22), K(52.72, 1.06), K(54.69, 1.04), K(54.69, 1.1, "push"), K(62.31, 1.18), K(63.48, 1.06),
       K(64.92, 1.04), K(67.94, 1.22), K(69.38, 1.06), K(70.39, 1.2), K(71.44, 1.06), K(72.44, 1.18), K(74.12, 1.06),
       K(75.91, 1.2), K(76.89, 1.08), K(77.81, 1.2), K(79.13, 1.06), K(81.47, 1.2), K(83.16, 1.04), K(83.16, 1.12, "push")]
T = {k: tm(v) for k, v in dict(
    dt=2.54, nfp=5.94, up=8.34, upOut=10.45,
    tA=13.58, tB=18.00, tB2=21.44, tBin=24.98, tBin2=26.61, tOut=27.37, prof=28.84, prOut=30.00, two=30.38, ok=34.45, twoOut=35.10,
    pick=36.12, pick2=38.37, pickOk=40.65, pickOut=41.10, sd=42.34, sdOut=45.25, both=46.27, bothOut=48.84, news=50.02, prof2=52.12, newsOut=54.08,
    daily=55.85, dailyOut=61.92, easy=62.31, easyOut=64.30, say=64.92,
    warn=67.94, w0=72.44, w1=74.12, w2=75.91, w3=77.81, wOut=78.70, adv=79.13, noIn=81.47, advOut=82.57,
    tg=84.34, gold=86.56, free=89.34, tap=90.98).items()}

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

.cap{{top:1330px}}
#dt{{left:50%;top:150px;width:620px;height:250px;margin-left:-310px;opacity:0;display:flex;align-items:center;gap:30px;padding:0 34px}}
#dt .pg{{width:170px;height:190px;border-radius:22px;background:#fff;overflow:hidden;text-align:center;flex:none}}
#dt .pg .t{{height:50px;background:#e5484d;font:800 30px/50px "Golos KZ";color:#fff}}
#dt .pg .n{{font:700 110px/1.25 "Oswald KZ";color:#111}}
#dt .nf{{font:700 90px/1 "Oswald KZ";color:#FFD23F;opacity:0}}
#dt .nf small{{display:block;font:800 34px "Golos KZ";color:#fff;margin-top:6px}}
#up{{left:50%;top:430px;width:620px;height:200px;margin-left:-310px;opacity:0}}
#up svg{{position:absolute;left:30px;top:20px;width:560px;height:160px;overflow:visible}}
#up .ln{{fill:none;stroke:#3DFF8C;stroke-width:10;stroke-linecap:round;stroke-linejoin:round;stroke-dasharray:900;stroke-dashoffset:900;filter:drop-shadow(0 0 12px rgba(61,255,140,.6))}}
.ty{{position:absolute;top:150px;width:470px;height:390px;border-radius:32px;opacity:0;background:rgba(9,13,22,.88);box-shadow:0 20px 50px rgba(0,0,0,.45);text-align:center;padding-top:26px}}
.ty .ic{{font:700 100px/1 "Oswald KZ"}}
.ty .t{{font:800 46px/1.1 "Golos KZ";color:#fff;margin-top:14px}}
.ty .s{{font:700 32px "Golos KZ";color:#9fb3d1;margin-top:10px}}
.ty .bars{{display:flex;gap:10px;justify-content:center;margin-top:20px;height:90px;align-items:flex-end}}
.ty .bars i{{width:30px;border-radius:6px;background:#3DFF8C;transform-origin:bottom}}
#ta{{left:40px;border:4px solid #3DFF8C}} #ta .ic{{color:#3DFF8C}}
#tb{{left:570px;border:4px solid #FFD23F}} #tb .ic{{color:#FFD23F}}
#tb .bars i{{background:#FFD23F}}
#ok2{{position:absolute;left:50%;top:560px;transform:translateX(-50%);opacity:0;background:#17b26a;color:#fff;font:800 46px "Golos KZ";padding:12px 30px;border-radius:20px;white-space:nowrap}}
#pk{{top:190px}}
#sd{{top:190px}}
#bo{{top:190px}}
#nw{{top:190px}}
#dl{{top:190px}}
#ez{{top:190px}}
#sy{{top:190px}}
#wr{{left:50%;top:120px;width:740px;height:600px;margin-left:-370px;opacity:0;border:3px solid #e5484d}}
#wr .hd{{position:absolute;left:30px;right:30px;top:24px;font:800 48px "Golos KZ";color:#ff6b6f;text-align:center}}
#wl{{position:absolute;left:0;right:0;top:120px;height:460px}}

</style>
</head>
<body>
<div id="root" data-composition-id="main" data-start="0" data-duration="{DUR}" data-width="1080" data-height="1920">
  <div id="cam"><video id="src" class="clip" src="assets/edit.mp4" data-start="0" data-duration="{DUR}" data-track-index="0" data-has-audio="true"></video></div>
  <div class="layer clip" id="fx" data-start="0" data-duration="{DUR}" data-track-index="1"><div id="vig"></div><div id="flash"></div><div id="white"></div></div>
  <div class="layer clip" id="gfx" data-start="0" data-duration="{DUR}" data-track-index="2">
    <div class="panel" id="dt"><div class="pg"><div class="t">ДЕКАБРЬ</div><div class="n">4</div></div><div class="nf" id="nf">NFP<small>МАҢЫЗДЫ ЖАҢАЛЫҚ</small></div></div>
    <div class="panel" id="up"><svg viewBox="0 0 560 160"><path class="ln" d="M0 150 L70 130 L120 140 L190 100 L240 110 L320 60 L370 70 L450 25 L560 5"/></svg></div>
    <div class="ty" id="ta"><div class="ic">1</div><div class="t">КҮНДЕЛІКТІ<br>ТРЕЙД</div><div class="s">күн сайын табыс</div>
      <div class="bars"><i style="height:30px"></i><i style="height:45px"></i><i style="height:40px"></i><i style="height:60px"></i><i style="height:70px"></i><i style="height:85px"></i></div></div>
    <div class="ty" id="tb"><div class="ic">2</div><div class="t">ЖАҢАЛЫҚҚА<br>КІРУ</div><div class="s">айына 2-3 рет</div>
      <div class="bars"><i style="height:8px"></i><i style="height:8px"></i><i style="height:90px"></i><i style="height:8px"></i><i style="height:8px"></i><i style="height:80px"></i></div></div>
    <div id="ok2">ЕКЕУІ ДЕ ЖАМАН ЕМЕС ✓</div>
    <div class="chip" id="pk">ӨЗІҢІЗГЕ&nbsp;<b id="pkb">ҚАЙСЫСЫ ЖАҚЫН?</b></div>
    <div class="chip" id="sd">ӨЗ&nbsp;<b>СДЕЛКАЛАРЫҢЫЗ</b>&nbsp;→ САУДА</div>
    <div class="chip" id="bo">МАҒАН&nbsp;<b>ЕКЕУІ ДЕ ✓</b></div>
    <div class="chip" id="nw">КЕШЕ: ЖАҢАЛЫҚ →&nbsp;<b style="color:#3DFF8C">+ ПАЙДА</b></div>
    <div class="chip" id="ez">МЕН ҮШІН&nbsp;<b>ЫҢҒАЙЛЫ ✓</b></div>
    <div class="chip" id="sy">⚠&nbsp;<b>НОВИЧОКТАРҒА КЕҢЕС</b></div>
    <div class="chip" id="dl">КҮНДЕЛІКТІ&nbsp;<b>САУДА</b></div>
    <div class="panel" id="wr"><div class="hd">⚠ НОВИЧОК БОЛСАҢЫЗ</div><div id="wl"><div class="nx bad" id="w0" style="top:0px"><div class="xx"><svg viewBox="0 0 24 24"><path d="M6 6l12 12M18 6L6 18"/></svg></div><div>ВОЛАТИЛЬНОСТЬ ЖОҒАРЫ</div></div><div class="nx bad" id="w1" style="top:110px"><div class="xx"><svg viewBox="0 0 24 24"><path d="M6 6l12 12M18 6L6 18"/></svg></div><div>МАНИПУЛЯЦИЯ</div></div><div class="nx bad" id="w2" style="top:220px"><div class="xx"><svg viewBox="0 0 24 24"><path d="M6 6l12 12M18 6L6 18"/></svg></div><div>БАҒА ТЕЗ ҚҰЛАУЫ</div></div><div class="nx bad" id="w3" style="top:330px"><div class="xx"><svg viewBox="0 0 24 24"><path d="M6 6l12 12M18 6L6 18"/></svg></div><div>ИМПУЛЬСПЕН ҰШУЫ</div></div></div></div>
    <div class="tg" id="tg1"><div class="row"><div class="av"></div><div><div class="nm">Жаудір</div><div class="sb"><svg viewBox="0 0 64 64"><circle cx="32" cy="32" r="32" fill="#2AABEE"/><path d="M14 31.5l31-12.4c1.5-.6 2.8.4 2.3 2.6l-5.3 25c-.4 1.8-1.5 2.2-3 1.4l-8.2-6-4 3.8c-.4.4-.8.8-1.7.8l.6-8.4 15.2-13.8c.7-.6-.1-.9-1-.3L21.1 37.6l-8.1-2.5c-1.8-.6-1.8-1.8.4-2.6z" fill="#fff"/></svg>Telegram канал</div></div></div><div class="tags"><span class="f">ТЕГІН</span><span class="">АЛТЫН</span><span class="">НӨЛДЕН ҮЙРЕТЕМІЗ</span></div><div class="bt">КАНАЛҒА ЖАЗЫЛУ<div class="rip"></div></div></div>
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

pop("#dt", T.dt);
tl.fromTo("#nf", {{ opacity: 0, x: 40 }}, {{ opacity: 1, x: 0, duration: 0.25, ease: "back.out(2)" }}, T.nfp);
pop("#up", T.up - 0.1);
tl.fromTo("#up .ln", {{ strokeDashoffset: 900 }}, {{ strokeDashoffset: 0, duration: 1.2, ease: "power2.out", immediateRender: false }}, T.up);
out(["#dt", "#up"], T.upOut);
pop("#ta", T.tA, {{ opacity: 0, y: 40, scale: 0.85 }});
tl.fromTo("#ta .bars i", {{ scaleY: 0 }}, {{ scaleY: 1, duration: 0.15, stagger: 0.1, immediateRender: false }}, T.tA + 0.2);
pop("#tb", T.tB, {{ opacity: 0, y: 40, scale: 0.85 }});
tl.fromTo("#tb .bars i", {{ scaleY: 0 }}, {{ scaleY: 1, duration: 0.15, stagger: 0.1, immediateRender: false }}, T.tB2);
[T.tBin, T.tBin2].forEach(t => tl.fromTo("#tb", {{ scale: 1, boxShadow: "0 0 0 rgba(255,210,63,0)" }}, {{ scale: 1.06, boxShadow: "0 0 50px rgba(255,210,63,.7)", duration: 0.15, yoyo: true, repeat: 1, immediateRender: false }}, t));
tl.fromTo("#tb", {{ scale: 1 }}, {{ scale: 1.05, duration: 0.15, yoyo: true, repeat: 1, immediateRender: false }}, T.prof);
pop("#ok2", T.ok, {{ opacity: 0, scale: 0.5, y: 0 }});
out(["#ta", "#tb", "#ok2"], T.twoOut);
pop("#pk", T.pick);
tl.set("#pkb", {{ textContent: "1 немесе 2?" }}, T.pick2);
tl.fromTo("#pk", {{ scale: 1 }}, {{ scale: 1.06, duration: 0.12, yoyo: true, repeat: 1, immediateRender: false }}, T.pick2);
tl.set("#pkb", {{ textContent: "АЛДЫН АЛА БІЛІҢІЗ ✓" }}, T.pickOk);
out("#pk", T.pickOut);
pop("#sd", T.sd); out("#sd", T.sdOut);
pop("#bo", T.both); out("#bo", T.bothOut);
pop("#nw", T.news);
tl.fromTo("#nw b", {{ scale: 1 }}, {{ scale: 1.2, duration: 0.14, yoyo: true, repeat: 1, immediateRender: false }}, T.prof2);
out("#nw", T.newsOut);
pop("#dl", T.daily); out("#dl", T.dailyOut);
pop("#ez", T.easy); out("#ez", T.easyOut);
pop("#sy", T.say); out("#sy", T.warn - 0.25);
pop("#wr", T.warn);
[T.w0, T.w1, T.w2, T.w3].forEach((t, i) => row("#w" + i, t));
tl.fromTo("#flash", {{ opacity: 0 }}, {{ opacity: 0.5, duration: 0.05 }}, T.w2);
tl.to("#flash", {{ opacity: 0, duration: 0.4 }}, T.w2 + 0.06);
tl.fromTo("#wr", {{ x: -10 }}, {{ x: 10, duration: 0.05, yoyo: true, repeat: 5, immediateRender: false }}, T.noIn);
out("#wr", T.advOut);
pop("#tg1", T.tg, {{ opacity: 0, y: -80, scale: 0.9 }});
tl.fromTo("#tg1 .tags span:nth-child(2)", {{ scale: 1 }}, {{ scale: 1.2, duration: 0.14, yoyo: true, repeat: 1, immediateRender: false }}, T.gold);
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
