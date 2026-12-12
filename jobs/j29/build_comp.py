#!/usr/bin/env python3
"""j29 — ad reel «50$ → 198$». Ref language (ref9 'after'): warm grade, small lowercase captions, keyword in yellow
caps, big numbers behind the subject (cutout), clean full-screen white end card. All times = EDIT seconds."""
import json, os, shutil

HERE = os.path.dirname(os.path.abspath(__file__)); P = os.path.join(HERE, "hf"); B = os.path.join(HERE, "build")
FONTS = os.path.join(HERE, "..", "..", "assets", "fonts"); os.makedirs(os.path.join(P, "assets", "fonts"), exist_ok=True)
for a, b in (("Oswald[wght].ttf", "oswald.ttf"), ("GolosText[wght].ttf", "golos.ttf")):
    shutil.copy(os.path.join(FONTS, a), os.path.join(P, "assets", "fonts", b))
ed = os.path.join(P, "assets", "edit.mp4")
if not os.path.exists(ed) or os.path.getmtime(ed) < os.path.getmtime(os.path.join(B, "edit.mov")):
    os.system(f"ffmpeg -v error -y -i {B}/edit.mov -c:v libx264 -crf 12 -preset medium -g 30 -pix_fmt yuv420p -colorspace bt709 "
              f"-color_trc bt709 -color_primaries bt709 -c:a aac -b:a 320k {ed}")
EDIT = 41.40; END_HOLD = 1.6; DUR = round(EDIT + END_HOLD, 3)
M = {o["label"]: o for o in json.load(open(os.path.join(B, "map.json")))}

# captions: (start, end, text, kind) kind w = small white lowercase, k = yellow keyword caps
CAPS = [
    (0.00, 0.80, "мен бүгін", "w"), (0.80, 1.94, "50 доллардан", "w"), (1.94, 2.38, "салып", "w"),
    (2.38, 3.48, "198 доллар", "w"), (3.48, 4.20, "ТАЗА ЖАСАДЫМ", "k"), (4.20, 4.86, "және барлығын", "w"),
    (4.86, 5.90, "ШЫҒАРЫП АЛДЫМ", "k"), (5.96, 6.80, "достар, мына", "w"), (6.80, 7.42, "РЕАЛЬНЫЙ СЧЁТ", "k"),
    (7.42, 8.24, "ешқандай", "w"), (8.24, 9.06, "демо-пемо емес", "w"), (9.06, 10.48, "міне, пополнение", "w"),
    (10.48, 11.62, "248 доллар", "w"), (11.62, 13.30, "моментально салдым бүгін", "w"),
    (13.30, 14.86, "және моментально ақшамды", "w"), (14.86, 15.58, "эфирдің көзінше", "w"), (15.58, 15.95, "шығарып отырмын", "w"),
    (16.04, 16.94, "егер де дәл осылай", "w"), (16.94, 17.46, "МЕНІМЕН БІРГЕ", "k"), (17.46, 18.45, "сауда жасағың келсе", "w"),
    (18.68, 19.66, "нақты қай жерден", "w"), (19.66, 20.07, "КІРУ КЕРЕК", "k"), (20.07, 20.54, "қай жерден", "w"),
    (20.54, 20.95, "ШЫҒУ", "k"), (20.95, 22.14, "барлығын толығымен айтып", "w"), (22.14, 22.75, "түсіндіремін", "w"),
    (22.75, 23.45, "КӨРСЕТЕМІН", "k"), (23.54, 24.71, "достар, сонымен қатар", "w"), (24.71, 25.71, "дәл бүгін", "w"),
    (25.71, 26.89, "менің VIP каналыма", "w"), (26.89, 27.91, "тіркелген жандарға", "w"), (27.91, 28.54, "тағы да", "w"),
    (28.54, 29.09, "50 доллар", "w"), (29.09, 30.20, "беретін боламын", "w"), (30.23, 30.70, "сол себепті", "w"),
    (30.70, 31.04, "БҮГІН", "k"), (31.04, 32.55, "тіркеліп үлгеріп қалыңыздар", "w"),
    (32.76, 33.67, "бүгін сағат сегізінде", "w"), (33.67, 34.34, "сабағым болады", "w"), (34.34, 35.31, "сол сабағымда күтемін", "w"),
    (35.31, 36.38, "астында «Подробнее»", "w"), (36.38, 37.30, "батырмасын басып", "w"), (37.30, 38.49, "форманы толтырсаңыздар", "w"),
    (38.49, 39.03, "менің", "w"), (39.03, 39.63, "ЖАБЫҚ ЧАТЫМА", "k"), (39.63, 40.20, "қосыласыздар", "w"),
]
for (a, b, *_), (c, d, *_) in zip(CAPS, CAPS[1:]):
    assert c >= b - 0.01 and b - a >= 0.3, (a, b, c)
