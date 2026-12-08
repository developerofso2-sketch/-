#!/usr/bin/env python3
"""j17 «Бір күндік пайданы не істеймін?» — kindness reel, style of ref8 (sparse two-line key-phrase captions,
raw footage, punch-ins on jump cuts). Times below are SOURCE times; tm() maps them onto the cut (build/segs.txt)."""
import json, os, shutil

HERE = os.path.dirname(os.path.abspath(__file__))
P = os.path.join(HERE, "hf"); B = os.path.join(HERE, "build")
os.makedirs(os.path.join(P, "assets", "fonts"), exist_ok=True)
FONTS = os.path.join(HERE, "..", "..", "assets", "fonts")
shutil.copy(os.path.join(FONTS, "Montserrat[wght].ttf"), os.path.join(P, "assets", "fonts", "montserrat.ttf"))
ed = os.path.join(P, "assets", "edit.mp4")
if not os.path.exists(ed) or os.path.getmtime(ed) < os.path.getmtime(os.path.join(B, "edit.mov")):
    os.system(f"ffmpeg -v error -y -i {B}/edit.mov -c:v libx264 -crf 12 -preset slow -pix_fmt yuv420p -c:a aac -b:a 320k {ed}")

SEGS = [tuple(map(float, p)) for p in zip(*[iter(open(os.path.join(B, "segs.txt")).read().split())] * 2)]
STARTS = []
acc = 0.0
for s, e in SEGS:
    STARTS.append(round(acc, 3)); acc += e - s
DUR = round(acc, 3)


def tm(t):
    a = 0.0
    for s, e in SEGS:
        if s - 0.06 <= t <= e + 0.06:
            return round(a + min(max(t - s, 0), e - s), 3)
        a += e - s
    raise SystemExit(f"time {t} is not in the cut")


# (src_start, src_end, line1, line2, y)  — words exactly as spoken (ASR checked by two models)
CAPS = [
    (1.22, 3.10, "БҮГІНГІ ПАЙДАМ", "580 ДОЛЛАР", 1240),
    (3.10, 4.30, "300 МЫҢ ТЕҢГЕГЕ", "ЖАҚЫН", 1240),
    (4.80, 7.00, "БІР КҮНДІК ПАЙДАНЫ", "НЕ ІСТЕЙМІН?", 1240),
    (9.90, 12.50, "БІР АДАМДАРДЫ", "ҚУАНТАТЫН БОЛАМЫН", 1240),
    (34.10, 35.20, "БІР ГҮЛ АЛСАМ", "БОЛА МА?", 1300),
    (39.40, 41.90, "РАХМЕТ КӨП,", "АПА", 1300),
    (56.55, 58.15, "ЖАҢА МЕНІҢ ІНІМЕ", "КӨМЕКТЕСКЕН ЕКЕНСІЗ", 1300),
    (60.41, 63.90, "БІР КҮНДІК ТАБЫСЫҢЫЗ", "ҚАНША?", 1250),
    (66.10, 68.30, "10 МЫҢ...", "20 МЫҢ", 1250),
    (74.80, 76.30, "«МАМАМНЫҢ", "ТУҒАН КҮНІ» ДЕГЕН", 1250),
    (79.20, 81.42, "ОНДА МЕН СІЗГЕ", "КӨМЕКТЕСКІМ КЕЛІП ТҰР", 1250),
    (86.70, 90.40, "СОЛ ТАБЫСТЫҢ ЕКІ ЕСЕСІН", "БЕРГІМ КЕЛІП ТҰР", 1250),
    (95.70, 97.00, "КӨМЕКТЕСЕТІНДЕР", "АЗ", 1300),
    (107.00, 110.10, "МАҒАН ТІРКЕЛ ДЕ", "20 МЫҢ ТЕҢГЕ ҰТЫП АЛ", 1250),
    (111.50, 112.62, "БҮГІНГІ КҮННІҢ", "ЖЕҢІМПАЗЫН АНЫҚТАЙМЫЗ", 1250),
    (129.60, 131.35, "ЖЕКЕГЕ ЖАЗАМЫН", "ҚАЗІР", 1380),
    (136.62, 139.76, "ТІРКЕЛГЕНІҢ ҮШІН", "АҚШАЛАЙ СЫЙЛЫҚ АЛАСЫҢ", 1250),
    (140.06, 142.50, "ОЛ ҮШІН ТЕК ҚАНА", "МАҒАН ТІРКЕЛСЕҢ БОЛДЫ", 1250),
]

