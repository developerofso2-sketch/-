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
    (0.60, 1.42, "*ФАКТ ЕСТЬ ФАКТ*", Y),
    (1.42, 1.75, "ДЕП МЫНАНЫ", None),
    (1.75, 2.57, "ҚАРАҢЫЗДАРШЫ, ДОСТАР", None),
    (3.30, 3.94, "БІЗДЕ ТЕК ҚАНА", None),
    (3.94, 4.72, "*СИГНАЛ* БЕРІЛЕДІ", G),
    (5.07, 6.02, "ОРЫНДАП БЕРГЕННЕН КЕЙІН", None),
    (6.02, 6.42, "БОЛДЫ", None),
    (6.42, 7.36, "СІЗДЕР ПАЙДАЛАНЫҢЫЗ", None),
    (7.36, 8.00, "АЛАСЫЗДАР, КЕТЕСІЗДЕР", None),
    (8.04, 9.08, "МЫСАЛҒА *SELL* БЕРІЛДІ", R),
    (9.38, 10.81, "3655-59-ДАН", None),
    (11.29, 12.32, "*TAKE PROFIT* 45-ТЕ", G),
    (12.32, 12.87, "40-ТА ТҰР", None),
    (13.21, 13.66, "ЕНДІ ТӨМЕН ЖАҚҚА", None),
    (13.66, 14.26, "ҚАРАСАҢЫЗДАР", None),
    (14.26, 15.08, "*TAKE PROFIT 1*", G),
    (15.54, 16.26, "*2, 3*", G),
    (16.26, 17.28, "БІЗДЕ ОРЫНДАП БЕРГЕН", None),
    (17.28, 17.62, "ЯҒНИ", None),
    (17.62, 18.54, "БҰЛ НЕ ДЕГЕН", None),
    (18.54, 19.46, "СІЗДЕРГЕ ЕШҚАНДАЙ ДА", None),
    (19.46, 19.92, "1 КУРС", None),
    (19.92, 20.56, "АЛЫП ОҒАН ЕЩЕ", None),
    (20.56, 21.10, "*300 000*", R),
    (21.10, 22.32, "*500 000* МИЛЛИОНҒА ДЕЙІН", R),
    (22.32, 22.58, "ТӨЛЕП", None),
    (22.58, 23.41, "АҚШАНЫҢ *ҚАЖЕТІ ЖОҚ*", R),
    (23.81, 24.70, "НЕГЕ? ӨЙТКЕНІ МЕНІҢ", None),
    (24.70, 25.26, "ӨЗІМ АВТОР", None),
    # 25.26-26.02 guide «статьям бойынша», ASR «сатеген бойыншы» -> not captioned (asked the user)
    (26.39, 26.95, "БІРІНШІСІНЕН", None),
    (26.95, 27.38, "*СИГНАЛ* БЕРІЛЕДІ", G),
    (27.44, 28.39, "ЕКІНШІСІНЕН СІЗДЕРГЕ", None),
    (28.76, 29.58, "*КУРАТОР* ӨЗІ ЗВОНДАП", Y),
    (29.58, 30.36, "КӨМЕКТЕСЕТІН", None),
    (30.70, 31.42, "ҚАЛАЙ СДЕЛКА БЕРУ", None),
    (31.42, 32.36, "ҚАЛАЙ ЖҰМЫС ЖАСАУ КЕРЕК", None),
    (32.67, 33.34, "СОНЫҢ БАРЛЫҒЫ СІЗДЕРГЕ", None),
    (33.34, 34.10, "*ТЕГІН* БЕРІЛЕДІ", Y),
    (34.10, 34.70, "ЕШҚАНДАЙ АҚША", None),
    (34.70, 35.54, "*ТӨЛЕМЕЙСІЗДЕР*", G),
    (35.95, 36.35, "ДОСТАР, СОЛ", None),
    (36.35, 36.85, "*ТЕГІН* АЛУ ҮШІН", Y),
    (36.85, 37.39, "МЫНА ТӨМЕНДЕ ТҰРҒАН", None),
    (37.72, 38.50, "*ПОДРОБНЕЕ* КНОПКАСЫН", Y),
    (38.54, 39.19, "*ТЕЛЕГРАМ* КАНАЛҒА", B),
    (39.37, 39.78, "ӨТІҢІЗДЕР", None),
]
HI = [(3.2, 17.25)]
TOPCAP = [(0.5, 3.0)]
_face = json.load(open(os.path.join(HERE, "build", "face.json")))


