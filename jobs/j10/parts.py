DATA = r'''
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
    (1.34, 1.96, "МЫНАНЫ ҚАРАҢЫЗДАРШЫ", None),
    (2.33, 2.98, "МЕН ДӘЛ ҚАЗІР", None),
    (2.98, 4.14, "*31 000* ПОЧТИ ДОЛЛАР", G),
    (4.14, 4.97, "ПАЙДА ТҰРМЫН", None),
    (5.18, 6.22, "БҰЛ АҚШАНЫ ТАБУ", None),
    (6.22, 6.82, "ҮШІН МЕН", None),
    # 6.8-8.6 guide «1 күн / 2 күнніңше таба / салған жоқпын» unclear -> graphic only
    (8.62, 9.28, "ЯҒНИ *1 АЙ*", Y),
    (9.28, 9.92, "БҰРЫН, *2 АЙ*", Y),
    (9.92, 10.59, "БҰРЫН, *3 АЙ* БҰРЫН", Y),
    (11.00, 11.94, "ОЛ БАРЛЫҒЫ *ПЛАНДАЛЫП*", G),
    (11.94, 12.44, "КЕЛАТҚАН НӘРСЕ", None),
    (12.52, 13.50, "ЯҒНИ *АЛТЫН* БАҒАСЫ", Y),
    (13.83, 14.40, "ТОҚТАМАЙ ӨСТІ", None),
    (14.40, 15.14, "*5400*", G),
    (15.53, 16.04, "ДОЛЛАРҒА ДЕЙІН", None),
    (16.04, 16.62, "И СОСЫН ҚҰЛАДЫ", None),
    (16.98, 18.48, "*30 ПРОЦЕНТКЕ* ҚҰЛАДЫ", R),
    # 18.48-19.18 guide «мен алдым да», ASR «мен алдында» -> not captioned
    (19.67, 20.96, "КЕЛГЕН ЗОНАМЫЗДАН", None),
    (21.27, 21.82, "*БАЙҒА* СДЕЛКАҒА", G),
    (21.82, 22.84, "КІРГЕН БОЛАТЫНМЫЗ", None),
    (23.16, 24.12, "ЕНДІ ДОСТАР, БҰНДАЙ АҚШАНЫ", None),
    (24.12, 25.04, "*ТАБЫС* ТАБУ ҮШІН", G),
    (25.43, 26.18, "БҰНДАЙ СІЗДЕРГЕ НӘТИЖЕ", None),
    (26.18, 27.14, "ҮШІН ЕШКІМНЕН 1", None),
    (27.14, 27.81, "КУРС АЛМАЙ", None),
    (28.18, 29.20, "ОҒАН ЕЩЕ *АҚША ТӨЛЕП*", R),
    (29.32, 30.60, "БӘЛЕНБАЙ *МИЛЛИОНДАП* ТӨЛЕП", R),
    (31.02, 31.42, "*ҚАЖЕТІ ЖОҚ*", R),
    (31.42, 32.90, "НЕГЕ? ӨЙТКЕНІ ҚАЗІРГІ ЗАМАНДА", None),
    (33.25, 34.52, "БАРЛЫҒЫН МЕН ӨЗІМ СІЗДЕРГЕ", None),
    (34.52, 35.60, "*АВТОРСКИЙ* СТРАТЕГИЯМДЫ", Y),
    (35.60, 36.67, "*ТЕГІН* БЕРІВАТЫРМЫН", Y),
    (37.21, 38.32, "*СИГНАЛ* КАНАЛҒА КІРЕСІЗДЕР", G),
    (38.44, 39.04, "ҚАЛАЙ *КУРАТОР*", Y),
    (39.04, 39.74, "ЖҰМЫС ЖАСАУ КЕРЕК", None),
    (39.74, 40.50, "ҚАЛАЙ ТАБЫС ТАБУ КЕРЕК", None),
    (40.86, 41.60, "БАРЛЫҒЫН *ТЕГІН* БЕРЕМІН", Y),
    (41.60, 42.19, "ОЛ САБАҚТЫ ДА", None),
    (42.56, 43.82, "*КУРАТОРДЫҢ* НОМЕРІН ДЕ", Y),
    (43.82, 44.74, "АЛУ ҮШІН ТӨМЕНДЕГІ", None),
    (45.09, 46.50, "*TELEGRAM* КАНАЛҒА ӨТІП", B),
    (47.01, 47.98, "І *ТЕГІН* ТІРКЕЛІП", Y),
    (47.98, 48.70, "АЛСАҢЫЗДАР БОЛАДЫ", None),
]
HI = [(1.3, 5.6)]
_face = json.load(open(os.path.join(HERE, "build", "face.json")))


def face_at(te):
    good = [f for f in _face if 250 < f[1] < 830 and 800 < f[2] < 1150 and f[3] > 250]
    best = min(good, key=lambda f: abs(f[0] - te))
    return best[1], best[2]


def K(t, s, kind="snap", screen=False):
    if screen:
        return (t, s, 540, 800, kind)
    x, y = face_at(tm(t) + 0.1)
    return (t, s, x, y, kind)


CAM = [K(1.30, 1.06), K(2.33, 1.0, screen=True), K(2.98, 1.08, screen=True), K(5.18, 1.06), K(6.22, 1.18),
       K(8.62, 1.08), K(9.92, 1.2), K(11.00, 1.08), K(11.00, 1.16, "push"), K(12.52, 1.1), K(14.40, 1.26), K(15.53, 1.1),
       K(16.98, 1.3), K(19.67, 1.1), K(21.27, 1.22), K(23.16, 1.08), K(24.12, 1.18), K(25.43, 1.08), K(28.18, 1.18),
       K(29.32, 1.1), K(31.02, 1.32), K(31.42, 1.08), K(33.25, 1.06), K(33.25, 1.14, "push"), K(35.60, 1.26),
       K(37.21, 1.1), K(38.44, 1.18), K(39.74, 1.08), K(40.86, 1.24), K(41.60, 1.08), K(42.56, 1.16), K(45.09, 1.1),
       K(47.01, 1.22), K(47.98, 1.1)]
T = {k: tm(v) for k, v in dict(
    chip=1.34, pnl=2.98, pnlOut=5.0, d1=6.82, d2=7.40, dX=8.20, dOut=8.60,
    m1=8.62, mOut=12.44, gold=12.52, g30=16.98, g40=17.90, goldOut=18.48,
    exp=19.67, e1=21.27, e2=21.82, eX=21.0, expOut=22.84,
    x0=27.14, x1=28.58, x2=29.68, xOut=31.40,
    k0=34.52, k1=37.21, k2=38.44, kOut=40.60, free=41.20, freeOut=41.62,
    tg=42.56, tap=47.10).items()}
'''