T = dict(n50=0.80, n198=2.38, net=3.48, out=4.86, real=6.80, demo=8.24, emes=8.84, n248=10.48, live=14.86, shot2=16.04,
         kiru=19.66, shygu=20.54, vip=26.25, plus50=28.54, today=30.70, t20=32.99, btn=35.31, tap=36.95, form=37.30,
         chat=39.03, card=40.20, end=DUR)
cutA7, cutB2 = M["A7"], M["B2"]


def esc(s):
    return s.replace("&", "&amp;").replace("<", "&lt;")


def fs(t, k):
    return min(104, int(900 / (len(t) * 0.56))) if k == "k" else min(58, int(930 / (len(t) * 0.63)))
caps_html = "\n".join(f'<div class="cap {k}" id="c{i}"><span style="font-size:{fs(t, k)}px">{esc(t)}</span></div>' for i, (a, b, t, k) in enumerate(CAPS))
html = f"""<!doctype html>
<html lang="kk"><head><meta charset="UTF-8" /><meta name="viewport" content="width=1080, height=1920" />
<script src="https://cdn.jsdelivr.net/npm/gsap@3.15.0/dist/gsap.min.js"></script>
<style>
@font-face{{font-family:"Oswald KZ";src:url(assets/fonts/oswald.ttf) format("truetype");font-weight:200 700;font-display:block}}
@font-face{{font-family:"Golos KZ";src:url(assets/fonts/golos.ttf) format("truetype");font-weight:400 900;font-display:block}}
*{{margin:0;padding:0;box-sizing:border-box}}
html,body{{width:1080px;height:1920px;overflow:hidden;background:#000}}
#root{{position:relative;width:1080px;height:1920px;overflow:hidden}}
#cam{{position:absolute;inset:0;transform-origin:540px 860px}}
#cam video{{position:absolute;left:0;top:0;width:1080px;height:1920px;object-fit:cover}}
.behind{{position:absolute;left:0;right:0;text-align:center;font:700 330px/1 "Oswald KZ";color:#fff;letter-spacing:-.01em;opacity:0;
  text-shadow:0 0 60px rgba(255,255,255,.35)}}
.behind.y{{color:#FFD43B;text-shadow:0 0 70px rgba(255,212,59,.35)}}
.layer{{position:absolute;inset:0;pointer-events:none}}
.cap{{position:absolute;left:60px;right:60px;top:1280px;text-align:center;opacity:0;white-space:nowrap}}
.cap.w span{{font:700 58px/1.1 "Golos KZ";color:#fff;text-shadow:0 3px 14px rgba(0,0,0,.55),0 1px 2px rgba(0,0,0,.7)}}
.cap.k span{{display:inline-block;font:700 104px/1 "Oswald KZ";color:#FFD43B;text-transform:uppercase;letter-spacing:.01em;
  text-shadow:0 4px 20px rgba(0,0,0,.45);padding:0 18px 6px;background:linear-gradient(transparent 62%,rgba(255,212,59,.28) 62%)}}
.num{{position:absolute;left:0;right:0;text-align:center;opacity:0;font:700 250px/1 "Oswald KZ";color:#fff;text-shadow:0 10px 40px rgba(0,0,0,.45)}}
.num small{{display:block;font:700 46px/1 "Golos KZ";letter-spacing:.22em;color:#fff;opacity:.92;margin-top:18px;text-shadow:0 3px 14px rgba(0,0,0,.6)}}
.num.g{{color:#5BFF9C}}
#demo{{position:absolute;left:0;right:0;top:420px;text-align:center;opacity:0}}
#demo b{{position:relative;display:inline-block;font:700 230px/1 "Oswald KZ";color:#fff;text-shadow:0 10px 40px rgba(0,0,0,.45)}}
#demo .strike{{position:absolute;left:-4%;top:52%;height:22px;width:108%;background:#FF4B4B;transform-origin:0 50%;transform:scaleX(0);border-radius:11px;
  box-shadow:0 6px 24px rgba(255,75,75,.45)}}
#demo i{{display:block;font:normal 700 64px/1 "Golos KZ";letter-spacing:.3em;color:#FF6B6B;margin-top:20px;opacity:0;text-shadow:0 3px 14px rgba(0,0,0,.5)}}
#live{{position:absolute;left:64px;top:150px;opacity:0;display:flex;align-items:center;gap:16px;background:rgba(14,14,16,.72);
  border-radius:16px;padding:14px 26px 16px 22px;font:800 40px "Golos KZ";color:#fff;letter-spacing:.12em}}
#live .dot{{width:22px;height:22px;border-radius:50%;background:#FF3B30;box-shadow:0 0 18px rgba(255,59,48,.8)}}
#cta{{position:absolute;left:50%;top:1500px;width:640px;margin-left:-320px;opacity:0;text-align:center}}
#cta .btn{{position:relative;overflow:hidden;background:#fff;color:#111;border-radius:22px;padding:26px 0 30px;font:800 54px "Golos KZ";
  box-shadow:0 18px 50px rgba(0,0,0,.35)}}
#cta .rip{{position:absolute;left:50%;top:50%;width:160px;height:160px;margin:-80px;border-radius:50%;background:rgba(0,0,0,.12);opacity:0}}
#cta svg{{width:60px;height:60px;margin-top:18px;filter:drop-shadow(0 3px 8px rgba(0,0,0,.5))}}
#form{{position:absolute;left:50%;top:330px;width:700px;margin-left:-350px;opacity:0;background:rgba(255,255,255,.96);border-radius:30px;
  padding:34px 40px 38px;box-shadow:0 30px 80px rgba(0,0,0,.35)}}
#form .row{{height:74px;border-radius:16px;background:#F1F2F4;margin-top:18px;display:flex;align-items:center;padding:0 26px;
  font:700 38px "Golos KZ";color:#1a1a1a;overflow:hidden}}
#form .row:first-child{{margin-top:0}}
#form .fill{{white-space:nowrap;overflow:hidden;width:0}}
#form .ok{{margin-left:auto;width:44px;height:44px;border-radius:50%;background:#22C55E;opacity:0;display:flex;align-items:center;justify-content:center}}
#form .ok svg{{width:28px;height:28px}}
#card{{position:absolute;inset:0;opacity:0;background:#F6F5F2;display:flex;flex-direction:column;align-items:center;justify-content:center}}
#card .ic{{width:200px;height:200px;border-radius:56px;background:#111;display:flex;align-items:center;justify-content:center;box-shadow:0 26px 60px rgba(0,0,0,.25)}}
#card .ic svg{{width:110px;height:110px}}
#card h1{{font:700 150px/1 "Oswald KZ";color:#111;margin-top:56px;letter-spacing:.01em}}
#card p{{font:600 50px/1.3 "Golos KZ";color:#555;margin-top:22px;text-align:center}}
#card p b{{color:#111}}
#card .btn2{{margin-top:70px;background:#111;color:#fff;border-radius:24px;padding:28px 76px 32px;font:800 54px "Golos KZ";position:relative;overflow:hidden}}
#card .btn2 .sh{{position:absolute;top:-20%;bottom:-20%;width:120px;left:-160px;background:linear-gradient(90deg,transparent,rgba(255,255,255,.35),transparent);transform:skewX(-20deg)}}
#card .bye{{font:600 44px "Golos KZ";color:#777;margin-top:46px}}
</style></head><body>
<div id="root" data-composition-id="main" data-start="0" data-duration="{DUR}" data-width="1080" data-height="1920">
  <div id="cam">
    <video id="src" class="clip" src="assets/edit.mp4" data-start="0" data-duration="{EDIT}" data-track-index="0" data-has-audio="true"></video>
    <div class="layer clip" id="bh" data-start="0" data-duration="{DUR}" data-track-index="1">
      <div class="behind" id="bvip" style="top:430px">VIP</div>
      <div class="behind y" id="b50" style="top:430px">+$50</div>
      <div class="behind" id="b20" style="top:400px">20:00</div>
    </div>
    <video class="clip" id="cA7" src="assets/cutA7.webm" data-start="{cutA7['t0']}" data-duration="{round(cutA7['t1'] - cutA7['t0'], 4)}" data-track-index="2" muted></video>
    <video class="clip" id="cB2" src="assets/cutB2.webm" data-start="{cutB2['t0']}" data-duration="{round(cutB2['t1'] - cutB2['t0'], 4)}" data-track-index="3" muted></video>
  </div>
  <div class="layer clip" id="gfx" data-start="0" data-duration="{DUR}" data-track-index="4">
    <div class="num" id="n1" style="top:300px"><span id="n1v">$50</span><small id="n1s">САЛДЫМ</small></div>
    <div id="demo"><b>ДЕМО<span class="strike"></span></b><i>ЕМЕС</i></div>
    <div class="num" id="n2" style="top:300px"><span id="n2v">$248</span><small>ПОПОЛНЕНИЕ</small></div>
    <div id="live"><span class="dot"></span>ЭФИР</div>
    <div id="form"><div class="row"><span class="fill" id="f1">Аты-жөні</span><span class="ok">{'<svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7" fill="none" stroke="#fff" stroke-width="3.4" stroke-linecap="round" stroke-linejoin="round"/></svg>'}</span></div>
      <div class="row"><span class="fill" id="f2">+7 ••• ••• •• ••</span><span class="ok">{'<svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7" fill="none" stroke="#fff" stroke-width="3.4" stroke-linecap="round" stroke-linejoin="round"/></svg>'}</span></div></div>
    <div id="cta"><div class="btn">Подробнее<div class="rip"></div></div>
      <svg viewBox="0 0 24 24"><path d="M12 4v15M5.5 12.5L12 19l6.5-6.5" fill="none" stroke="#fff" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/></svg></div>
  </div>
  <div class="layer clip" id="caps" data-start="0" data-duration="{DUR}" data-track-index="5">
{caps_html}
  </div>
  <div class="layer clip" id="endc" data-start="0" data-duration="{DUR}" data-track-index="6">
    <div id="card">
      <div class="ic"><svg viewBox="0 0 24 24"><rect x="5" y="10.5" width="14" height="10" rx="2.4" fill="#fff"/><path d="M8.2 10.5V8a3.8 3.8 0 0 1 7.6 0v2.5" fill="none" stroke="#fff" stroke-width="2.2"/></svg></div>
      <h1>ЖАБЫҚ ЧАТ</h1>
      <p>Бүгін сағат <b>20:00</b> — сабақ</p>
      <div class="btn2">Подробнее ↓<div class="sh"></div></div>
      <div class="bye">сіздерді күтемін</div>
    </div>
  </div>
</div>
<script>
const tl = gsap.timeline({{ paused: true }});
const T = {json.dumps(T)}; const DUR = {DUR};
const CAPS = {json.dumps([[a, b, k] for a, b, t, k in CAPS])};
// camera: gentle push inside talking shots only (no zoom spam); hard cuts carry the rhythm
[[{M['B1a']['t0']}, {M['B1b']['t1']}], [{M['A7']['t0']}, {M['A8']['t1']}], [{M['B2']['t0']}, {M['B4']['t1']}]].forEach(([a, b]) => {{
  tl.fromTo("#cam", {{ scale: 1.0 }}, {{ scale: 1.045, duration: b - a, ease: "none", immediateRender: false }}, a);
}});
tl.set("#cam", {{ scale: 1 }}, {M['A8']['t0']}); tl.set("#cam", {{ scale: 1 }}, {M['B3']['t0']});
CAPS.forEach(([s, e, k], i) => {{
  const id = "#c" + i;
  tl.fromTo(id, {{ opacity: 0, y: 14, scale: k === "k" ? 0.86 : 0.96 }}, {{ opacity: 1, y: 0, scale: 1, duration: k === "k" ? 0.22 : 0.16,
    ease: k === "k" ? "back.out(1.7)" : "power3.out" }}, s);
  tl.to(id, {{ opacity: 0, duration: 0.06 }}, e - 0.06);
}});
// hook: $50 -> $198
tl.fromTo("#n1", {{ opacity: 0, y: 40, filter: "blur(10px)" }}, {{ opacity: 1, y: 0, filter: "blur(0px)", duration: 0.32, ease: "power3.out" }}, T.n50);
const c1 = {{ v: 50 }};
tl.fromTo(c1, {{ v: 50 }}, {{ v: 198, duration: 0.95, ease: "power2.inOut", immediateRender: false,
  onUpdate: () => {{ document.getElementById("n1v").textContent = "$" + Math.round(c1.v); }} }}, T.n198);
tl.to("#n1", {{ color: "#5BFF9C", duration: 0.25 }}, T.n198 + 0.7);
tl.fromTo("#n1", {{ scale: 1 }}, {{ scale: 1.08, duration: 0.14, yoyo: true, repeat: 1, ease: "power2.out", immediateRender: false }}, T.n198 + 0.95);
tl.set("#n1s", {{ textContent: "ТАЗА ПАЙДА" }}, T.net);
tl.fromTo("#n1s", {{ opacity: 0, y: 10 }}, {{ opacity: 0.92, y: 0, duration: 0.2, immediateRender: false }}, T.net);
tl.to("#n1", {{ opacity: 0, y: -30, filter: "blur(8px)", duration: 0.28, ease: "power2.in" }}, T.out - 0.1);
// real account: ДЕМО struck out
tl.fromTo("#demo", {{ opacity: 0, y: 30 }}, {{ opacity: 1, y: 0, duration: 0.25, ease: "power3.out" }}, T.real);
tl.fromTo("#demo .strike", {{ scaleX: 0 }}, {{ scaleX: 1, duration: 0.28, ease: "power3.inOut", immediateRender: false }}, T.demo);
tl.fromTo("#demo i", {{ opacity: 0, y: 12 }}, {{ opacity: 1, y: 0, duration: 0.2, immediateRender: false }}, T.emes);
tl.to("#demo", {{ opacity: 0, y: -24, duration: 0.25, ease: "power2.in" }}, 9.0);
// $248 deposit
tl.fromTo("#n2", {{ opacity: 0, y: 40, filter: "blur(10px)" }}, {{ opacity: 1, y: 0, filter: "blur(0px)", duration: 0.32, ease: "power3.out" }}, T.n248);
tl.to("#n2", {{ opacity: 0, y: -30, filter: "blur(8px)", duration: 0.28, ease: "power2.in" }}, 13.2);
// ЭФИР badge while he says «эфирдің көзінше»
tl.fromTo("#live", {{ opacity: 0, x: -30 }}, {{ opacity: 1, x: 0, duration: 0.25, ease: "power3.out" }}, T.live);
tl.fromTo("#live .dot", {{ opacity: 1 }}, {{ opacity: 0.25, duration: 0.4, yoyo: true, repeat: 1, ease: "sine.inOut", immediateRender: false }}, T.live + 0.3);
tl.to("#live", {{ opacity: 0, duration: 0.12 }}, 15.9);
// behind the subject: VIP -> +$50, then 20:00
tl.fromTo("#bvip", {{ opacity: 0, y: 60, scale: 0.92 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.4, ease: "power3.out" }}, T.vip);
tl.to("#bvip", {{ opacity: 0, y: -40, duration: 0.22, ease: "power2.in" }}, T.plus50 - 0.2);
tl.fromTo("#b50", {{ opacity: 0, y: 60, scale: 0.92 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.4, ease: "power3.out" }}, T.plus50);
tl.to("#b50", {{ opacity: 0, duration: 0.2 }}, {M['A7']['t1']} - 0.2);
tl.fromTo("#b20", {{ opacity: 0, y: 60, scale: 0.92 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.4, ease: "power3.out" }}, T.t20);
tl.to("#b20", {{ opacity: 0, duration: 0.2 }}, {M['B2']['t1']} - 0.2);
// CTA: button points to the real ad button below, tap, form fills, then end card
tl.fromTo("#cta", {{ opacity: 0, y: 60 }}, {{ opacity: 1, y: 0, duration: 0.35, ease: "power3.out" }}, T.btn);
tl.fromTo("#cta svg", {{ y: 0 }}, {{ y: 14, duration: 0.45, yoyo: true, repeat: 3, ease: "sine.inOut", immediateRender: false }}, T.btn + 0.35);
tl.fromTo("#cta .btn", {{ scale: 1 }}, {{ scale: 0.94, duration: 0.09, yoyo: true, repeat: 1, immediateRender: false }}, T.tap);
tl.fromTo("#cta .rip", {{ opacity: 1, scale: 0.2 }}, {{ opacity: 0, scale: 4, duration: 0.5, ease: "power2.out", immediateRender: false }}, T.tap);
tl.to("#cta", {{ opacity: 0, y: 30, duration: 0.22 }}, T.form - 0.05);
tl.fromTo("#form", {{ opacity: 0, y: 50 }}, {{ opacity: 1, y: 0, duration: 0.3, ease: "power3.out" }}, T.form - 0.05);
tl.fromTo("#f1", {{ width: 0 }}, {{ width: 300, duration: 0.45, ease: "steps(9)", immediateRender: false }}, T.form + 0.15);
tl.fromTo("#form .row:nth-child(1) .ok", {{ opacity: 0, scale: 0 }}, {{ opacity: 1, scale: 1, duration: 0.2, ease: "back.out(3)", immediateRender: false }}, T.form + 0.62);
tl.fromTo("#f2", {{ width: 0 }}, {{ width: 400, duration: 0.5, ease: "steps(12)", immediateRender: false }}, T.form + 0.7);
tl.fromTo("#form .row:nth-child(2) .ok", {{ opacity: 0, scale: 0 }}, {{ opacity: 1, scale: 1, duration: 0.2, ease: "back.out(3)", immediateRender: false }}, T.form + 1.25);
tl.to("#form", {{ opacity: 0, y: -30, duration: 0.25 }}, T.chat - 0.1);
tl.fromTo("#card", {{ opacity: 0, y: 140 }}, {{ opacity: 1, y: 0, duration: 0.5, ease: "power4.out" }}, T.card);
tl.from("#card .ic", {{ scale: 0.6, opacity: 0, duration: 0.4, ease: "back.out(2)" }}, T.card + 0.15);
tl.from("#card h1", {{ y: 40, opacity: 0, duration: 0.35, ease: "power3.out" }}, T.card + 0.25);
tl.from("#card p", {{ y: 30, opacity: 0, duration: 0.3, ease: "power3.out" }}, T.card + 0.35);
tl.from("#card .btn2", {{ y: 30, opacity: 0, duration: 0.3, ease: "power3.out" }}, T.card + 0.45);
tl.from("#card .bye", {{ opacity: 0, duration: 0.3 }}, T.card + 0.6);
// card hold breathes (no frozen frames)
tl.fromTo("#card .ic", {{ scale: 1 }}, {{ scale: 1.06, duration: DUR - T.card - 0.6, ease: "sine.inOut", immediateRender: false }}, T.card + 0.6);
tl.fromTo("#card h1", {{ letterSpacing: "0.01em" }}, {{ letterSpacing: "0.035em", duration: DUR - T.card - 0.6, ease: "sine.inOut", immediateRender: false }}, T.card + 0.6);
tl.fromTo("#card .btn2 .sh", {{ x: 0 }}, {{ x: 900, duration: 0.9, ease: "power2.inOut", immediateRender: false }}, T.card + 0.9);
window.__timelines = window.__timelines || {{}};
window.__timelines["main"] = tl;
tl.seek(0);
</script></body></html>"""
open(os.path.join(P, "index.html"), "w", encoding="utf-8").write(html)
open(os.path.join(P, "meta.json"), "w").write('{"name":"j29"}')
json.dump({"T": T, "dur": DUR}, open(os.path.join(B, "timing.json"), "w"), indent=1)
print("dur", DUR)