# camera: per source range -> (origin x, origin y, zoom A, zoom B); A/B alternate on every jump cut
SHOTS = [(1.0, 12.4, 500, 640, 1.0, 1.1), (15.5, 31.9, 700, 820, 1.18, 1.3), (31.9, 37.4, 540, 900, 1.05, 1.12),
         (37.4, 42.0, 700, 820, 1.18, 1.3), (44.5, 58.2, 640, 860, 1.12, 1.25), (60.3, 60.6, 640, 860, 1.12, 1.12),
         (60.6, 91.4, 640, 560, 1.0, 1.1), (91.4, 106.0, 560, 800, 1.15, 1.27), (106.8, 117.0, 540, 560, 1.0, 1.1),
         (117.0, 134.0, 540, 960, 1.0, 1.12), (135.8, 143.0, 540, 640, 1.0, 1.08)]
EMPH = [2.10, 6.24, 34.4, 57.0, 66.17, 79.6, 89.2, 108.6, 138.78]  # punch-in on the stressed word


def shot(t):
    for a, b, x, y, za, zb in SHOTS:
        if a <= t < b:
            return x, y, za, zb
    raise SystemExit(f"no shot for {t}")


CAM = []
for i, (s, e) in enumerate(SEGS):
    x, y, za, zb = shot(s + 0.01)
    z = za if i % 2 == 0 else zb
    CAM.append([STARTS[i], z, x, y, "snap"])
    if e - s > 2.5:  # slow push inside a long take keeps it alive
        CAM.append([STARTS[i] + 0.04, round(z + 0.05, 3), x, y, "push"])
for t in [31.95, 60.62, 91.42, 135.9]:  # scene changes inside a kept segment
    x, y, za, zb = shot(t)
    CAM.append([tm(t), za, x, y, "snap"])
    CAM.append([tm(t) + 0.04, round(za + 0.05, 3), x, y, "push"])
for t in EMPH:
    x, y, za, zb = shot(t)
    CAM.append([tm(t), round(zb + 0.08, 3), x, y, "snap"])
    CAM.append([tm(t) + 0.04, round(zb + 0.12, 3), x, y, "push"])
CAM.sort(key=lambda c: c[0])


def esc(s):
    return s.replace("&", "&amp;").replace("<", "&lt;")


def cap_html(i, l1, l2, y):
    s1 = int(min(96, 790 / (len(l1) * 0.70)))
    s2 = int(min(78, s1 * 0.86, 790 / (len(l2) * 0.70)))
    letters = "".join(f'<span class="ch">{esc(c) if c != " " else "&nbsp;"}</span>' for c in l2)
    return (f'<div class="cap" id="c{i}" style="top:{y}px"><div class="l1" style="font-size:{s1}px">{esc(l1)}</div>'
            f'<div class="l2" style="font-size:{s2}px">{letters}</div></div>')


caps = "\n".join(cap_html(i, *c[2:]) for i, c in enumerate(CAPS))
CC = [[tm(s), tm(e)] for s, e, *_ in CAPS]
for (a, b), c in zip(CC, CAPS):
    assert b - a > 0.6, f"caption too short after cut: {c}"

