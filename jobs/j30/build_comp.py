#!/usr/bin/env python3
"""j30 — premium edit «Эфирдегі ұтыс»: live giveaway, countdown, winner call. Documentary language: film grade,
sentence captions, restrained titles, countdown numerals synced to his voice, slow pushes on static shots. EDIT seconds."""
import json, os, shutil

HERE = os.path.dirname(os.path.abspath(__file__)); P = os.path.join(HERE, "hf"); B = os.path.join(HERE, "build")
FONTS = os.path.join(HERE, "..", "..", "assets", "fonts"); os.makedirs(os.path.join(P, "assets", "fonts"), exist_ok=True)
for a, b in (("Oswald[wght].ttf", "oswald.ttf"), ("GolosText[wght].ttf", "golos.ttf")):
    shutil.copy(os.path.join(FONTS, a), os.path.join(P, "assets", "fonts", b))
ed = os.path.join(P, "assets", "edit.mp4")
if not os.path.exists(ed) or os.path.getmtime(ed) < os.path.getmtime(os.path.join(B, "edit.mov")):
    os.system(f"ffmpeg -v error -y -i {B}/edit.mov -c:v libx264 -crf 12 -preset medium -g 30 -pix_fmt yuv420p -colorspace bt709 "
              f"-color_trc bt709 -color_primaries bt709 -c:a aac -b:a 320k {ed}")
M = {o["label"]: o for o in json.load(open(os.path.join(B, "map.json")))}
EDIT = M["P15b"]["t1"]; HOLD = 1.8; DUR = round(EDIT + HOLD, 3)

CAPS = [
    (0.05, 1.95, "Міне, осы кісі ұтып алды!", ""),
    (2.95, 5.75, "Сіздермен де, өзім ғана алмай, бөлісіп отырайын дедім.", ""),
    (5.80, 9.40, "Достар, елу доллар берейін деп жатырмын.", ""),
    (9.40, 10.62, "Барлығы әділ.", ""),
    (10.62, 11.86, "«Стоп» деп жазыңыздаршы, достар.", ""),
    (11.88, 13.98, "Стоп, стоп, стоп деп жазыңыздаршы!", ""),
    (14.04, 14.90, "Неше секунд санайын?", ""),
    (14.92, 17.02, "Он секунд, достар.", ""),
    (17.05, 17.85, "Бастаймыз.", ""),
    (32.05, 33.40, "Лаура деген ханым…", ""),
    (33.45, 35.30, "Міне, осы кісі ұтып алды!", ""),
    (35.30, 38.60, "Лаура ханым, барсыз ба эфирде?", ""),
    (38.70, 40.85, "Видеозвонокпен звондап жіберейін.", ""),
    (40.90, 41.55, "Сәлеметсіз бе!", ""),
    (41.60, 44.65, "Қалайсыз, Лаура ханым?", ""),
    (44.75, 46.40, "VIP каналда барсыз ба?", ""),
    (46.50, 48.22, "— Иә, иә, бармын.", "her"),
    (48.30, 50.25, "Онда сіздің шотыңызға салып берейік пе?", ""),
    (50.35, 53.42, "— Өйткені таныстарымда бар, сіздерді мақтайды.", "her"),
    (53.50, 56.88, "— «Сигнал келді» деп хабарласып жатады.", "her"),
    (56.95, 59.72, "Сіздерге 5 000 доллар тұратын білімдерді төгіп-шашып беремін.", ""),
]
for (a, b, *_), (c, d, *_) in zip(CAPS, CAPS[1:]):
    assert c >= b - 0.01 and b - a >= 0.4, (a, b, c)
COUNT = [17.92, 18.60, 19.70, 20.84, 21.96, 23.10, 24.60, 26.00, 27.40, 29.90]   # бір … он, as he says them
T = dict(title=M["P2a"]["t0"], live=M["P3"]["t0"], liveOut=M["P10"]["t0"], win=31.0, call=M["P10"]["t0"], conn=M["P11"]["t0"],
         callOut=M["P12b"]["t1"], her=M["P13"]["t0"], herOut=M["P14"]["t1"], fish=60.15, rod=60.70, end=EDIT)


def esc(s):
    return s.replace("&", "&amp;").replace("<", "&lt;")


