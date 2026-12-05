#!/usr/bin/env python3
"""HyperFrames composition for j4 («авторлық стратегиямды тегін беремін»).
Times are ORIGINAL source times (word timings / guide subs / speech energy); tm() maps them onto the cut edit."""
import json, os, shutil

HERE = os.path.dirname(os.path.abspath(__file__))
P = os.path.join(HERE, "hf")
os.makedirs(os.path.join(P, "assets", "fonts"), exist_ok=True)
FONTS = os.path.join(HERE, "..", "..", "assets", "fonts")
shutil.copy(os.path.join(FONTS, "Oswald[wght].ttf"), os.path.join(P, "assets", "fonts", "oswald.ttf"))
shutil.copy(os.path.join(FONTS, "GolosText[wght].ttf"), os.path.join(P, "assets", "fonts", "golos.ttf"))
if not os.path.exists(os.path.join(P, "assets", "edit.mp4")):
    os.system(f"ffmpeg -v error -y -i {HERE}/build/edit.mov -c:v libx264 -crf 12 -preset slow -pix_fmt yuv420p "
              f"-c:a aac -b:a 320k {P}/assets/edit.mp4")


SEGS = [tuple(map(float, p)) for p in zip(*[iter(open(os.path.join(HERE, "build", "segs.txt")).read().split())] * 2)]


def tm(t):
    acc = 0.0
    for s, e in SEGS:
        if t < s:
            return round(acc, 3)
        if t <= e:
            return round(acc + t - s, 3)
        acc += e - s
    return round(acc, 3)


DUR = tm(99)
Y, G, R, B = "y", "g", "r", "b"
CAPS = [
    (1.34, 1.98, "*ТЕГІН* КУРС", Y),
    (2.49, 3.10, "*ТЕГІН* ОҚУ", Y),
    (3.68, 3.96, "БІЛІМ", None),
    (3.96, 4.76, "СТРАТЕГИЯ БАРЛЫҒЫН", None),
    (5.00, 5.88, "СІЗДЕРГЕ ОСЫНЫҢ", None),
    (5.88, 6.80, "БАРЛЫҒЫН *ТЕГІН*", Y),
    (6.80, 7.84, "БЕРУГЕ ДАЙЫН ОТЫРМЫН", None),
    (8.27, 9.08, "ҚАЗІР КӨБІСІ", None),
    (9.08, 9.80, "ӘЛІ КҮНГЕ ДЕЙІН", None),
    (9.80, 10.86, "*КУРС* АЛЫВАТЫР", R),
    (11.26, 11.60, "МЕН СОҒАН ТАҢ", None),
    (11.60, 12.00, "ҚАЛАМЫН ШЕ", None),
    (12.00, 12.75, "НЕГЕ ДЕСЕҢІЗДЕР", None),
    (13.11, 13.62, "ӨЙТКЕНІ ҚАЗІР", None),
    (13.62, 14.54, "*КУРС* АЛАСЫҢ", None),
    (14.88, 15.50, "ОНЫҢ ЕРТЕҢ АРТЫНАН", None),
    (15.50, 16.06, "*НӘТИЖЕ* ШЫҚПАЙ ҚАЛСА", R),
    (16.06, 16.80, "САҒАН КУРСТЫҢ АҚШАСЫН", None),
    (16.80, 17.69, "ЕШКІМ *ҚАЙТАРЫП БЕРМЕЙДІ*", R),
    (18.03, 18.88, "АЛ МЕН СІЗДЕРГЕ", None),
    (19.23, 19.76, "ОСЫНДАЙ ТАБЫСТЫ", None),
    (19.76, 20.92, "*КҮНДЕЛІКТІ* ТАБЫС ҮШІН", G),
    (21.19, 21.70, "ЕШҚАНДАЙ ДА 1", None),
    (21.70, 22.16, "*РОБОТ*", R),
    (22.16, 23.06, "*ИНДИКАТОР* БЕРІП ҚОЙЫП", R),
    (23.06, 23.60, "МӘ, ІСТЕ ДЕП", None),
    (23.60, 24.03, "ОТЫРМАЙМЫН", None),
    (24.31, 25.38, "СІЗДЕРГЕ КҮНДЕЛІКТІ *ТЕГІН*", Y),
    (25.38, 26.22, "*СИГНАЛ* КАНАЛЫМДЫ", G),
    (26.48, 27.00, "СІЗДЕРГЕ АРНАЙЫ", None),
    (27.00, 27.70, "*КУРАТОРДЫ* БЕРЕМІН", Y),
    # 27.70-28.60 guide «ол курация деген», ASR «ол куратор сіздерге» -> not captioned (asked the user)
    (28.60, 29.26, "СТРАТЕГИЯНЫ", None),
    (29.26, 30.10, "ҚАЛАЙ ЖҰМЫС ЖАСАЙМЫН", None),
    (30.10, 30.75, "СОНЫҢ БАРЛЫҒЫН", None),
    (31.07, 31.58, "ҮЙРЕТЕТІН БОЛАДЫ", None),
    (32.05, 32.84, "*ТЕГІН* СИГНАЛ КАНАЛҒА", Y),
    (32.84, 33.22, "ӨТУ ҮШІН", None),
    (33.22, 33.70, "МЫНА ТӨМЕНДЕГІ", None),
    (33.70, 34.10, "*ПОДРОБНЕЕ*", Y),
    (34.10, 34.61, "КНОПКАСЫН БАСЫП", None),
    (35.02, 35.88, "*TELEGRAM* КАНАЛЫНА ӨТ", B),
]
HI = [(32.0, 99)]
_face = json.load(open(os.path.join(HERE, "build", "face.json")))