CSS = r'''
.cap{{top:1200px}}
.cap.hi{{top:1380px}}
.cap.hi .w{{background:rgba(8,11,18,.72);border-radius:14px;padding:2px 14px 6px;margin:0 .06em}}
#chip{{position:absolute;left:50%;top:230px;margin-left:-300px;width:600px;height:110px;opacity:0;display:flex;align-items:center;justify-content:center;gap:16px;
  background:rgba(8,11,18,.84);border:2px solid rgba(255,210,63,.45);border-radius:30px;font:800 44px "Golos KZ";color:#fff}}
#chip b{{color:#FFD23F}}
#pnl{{position:absolute;left:50%;top:120px;margin-left:-330px;width:660px;text-align:center;opacity:0;padding:20px 0 26px;border-radius:34px;
  background:rgba(6,30,18,.88);border:3px solid #3DFF8C;box-shadow:0 0 60px rgba(61,255,140,.45)}}
#pnl .l{{font:800 40px "Golos KZ";color:#bff5d4;letter-spacing:.1em}}
#pnl .n{{font:700 150px/1 "Oswald KZ";color:#3DFF8C;text-shadow:0 0 40px rgba(61,255,140,.6)}}
/* days -> month */
#dy{{left:50%;top:180px;width:700px;height:250px;margin-left:-350px;opacity:0}}
.dd{{position:absolute;top:40px;width:180px;height:170px;border-radius:24px;background:#fff;text-align:center;opacity:0}}
.dd .t{{height:44px;background:#e5484d;border-radius:24px 24px 0 0}}
.dd .n{{font:700 80px/1.3 "Oswald KZ";color:#111}}
#dy .ar{{position:absolute;left:255px;top:90px;font:700 70px "Oswald KZ";color:#fff;opacity:0}}
#dy .x{{position:absolute;left:30px;right:250px;top:115px;height:20px;background:#FF3030;border-radius:10px;transform-origin:left;transform:scaleX(0);box-shadow:0 0 24px rgba(255,48,48,.7)}}
#mo{{position:absolute;left:50%;top:170px;margin-left:-280px;width:560px;height:240px;opacity:0;border-radius:30px;background:rgba(9,13,22,.86);border:2px solid rgba(255,210,63,.5);
  display:flex;align-items:center;justify-content:center;gap:24px}}
#mo .c{{width:150px;height:160px;border-radius:22px;background:#fff;text-align:center;overflow:hidden}}
#mo .c .t{{height:42px;background:#e5484d}}
#mo .c .n{{font:700 84px/1.35 "Oswald KZ";color:#111}}
#mo .tx{{font:700 90px/1 "Oswald KZ";color:#FFD23F}}
#mo .tx small{{display:block;font:800 36px "Golos KZ";color:#fff;margin-top:6px}}
/* gold crash */
#gd{{left:50%;top:140px;width:740px;height:420px;margin-left:-370px;opacity:0}}
#gd .hd{{position:absolute;left:30px;top:22px;display:flex;align-items:center;gap:16px;font:800 42px "Golos KZ";color:#fff}}
#gd .bar{{width:66px;height:42px;border-radius:8px;background:linear-gradient(135deg,#ffe38a,#d4a21c 60%,#a5780a);transform:skewX(-12deg)}}
#gd svg{{position:absolute;left:30px;top:100px;width:680px;height:290px;overflow:visible}}
#gd .ln{{fill:none;stroke:#ff5a5f;stroke-width:9;stroke-linejoin:round;stroke-linecap:round;stroke-dasharray:1300;stroke-dashoffset:1300;filter:drop-shadow(0 0 12px rgba(255,90,95,.6))}}
#gd .pc{{position:absolute;right:30px;top:18px;font:700 76px "Oswald KZ";color:#ff5a5f}}
/* experts */
.ex{{position:absolute;opacity:0;background:#fff;color:#1b2338;font:800 40px "Golos KZ";padding:18px 26px;border-radius:28px;box-shadow:0 14px 30px rgba(0,0,0,.4)}}
.ex:after{{content:"";position:absolute;left:40px;bottom:-16px;border-left:16px solid transparent;border-right:16px solid transparent;border-top:18px solid #fff}}
#mute{{position:absolute;left:50%;top:170px;margin-left:-90px;width:180px;height:180px;border-radius:50%;background:#e5484d;opacity:0;display:flex;align-items:center;justify-content:center;
  box-shadow:0 0 40px rgba(229,72,77,.6)}}
#mute svg{{width:110px;height:110px}}
/* avoid list + free list */
.lst{{left:50%;top:150px;width:720px;height:400px;margin-left:-360px;opacity:0}}
.nx{{position:absolute;left:30px;right:30px;height:96px;display:flex;align-items:center;gap:22px;opacity:0;font:800 46px "Golos KZ";color:#fff}}
.nx .xx{{width:62px;height:62px;border-radius:16px;display:flex;align-items:center;justify-content:center;flex:none}}
.nx .xx svg{{width:40px;height:40px;fill:none;stroke:#fff;stroke-width:4;stroke-linecap:round;stroke-linejoin:round}}
.nx.bad .xx{{background:#e5484d}} .nx.ok .xx{{background:#17b26a}}
.nx .pz{{margin-left:auto;font:700 46px "Oswald KZ";color:#3DFF8C}}
#fr{{position:absolute;left:50%;top:230px;margin-left:-260px;width:520px;text-align:center;background:#FFD23F;color:#111;font:700 150px/1.1 "Oswald KZ";
  border-radius:26px;opacity:0;box-shadow:0 0 70px rgba(255,210,63,.6);overflow:hidden}}
#fr .shn{{position:absolute;top:-20%;bottom:-20%;width:100px;left:-140px;background:linear-gradient(90deg,transparent,rgba(255,255,255,.85),transparent);transform:skewX(-20deg)}}
#tgc{{position:absolute;left:50%;top:80px;width:700px;margin-left:-350px;border-radius:40px;overflow:hidden;opacity:0;background:#17212b;box-shadow:0 30px 70px rgba(0,0,0,.6);border:2px solid rgba(255,255,255,.12)}}
#tgc .cv{{height:230px;background:url(assets/tg_cover.jpg) center/cover;position:relative}}
#tgc .cv:after{{content:"";position:absolute;inset:0;background:linear-gradient(rgba(0,0,0,0) 45%,rgba(23,33,43,1))}}
#tgc .av{{position:absolute;left:30px;top:170px;width:116px;height:116px;border-radius:50%;border:6px solid #17212b;background:url(assets/tg_avatar.jpg) center/cover;z-index:2}}
#tgc .bd{{padding:18px 30px 26px 170px}}
#tgc .nm{{font:800 50px "Golos KZ";color:#fff}}
#tgc .sb{{font:600 30px "Golos KZ";color:#8fa3b8;margin-top:2px}}
#tgc .ln{{font:700 30px "Golos KZ";color:#5fb8ff;margin-top:4px}}
#tgc .row2{{display:flex;align-items:center;gap:20px;margin:18px 0 0 -140px}}
#tgc .btn{{flex:1;text-align:center;background:#2AABEE;color:#fff;font:800 46px "Golos KZ";padding:14px 0 18px;border-radius:24px;position:relative}}
#tgc .rip{{position:absolute;left:50%;top:50%;width:140px;height:140px;margin:-70px;border-radius:50%;border:6px solid #fff;opacity:0}}
#tgc .arr{{width:76px;height:76px}}
#tgc .arr svg{{width:76px;height:76px;fill:none;stroke:#FFD23F;stroke-width:9;stroke-linecap:round;stroke-linejoin:round;filter:drop-shadow(0 0 14px rgba(255,210,63,.7))}}
'''