def face_at(te):
    best = min(_face, key=lambda f: abs(f[0] - te))
    x, y = best[1], best[2]
    if not (150 < x < 930 and 600 < y < 1100):
        x, y = 600, 850
    return x, y


def K(t, s, kind="snap", screen=False):
    if screen:
        return (t, s, 540, 800, kind)
    x, y = face_at(tm(t) + 0.1)
    return (t, s, x, y - 40, kind)


CAM = [K(0.55, 1.0, screen=True), K(0.60, 1.08, screen=True), K(1.75, 1.0, screen=True),
       K(3.30, 1.0, screen=True), K(3.30, 1.06, "push", screen=True), K(8.04, 1.0, screen=True), K(9.38, 1.1, screen=True),
       K(11.29, 1.0, screen=True), K(13.21, 1.0, screen=True), K(13.21, 1.08, "push", screen=True),
       K(17.28, 1.08), K(18.54, 1.0), K(20.56, 1.16), K(21.10, 1.08), K(22.58, 1.22), K(23.81, 1.06), K(24.70, 1.14),
       K(26.39, 1.06), K(28.76, 1.18), K(30.70, 1.08), K(32.67, 1.04), K(33.34, 1.2), K(34.10, 1.06), K(34.70, 1.16),
       K(35.95, 1.04), K(38.54, 1.12)]
T = {k: tm(v) for k, v in dict(
    fakt=0.62, sig=3.94, sell=8.04, entry=9.38, tp=11.29, tp40=12.32, tp1=14.26, tp2=15.54, tp3=15.92, done=16.26, ladOut=17.26,
    price=19.46, p3=20.56, p5=21.10, nope=22.96, priceOut=23.70,
    pil1=26.39, pil2=27.44, call=28.76, how1=30.70, how2=31.42, pilOut=32.62,
    free=33.34, zero=34.70, freeOut=35.70,
    tg=35.95, tap=38.00).items()}