html = f"""<!doctype html>
<html lang="kk">
<head>
<meta charset="UTF-8" />
<meta name="viewport" content="width=1080, height=1920" />
<script src="https://cdn.jsdelivr.net/npm/gsap@3.15.0/dist/gsap.min.js"></script>
<style>
@font-face{{font-family:"Montserrat KZ";src:url(assets/fonts/montserrat.ttf) format("truetype");font-weight:100 900;font-display:block}}
*{{margin:0;padding:0;box-sizing:border-box}}
html,body{{width:1080px;height:1920px;overflow:hidden;background:#000}}
#root{{position:relative;width:1080px;height:1920px;overflow:hidden;font-family:"Montserrat KZ"}}
#cam{{position:absolute;inset:0}}
#cam video{{position:absolute;inset:0;width:1080px;height:1920px;object-fit:cover}}
.layer{{position:absolute;inset:0;pointer-events:none}}
.cap{{position:absolute;left:60px;right:60px;white-space:nowrap;text-align:center;opacity:0}}
.l1,.l2{{font-weight:900;text-transform:uppercase;line-height:1.08;letter-spacing:.01em;-webkit-text-stroke:9px #111;paint-order:stroke fill;
  text-shadow:0 6px 18px rgba(0,0,0,.55)}}
.l1{{color:#FFE680}}
.l2{{color:#fff;margin-top:4px}}
.ch{{opacity:0}}
#proof{{position:absolute;inset:0;opacity:0;background:rgba(6,8,12,.72)}}
#proof .card{{position:absolute;left:50%;top:330px;width:700px;margin-left:-350px;border-radius:34px;overflow:hidden;box-shadow:0 30px 80px rgba(0,0,0,.6);border:4px solid #fff}}
#proof .card img{{display:block;width:100%}}
#proof .lbl{{position:absolute;left:0;right:0;top:190px;text-align:center;font:900 64px/1 "Montserrat KZ";color:#FFE680;-webkit-text-stroke:8px #111;paint-order:stroke fill}}
</style>
</head>
<body>
<div id="root" data-composition-id="main" data-start="0" data-duration="{DUR}" data-width="1080" data-height="1920">
  <div id="cam"><video id="src" class="clip" src="assets/edit.mp4" data-start="0" data-duration="{DUR}" data-track-index="0" data-has-audio="true"></video></div>
  <div class="layer clip" id="pf" data-start="0" data-duration="{DUR}" data-track-index="2"><div id="proof"><div class="lbl">ЖЕҢІМПАЗҒА ЖІБЕРІЛДІ</div><div class="card"><img src="assets/receipt.jpg" alt="Kaspi чек 20 000 ₸"></div></div></div>
  <div class="layer clip" id="caps" data-start="0" data-duration="{DUR}" data-track-index="1">
{caps}
  </div>
</div>
<script>
const tl = gsap.timeline({{ paused: true }});
const CAPS = {json.dumps(CC)};
const CAM = {json.dumps(CAM)};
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
  const out = Math.min(e + 0.3, next);
  tl.fromTo(id, {{ opacity: 0 }}, {{ opacity: 1, duration: 0.01 }}, s);
  tl.fromTo(id + " .l1", {{ scale: 0.7, y: 20 }}, {{ scale: 1, y: 0, duration: 0.2, ease: "back.out(2)", immediateRender: false }}, s);
  const n = document.querySelectorAll(id + " .ch").length;
  const st = Math.min(0.035, Math.max(0.012, (e - s - 0.35) * 0.6 / n));
  tl.fromTo(id + " .ch", {{ opacity: 0 }}, {{ opacity: 1, duration: 0.01, stagger: st, immediateRender: false }}, s + 0.16);
  tl.to(id, {{ opacity: 0, duration: 0.08 }}, out - 0.08);
}});
const P0 = {tm(133.45)}, P1 = {tm(135.80)};
tl.fromTo("#proof", {{ opacity: 0 }}, {{ opacity: 1, duration: 0.15 }}, P0);
tl.fromTo("#proof .card", {{ scale: 0.6, y: 120, rotation: -4 }}, {{ scale: 1, y: 0, rotation: 0, duration: 0.35, ease: "back.out(1.6)", immediateRender: false }}, P0);
tl.fromTo("#proof .lbl", {{ scale: 0.5, opacity: 0 }}, {{ scale: 1, opacity: 1, duration: 0.25, ease: "back.out(2)", immediateRender: false }}, P0 + 0.2);
tl.fromTo("#proof .card", {{ scale: 1 }}, {{ scale: 1.04, duration: 1.8, ease: "sine.inOut", immediateRender: false }}, P0 + 0.4);
tl.to("#proof", {{ opacity: 0, duration: 0.12 }}, P1 - 0.12);
window.__timelines = window.__timelines || {{}};
window.__timelines["main"] = tl;
tl.seek(0);
</script>
</body>
</html>
"""
open(os.path.join(P, "index.html"), "w", encoding="utf-8").write(html)
open(os.path.join(P, "meta.json"), "w").write('{"name":"j17"}')
json.dump({"segs": SEGS, "starts": STARTS, "caps": [[tm(s), tm(e), a, b] for s, e, a, b, _ in CAPS], "dur": DUR},
          open(os.path.join(B, "timing.json"), "w"), ensure_ascii=False, indent=1)
print("dur", DUR, "caps", len(CAPS), "cam", len(CAM))