CHK = '<svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7"/></svg>'
XX = '<svg viewBox="0 0 24 24"><path d="M6 6l12 12M18 6L6 18"/></svg>'
MUTE = '<svg viewBox="0 0 24 24"><path d="M4 9h4l5-4v14l-5-4H4z" fill="#fff"/><path d="M16 9l5 6M21 9l-5 6" stroke="#fff" stroke-width="2.4" stroke-linecap="round"/></svg>'


def _items(prefix, cls, icon, items, price=""):
    return "".join(f'<div class="nx {cls}" id="{prefix}{i}" style="top:{30 + i * 116}px"><div class="xx">{icon}</div><div>{t}</div>'
                   + (f'<div class="pz">{price}</div>' if price else "") + "</div>" for i, t in enumerate(items))


HTML = r'''  <div class="layer clip" id="gfx" data-start="0" data-duration="{DUR}" data-track-index="2">
    <div id="chip">МЫНАНЫ&nbsp;<b>ҚАРАҢЫЗ 👇</b></div>
    <div id="pnl"><div class="l">ПАЙДА</div><div class="n">+$<span id="pn">0</span></div></div>
    <div class="panel" id="dy"><div class="dd" id="dd1" style="left:40px"><div class="t"></div><div class="n">1</div></div><div class="ar">→</div>
      <div class="dd" id="dd2" style="left:340px"><div class="t"></div><div class="n">2</div></div><div class="x"></div></div>
    <div id="mo"><div class="c"><div class="t"></div><div class="n" id="mn">1</div></div><div class="tx"><span id="mt">АЙ</span><small>БҰРЫН · ПЛАН</small></div></div>
    <div class="panel" id="gd"><div class="hd"><div class="bar"></div>АЛТЫН</div><div class="pc" id="gpc">$5400</div>
      <svg viewBox="0 0 680 290"><path class="ln" d="M0 260 L60 230 L110 240 L170 180 L220 190 L280 120 L330 130 L380 40 L420 20 L470 90 L520 80 L580 190 L640 210 L680 250"/></svg></div>
    <div class="ex" id="e0" style="left:120px;top:220px">ЗОНА ✓</div>
    <div class="ex" id="e1" style="left:480px;top:330px">▲ BUY · КІРДІК</div>
    <div id="mute" style="display:none">''' + MUTE + '''</div>
    <div class="panel lst" id="nl">''' + _items("n", "bad", XX, ["1 КУРС АЛУ", "АҚША ТӨЛЕУ", "МИЛЛИОНДАП ТӨЛЕУ"]) + '''</div>
    <div class="panel lst" id="kl">''' + _items("k", "ok", CHK, ["АВТОР СТРАТЕГИЯ", "СИГНАЛ КАНАЛ", "КУРАТОР"], "0 ₸") + '''</div>
    <div id="fr">ТЕГІН<div class="shn"></div></div>
    <div id="tgc"><div class="cv"></div><div class="av"></div><div class="bd"><div class="nm">Едон трейдинг</div><div class="sb">1 001 подписчик</div>
      <div class="ln">t.me/edon_crypto</div>
      <div class="row2"><div class="btn">ПОДРОБНЕЕ<div class="rip"></div></div><div class="arr"><svg viewBox="0 0 76 76"><path d="M38 8v52M16 38l22 22 22-22"/></svg></div></div></div></div>
  </div>
'''

