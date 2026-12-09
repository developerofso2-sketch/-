#!/usr/bin/env python3
"""HyperFrames composition for j23 («авторлық стратегиямды тегін беремін»).
Times are ORIGINAL source times (word timings / guide subs / speech energy); tm() maps them onto the cut edit."""
import json, os, shutil

HERE = os.path.dirname(os.path.abspath(__file__))
P = os.path.join(HERE, "hf")
os.makedirs(os.path.join(P, "assets", "fonts"), exist_ok=True)
FONTS = os.path.join(HERE, "..", "..", "assets", "fonts")
shutil.copy(os.path.join(FONTS, "Oswald[wght].ttf"), os.path.join(P, "assets", "fonts", "oswald.ttf"))
shutil.copy(os.path.join(FONTS, "GolosText[wght].ttf"), os.path.join(P, "assets", "fonts", "golos.ttf"))
if not os.path.exists(os.path.join(P, "assets", "edit.mp4")) or os.path.getmtime(os.path.join(P, "assets", "edit.mp4")) < os.path.getmtime(os.path.join(HERE, "build", "edit.mov")):
    os.system(f"ffmpeg -v error -y -i {HERE}/build/edit.mov -c:v libx264 -crf 12 -preset medium -pix_fmt yuv420p -colorspace bt709 -color_trc bt709 -color_primaries bt709 "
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

CAPS = [(1.26, 2.06, 'НЕГЕ МЕН ТЕК ҚАНА', None), (2.06, 2.86, '*АЛТЫНМЕН*', 'y'), (2.86, 3.5, 'САУДА ЖАСАЙМЫН?', None), (3.56, 4.8, 'СЕБЕБІ *АЛТЫНҒА*', 'y'), (4.8, 5.82, 'ӘЛЕМДЕГІ КӨПТЕГЕН', None), (5.82, 6.345, '*ЭКОНОМИКАЛЫҚ*', 'y'), (6.345, 6.72, 'ЖАҢАЛЫҚТАР', 'y'), (6.72, 7.15, 'ӘСЕР ЕТЕДІ', None), (7.4, 8.96, 'ОЛ *ДОЛЛАРДЫҢ* *КҮШЕЮІ*', 'g'), (8.96, 9.576, '*ПАЙЫЗДЫҚ*', 'y'), (9.576, 10.5, '*МӨЛШЕРЛЕМЕЛЕР*', 'y'), (10.52, 11.52, 'ЖӘНЕ ДЕ ӘРИНЕ', None), (11.52, 12.507, 'МАҢЫЗДЫ ЭКОНОМИКАЛЫҚ', None), (12.507, 13.0, 'ЖАҢАЛЫҚТАР', None), (13.02, 13.839, 'БҰЛАРДЫҢ БАРЛЫҒЫ', 'y'), (13.839, 14.3, '*ТІКЕЛЕЙ*', 'y'), (14.68, 15.82, '*АЛТЫННЫҢ* *БАҒАСЫНА*', 'y'), (15.82, 16.75, 'ӘСЕР ЕТЕДІ', None), (16.8, 17.445, 'ЖАЛПЫ БҰЛ', None), (17.445, 18.52, 'АЛТЫН ДЕГЕНІМІЗ', None), (18.52, 19.68, 'БҰЛ ЯҒНИ РЫНОКТАҒЫ', None), (19.68, 20.014, 'ПРОСТО', None), (20.014, 20.85, 'ҚОЗҒАЛЫП ТҰРҒАН', None), (21.4, 22.3, '*ҚЫЗЫЛ-ЖАСЫЛ* СЫЗЫҚТАР', 'r'), (22.3, 22.66, '*ЕМЕС*', 'r'), (22.66, 23.92, 'БҰНЫҢ БАРЛЫҒЫ ЯҒНИ', None), (23.92, 25.14, 'ӘРИНЕ *ЖАҢАЛЫҚТАРҒА* ДА', 'g'), (25.14, 26.0, '*ТІКЕЛЕЙ* *БАЙЛАНЫСТЫ*', 'g'), (26.05, 27.45, 'СОЛ ҮШІН БАРЛЫҚ', None), (27.45, 28.84, '*ЖАҢАЛЫҚТАРДЫ*', 'y'), (28.84, 29.696, '*ҮНЕМІ* *БАҚЫЛАП*', 'g'), (29.696, 30.25, 'ОТЫРУ ҚАЖЕТ', 'g'), (30.32, 31.93, 'СЕБЕБІ ОНЫҢ ЯҒНИ', None), (31.93, 33.27, 'НАРЫҚТАҒЫ АЛТЫННЫҢ', None), (33.27, 34.2, 'ҚОЗҒАЛЫСЫНА ЖАЛПЫ', None), (34.2, 35.4, 'ЖАҢАЛЫҚТАРДЫҢ', None), (35.4, 36.23, 'ТИГІЗЕТІН', None), (36.23, 37.05, 'ӘСЕРІ *ӨТЕ* *ЗОР*', 'y'), (37.1, 38.38, 'МЫСАЛЫ БІР *МАҢЫЗДЫ*', 'y'), (38.38, 38.91, 'ЖАҢАЛЫҚ ШЫҚСА', None), (38.91, 40.34, 'АЛТЫН ҚОЗҒАЛЫСЫ', None), (40.34, 41.16, '*ӨТЕ* *ҚАТТЫ* БОЛАДЫ', 'y'), (41.28, 41.78, 'БІЛЕСІЗДЕР', None), (41.78, 42.441, 'БАҒА ҚАТТЫ', 'g'), (42.441, 43.3, '*ҰШУЫ* МҮМКІН', 'g'), (43.34, 44.062, 'НЕМЕСЕ БАҒА ҚАТТЫ', 'r'), (44.062, 44.7, '*ҚҰЛАУЫ* МҮМКІН', 'r'), (44.78, 45.83, 'ЯҒНИ ОЛ ШЫҚҚАН', None), (45.83, 46.8, 'ЖАҢАЛЫҚҚА БАЙЛАНЫСТЫ', None), (47.08, 48.41, 'ЕГЕР *ЖАҚСЫ* ЖАҢАЛЫҚ', 'g'), (48.41, 49.45, 'ШЫҚСА БАҒА *ҰШАДЫ*', 'g'), (49.53, 50.94, 'ЕГЕР *ЖАҚСЫ* *ЕМЕС*', 'r'), (50.94, 51.279, 'ЖАҢАЛЫҚТАР', None), (51.279, 51.72, 'ШЫҒАТЫН БОЛСА', None), (51.72, 52.172, 'БАҒА ТӨМЕН', 'r'), (52.172, 52.85, 'ҚАРАЙ *ҚҰЛАЙДЫ*', 'r'), (53.49, 54.22, 'СОЛ СЕБЕПТІ', None), (54.22, 54.878, '*АЛТЫНМЕН* ЖҰМЫС', 'y'), (54.878, 55.7, 'ЖАСАЙТЫН БОЛСАҢЫЗДАР', 'y'), (55.76, 57.05, 'ӘРИНЕ ОСЫНЫҢ БАРЛЫҒЫН', None), (57.05, 57.7, '*ЕСКЕРГЕН* *ДҰРЫС*', 'g'), (57.76, 59.17, 'ЖАЛПЫ МЕНІҢ ӨЗІМНІҢ', None), (59.17, 60.0, '*TELEGRAM* КАНАЛЫМ БАР', 'b'), (60.02, 60.8, 'АЛТЫНҒА ҚАТЫСТЫ', None), (60.84, 61.76, 'СОЛ ЖАҚТА БІЗДЕ', None), (61.76, 62.66, 'БАРЛЫҒЫ *ТЕГІН* ТҮРДЕ', 'g'), (62.66, 63.35, '*НӨЛДЕН* БАСТАП', 'y'), (63.35, 64.15, 'ҮЙРЕТІЛЕТІН БОЛАДЫ', None), (64.22, 65.16, 'МЕНІҢ КАНАЛЫМА', None), (65.16, 65.453, '*ТІРКЕЛІП*', 'y'), (65.453, 65.95, 'ЖАЗЫЛЫП АЛЫҢЫЗДАР', 'y'), (66.0, 67.0, 'ПРОФИЛЬДЕ НОМЕР ТҰР', None), (67.0, 68.0, 'СОЛ БОЙЫНША *ЖАЗЫҢЫЗ*', 'g'), (68.0, 69.09, 'БІЗ СІЗДЕРДІ *ГРУППАҒА*', 'y'), (69.09, 69.9, 'ҚОСАТЫН БОЛАМЫЗ', None)]
HI = []
CAM = sorted([K(1.268, 1.0), K(1.307, 1.04, "push"), K(2.868, 1.07), K(2.907, 1.11, "push"), K(7.401, 1.0), K(7.440, 1.04, "push"), K(14.668, 1.07), K(14.707, 1.11, "push"), K(21.401, 1.0), K(21.440, 1.04, "push"), K(24.634, 1.07), K(24.673, 1.11, "push"), K(27.434, 1.0), K(27.473, 1.04, "push"), K(47.534, 1.07), K(47.573, 1.11, "push"), K(50.468, 1.0), K(50.507, 1.04, "push"), K(53.501, 1.07), K(53.540, 1.11, "push"), K(2.060, 1.2), K(2.100, 1.23, "push"), K(2.869, 1.04), K(2.907, 1.07, "push"), K(22.300, 1.2), K(22.340, 1.23, "push"), K(23.902, 1.04), K(23.940, 1.07, "push"), K(36.230, 1.2), K(36.270, 1.23, "push"), K(37.832, 1.04), K(37.870, 1.07, "push"), K(41.780, 1.2), K(41.820, 1.23, "push"), K(43.382, 1.04), K(43.420, 1.07, "push"), K(51.720, 1.2), K(51.760, 1.23, "push"), K(53.322, 1.04), K(53.360, 1.07, "push")], key=lambda c: tm(c[0]))
T = {k: tm(v) for k, v in {'g0_in': 1.28, 'g0_out': 3.5, 'g1_in': 7.4, 'g1_out': 13.0, 'g1r0': 7.98, 'g1r1': 8.96, 'g1r2': 11.52, 'g2_in': 13.02, 'g2_out': 16.7, 'g3_in': 17.5, 'g3_out': 26.0, 'g3_b': 23.92, 'g3_x': 22.3, 'g4_in': 26.05, 'g4_out': 30.25, 'g5_in': 37.87, 'g5_out': 44.7, 'g6_in': 47.08, 'g6_out': 49.48, 'g7_in': 49.53, 'g7_out': 52.9, 'g8_in': 55.76, 'g8_out': 57.7, 'cta_in': 57.76, 'cta_tap': 67.55, 's0': 1.28, 's1': 7.4, 's2': 7.98, 's3': 8.96, 's4': 11.52, 's5': 13.02, 's6': 17.5, 's7': 23.92, 's8': 22.3, 's9': 24.270000000000003, 's10': 26.05, 's11': 37.87, 's12': 38.07, 's13': 47.08, 's14': 47.28, 's15': 49.53, 's16': 49.730000000000004, 's17': 55.76, 's18': 57.76, 's19': 67.55}.items()}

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
CAPS[:] = _split(_split(CAPS, 21), 21)


def cap_html(i, text, col):
    import re as _re
    # "*A B*" -> "*A* *B*" so each word is its own span; "*TELEGRAM*-ЫМА" stays one word
    t2 = _re.sub(r"\*([^*]+)\*", lambda m: " ".join(f"*{w}*" for w in m.group(1).split()), text)
    words = []
    for w in t2.split():
        inner = _re.sub(r"\*([^*]+)\*", lambda m: f'<span class="kw {col}">{m.group(1)}</span>', w)
        words.append(f'<span class="w">{inner}</span>')
    n = len(text.replace("*", ""))
    size = max(66, min(100, int(840 / (n * 0.62))))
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

.cap{{top:1390px;white-space:nowrap;-webkit-text-stroke:10px #0d0d0d;paint-order:stroke fill;text-shadow:0 8px 24px rgba(0,0,0,.45)}}
.cap.hi{{top:1390px}}
.kw.y,.kw.g,.kw.r,.kw.b{{-webkit-text-stroke:10px #0d0d0d;paint-order:stroke fill}}
.g-chip{{position:absolute;left:50%;opacity:0;display:block;text-align:center;white-space:nowrap;
  background:rgba(10,13,20,.9);border:3px solid rgba(255,210,63,.55);border-radius:34px;font:800 50px "Golos KZ";color:#fff;padding:20px 38px;
  box-shadow:0 18px 44px rgba(0,0,0,.35);transform:translateX(-50%)}}
.g-chip b{{color:#FFD23F}}
.g-big{{position:absolute;left:0;right:0;text-align:center;opacity:0;font:700 210px/1 "Oswald KZ";-webkit-text-stroke:12px #0d0d0d;paint-order:stroke fill}}
.g-big small{{display:block;font:900 58px "Golos KZ";color:#fff;letter-spacing:.04em;margin-top:8px;-webkit-text-stroke:8px #0d0d0d;paint-order:stroke fill}}
.g-panel{{position:absolute;left:50%;width:820px;margin-left:-410px;opacity:0;background:rgba(10,13,20,.9);border:2px solid rgba(255,255,255,.16);
  border-radius:34px;box-shadow:0 22px 54px rgba(0,0,0,.4);padding:22px 32px 24px}}
.g-panel .hd{{font:800 40px "Golos KZ";color:#FFD23F;margin-bottom:8px}}
.g-row{{display:flex;align-items:center;gap:20px;height:0;overflow:hidden;opacity:0;font:800 44px "Golos KZ";color:#fff;white-space:nowrap}}
.g-row .ic{{width:56px;height:56px;border-radius:18px;display:flex;align-items:center;justify-content:center;flex:none}}
.g-row .ic svg{{width:42px;height:42px;fill:none;stroke:#fff;stroke-width:3.6;stroke-linecap:round;stroke-linejoin:round}}
.g-row.ok .ic{{background:#17b26a}} .g-row.bad .ic{{background:#e5484d}}
.g-stamp{{position:absolute;left:50%;opacity:0;overflow:hidden;white-space:nowrap;padding:6px 54px 12px;border-radius:28px;font:700 128px/1.1 "Oswald KZ";
  color:#111;transform:translateX(-50%) rotate(-5deg);box-shadow:0 0 70px rgba(255,210,63,.5)}}
.g-stamp .shn{{position:absolute;top:-20%;bottom:-20%;width:110px;left:-150px;background:linear-gradient(90deg,transparent,rgba(255,255,255,.85),transparent);transform:skewX(-20deg)}}
.g-vs{{position:absolute;left:50%;width:960px;margin-left:-480px;height:300px;opacity:0}}
.g-vs .o{{position:absolute;top:0;width:450px;height:300px;border-radius:32px;background:rgba(10,13,20,.9);padding:26px 84px 26px 28px;opacity:0;overflow:hidden}}
.g-vs .a{{padding-right:28px}}
.g-vs .o .t{{font:700 60px/1.04 "Oswald KZ";color:#fff}}
.g-vs .o .s{{font:800 32px/1.18 "Golos KZ";color:#cfd6df;margin-top:12px}}
.g-vs .a{{left:0;border:4px solid #e5484d}} .g-vs .b{{left:510px;border:4px solid #17b26a}}
.g-vs .vv{{position:absolute;left:50%;top:110px;width:84px;height:84px;margin-left:-42px;border-radius:50%;background:#FFD23F;color:#111;
  font:700 40px/84px "Oswald KZ";text-align:center;opacity:0;z-index:2}}
.g-vs .x{{position:absolute;inset:0;display:flex;align-items:center;justify-content:center;opacity:0}}
.g-vs .x svg{{width:190px;height:190px;fill:none;stroke:#FF3030;stroke-width:3;stroke-linecap:round;filter:drop-shadow(0 0 10px rgba(255,48,48,.8))}}
.g-vs .ok{{position:absolute;right:20px;top:20px;width:66px;height:66px;border-radius:18px;background:#17b26a;opacity:0;display:flex;align-items:center;justify-content:center}}
.g-vs .ok svg{{width:44px;height:44px;fill:none;stroke:#fff;stroke-width:3.4;stroke-linecap:round;stroke-linejoin:round}}
.g-chart{{position:absolute;left:50%;width:820px;height:300px;margin-left:-410px;opacity:0;background:rgba(10,13,20,.9);border-radius:34px;
  border:2px solid rgba(255,255,255,.16);box-shadow:0 22px 54px rgba(0,0,0,.4)}}
.g-chart .hd{{position:absolute;left:32px;top:22px;font:800 42px "Golos KZ";color:#fff}}
.g-chart .val{{position:absolute;right:32px;top:14px;font:700 62px "Oswald KZ"}}
.g-chart svg{{position:absolute;left:32px;top:92px;width:756px;height:180px;overflow:visible}}
.g-chart .ln{{fill:none;stroke-width:9;stroke-linecap:round;stroke-linejoin:round;stroke-dasharray:1400;stroke-dashoffset:1400}}
.g-cta{{position:absolute;left:50%;width:840px;margin-left:-420px;opacity:0;border-radius:38px;background:#121923;border:2px solid rgba(255,210,63,.45);
  box-shadow:0 30px 70px rgba(0,0,0,.55);padding:22px 30px 24px}}
.g-cta .tt{{font:900 48px/1.1 "Golos KZ";color:#fff}}
.g-cta .tags{{display:flex;gap:10px;margin-top:12px;flex-wrap:wrap}}
.g-cta .tags span{{background:#232d3a;color:#e6edf3;font:800 30px "Golos KZ";padding:6px 16px;border-radius:12px}}
.g-cta .tags span.f{{background:#FFD23F;color:#111}}
.g-cta .bt{{margin-top:16px;text-align:center;background:#17b26a;color:#fff;font:900 48px "Golos KZ";padding:12px 0 16px;border-radius:26px;position:relative}}
.g-cta .bt.tgb{{background:#2AABEE}}
.g-cta .rip{{position:absolute;left:50%;top:50%;width:150px;height:150px;margin:-75px;border-radius:50%;border:6px solid #fff;opacity:0}}

</style>
</head>
<body>
<div id="root" data-composition-id="main" data-start="0" data-duration="{DUR}" data-width="1080" data-height="1920">
  <div id="cam"><video id="src" class="clip" src="assets/edit.mp4" data-start="0" data-duration="{DUR}" data-track-index="0" data-has-audio="true"></video></div>
  <div class="layer clip" id="fx" data-start="0" data-duration="{DUR}" data-track-index="1"><div id="vig"></div><div id="flash"></div><div id="white"></div></div>
  <div class="layer clip" id="gfx" data-start="0" data-duration="{DUR}" data-track-index="2">
<div class="g-chip" id="g0" style="top:130px;font-size:50px">НЕГЕ ТЕК ҚАНА <b>АЛТЫН?</b></div><div class="g-panel" id="g1" style="top:1060px"><div class="hd">АЛТЫНҒА ӘСЕР ЕТЕДІ:</div><div class="g-row ok" id="g1r0"><div class="ic"><svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7"/></svg></div><div>ДОЛЛАРДЫҢ КҮШЕЮІ</div></div><div class="g-row ok" id="g1r1"><div class="ic"><svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7"/></svg></div><div>ПАЙЫЗДЫҚ МӨЛШЕРЛЕМЕ</div></div><div class="g-row ok" id="g1r2"><div class="ic"><svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7"/></svg></div><div>МАҢЫЗДЫ ЖАҢАЛЫҚТАР</div></div></div><div class="g-chip" id="g2" style="top:130px;font-size:41px">ТІКЕЛЕЙ <b>БАҒАСЫНА</b> ӘСЕР ЕТЕДІ</div><div class="g-vs" id="g3" style="top:1060px"><div class="o a" id="g3a"><div class="t" style="font-size:49px;white-space:nowrap">ҚЫЗЫЛ-ЖАСЫЛ</div><div class="s">СЫЗЫҚТАР ҒАНА</div><div class="x"><svg viewBox="0 0 24 24"><path d="M6 6l12 12M18 6L6 18"/></svg></div></div><div class="o b" id="g3b"><div class="t" style="font-size:45px;white-space:nowrap">ЖАҢАЛЫҚТАР</div><div class="s">ТІКЕЛЕЙ БАЙЛАНЫСТЫ</div><div class="ok"><svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7"/></svg></div></div><div class="vv">VS</div></div><div class="g-chip" id="g4" style="top:130px;font-size:43px">ЖАҢАЛЫҚТАРДЫ <b>ҮНЕМІ БАҚЫЛАУ</b></div><div class="g-chart" id="g5" style="top:1060px"><div class="hd" style="font-size:42px;white-space:nowrap">МАҢЫЗДЫ ЖАҢАЛЫҚ ШЫҚСА</div><svg viewBox="0 0 756 230" preserveAspectRatio="none"><path class="ln" style="stroke:#FFD23F;filter:drop-shadow(0 0 10px #FFD23F99)" d="M0 120 L60 60 L120 150 L180 40 L240 170 L300 70 L360 160 L420 50 L480 140 L560 90 L640 160 L756 80"/></svg></div><div class="g-chart" id="g6" style="top:1060px"><div class="hd" style="font-size:35px;white-space:nowrap">ЖАҚСЫ ЖАҢАЛЫҚ — БАҒА ҰШАДЫ</div><svg viewBox="0 0 756 230" preserveAspectRatio="none"><path class="ln" style="stroke:#3DFF8C;filter:drop-shadow(0 0 10px #3DFF8C99)" d="M0 200 L80 170 L140 185 L220 130 L290 145 L370 90 L440 105 L520 55 L600 70 L680 25 L756 10"/></svg></div><div class="g-chart" id="g7" style="top:1060px"><div class="hd" style="font-size:37px;white-space:nowrap">ЖАҚСЫ ЕМЕС — БАҒА ҚҰЛАЙДЫ</div><svg viewBox="0 0 756 230" preserveAspectRatio="none"><path class="ln" style="stroke:#FF4D4D;filter:drop-shadow(0 0 10px #FF4D4D99)" d="M0 15 L70 40 L120 30 L190 90 L240 80 L310 140 L360 130 L430 180 L480 170 L560 205 L756 225"/></svg></div><div class="g-stamp" id="g8" style="top:130px;background:#FFD23F;font-size:128px">ЕСКЕРІҢІЗ!<div class="shn"></div></div><div class="g-cta" id="cta" style="top:1065px"><div class="tt">TELEGRAM КАНАЛ · АЛТЫН</div><div class="tags"><span class="f">ТЕГІН</span><span class="">НӨЛДЕН БАСТАП</span><span class="">ГРУППАҒА ҚОСАМЫЗ</span></div><div class="bt tgb">НОМЕРГЕ ЖАЗУ<div class="rip"></div></div></div>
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

const popX = (sel, t, dx) => tl.fromTo(sel, {{ opacity: 0, x: dx }}, {{ opacity: 1, x: 0, duration: 0.25, ease: "back.out(2)" }}, t);
const stampG = (sel, t) => {{
  tl.fromTo(sel, {{ opacity: 0, scale: 2.4 }}, {{ opacity: 1, scale: 1, duration: 0.16, ease: "power4.in" }}, t);
  tl.fromTo("#white", {{ opacity: 0 }}, {{ opacity: 0.25, duration: 0.03 }}, t + 0.16);
  tl.to("#white", {{ opacity: 0, duration: 0.25 }}, t + 0.2);
  tl.fromTo(sel + " .shn", {{ x: 0 }}, {{ x: 1100, duration: 0.5, ease: "power2.inOut", immediateRender: false }}, t + 0.22);
}};
pop("#g0", T.g0_in); out("#g0", T.g0_out - 0.2);
pop("#g1", T.g1_in); out("#g1", T.g1_out - 0.2);
tl.fromTo("#g1r0", {{ opacity: 0, height: 0, x: -50 }}, {{ opacity: 1, height: 78, x: 0, duration: 0.22, ease: "power3.out", immediateRender: false }}, T.g1r0);
tl.fromTo("#g1r1", {{ opacity: 0, height: 0, x: -50 }}, {{ opacity: 1, height: 78, x: 0, duration: 0.22, ease: "power3.out", immediateRender: false }}, T.g1r1);
tl.fromTo("#g1r2", {{ opacity: 0, height: 0, x: -50 }}, {{ opacity: 1, height: 78, x: 0, duration: 0.22, ease: "power3.out", immediateRender: false }}, T.g1r2);
pop("#g2", T.g2_in); out("#g2", T.g2_out - 0.2);
tl.set("#g3", {{ opacity: 1 }}, T.g3_in); popX("#g3a", T.g3_in, -80);pop("#g3 .vv", T.g3_b - 0.1, {{ opacity: 0, scale: 0 }}); popX("#g3b", T.g3_b, 80);tl.to("#g3", {{ opacity: 0, y: -30, duration: 0.2 }}, T.g3_out - 0.2);
tl.fromTo("#g3a .x", {{ opacity: 0, scale: 1.8 }}, {{ opacity: 1, scale: 1, duration: 0.14, ease: "power4.in" }}, T.g3_x);tl.to("#g3a", {{ opacity: 0.6, duration: 0.2 }}, T.g3_x + 0.2);tl.fromTo("#g3b .ok", {{ opacity: 0, scale: 0 }}, {{ opacity: 1, scale: 1, duration: 0.18, ease: "back.out(3)" }}, Math.max(T.g3_x, T.g3_b) + 0.35);
pop("#g4", T.g4_in); out("#g4", T.g4_out - 0.2);
pop("#g5", T.g5_in); tl.fromTo("#g5 .ln", {{ strokeDashoffset: 1400 }}, {{ strokeDashoffset: 0, duration: Math.min(2.2, T.g5_out - T.g5_in - 0.5), ease: "power1.inOut", immediateRender: false }}, T.g5_in + 0.15); out("#g5", T.g5_out - 0.2);
pop("#g6", T.g6_in); tl.fromTo("#g6 .ln", {{ strokeDashoffset: 1400 }}, {{ strokeDashoffset: 0, duration: Math.min(2.2, T.g6_out - T.g6_in - 0.5), ease: "power1.inOut", immediateRender: false }}, T.g6_in + 0.15); out("#g6", T.g6_out - 0.2);
pop("#g7", T.g7_in); tl.fromTo("#g7 .ln", {{ strokeDashoffset: 1400 }}, {{ strokeDashoffset: 0, duration: Math.min(2.2, T.g7_out - T.g7_in - 0.5), ease: "power1.inOut", immediateRender: false }}, T.g7_in + 0.15); out("#g7", T.g7_out - 0.2);
stampG("#g8", T.g8_in); out("#g8", T.g8_out - 0.2);
pop("#cta", T.cta_in, {{ opacity: 0, y: 90, scale: 0.92 }}); tap("#cta", T.cta_tap);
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