def face_at(te):
    best = min(_face, key=lambda f: abs(f[0] - te))
    x, y = best[1], best[2]
    if not (150 < x < 930 and 600 < y < 1200):
        x, y = 540, 960
    return x, y


def K(t, s, kind="snap"):
    x, y = face_at(tm(t) + 0.1)
    return (t, s, x, y - 40, kind)


CAM = [K(0.5, 1.0), K(1.34, 1.1), K(2.49, 1.2), K(3.68, 1.1), K(3.68, 1.16, "push"), K(5.88, 1.26), K(6.80, 1.1),
       K(8.27, 1.08), K(9.80, 1.2), K(11.26, 1.1), K(11.60, 1.32), K(12.00, 1.1), K(13.11, 1.08), K(13.11, 1.14, "push"),
       K(15.50, 1.24), K(16.06, 1.1), K(16.80, 1.26), K(18.03, 1.08), K(19.76, 1.18), K(21.19, 1.08), K(21.70, 1.2),
       K(23.06, 1.1), K(23.60, 1.28), K(24.31, 1.08), K(25.38, 1.2), K(26.48, 1.08), K(27.00, 1.22), K(28.60, 1.08),
       K(28.60, 1.16, "push"), K(31.07, 1.1), K(32.05, 1.08), K(32.05, 1.14, "push"), K(35.02, 1.26)]
T = {k: tm(v) for k, v in dict(
    f1=1.34, f2=2.49, f3=3.68, f4=3.96, all=5.88, listOut=7.84,
    crowd=8.27, crowdBuy=9.80, crowdOut=10.86,
    flat=13.62, fail=15.50, refund=16.06, refundX=17.10, refundOut=17.95,
    robot=21.70, ind=22.16, robotX=23.60, robotOut=24.20,
    sig=24.31, s1=25.38, s2=25.70, s3=26.00, sigOut=26.45,
    cur=26.48, curOn=27.00, board=28.60, curOut=31.62,
    cta=32.05, tap=34.10, tg=35.02).items()}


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
    cls = " hi" if any(a <= st < b for a, b in HI) else ""
    return f'<div class="cap{cls}" id="c{i}" style="font-size:{size}px">{"".join(words)}</div>'