JS = r'''
tl.fromTo("#chip", {{ opacity: 0, y: -40 }}, {{ opacity: 1, y: 0, duration: 0.25, ease: "back.out(2)" }}, T.chip);
tl.to("#chip", {{ opacity: 0, y: -30, duration: 0.2 }}, T.pnl - 0.3);
const pn = {{ v: 0 }};
tl.fromTo("#pnl", {{ opacity: 0, scale: 0.7 }}, {{ opacity: 1, scale: 1, duration: 0.25, ease: "back.out(2)" }}, T.pnl - 0.1);
tl.fromTo(pn, {{ v: 0 }}, {{ v: 31000, duration: 0.9, ease: "power2.out", onUpdate: () => {{ document.getElementById("pn").textContent = Math.round(pn.v / 100) * 100 === 0 ? "0" : (Math.round(pn.v / 100) * 100).toLocaleString("ru-RU"); }} }}, T.pnl);
tl.to("#pnl", {{ opacity: 0, y: -30, duration: 0.2 }}, T.pnlOut);
// "1 day, 2 days" -> crossed -> "over 1 month"
tl.fromTo("#dy", {{ opacity: 0, y: -40 }}, {{ opacity: 1, y: 0, duration: 0.22 }}, T.d1 - 0.05);
tl.fromTo("#dd1", {{ opacity: 0, scale: 0.6 }}, {{ opacity: 1, scale: 1, duration: 0.2, ease: "back.out(2)" }}, T.d1);
tl.fromTo("#dy .ar", {{ opacity: 0, x: -20 }}, {{ opacity: 1, x: 0, duration: 0.2 }}, T.d2 - 0.15);
tl.fromTo("#dd2", {{ opacity: 0, scale: 0.6 }}, {{ opacity: 1, scale: 1, duration: 0.2, ease: "back.out(2)" }}, T.d2);
tl.fromTo("#dy .x", {{ scaleX: 0 }}, {{ scaleX: 1, duration: 0.14, ease: "power3.out", immediateRender: false }}, T.dX);
tl.to("#dy", {{ opacity: 0, y: -30, duration: 0.2 }}, T.dOut);
tl.fromTo("#mo", {{ opacity: 0, scale: 0.7 }}, {{ opacity: 1, scale: 1, duration: 0.25, ease: "back.out(2)" }}, T.m1);
tl.set("#mn", {{ textContent: "2" }}, T.m1 + 0.66);
tl.set("#mn", {{ textContent: "3" }}, T.m1 + 1.30);
tl.fromTo("#mo .c", {{ rotationX: 0 }}, {{ rotationX: 360, duration: 0.3, immediateRender: false }}, T.m1 + 0.55);
tl.fromTo("#mo .c", {{ rotationX: 0 }}, {{ rotationX: 360, duration: 0.3, immediateRender: false }}, T.m1 + 1.2);
tl.to("#mo", {{ opacity: 0, y: -30, duration: 0.2 }}, T.mOut);
// gold crash
tl.fromTo("#gd", {{ opacity: 0, y: -40 }}, {{ opacity: 1, y: 0, duration: 0.25 }}, T.gold);
tl.fromTo("#gd .ln", {{ strokeDashoffset: 1300 }}, {{ strokeDashoffset: 0, duration: 4.0, ease: "none", immediateRender: false }}, T.gold + 0.2);
tl.set("#gpc", {{ textContent: "−30%" }}, T.g30);
tl.fromTo("#flash", {{ opacity: 0 }}, {{ opacity: 0.6, duration: 0.05 }}, T.g30);
tl.to("#flash", {{ opacity: 0, duration: 0.4 }}, T.g30 + 0.06);
tl.to("#gd", {{ opacity: 0, y: -30, duration: 0.2 }}, T.goldOut);
// experts said nothing
tl.fromTo("#mute", {{ opacity: 0, scale: 0.4 }}, {{ opacity: 1, scale: 1, duration: 0.22, ease: "back.out(2.6)" }}, T.exp);
tl.to("#mute", {{ opacity: 0, scale: 0.7, duration: 0.18 }}, T.eX + 0.3);
tl.fromTo("#e0", {{ opacity: 0, scale: 0.5 }}, {{ opacity: 1, scale: 1, duration: 0.2, ease: "back.out(2.4)" }}, T.e1);
tl.fromTo("#e1", {{ opacity: 0, scale: 0.5 }}, {{ opacity: 1, scale: 1, duration: 0.2, ease: "back.out(2.4)" }}, T.e2);
tl.to(["#e0", "#e1"], {{ opacity: 0, scaleY: 0.05, duration: 0.12 }}, T.expOut);
// what you avoid
tl.fromTo("#nl", {{ opacity: 0, y: -40 }}, {{ opacity: 1, y: 0, duration: 0.22 }}, T.x0 - 0.1);
[T.x0, T.x1, T.x2].forEach((t, i) => {{ tl.fromTo("#n" + i, {{ opacity: 0, x: -50 }}, {{ opacity: 1, x: 0, duration: 0.2, ease: "power3.out" }}, t); }});
tl.to("#nl", {{ opacity: 0, y: -30, duration: 0.2 }}, T.xOut);
// what you get free
tl.fromTo("#kl", {{ opacity: 0, y: -40 }}, {{ opacity: 1, y: 0, duration: 0.22 }}, T.k0 - 0.1);
[T.k0, T.k1, T.k2].forEach((t, i) => {{ tl.fromTo("#k" + i, {{ opacity: 0, x: -50 }}, {{ opacity: 1, x: 0, duration: 0.2, ease: "power3.out" }}, t); }});
tl.to("#kl", {{ opacity: 0, y: -30, duration: 0.2 }}, T.kOut);
tl.fromTo("#fr", {{ opacity: 0, scale: 2.4, rotation: -14 }}, {{ opacity: 1, scale: 1, rotation: -6, duration: 0.16, ease: "power4.in" }}, T.free);
tl.fromTo("#white", {{ opacity: 0 }}, {{ opacity: 0.3, duration: 0.03 }}, T.free + 0.16);
tl.to("#white", {{ opacity: 0, duration: 0.25 }}, T.free + 0.2);
tl.fromTo("#fr .shn", {{ x: 0 }}, {{ x: 800, duration: 0.45, ease: "power2.inOut", immediateRender: false }}, T.free + 0.2);
tl.to("#fr", {{ opacity: 0, scale: 0.85, duration: 0.15 }}, T.freeOut);
tl.fromTo("#tgc", {{ opacity: 0, y: -80, scale: 0.9 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.35, ease: "back.out(1.6)" }}, T.tg);
tl.fromTo("#tgc .arr", {{ y: 0 }}, {{ y: 16, duration: 0.3, yoyo: true, repeat: 7, ease: "sine.inOut", immediateRender: false }}, T.tg + 0.5);
tl.fromTo("#tgc .btn", {{ scale: 1 }}, {{ scale: 0.92, duration: 0.08, yoyo: true, repeat: 1, immediateRender: false }}, T.tap);
tl.fromTo("#tgc .rip", {{ opacity: 0.9, scale: 0.3 }}, {{ opacity: 0, scale: 3.6, duration: 0.5, ease: "power2.out", immediateRender: false }}, T.tap);
'''