'''

CSS = r'''
.cap{{top:1260px}}
.cap.hi{{top:1380px}}
.cap.hi .w{{background:rgba(8,11,18,.72);border-radius:14px;padding:2px 14px 6px;margin:0 .06em}}
.cap.tp{{top:360px}}
/* ФАКТ seal */
#fk{{position:absolute;left:700px;top:500px;width:260px;height:260px;opacity:0}}
#fk .ring{{position:absolute;inset:0;border-radius:50%;border:12px solid #FFD23F;box-shadow:0 0 50px rgba(255,210,63,.6),inset 0 0 30px rgba(255,210,63,.4)}}
#fk .tx{{position:absolute;inset:0;display:flex;flex-direction:column;align-items:center;justify-content:center;font:700 78px/1 "Oswald KZ";color:#FFD23F}}
#fk .tx small{{font:800 34px "Golos KZ";color:#fff;margin-top:8px}}
/* price ladder */
#ld{{left:40px;top:150px;width:520px;height:660px;opacity:0}}
#ld .hd{{position:absolute;left:26px;top:20px;font:800 40px "Golos KZ";color:#fff}}
#ld .hd i{{font-style:normal;color:#ff5a5f}}
.lv{{position:absolute;left:26px;right:26px;height:4px;opacity:0}}
.lv b{{position:absolute;left:0;top:-26px;font:700 40px "Oswald KZ";color:#fff}}
.lv span{{position:absolute;right:66px;top:-24px;font:800 32px "Golos KZ";padding:2px 12px;border-radius:10px}}
.lv.en{{background:repeating-linear-gradient(90deg,#ff5a5f 0 14px,transparent 14px 24px)}}
.lv.en span{{background:#3a1218;color:#ff8a8d}}
.lv.tp{{background:repeating-linear-gradient(90deg,#3DFF8C 0 14px,transparent 14px 24px)}}
.lv.tp span{{background:#0f3a26;color:#3DFF8C}}
.lv .ok{{position:absolute;right:-6px;top:-30px;width:56px;height:56px;border-radius:14px;background:#17b26a;opacity:0;display:flex;align-items:center;justify-content:center}}
.lv .ok svg{{width:40px;height:40px;fill:none;stroke:#fff;stroke-width:3.6;stroke-linecap:round;stroke-linejoin:round}}
#pm{{position:absolute;left:210px;top:150px;width:34px;height:34px;margin:-17px 0 0 -17px;border-radius:50%;background:#FFD23F;opacity:0;box-shadow:0 0 30px rgba(255,210,63,.9)}}
#ld .done{{position:absolute;left:50%;bottom:26px;margin-left:-180px;width:360px;text-align:center;background:#17b26a;color:#fff;font:800 44px/1.5 "Golos KZ";border-radius:18px;opacity:0}}
/* course price */
#cp{{left:50%;top:170px;width:700px;height:300px;margin-left:-350px;opacity:0}}
#cp .lb{{position:absolute;left:40px;top:30px;font:800 44px "Golos KZ";color:#9fb3d1}}
#cp .num{{position:absolute;left:40px;top:96px;font:700 140px/1 "Oswald KZ";color:#ff5a5f}}
#cp .x{{position:absolute;left:20px;right:20px;top:150px;height:22px;background:#FF3030;border-radius:12px;transform-origin:left;transform:scaleX(0);box-shadow:0 0 30px rgba(255,48,48,.7)}}
#cp .no{{position:absolute;right:34px;top:30px;background:#e5484d;color:#fff;font:800 40px "Golos KZ";padding:8px 20px;border-radius:16px;opacity:0}}
/* pillars */
.pl{{position:absolute;top:120px;width:440px;height:400px;opacity:0;border-radius:32px;background:rgba(9,13,22,.84);border:2px solid rgba(255,255,255,.14);box-shadow:0 20px 50px rgba(0,0,0,.45);text-align:center}}
.pl .n{{font:700 120px/1 "Oswald KZ";color:#FFD23F;margin-top:24px}}
.pl .ic{{width:120px;height:120px;margin:12px auto 0;border-radius:30px;display:flex;align-items:center;justify-content:center}}
.pl .ic svg{{width:84px;height:84px}}
.pl .t{{font:800 50px "Golos KZ";color:#fff;margin-top:16px}}
.pl .s{{font:600 32px "Golos KZ";color:#9fb3d1;margin-top:6px}}
.hw{{position:absolute;left:100px;right:100px;height:84px;border-radius:22px;background:rgba(9,13,22,.86);border:2px solid rgba(61,255,140,.35);opacity:0;
  display:flex;align-items:center;gap:20px;padding:0 26px;font:800 44px "Golos KZ";color:#fff}}
.hw i{{font-style:normal;color:#3DFF8C;font-size:50px}}
/* free + zero */
#fr{{position:absolute;left:50%;top:230px;margin-left:-260px;width:520px;text-align:center;background:#FFD23F;color:#111;font:700 150px/1.1 "Oswald KZ";
  border-radius:26px;opacity:0;box-shadow:0 0 70px rgba(255,210,63,.6);overflow:hidden}}
#fr .shn{{position:absolute;top:-20%;bottom:-20%;width:100px;left:-140px;background:linear-gradient(90deg,transparent,rgba(255,255,255,.85),transparent);transform:skewX(-20deg)}}
#zr{{position:absolute;left:50%;top:470px;margin-left:-200px;width:400px;text-align:center;opacity:0;font:700 120px/1 "Oswald KZ";color:#3DFF8C;
  text-shadow:0 0 40px rgba(61,255,140,.6),0 8px 24px rgba(0,0,0,.5)}}
/* Telegram channel card (compact, above the head) */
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
SIG = '<svg viewBox="0 0 24 24"><path d="M3 17l5-6 4 4 8-9" fill="none" stroke="#3DFF8C" stroke-width="2.6" stroke-linecap="round" stroke-linejoin="round"/></svg>'
PHONE = '<svg viewBox="0 0 24 24"><path d="M6.6 10.8a15 15 0 006.6 6.6l2.2-2.2a1 1 0 011-.25 11.4 11.4 0 003.6.6 1 1 0 011 1V20a1 1 0 01-1 1A17 17 0 013 4a1 1 0 011-1h3.5a1 1 0 011 1c0 1.25.2 2.45.6 3.6a1 1 0 01-.25 1z" fill="#FFD23F"/></svg>'

LEVELS = [("en", "3659", "SELL", 120), ("en", "3655", "", 170), ("tp", "3645", "TP 1", 290), ("tp", "3640", "TP 2", 370), ("tp", "3635", "TP 3", 450)]

HTML = r'''  <div class="layer clip" id="gfx" data-start="0" data-duration="{DUR}" data-track-index="2">
    <div id="fk"><div class="ring"></div><div class="tx">ФАКТ<small>✓ нақты</small></div></div>
    <div class="panel" id="ld"><div class="hd">XAU/USD <i>▼ SELL</i></div>''' + "".join(
    f'<div class="lv {c}" id="l{i}" style="top:{y}px"><b>{p}</b>' + (f'<span>{lab}</span>' if lab else "") + (f'<div class="ok">{CHK}</div>' if c == "tp" else "") + "</div>"
    for i, (c, p, lab, y) in enumerate(LEVELS)) + '''<div id="pm"></div><div class="done">✓ ОРЫНДАЛДЫ</div></div>
    <div class="panel" id="cp"><div class="lb">1 КУРСҚА</div><div class="num"><span id="cpn">0</span> ₸</div><div class="x"></div><div class="no">ҚАЖЕТІ ЖОҚ</div></div>
    <div class="pl" id="pl1" style="left:80px"><div class="n">1</div><div class="ic" style="background:#0f3a26">''' + SIG + '''</div><div class="t">СИГНАЛ</div><div class="s">күнделікті</div></div>
    <div class="pl" id="pl2" style="left:560px"><div class="n">2</div><div class="ic" style="background:#3a2f0a">''' + PHONE + '''</div><div class="t">КУРАТОР</div><div class="s">өзі звондайды</div></div>
    <div class="hw" id="h1" style="top:180px"><i>✓</i>Қалай сделка беру</div>
    <div class="hw" id="h2" style="top:290px"><i>✓</i>Қалай жұмыс жасау</div>
    <div id="fr">ТЕГІН<div class="shn"></div></div>
    <div id="zr">0 ₸</div>
    <div id="tgc"><div class="cv"></div><div class="av"></div><div class="bd"><div class="nm">Едон трейдинг</div><div class="sb">1 001 подписчик</div>
      <div class="ln">t.me/edon_crypto</div>
      <div class="row2"><div class="btn">ПОДРОБНЕЕ<div class="rip"></div></div><div class="arr"><svg viewBox="0 0 76 76"><path d="M38 8v52M16 38l22 22 22-22"/></svg></div></div></div></div>
  </div>
'''

JS = r'''
// ФАКТ seal stamps next to him
tl.fromTo("#fk", {{ opacity: 0, scale: 2.2, rotation: -20 }}, {{ opacity: 1, scale: 1, rotation: -8, duration: 0.18, ease: "power4.in" }}, T.fakt);
tl.to("#fk", {{ opacity: 0, scale: 0.8, duration: 0.2 }}, T.sig - 1.2);
// price ladder: SELL zone, TP lines, price falls through TP1-TP3
tl.fromTo("#ld", {{ opacity: 0, x: -60 }}, {{ opacity: 1, x: 0, duration: 0.28, ease: "power3.out" }}, T.sell);
tl.fromTo(["#l0", "#l1"], {{ opacity: 0, scaleX: 0 }}, {{ opacity: 1, scaleX: 1, duration: 0.25, stagger: 0.12, transformOrigin: "left", ease: "power2.out" }}, T.sell + 0.25);
tl.fromTo("#l2", {{ opacity: 0, scaleX: 0 }}, {{ opacity: 1, scaleX: 1, duration: 0.22, transformOrigin: "left" }}, T.tp);
tl.fromTo("#l3", {{ opacity: 0, scaleX: 0 }}, {{ opacity: 1, scaleX: 1, duration: 0.22, transformOrigin: "left" }}, T.tp40);
tl.fromTo("#l4", {{ opacity: 0, scaleX: 0 }}, {{ opacity: 1, scaleX: 1, duration: 0.22, transformOrigin: "left" }}, T.tp40 + 0.2);
tl.fromTo("#pm", {{ opacity: 0, y: 0 }}, {{ opacity: 1, duration: 0.15, immediateRender: false }}, T.entry + 0.3);
tl.to("#pm", {{ y: 140, duration: 0.5, ease: "power2.in" }}, T.tp1 - 0.5);
tl.fromTo("#l2 .ok", {{ opacity: 0, scale: 0 }}, {{ opacity: 1, scale: 1, duration: 0.16, ease: "back.out(3)" }}, T.tp1);
tl.to("#pm", {{ y: 220, duration: 0.45, ease: "power2.in" }}, T.tp2 - 0.45);
tl.fromTo("#l3 .ok", {{ opacity: 0, scale: 0 }}, {{ opacity: 1, scale: 1, duration: 0.16, ease: "back.out(3)" }}, T.tp2);
tl.to("#pm", {{ y: 300, duration: 0.3, ease: "power2.in" }}, T.tp3 - 0.3);
tl.fromTo("#l4 .ok", {{ opacity: 0, scale: 0 }}, {{ opacity: 1, scale: 1, duration: 0.16, ease: "back.out(3)" }}, T.tp3);
tl.fromTo("#ld .done", {{ opacity: 0, y: 20 }}, {{ opacity: 1, y: 0, duration: 0.2, ease: "back.out(2)" }}, T.done);
tl.to("#ld", {{ opacity: 0, x: -60, duration: 0.22 }}, T.ladOut);
// course price 300 000 -> 500 000, crossed out
const cp = {{ v: 0 }};
tl.fromTo("#cp", {{ opacity: 0, y: -40 }}, {{ opacity: 1, y: 0, duration: 0.22 }}, T.price);
tl.fromTo(cp, {{ v: 0 }}, {{ v: 300000, duration: 0.5, ease: "power2.out", onUpdate: () => {{ document.getElementById("cpn").textContent = Math.round(cp.v / 1000) * 1000 === 0 ? "0" : (Math.round(cp.v / 1000) * 1000).toLocaleString("ru-RU"); }} }}, T.p3 - 0.3);
tl.fromTo(cp, {{ v: 300000 }}, {{ v: 500000, duration: 0.6, ease: "power2.out", immediateRender: false, onUpdate: () => {{ document.getElementById("cpn").textContent = (Math.round(cp.v / 1000) * 1000).toLocaleString("ru-RU"); }} }}, T.p5);
tl.fromTo("#cp .x", {{ scaleX: 0 }}, {{ scaleX: 1, duration: 0.14, ease: "power3.out", immediateRender: false }}, T.nope);
tl.fromTo("#cp .no", {{ opacity: 0, scale: 2 }}, {{ opacity: 1, scale: 1, duration: 0.15, ease: "power4.in" }}, T.nope + 0.08);
tl.to("#cp", {{ opacity: 0, y: -30, duration: 0.2 }}, T.priceOut);
// two pillars
tl.fromTo("#pl1", {{ opacity: 0, y: -60 }}, {{ opacity: 1, y: 0, duration: 0.25, ease: "back.out(1.8)" }}, T.pil1);
tl.fromTo("#pl2", {{ opacity: 0, y: -60 }}, {{ opacity: 1, y: 0, duration: 0.25, ease: "back.out(1.8)" }}, T.pil2);
tl.to("#pl2 .ic", {{ rotation: 12, duration: 0.05, yoyo: true, repeat: 9, ease: "none" }}, T.call);
tl.to(["#pl1", "#pl2"], {{ opacity: 0, y: -30, duration: 0.18 }}, T.how1 - 0.2);
tl.fromTo("#h1", {{ opacity: 0, x: -50 }}, {{ opacity: 1, x: 0, duration: 0.2, ease: "power3.out" }}, T.how1);
tl.fromTo("#h2", {{ opacity: 0, x: -50 }}, {{ opacity: 1, x: 0, duration: 0.2, ease: "power3.out" }}, T.how2);
tl.to(["#h1", "#h2"], {{ opacity: 0, y: -30, duration: 0.2, stagger: 0.03 }}, T.pilOut);
// ТЕГІН + 0 ₸
tl.fromTo("#fr", {{ opacity: 0, scale: 2.4, rotation: -14 }}, {{ opacity: 1, scale: 1, rotation: -6, duration: 0.16, ease: "power4.in" }}, T.free);
tl.fromTo("#white", {{ opacity: 0 }}, {{ opacity: 0.3, duration: 0.03 }}, T.free + 0.16);
tl.to("#white", {{ opacity: 0, duration: 0.25 }}, T.free + 0.2);
tl.fromTo("#fr .shn", {{ x: 0 }}, {{ x: 800, duration: 0.45, ease: "power2.inOut", immediateRender: false }}, T.free + 0.25);
tl.fromTo("#zr", {{ opacity: 0, scale: 0.5 }}, {{ opacity: 1, scale: 1, duration: 0.22, ease: "back.out(2.4)" }}, T.zero);
tl.to(["#fr", "#zr"], {{ opacity: 0, y: -30, duration: 0.2 }}, T.freeOut);
// Telegram channel card
tl.fromTo("#tgc", {{ opacity: 0, y: -80, scale: 0.9 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.35, ease: "back.out(1.6)" }}, T.tg);
tl.fromTo("#tgc .arr", {{ y: 0 }}, {{ y: 16, duration: 0.3, yoyo: true, repeat: 7, ease: "sine.inOut", immediateRender: false }}, T.tg + 0.5);
tl.fromTo("#tgc .btn", {{ scale: 1 }}, {{ scale: 0.92, duration: 0.08, yoyo: true, repeat: 1, immediateRender: false }}, T.tap);
tl.fromTo("#tgc .rip", {{ opacity: 0.9, scale: 0.3 }}, {{ opacity: 0, scale: 3.6, duration: 0.5, ease: "power2.out", immediateRender: false }}, T.tap);
'''