caps = "\n".join(cap_html(i, t, c) for i, (s, e, t, c) in enumerate(CAPS))
js_caps = json.dumps([[tm(s), tm(e)] for s, e, _, _ in CAPS])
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
.cap.hi{{top:1190px}}
/* free list */
#fl{{left:50%;top:150px;width:640px;margin-left:-320px;height:520px;opacity:0}}
.fr{{position:absolute;left:36px;right:36px;height:96px;display:flex;align-items:center;gap:22px;opacity:0}}
.fr .ck{{width:62px;height:62px;border-radius:16px;background:#17b26a;display:flex;align-items:center;justify-content:center}}
.fr .ck svg{{width:44px;height:44px;fill:none;stroke:#fff;stroke-width:3.4;stroke-linecap:round;stroke-linejoin:round}}
.fr .tx{{font:800 50px "Golos KZ";color:#fff}}
.fr .pz{{margin-left:auto;font:700 46px "Oswald KZ";color:#3DFF8C}}
#allfree{{position:absolute;left:50%;top:420px;margin-left:-230px;width:460px;text-align:center;background:#FFD23F;color:#111;font:700 110px/1.1 "Oswald KZ";
  border-radius:22px;opacity:0;box-shadow:0 0 60px rgba(255,210,63,.6);overflow:hidden}}
#allfree .shn{{position:absolute;top:-20%;bottom:-20%;width:90px;left:-130px;background:linear-gradient(90deg,transparent,rgba(255,255,255,.85),transparent);transform:skewX(-20deg)}}
/* crowd buying courses */
.pp{{position:absolute;top:300px;width:150px;height:200px;opacity:0;text-align:center}}
.pp .hd{{width:84px;height:84px;margin:0 auto;border-radius:50%;background:#cfd8ef}}
.pp .bd{{width:140px;height:80px;margin:8px auto 0;border-radius:70px 70px 14px 14px;background:#cfd8ef}}
.pp .tg{{position:absolute;left:50%;top:-58px;margin-left:-70px;width:140px;background:#e5484d;color:#fff;font:800 30px/52px "Golos KZ";border-radius:14px;opacity:0;
  box-shadow:0 8px 20px rgba(229,72,77,.5)}}
/* flat result + refund receipt */
#res{{left:50%;top:170px;width:720px;height:330px;margin-left:-360px;opacity:0}}
#res svg{{position:absolute;left:40px;top:50px;width:640px;height:240px;overflow:visible}}
#res .ln{{fill:none;stroke:#e5484d;stroke-width:8;stroke-linecap:round;stroke-linejoin:round;stroke-dasharray:900;stroke-dashoffset:900;filter:drop-shadow(0 0 10px rgba(229,72,77,.6))}}
#res .lb{{position:absolute;left:44px;top:22px;font:800 38px "Golos KZ";color:#9fb3d1}}
#rcpt{{position:absolute;left:50%;top:150px;margin-left:-230px;width:460px;height:470px;background:#fff;opacity:0;border-radius:10px 10px 0 0;box-shadow:0 20px 44px rgba(0,0,0,.45);
  -webkit-mask:linear-gradient(#000,#000) top/100% calc(100% - 20px) no-repeat,radial-gradient(circle 14px at 14px 100%,transparent 13px,#000 14px) bottom/28px 20px repeat-x}}
#rcpt .h{{text-align:center;font:800 46px "Golos KZ";color:#1b2338;margin-top:40px;letter-spacing:.06em}}
#rcpt .l{{height:14px;margin:26px 40px 0;border-radius:7px;background:#d7dce8}}
#rcpt .sum{{position:absolute;left:40px;right:40px;bottom:70px;font:700 64px "Oswald KZ";color:#1b2338;display:flex;justify-content:space-between}}
#rcpt .st{{position:absolute;left:50%;top:190px;margin-left:-180px;width:360px;text-align:center;font:700 70px/1.1 "Oswald KZ";padding:8px 0;color:#e5484d;border:8px solid #e5484d;
  border-radius:18px;opacity:0;transform:rotate(-14deg)}}
/* robot + indicator */
.tool{{position:absolute;top:230px;width:330px;height:300px;opacity:0;text-align:center}}
.tool .ic{{width:210px;height:210px;margin:0 auto;border-radius:40px;background:rgba(9,13,22,.85);border:2px solid rgba(255,255,255,.18);display:flex;align-items:center;justify-content:center}}
.tool .ic svg{{width:150px;height:150px}}
.tool .nm{{font:800 44px "Golos KZ";color:#fff;margin-top:14px;text-shadow:0 4px 14px rgba(0,0,0,.6)}}
.tool .x{{position:absolute;left:50%;top:40px;margin-left:-70px;width:140px;height:140px;border-radius:50%;background:#e5484d;opacity:0;display:flex;align-items:center;justify-content:center;
  box-shadow:0 0 30px rgba(229,72,77,.7)}}
.tool .x svg{{width:80px;height:80px;fill:none;stroke:#fff;stroke-width:12;stroke-linecap:round}}
/* signal channel */
#sig{{left:50%;top:130px;width:620px;height:560px;margin-left:-310px;opacity:0}}
#sig .hd{{display:flex;align-items:center;gap:18px;padding:24px 28px;border-bottom:2px solid rgba(255,255,255,.1)}}
#sig .hd svg{{width:72px;height:72px}}
#sig .hd b{{font:800 40px "Golos KZ";color:#fff}}
#sig .hd i{{margin-left:auto;font:700 34px "Oswald KZ";color:#111;background:#FFD23F;padding:4px 16px;border-radius:12px;font-style:normal}}
.msg{{position:absolute;left:28px;width:420px;height:96px;border-radius:22px;background:#1f2a44;opacity:0;display:flex;align-items:center;gap:18px;padding:0 24px}}
.msg .ar{{font:700 50px "Oswald KZ"}}
.msg .bar{{flex:1;height:14px;border-radius:7px;background:#3a4766}}
.msg.up .ar{{color:#3DFF8C}} .msg.dn .ar{{color:#ff5a5f}}
/* curator */
#cur{{left:50%;top:170px;width:660px;height:200px;margin-left:-330px;opacity:0;display:flex;align-items:center;gap:26px;padding:0 34px}}
#cur .av{{width:130px;height:130px;border-radius:50%;background:#2b3550;position:relative;display:flex;align-items:center;justify-content:center;flex:none}}
#cur .av svg{{width:90px;height:90px}}
#cur .on{{position:absolute;right:4px;bottom:4px;width:34px;height:34px;border-radius:50%;background:#3DFF8C;border:5px solid #0b111d;opacity:0}}
#cur .nm{{font:800 56px "Golos KZ";color:#fff}}
#cur .sb{{font:600 32px "Golos KZ";color:#3DFF8C;opacity:0}}
#brd{{left:50%;top:400px;width:660px;height:250px;margin-left:-330px;opacity:0}}
#brd svg{{position:absolute;left:30px;top:30px;width:600px;height:190px;overflow:visible}}
#brd .ln{{fill:none;stroke:#3DFF8C;stroke-width:7;stroke-linecap:round;stroke-linejoin:round;stroke-dasharray:1000;stroke-dashoffset:1000}}
/* CTA */
.cta{{position:absolute;left:50%;top:1450px;width:620px;margin-left:-310px;text-align:center;opacity:0}}
.cta .btn{{display:inline-block;background:#fff;color:#111;font:800 70px "Golos KZ";padding:22px 70px 26px;border-radius:999px;position:relative;box-shadow:0 18px 40px rgba(0,0,0,.5)}}
.cta .rip{{position:absolute;left:50%;top:50%;width:140px;height:140px;margin:-70px;border-radius:50%;border:6px solid #FFD23F;opacity:0}}
.cta .arr{{width:84px;height:84px;margin:18px auto 0}}
.cta .arr svg{{width:84px;height:84px;fill:none;stroke:#FFD23F;stroke-width:9;stroke-linecap:round;stroke-linejoin:round;filter:drop-shadow(0 0 16px rgba(255,210,63,.7))}}
.tgchip{{position:absolute;left:50%;top:300px;margin-left:-300px;width:600px;height:170px;display:flex;align-items:center;gap:26px;justify-content:center;opacity:0;
  background:rgba(9,13,22,.8);border:2px solid rgba(76,195,255,.35);border-radius:34px;box-shadow:0 20px 50px rgba(0,0,0,.45)}}
.tgchip svg{{width:110px;height:110px}}
.tgchip span{{font:800 56px "Golos KZ";color:#fff}}

</style>
</head>
<body>
<div id="root" data-composition-id="main" data-start="0" data-duration="{DUR}" data-width="1080" data-height="1920">
  <div id="cam"><video id="src" class="clip" src="assets/edit.mp4" data-start="0" data-duration="{DUR}" data-track-index="0" data-has-audio="true"></video></div>
  <div class="layer clip" id="fx" data-start="0" data-duration="{DUR}" data-track-index="1"><div id="vig"></div><div id="flash"></div><div id="white"></div></div>
  <div class="layer clip" id="gfx" data-start="0" data-duration="{DUR}" data-track-index="2">
    <div class="panel" id="fl"><div class="fr" id="r0" style="top:24px"><div class="ck"><svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7"/></svg></div><div class="tx">КУРС</div><div class="pz">0 ₸</div></div><div class="fr" id="r1" style="top:124px"><div class="ck"><svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7"/></svg></div><div class="tx">ОҚУ</div><div class="pz">0 ₸</div></div><div class="fr" id="r2" style="top:224px"><div class="ck"><svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7"/></svg></div><div class="tx">БІЛІМ</div><div class="pz">0 ₸</div></div><div class="fr" id="r3" style="top:324px"><div class="ck"><svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7"/></svg></div><div class="tx">СТРАТЕГИЯ</div><div class="pz">0 ₸</div></div><div id="allfree">ТЕГІН<div class="shn"></div></div></div>
    <div class="pp" id="p0" style="left:90px"><div class="hd"></div><div class="bd"></div><div class="tg">КУРС $</div></div><div class="pp" id="p1" style="left:275px"><div class="hd"></div><div class="bd"></div><div class="tg">КУРС $</div></div><div class="pp" id="p2" style="left:460px"><div class="hd"></div><div class="bd"></div><div class="tg">КУРС $</div></div><div class="pp" id="p3" style="left:645px"><div class="hd"></div><div class="bd"></div><div class="tg">КУРС $</div></div><div class="pp" id="p4" style="left:830px"><div class="hd"></div><div class="bd"></div><div class="tg">КУРС $</div></div>
    <div class="panel" id="res"><div class="lb">НӘТИЖЕ</div><svg viewBox="0 0 640 240"><path class="ln" d="M0 120 L80 110 L150 130 L230 115 L300 135 L380 150 L450 145 L530 190 L640 230"/></svg></div>
    <div id="rcpt"><div class="h">КУРС</div><div class="l"></div><div class="l" style="margin-right:120px"></div><div class="l"></div><div class="l" style="margin-right:80px"></div>
      <div class="sum"><span>−</span><span>$$$</span></div><div class="st">ҚАЙТАРУ<br>✗</div></div>
    <div class="tool" id="robot" style="left:150px"><div class="ic"><svg viewBox="0 0 64 64"><rect x="12" y="20" width="40" height="32" rx="9" fill="#cfd8ef"/><circle cx="25" cy="35" r="5" fill="#1b2338"/><circle cx="39" cy="35" r="5" fill="#1b2338"/><rect x="24" y="44" width="16" height="4" rx="2" fill="#1b2338"/><path d="M32 20v-8" stroke="#cfd8ef" stroke-width="4"/><circle cx="32" cy="10" r="4" fill="#FFD23F"/></svg></div><div class="nm">РОБОТ</div><div class="x"><svg viewBox="0 0 24 24"><path d="M6 6l12 12M18 6L6 18"/></svg></div></div>
    <div class="tool" id="ind" style="left:600px"><div class="ic"><svg viewBox="0 0 64 64"><path d="M6 50 L20 36 L30 42 L44 22 L58 28" fill="none" stroke="#3DFF8C" stroke-width="5" stroke-linecap="round" stroke-linejoin="round"/><path d="M6 40 L20 30 L30 34 L44 16 L58 18" fill="none" stroke="#FFD23F" stroke-width="3" stroke-dasharray="4 4"/><rect x="4" y="54" width="56" height="4" rx="2" fill="#cfd8ef"/></svg></div><div class="nm">ИНДИКАТОР</div><div class="x"><svg viewBox="0 0 24 24"><path d="M6 6l12 12M18 6L6 18"/></svg></div></div>
    <div class="panel" id="sig"><div class="hd">{PLANE}<b>СИГНАЛ</b><i>ТЕГІН</i></div>
      <div class="msg up" id="m0" style="top:150px"><span class="ar">▲</span><span class="bar"></span></div>
      <div class="msg dn" id="m1" style="top:265px;left:170px"><span class="ar">▼</span><span class="bar"></span></div>
      <div class="msg up" id="m2" style="top:380px"><span class="ar">▲</span><span class="bar"></span></div></div>
    <div class="panel" id="cur"><div class="av"><svg viewBox="0 0 24 24"><circle cx="12" cy="8" r="4.2" fill="#cfd8ef"/><path d="M3.5 21c.8-4.4 4.2-6.6 8.5-6.6s7.7 2.2 8.5 6.6" fill="#cfd8ef"/></svg><div class="on"></div></div><div><div class="nm">КУРАТОР</div><div class="sb">● online</div></div></div>
    <div class="panel" id="brd"><svg viewBox="0 0 600 190"><path class="ln" d="M0 160 L70 140 L120 150 L190 100 L250 115 L330 70 L390 85 L470 40 L530 50 L600 10"/></svg></div>
    <div class="tgchip" id="tg1">{PLANE}<span>TELEGRAM</span></div>
    <div class="cta" id="cta1"><div class="btn">ПОДРОБНЕЕ<div class="rip"></div></div><div class="arr"><svg viewBox="0 0 84 84"><path d="M42 10v54M18 42l24 24 24-24"/></svg></div></div>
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

// free list: КУРС / ОҚУ / БІЛІМ / СТРАТЕГИЯ, then БАРЛЫҒЫН ТЕГІН
tl.fromTo("#fl", {{ opacity: 0, y: -40 }}, {{ opacity: 1, y: 0, duration: 0.22 }}, T.f1 - 0.05);
[T.f1, T.f2, T.f3, T.f4].forEach((t, i) => {{
  tl.fromTo("#r" + i, {{ opacity: 0, x: -60 }}, {{ opacity: 1, x: 0, duration: 0.2, ease: "power3.out" }}, t);
}});
tl.fromTo("#allfree", {{ opacity: 0, scale: 2.4, rotation: -14 }}, {{ opacity: 1, scale: 1, rotation: -6, duration: 0.16, ease: "power4.in" }}, T.all);
tl.fromTo("#white", {{ opacity: 0 }}, {{ opacity: 0.3, duration: 0.03 }}, T.all + 0.16);
tl.to("#white", {{ opacity: 0, duration: 0.25 }}, T.all + 0.2);
tl.fromTo("#allfree .shn", {{ x: 0 }}, {{ x: 720, duration: 0.45, ease: "power2.inOut", immediateRender: false }}, T.all + 0.25);
tl.to("#fl", {{ opacity: 0, y: -30, duration: 0.2 }}, T.listOut);
// crowd still buying courses
[0, 1, 2, 3, 4].forEach(i => {{
  tl.fromTo("#p" + i, {{ opacity: 0, y: 40 }}, {{ opacity: 1, y: 0, duration: 0.2, ease: "power3.out" }}, T.crowd + i * 0.1);
  tl.fromTo("#p" + i + " .tg", {{ opacity: 0, y: 20, scale: 0.6 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.18, ease: "back.out(2.4)" }}, T.crowdBuy + i * 0.12);
}});
tl.to([0, 1, 2, 3, 4].map(i => "#p" + i), {{ opacity: 0, y: -20, duration: 0.2, stagger: 0.03 }}, T.crowdOut);
// result goes down -> receipt, no refund
tl.fromTo("#res", {{ opacity: 0, y: -40 }}, {{ opacity: 1, y: 0, duration: 0.22 }}, T.flat);
tl.fromTo("#res .ln", {{ strokeDashoffset: 900 }}, {{ strokeDashoffset: 0, duration: 1.6, ease: "power1.in", immediateRender: false }}, T.flat + 0.1);
tl.fromTo("#flash", {{ opacity: 0 }}, {{ opacity: 0.6, duration: 0.05 }}, T.fail + 0.3);
tl.to("#flash", {{ opacity: 0, duration: 0.4 }}, T.fail + 0.36);
tl.to("#res", {{ opacity: 0, y: -30, duration: 0.18 }}, T.refund - 0.05);
tl.fromTo("#rcpt", {{ opacity: 0, y: -300 }}, {{ opacity: 1, y: 0, duration: 0.4, ease: "power2.out" }}, T.refund);
tl.fromTo("#rcpt .st", {{ opacity: 0, scale: 2.4 }}, {{ opacity: 1, scale: 1, duration: 0.15, ease: "power4.in" }}, T.refundX);
tl.to("#rcpt", {{ opacity: 0, y: 60, duration: 0.25 }}, T.refundOut);
// robot + indicator: shown, then refused
tl.fromTo("#robot", {{ opacity: 0, scale: 0.6, y: 30 }}, {{ opacity: 1, scale: 1, y: 0, duration: 0.25, ease: "back.out(2)" }}, T.robot);
tl.fromTo("#ind", {{ opacity: 0, scale: 0.6, y: 30 }}, {{ opacity: 1, scale: 1, y: 0, duration: 0.25, ease: "back.out(2)" }}, T.ind);
tl.fromTo("#robot .x", {{ opacity: 0, scale: 0 }}, {{ opacity: 1, scale: 1, duration: 0.16, ease: "back.out(3)" }}, T.robotX);
tl.fromTo("#ind .x", {{ opacity: 0, scale: 0 }}, {{ opacity: 1, scale: 1, duration: 0.16, ease: "back.out(3)" }}, T.robotX + 0.1);
tl.to(["#robot", "#ind"], {{ opacity: 0, y: 40, duration: 0.2 }}, T.robotOut);
// free daily signal channel
tl.fromTo("#sig", {{ opacity: 0, y: -50, scale: 0.9 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.25, ease: "back.out(1.6)" }}, T.sig);
[T.s1, T.s2, T.s3].forEach((t, i) => {{
  tl.fromTo("#m" + i, {{ opacity: 0, y: 30, scale: 0.8 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.18, ease: "back.out(2.4)" }}, t);
}});
tl.to("#sig", {{ opacity: 0, y: -30, duration: 0.2 }}, T.sigOut);
// personal curator, then a teaching board
tl.fromTo("#cur", {{ opacity: 0, x: -80 }}, {{ opacity: 1, x: 0, duration: 0.25, ease: "power3.out" }}, T.cur);
tl.fromTo("#cur .on", {{ opacity: 0, scale: 0 }}, {{ opacity: 1, scale: 1, duration: 0.18, ease: "back.out(3)" }}, T.curOn);
tl.fromTo("#cur .sb", {{ opacity: 0 }}, {{ opacity: 1, duration: 0.2 }}, T.curOn + 0.05);
tl.fromTo("#brd", {{ opacity: 0, y: 30 }}, {{ opacity: 1, y: 0, duration: 0.22 }}, T.board);
tl.fromTo("#brd .ln", {{ strokeDashoffset: 1000 }}, {{ strokeDashoffset: 0, duration: 2.2, ease: "power1.inOut", immediateRender: false }}, T.board + 0.1);
tl.to(["#cur", "#brd"], {{ opacity: 0, y: -30, duration: 0.2 }}, T.curOut);
// CTA
tl.fromTo("#tg1", {{ opacity: 0, y: -40, scale: 0.7 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.25, ease: "back.out(2.2)" }}, T.cta);
tl.fromTo("#cta1", {{ opacity: 0, y: 80, scale: 0.7 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.28, ease: "back.out(2)" }}, T.cta + 0.6);
tl.fromTo("#cta1 .btn", {{ scale: 1 }}, {{ scale: 0.9, duration: 0.08, yoyo: true, repeat: 1, immediateRender: false }}, T.tap);
tl.fromTo("#cta1 .rip", {{ opacity: 0.9, scale: 0.3 }}, {{ opacity: 0, scale: 3.2, duration: 0.5, ease: "power2.out", immediateRender: false }}, T.tap);
tl.fromTo("#cta1 .arr", {{ y: 0 }}, {{ y: 20, duration: 0.3, yoyo: true, repeat: 7, ease: "sine.inOut", immediateRender: false }}, T.cta + 0.9);
tl.fromTo("#tg1", {{ scale: 1 }}, {{ scale: 1.08, duration: 0.14, yoyo: true, repeat: 1, immediateRender: false }}, T.tg);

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