caps = "\n".join(f'<div class="cap {k}" id="c{i}">{esc(t)}</div>' for i, (a, b, t, k) in enumerate(CAPS))
nums = "".join(f'<div class="cn" id="n{i + 1}">{i + 1}</div>' for i in range(10))
PUSH = [(M[k]["t0"], M[k]["t1"], z) for k, z in (("HOOK", 1.06), ("P2a", 1.04), ("P2b", 1.05), ("P3", 1.06), ("P4", 1.05), ("P7", 1.14),
                                                  ("P8", 1.06), ("P9", 1.08), ("P10", 1.05), ("P11", 1.06), ("P12", 1.05), ("P12b", 1.05),
                                                  ("P13", 1.07), ("P14", 1.1), ("P15a", 1.06), ("P15b", 1.08))]
html = f"""<!doctype html>
<html lang="kk"><head><meta charset="UTF-8" /><meta name="viewport" content="width=1080, height=1920" />
<script src="https://cdn.jsdelivr.net/npm/gsap@3.15.0/dist/gsap.min.js"></script>
<style>
@font-face{{font-family:"Oswald KZ";src:url(assets/fonts/oswald.ttf) format("truetype");font-weight:200 700;font-display:block}}
@font-face{{font-family:"Golos KZ";src:url(assets/fonts/golos.ttf) format("truetype");font-weight:400 900;font-display:block}}
*{{margin:0;padding:0;box-sizing:border-box}}
html,body{{width:1080px;height:1920px;overflow:hidden;background:#000}}
#root{{position:relative;width:1080px;height:1920px;overflow:hidden}}
#cam{{position:absolute;inset:0;transform-origin:540px 900px}}
#cam video{{position:absolute;inset:0;width:1080px;height:1920px;object-fit:cover}}
.layer{{position:absolute;inset:0;pointer-events:none}}
#grain{{position:absolute;inset:0;background:radial-gradient(130% 80% at 50% 45%,transparent 60%,rgba(0,0,0,.35) 100%)}}
#band{{position:absolute;left:0;right:0;top:1260px;height:520px;background:linear-gradient(transparent,rgba(0,0,0,.42) 45%,rgba(0,0,0,.42) 70%,transparent)}}
.cap{{position:absolute;left:90px;right:90px;top:1430px;text-align:center;opacity:0;font:600 50px/1.28 "Golos KZ";color:#fff;
  text-shadow:0 2px 3px rgba(0,0,0,.55),0 6px 24px rgba(0,0,0,.45)}}
.cap.her{{color:#FFE7B3;font-style:normal}}
#who{{position:absolute;left:90px;right:90px;top:1360px;text-align:center;opacity:0;font:700 30px "Golos KZ";letter-spacing:.32em;color:rgba(255,231,179,.85)}}
#title{{position:absolute;left:0;right:0;top:110px;text-align:center;opacity:0}}
#title .k{{font:600 34px "Golos KZ";letter-spacing:.55em;color:#fff;padding-left:.55em}}
#title .rule{{width:0;height:2px;background:rgba(255,255,255,.75);margin:30px auto}}
#title .v{{font:300 190px/1 "Oswald KZ";color:#fff;letter-spacing:.02em;text-shadow:0 8px 40px rgba(0,0,0,.35)}}
#live{{position:absolute;left:70px;top:120px;opacity:0;display:flex;align-items:center;gap:14px;font:700 30px "Golos KZ";letter-spacing:.3em;color:#fff}}
#live i{{width:16px;height:16px;border-radius:50%;background:#FF3B30;box-shadow:0 0 14px rgba(255,59,48,.9)}}
#count{{position:absolute;left:520px;right:20px;top:150px;height:460px;opacity:0}}
.cn{{position:absolute;left:0;right:0;top:0;text-align:center;font:300 380px/1 "Oswald KZ";color:#fff;opacity:0;text-shadow:0 10px 50px rgba(0,0,0,.4)}}
#bar{{position:absolute;left:50%;top:420px;width:300px;margin-left:-150px;height:3px;background:rgba(255,255,255,.22)}}
#bar b{{display:block;height:100%;width:100%;background:#fff;transform-origin:0 50%;transform:scaleX(0)}}
#flash{{position:absolute;inset:0;background:#fff;opacity:0}}
#win{{position:absolute;left:70px;top:1140px;opacity:0}}
#win .l{{font:700 28px "Golos KZ";letter-spacing:.42em;color:#FFE7B3}}
#win .n{{font:600 86px/1.05 "Golos KZ";color:#fff;margin-top:12px;text-shadow:0 4px 24px rgba(0,0,0,.45)}}
#win .p{{display:inline-block;margin-top:18px;border:2px solid rgba(255,255,255,.85);border-radius:40px;padding:8px 26px 10px;font:600 40px "Golos KZ";color:#fff}}
#call{{position:absolute;left:70px;top:120px;opacity:0;display:flex;align-items:center;gap:18px;font:700 30px "Golos KZ";letter-spacing:.24em;color:#fff}}
#call .ring{{width:18px;height:18px;border-radius:50%;background:#34C759;box-shadow:0 0 0 0 rgba(52,199,89,.6)}}
#call .tm{{font:500 30px "Golos KZ";letter-spacing:.12em;color:rgba(255,255,255,.75)}}
#fin{{position:absolute;left:0;right:0;top:120px;text-align:center}}
#fin div{{font:300 132px/1.06 "Oswald KZ";color:#fff;opacity:0;text-shadow:0 8px 40px rgba(0,0,0,.45)}}
#fin div b{{font-weight:600}}
#black{{position:absolute;inset:0;background:#000;opacity:0}}
#sign{{position:absolute;left:0;right:0;top:900px;text-align:center;opacity:0;font:600 32px "Golos KZ";letter-spacing:.55em;color:rgba(255,255,255,.8);padding-left:.55em}}
</style></head><body>
<div id="root" data-composition-id="main" data-start="0" data-duration="{DUR}" data-width="1080" data-height="1920">
  <div id="cam"><video id="src" class="clip" src="assets/edit.mp4" data-start="0" data-duration="{EDIT}" data-track-index="0" data-has-audio="true"></video>
    <video id="hookv" class="clip" src="assets/edit.mp4" data-start="0" data-duration="{M['HOOK']['t1']}" data-media-start="54.0" data-track-index="4" muted></video></div>
  <div class="layer clip" id="gfx" data-start="0" data-duration="{DUR}" data-track-index="1">
    <div id="grain"></div><div id="band"></div>
    <div id="title"><div class="k">ЭФИРДЕГІ ҰТЫС</div><div class="rule"></div><div class="v">$50</div></div>
    <div id="live"><i></i>ЭФИР</div>
    <div id="count">{nums}<div id="bar"><b></b></div></div>
    <div id="flash"></div>
    <div id="win"><div class="l">ЖЕҢІМПАЗ</div><div class="n">Лаура ханым</div><div class="p">$50</div></div>
    <div id="call"><span class="ring"></span><span id="cl">ВИДЕОҚОҢЫРАУ</span><span class="tm" id="tm"></span></div>
    <div id="who">ЛАУРА ХАНЫМ</div>
  </div>
  <div class="layer clip" id="caps" data-start="0" data-duration="{DUR}" data-track-index="2">
{caps}
  </div>
  <div class="layer clip" id="endl" data-start="0" data-duration="{DUR}" data-track-index="3">
    <div id="fin"><div id="f1">Балық емес —</div><div id="f2"><b>қармақ.</b></div></div>
    <div id="black"></div>
    <div id="sign">ЭФИРДЕГІ ҰТЫС</div>
  </div>
</div>
<script>
const tl = gsap.timeline({{ paused: true }});
const T = {json.dumps(T)};
const CAPS = {json.dumps([[a, b] for a, b, *_ in CAPS])};
const COUNT = {json.dumps(COUNT)};
// slow, motivated pushes: every shot breathes, a stronger one carries the countdown
{json.dumps(PUSH)}.forEach(([a, b, z]) => tl.fromTo("#cam", {{ scale: 1 }}, {{ scale: z, duration: b - a, ease: "none", immediateRender: false }}, a));
CAPS.forEach(([s, e], i) => {{
  tl.fromTo("#c" + i, {{ opacity: 0, y: 10 }}, {{ opacity: 1, y: 0, duration: 0.22, ease: "power2.out" }}, s);
  tl.to("#c" + i, {{ opacity: 0, duration: 0.12 }}, e - 0.12);
}});
// title after the flash-forward
tl.fromTo("#title", {{ opacity: 0 }}, {{ opacity: 1, duration: 0.4, ease: "power2.out" }}, T.title + 0.05);
tl.fromTo("#title .rule", {{ width: 0 }}, {{ width: 260, duration: 0.7, ease: "power3.inOut", immediateRender: false }}, T.title + 0.15);
tl.fromTo("#title .v", {{ opacity: 0, y: 24, filter: "blur(8px)" }}, {{ opacity: 1, y: 0, filter: "blur(0px)", duration: 0.6, ease: "power3.out", immediateRender: false }}, T.title + 0.45);
tl.to("#title", {{ opacity: 0, duration: 0.45 }}, T.live - 0.5);
tl.fromTo("#live", {{ opacity: 0 }}, {{ opacity: 1, duration: 0.4 }}, T.live);
tl.to("#live", {{ opacity: 0, duration: 0.3 }}, T.liveOut - 0.3);
// countdown 1..10 exactly on his count
tl.fromTo("#count", {{ opacity: 0 }}, {{ opacity: 1, duration: 0.2 }}, COUNT[0] - 0.05);
COUNT.forEach((t, i) => {{
  const id = "#n" + (i + 1);
  tl.fromTo(id, {{ opacity: 0, y: 70, filter: "blur(10px)" }}, {{ opacity: 1, y: 0, filter: "blur(0px)", duration: 0.3, ease: "power3.out", immediateRender: false }}, t);
  if (i < 9) tl.to(id, {{ opacity: 0, y: -60, filter: "blur(8px)", duration: 0.22, ease: "power2.in" }}, COUNT[i + 1] - 0.02);
  tl.to("#bar b", {{ scaleX: (i + 1) / 10, duration: 0.3, ease: "power2.out" }}, t);
}});
tl.fromTo("#n10", {{ scale: 1 }}, {{ scale: 1.06, duration: 0.5, ease: "power2.out", immediateRender: false }}, COUNT[9]);
tl.fromTo("#flash", {{ opacity: 0 }}, {{ opacity: 0.22, duration: 0.05 }}, COUNT[9]);
tl.to("#flash", {{ opacity: 0, duration: 0.45 }}, COUNT[9] + 0.06);
tl.to("#count", {{ opacity: 0, duration: 0.3 }}, {M['P7']['t1']} - 0.25);
// winner lower third
tl.fromTo("#win", {{ opacity: 0, x: -30 }}, {{ opacity: 1, x: 0, duration: 0.5, ease: "power3.out" }}, 32.05);
tl.from("#win .p", {{ opacity: 0, scale: 0.8, duration: 0.3, ease: "back.out(2)" }}, 33.45);
tl.to("#win", {{ opacity: 0, duration: 0.35 }}, T.call - 0.35);
// call: ringing then connected with a running timer
tl.fromTo("#call", {{ opacity: 0 }}, {{ opacity: 1, duration: 0.3 }}, T.call);
tl.fromTo("#call .ring", {{ boxShadow: "0 0 0 0 rgba(52,199,89,.6)" }}, {{ boxShadow: "0 0 0 22px rgba(52,199,89,0)", duration: 0.7, repeat: 2, ease: "power1.out", immediateRender: false }}, T.call + 0.1);
tl.set("#cl", {{ textContent: "БАЙЛАНЫСТА" }}, T.conn);
const ck = {{ v: 0 }};
tl.fromTo(ck, {{ v: 0 }}, {{ v: T.callOut - T.conn, duration: T.callOut - T.conn, ease: "none", immediateRender: false,
  onUpdate: () => {{ const s = Math.floor(ck.v); document.getElementById("tm").textContent = "00:" + String(s).padStart(2, "0"); }} }}, T.conn);
tl.to("#call", {{ opacity: 0, duration: 0.3 }}, T.callOut - 0.3);
tl.fromTo("#who", {{ opacity: 0 }}, {{ opacity: 1, duration: 0.3 }}, T.her);
tl.to("#who", {{ opacity: 0, duration: 0.2 }}, T.herOut - 0.2);
tl.fromTo("#who", {{ opacity: 0 }}, {{ opacity: 1, duration: 0.2, immediateRender: false }}, 46.5);
tl.to("#who", {{ opacity: 0, duration: 0.15, immediateRender: false }}, 48.15);
// closing words, then black
tl.fromTo("#f1", {{ opacity: 0, y: 30, filter: "blur(8px)" }}, {{ opacity: 1, y: 0, filter: "blur(0px)", duration: 0.5, ease: "power3.out" }}, T.fish);
tl.fromTo("#f2", {{ opacity: 0, y: 30, filter: "blur(8px)" }}, {{ opacity: 1, y: 0, filter: "blur(0px)", duration: 0.5, ease: "power3.out" }}, T.rod);
tl.fromTo("#black", {{ opacity: 0 }}, {{ opacity: 1, duration: 0.6, ease: "power1.inOut" }}, T.end - 0.2);
tl.to("#fin", {{ opacity: 0, duration: 0.4 }}, T.end + 0.35);
tl.fromTo("#sign", {{ opacity: 0 }}, {{ opacity: 1, duration: 0.5 }}, T.end + 0.6);
window.__timelines = window.__timelines || {{}};
window.__timelines["main"] = tl;
tl.seek(0);
</script></body></html>"""
open(os.path.join(P, "index.html"), "w", encoding="utf-8").write(html)
open(os.path.join(P, "meta.json"), "w").write('{"name":"j30"}')
json.dump({"T": T, "dur": DUR}, open(os.path.join(B, "timing.json"), "w"), indent=1)
print("dur", DUR)
