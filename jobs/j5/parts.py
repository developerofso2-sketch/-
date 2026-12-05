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
    (1.55, 2.10, "ҚАРАҢЫЗДАРШЫ", None),
    (2.10, 2.66, "МЕН СІЗДЕРГЕ КӨРСЕТЕЙІН", None),
    (2.72, 3.35, "ҚАРАҢЫЗДАР", None),
    (3.71, 4.24, "*АЛТЫН* БОЙЫНША", Y),
    (4.24, 5.34, "СИГНАЛ БЕРІЛДІ", None),
    (5.56, 7.25, "3655, 59 *SELL*", R),
    (7.67, 8.58, "*TAKE PROFIT* БАРЛЫҒЫ", G),
    (8.58, 8.88, "ЖАЗЫЛҒАН", None),
    (8.90, 9.44, "*STOP LOSS*-ТА", R),
    (9.44, 10.11, "БАРЛЫҒЫ ЖАЗЫЛҒАН", None),
    (10.51, 12.24, "ЕНДІ ЕСКЕРТЕМІЗ *ЖАҢАЛЫҚ*", Y),
    (12.24, 12.72, "БАР ДЕП", None),
    (12.95, 13.68, "ИӘ, ЕНДІ ҚАРАҢЫЗДАРШЫ", None),
    (13.68, 14.36, "БІЗДІҢ СИГНАЛДАРЫМЫЗ", None),
    (14.36, 15.22, "*TAKE PROFIT* БІРГЕ", G),
    (15.22, 15.73, "БАРЫП БЕРГЕН", None),
    (16.12, 16.86, "*ЕКІГЕ* БАРЫП БЕРГЕН", G),
    (17.31, 17.72, "И СОСЫН", None),
    (17.72, 18.67, "ҚАЛАЙ *ҮШКЕ* БАРЫП БЕРГЕН", G),
    (19.19, 19.98, "И СОСЫН БІЗДЕ ТАҒЫ ДА", None),
    (19.98, 20.44, "*06:30*", Y),
    (20.44, 20.89, "БАЙҒА ЖАҢАЛЫҚҚА", None),
    (21.15, 22.02, "АШЫҢЫЗДАР ДЕДІМ", None),
    (22.02, 22.92, "ОЛ ДА *ОРЫНДАП* БЕРГЕН", G),
    (22.94, 23.74, "ЯҒНИ БІЗДЕ", None),
    (24.07, 24.70, "СІЗДЕРГЕ СИГНАЛ", None),
    (24.70, 25.30, "БЕРІЛМЕЙ ТҰРЫП", None),
    (25.32, 25.92, "*КУРАТОР* СІЗДЕРГЕ", Y),
    (25.92, 26.45, "ХАБАРЛАСАДЫ", None),
    (26.92, 27.82, "СИГНАЛ БЕРІЛГЕННЕН КЕЙІН", None),
    (27.82, 28.34, "АЙТАДЫ", None),
    (28.68, 29.12, "БЫЛАЙ *КІРЕСІҢ*", Y),
    (29.12, 29.80, "БЫЛАЙ АШАСЫҢ СДЕЛКАНЫ", None),
    (29.80, 30.99, "БЫЛАЙ ЖҰМЫС ЖАСАЙСЫҢ", None),
    (31.32, 31.90, "МЫНАНДАЙ *СТРАТЕГИЯМЕН*", Y),
    (31.90, 32.46, "ЖАСАЙМЫЗ", None),
    (32.46, 33.25, "ЯҒНИ СІЗДЕРГЕ", None),
    (33.61, 34.85, "БАРЛЫҒЫН *ТЕГІН* БЕРІЛЕДІ", Y),
    (35.18, 35.88, "СІЗДЕРГЕ ЕШҚАНДАЙ 1", None),
    (35.88, 36.30, "КУРСҚА", None),
    (36.61, 37.30, "*АҚША ТӨЛЕП*", R),
    (37.30, 38.16, "БІРЕУДЕН БІЛІМІН АЛЫП", None),
    (38.16, 38.84, "ЕЩЕ ОНЫҢ ЕРТЕҢ", None),
    (38.84, 39.65, "АРТЫНАН *ЖҮГІРІП*", R),
    (39.99, 40.54, "ЕЩЕ ОЛ ЕРТЕҢ", None),
    (40.54, 41.98, "ҮЙРЕНБЕЙ ҚАЛСАҢ", None),
    (42.40, 42.94, "*СЕНЕН КӨРІП*", R),
    (42.94, 43.46, "ДЕГЕН СИЯҚТЫ НӘРСЕЛЕР", None),
    (43.46, 44.02, "БОЛМАУ ҮШІН", None),
    (44.02, 44.94, "БАРЛЫҒЫН БІЗ СІЗДЕРГЕ", None),
    (44.94, 45.62, "*ТЕГІН* БЕРІВАТЫРМЫЗ", Y),
    (45.98, 46.76, "СОЛ ТЕГІН ЗАТТЫ", None),
    (46.76, 47.20, "АЛУ ҮШІН", None),
    (47.50, 48.10, "МЫНА ТӨМЕНДЕ ТҰРҒАН", None),
    (48.10, 48.36, "*ПОДРОБНЕЕ*", Y),
    (48.36, 49.00, "КНОПКАСЫН БАСЫП", None),
    (49.00, 49.73, "*TELEGRAM* КАНАЛҒА", B),
    (49.73, 50.27, "ӨТІҢІЗДЕР", None),
]
HI = [(2.70, 18.70)]     # screen footage: boxed captions
TOPCAP = [(1.5, 2.70)]   # wide opening shot: captions on the empty wall
_face = json.load(open(os.path.join(HERE, "build", "face.json")))


def face_at(te):
    best = min(_face, key=lambda f: abs(f[0] - te))
    x, y = best[1], best[2]
    if not (150 < x < 930 and 650 < y < 1250):
        x, y = 540, 1000
    return x, y


def K(t, s, kind="snap", screen=False):
    if screen:
        return (t, s, 540, 900, kind)
    x, y = face_at(tm(t) + 0.1)
    return (t, s, x, y - 60, kind)


CAM = [K(1.5, 1.0, screen=True), K(2.72, 1.0, screen=True), K(2.72, 1.06, "push", screen=True),
       K(10.51, 1.0, screen=True), K(10.51, 1.06, "push", screen=True), K(14.36, 1.0, screen=True),
       K(14.36, 1.08, "push", screen=True),
       K(19.19, 1.0), K(19.98, 1.1), K(20.44, 1.0), K(22.02, 1.1), K(22.94, 1.0), K(25.32, 1.08), K(26.92, 1.0),
       K(28.68, 1.08), K(29.80, 1.0), K(31.32, 1.06), K(32.46, 1.0), K(33.61, 1.12), K(35.18, 1.0),
       K(36.61, 1.1), K(37.30, 1.0), K(38.84, 1.1), K(39.99, 1.0), K(42.40, 1.12), K(42.94, 1.0),
       K(44.94, 1.1), K(45.98, 1.0), K(49.00, 1.06)]
T = {k: tm(v) for k, v in dict(
    hook=1.55, sig=3.71, sell=5.56, tp=7.67, sl=8.90, news=10.51, newsOut=12.80,
    tp1=14.94, tp2=16.12, tp3=17.92, sigOut=18.66,
    clock=19.98, news2=20.44, done=22.02, clockOut=22.94,
    cur=25.32, b1=26.92, b2=28.68, b3=29.14, b4=29.80, b5=31.32, curOut=32.46,
    free=33.61, freeOut=34.86,
    x0=35.88, x1=38.84, x2=42.40, xOut=44.02,
    zero=44.94, zeroOut=45.90,
    tg=45.98, tap=48.36, tgEnd=50.27).items()}
'''

CSS = r'''
.cap{{top:1380px}}
.cap.hi{{top:1370px}}
.cap.hi .w{{background:rgba(8,11,18,.72);border-radius:14px;padding:2px 14px 6px;margin:0 .06em}}
.cap.tp{{top:430px}}
/* hook chip */
#hk{{position:absolute;left:50%;top:190px;margin-left:-330px;width:660px;height:120px;opacity:0;display:flex;align-items:center;justify-content:center;gap:18px;
  background:rgba(8,11,18,.82);border:2px solid rgba(61,255,140,.4);border-radius:30px;font:800 44px "Golos KZ";color:#fff}}
#hk b{{color:#3DFF8C}}
/* signal card */
#sc{{left:40px;top:150px;width:560px;height:540px;opacity:0}}
#sc .hd{{display:flex;align-items:center;gap:16px;padding:22px 26px 14px}}
#sc .gold{{width:70px;height:46px;border-radius:8px;background:linear-gradient(135deg,#ffe38a,#d4a21c 60%,#a5780a);box-shadow:inset 0 0 0 3px rgba(255,255,255,.35);transform:skewX(-12deg)}}
#sc .pair{{font:800 44px "Golos KZ";color:#fff}}
#sc .pair i{{font-style:normal;color:#FFD23F}}
.row{{position:absolute;left:26px;right:26px;height:62px;border-radius:14px;display:flex;align-items:center;padding:0 20px;opacity:0;
  font:700 44px "Oswald KZ";color:#fff;background:#1a2236}}
.row .k{{width:120px;color:#9fb3d1}}
.row .v{{flex:1}}
.row .ok{{width:46px;height:46px;border-radius:12px;background:#17b26a;display:flex;align-items:center;justify-content:center;opacity:0}}
.row .ok svg{{width:34px;height:34px;fill:none;stroke:#fff;stroke-width:3.6;stroke-linecap:round;stroke-linejoin:round}}
.row.sell{{background:#3a1218;border:2px solid #e5484d}}
.row.sell .k{{color:#ff8a8d}}
.row.tp .k{{color:#3DFF8C}}
.row.sl .k{{color:#ff8a8d}}
#nw{{position:absolute;right:40px;top:230px;width:390px;opacity:0;padding:18px 22px;border-radius:24px;background:rgba(40,28,6,.9);border:2px solid #FFD23F;
  font:800 40px/1.15 "Golos KZ";color:#FFD23F;box-shadow:0 0 40px rgba(255,210,63,.35)}}
#nw span{{display:block;font:700 34px "Golos KZ";color:#fff}}
/* clock */
#ck{{left:50%;top:170px;width:620px;height:220px;margin-left:-310px;opacity:0;display:flex;align-items:center;gap:30px;padding:0 36px}}
#ck .dial{{width:150px;height:150px;border-radius:50%;border:8px solid #FFD23F;position:relative;flex:none}}
#ck .hh{{position:absolute;left:50%;top:50%;width:8px;height:44px;margin:-44px 0 0 -4px;background:#fff;border-radius:4px;transform-origin:50% 100%;transform:rotate(195deg)}}
#ck .mh{{position:absolute;left:50%;top:50%;width:6px;height:60px;margin:-60px 0 0 -3px;background:#FFD23F;border-radius:3px;transform-origin:50% 100%;transform:rotate(180deg)}}
#ck .t{{font:700 110px/1 "Oswald KZ";color:#fff}}
#ck .ok{{position:absolute;right:30px;top:-30px;background:#17b26a;color:#fff;font:800 40px "Golos KZ";padding:10px 22px;border-radius:18px;opacity:0;
  box-shadow:0 0 30px rgba(23,178,106,.6)}}
/* curator chat */
#cu{{left:50%;top:120px;width:700px;height:600px;margin-left:-350px;opacity:0}}
#cu .hd{{display:flex;align-items:center;gap:18px;padding:22px 26px;border-bottom:2px solid rgba(255,255,255,.1)}}
#cu .av{{width:76px;height:76px;border-radius:50%;background:#2b3550;display:flex;align-items:center;justify-content:center;position:relative}}
#cu .av svg{{width:52px;height:52px}}
#cu .on{{position:absolute;right:0;bottom:0;width:22px;height:22px;border-radius:50%;background:#3DFF8C;border:4px solid #0b111d}}
#cu .nm{{font:800 42px "Golos KZ";color:#fff}}
#cu .st{{font:600 28px "Golos KZ";color:#3DFF8C}}
.bb{{position:absolute;left:30px;max-width:560px;padding:14px 24px;border-radius:24px 24px 24px 6px;background:#24304d;color:#fff;font:700 40px "Golos KZ";opacity:0}}
.bb b{{color:#3DFF8C}}
/* free stamp */
#fr{{position:absolute;left:50%;top:260px;margin-left:-260px;width:520px;text-align:center;background:#FFD23F;color:#111;font:700 150px/1.1 "Oswald KZ";
  border-radius:26px;opacity:0;box-shadow:0 0 70px rgba(255,210,63,.6);overflow:hidden}}
#fr .shn{{position:absolute;top:-20%;bottom:-20%;width:100px;left:-140px;background:linear-gradient(90deg,transparent,rgba(255,255,255,.85),transparent);transform:skewX(-20deg)}}
/* no-list */
#nl{{left:50%;top:150px;width:700px;height:400px;margin-left:-350px;opacity:0}}
.nx{{position:absolute;left:30px;right:30px;height:96px;display:flex;align-items:center;gap:22px;opacity:0;font:800 46px "Golos KZ";color:#fff}}
.nx .xx{{width:62px;height:62px;border-radius:16px;background:#e5484d;display:flex;align-items:center;justify-content:center;flex:none}}
.nx .xx svg{{width:40px;height:40px;fill:none;stroke:#fff;stroke-width:4;stroke-linecap:round}}
.nx .tx{{position:relative}}
.nx .tx:after{{content:"";position:absolute;left:-4px;right:-4px;top:52%;height:6px;background:#e5484d;border-radius:3px;transform:scaleX(var(--s,0));transform-origin:left}}
/* zero */
#zr{{position:absolute;left:50%;top:200px;margin-left:-250px;width:500px;text-align:center;opacity:0}}
#zr .n{{font:700 220px/1 "Oswald KZ";color:#3DFF8C;text-shadow:0 0 50px rgba(61,255,140,.6),0 10px 30px rgba(0,0,0,.5)}}
#zr .l{{font:800 56px "Golos KZ";color:#fff;letter-spacing:.1em;text-shadow:0 4px 18px rgba(0,0,0,.6)}}
/* Telegram channel card (from the user's channel) */
#tgc{{position:absolute;left:50%;top:80px;width:700px;margin-left:-350px;border-radius:40px;overflow:hidden;opacity:0;background:#17212b;
  box-shadow:0 30px 70px rgba(0,0,0,.6);border:2px solid rgba(255,255,255,.12)}}
#tgc .cv{{height:230px;background:url(assets/tg_cover.jpg) center/cover;position:relative}}
#tgc .cv:after{{content:"";position:absolute;inset:0;background:linear-gradient(rgba(0,0,0,0) 45%,rgba(23,33,43,1))}}
#tgc .av{{position:absolute;left:30px;top:170px;width:116px;height:116px;border-radius:50%;border:6px solid #17212b;background:url(assets/tg_avatar.jpg) center/cover;z-index:2}}
#tgc .bd{{padding:18px 30px 26px 170px}}
#tgc .nm{{font:800 50px "Golos KZ";color:#fff}}
#tgc .sb{{font:600 30px "Golos KZ";color:#8fa3b8;margin-top:2px}}
#tgc .ds{{display:none}}
#tgc .ln{{font:700 30px "Golos KZ";color:#5fb8ff;margin-top:4px}}
#tgc .row2{{display:flex;align-items:center;gap:20px;margin:18px 0 0 -140px}}
#tgc .btn{{flex:1;text-align:center;background:#2AABEE;color:#fff;font:800 46px "Golos KZ";padding:14px 0 18px;border-radius:24px;position:relative}}
#tgc .rip{{position:absolute;left:50%;top:50%;width:140px;height:140px;margin:-70px;border-radius:50%;border:6px solid #fff;opacity:0}}
#tgc .arr{{width:76px;height:76px}}
#tgc .arr svg{{width:76px;height:76px;fill:none;stroke:#FFD23F;stroke-width:9;stroke-linecap:round;stroke-linejoin:round;filter:drop-shadow(0 0 14px rgba(255,210,63,.7))}}
'''

CHK = '<svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7"/></svg>'
XX = '<svg viewBox="0 0 24 24"><path d="M6 6l12 12M18 6L6 18"/></svg>'
USER = '<svg viewBox="0 0 24 24"><circle cx="12" cy="8" r="4.2" fill="#cfd8ef"/><path d="M3.5 21c.8-4.4 4.2-6.6 8.5-6.6s7.7 2.2 8.5 6.6" fill="#cfd8ef"/></svg>'


def _row(i, cls, k, v, top):
    ok = f'<div class="ok">{CHK}</div>' if cls == "tp" else ""
    return f'<div class="row {cls}" id="w{i}" style="top:{top}px"><span class="k">{k}</span><span class="v">{v}</span>{ok}</div>'


ROWS = (_row(0, "sell", "SELL", "3655 – 3659", 100) + _row(1, "tp", "TP 1", "3645", 176) + _row(2, "tp", "TP 2", "3640", 246)
        + _row(3, "tp", "TP 3", "3635", 316) + _row(4, "tp", "TP 4", "3625", 386) + _row(5, "sl", "SL", "3665", 456))

HTML = r'''  <div class="layer clip" id="gfx" data-start="0" data-duration="{DUR}" data-track-index="2">
    <div id="hk">XAU/USD · TP <b>1 ✓ 2 ✓ 3 ✓</b></div>
    <div class="panel" id="sc"><div class="hd"><div class="gold"></div><div class="pair">АЛТЫН <i>XAU/USD</i></div></div>''' + ROWS + '''</div>
    <div id="nw">⚠ ЖАҢАЛЫҚ<span>NFP · ескерту</span></div>
    <div class="panel" id="ck"><div class="dial"><div class="hh"></div><div class="mh"></div></div><div class="t">06:30</div><div class="ok">✓ ОРЫНДАЛДЫ</div></div>
    <div class="panel" id="cu"><div class="hd"><div class="av">''' + USER + '''<div class="on"></div></div><div><div class="nm">КУРАТОР</div><div class="st">● online</div></div></div>
      <div class="bb" id="u0" style="top:150px">Сигнал берілді <b>✓</b></div>
      <div class="bb" id="u1" style="top:240px">Былай кіресің</div>
      <div class="bb" id="u2" style="top:330px">Былай ашасың</div>
      <div class="bb" id="u3" style="top:420px">Былай жұмыс жасайсың</div>
      <div class="bb" id="u4" style="top:510px"><b>Стратегия</b> 📈</div></div>
    <div id="fr">ТЕГІН<div class="shn"></div></div>
    <div class="panel" id="nl">''' + "".join(
    f'<div class="nx" id="n{i}" style="top:{30 + i * 116}px"><div class="xx">{XX}</div><div class="tx">{t}</div></div>'
    for i, t in enumerate(["КУРСҚА АҚША ТӨЛЕУ", "АРТЫНАН ЖҮГІРУ", "«СЕНЕН КӨРІП»"])) + '''</div>
    <div id="zr"><div class="n">0 ₸</div><div class="l">ТЕГІН</div></div>
    <div id="tgc"><div class="cv"></div><div class="av"></div><div class="bd"><div class="nm">Едон трейдинг</div><div class="sb">1 001 подписчик</div>
      <div class="ds">Трейдинг | күнделікті эфир</div><div class="ln">t.me/edon_crypto</div>
      <div class="row2"><div class="btn">ПОДРОБНЕЕ<div class="rip"></div></div><div class="arr"><svg viewBox="0 0 76 76"><path d="M38 8v52M16 38l22 22 22-22"/></svg></div></div></div></div>
  </div>
'''

JS = r'''
// hook chip: the payoff promised up front
tl.fromTo("#hk", {{ opacity: 0, y: -40, scale: 0.85 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.25, ease: "back.out(2)" }}, T.hook);
tl.to("#hk", {{ opacity: 0, y: -30, duration: 0.2 }}, T.sig - 0.35);
// signal card builds as he reads the real message
tl.fromTo("#sc", {{ opacity: 0, x: -60 }}, {{ opacity: 1, x: 0, duration: 0.28, ease: "power3.out" }}, T.sig);
tl.fromTo("#w0", {{ opacity: 0, x: -40 }}, {{ opacity: 1, x: 0, duration: 0.2, ease: "back.out(2)" }}, T.sell);
[1, 2, 3, 4].forEach((i, k) => {{
  tl.fromTo("#w" + i, {{ opacity: 0, x: -40 }}, {{ opacity: 1, x: 0, duration: 0.18, ease: "power3.out" }}, T.tp + k * 0.16);
}});
tl.fromTo("#w5", {{ opacity: 0, x: -40 }}, {{ opacity: 1, x: 0, duration: 0.18, ease: "power3.out" }}, T.sl);
tl.fromTo("#nw", {{ opacity: 0, scale: 0.6, rotation: 6 }}, {{ opacity: 1, scale: 1, rotation: 0, duration: 0.25, ease: "back.out(2.4)" }}, T.news);
tl.to("#nw", {{ x: 10, duration: 0.05, yoyo: true, repeat: 5 }}, T.news + 0.3);
tl.to("#nw", {{ opacity: 0, duration: 0.2 }}, T.newsOut);
[T.tp1, T.tp2, T.tp3].forEach((t, i) => {{
  tl.fromTo("#w" + (i + 1) + " .ok", {{ opacity: 0, scale: 0 }}, {{ opacity: 1, scale: 1, duration: 0.18, ease: "back.out(3)" }}, t);
  tl.to("#w" + (i + 1), {{ backgroundColor: "#0f3a26", duration: 0.2 }}, t);
}});
tl.to("#sc", {{ opacity: 0, x: -60, duration: 0.22 }}, T.sigOut);
// 06:30 news, done
tl.fromTo("#ck", {{ opacity: 0, y: -40 }}, {{ opacity: 1, y: 0, duration: 0.25, ease: "power3.out" }}, T.clock);
tl.fromTo("#ck .mh", {{ rotation: 0 }}, {{ rotation: 180, duration: 0.5, ease: "power2.out", immediateRender: false }}, T.clock);
tl.fromTo("#ck .ok", {{ opacity: 0, scale: 2, rotation: -10 }}, {{ opacity: 1, scale: 1, rotation: -4, duration: 0.16, ease: "power4.in" }}, T.done);
tl.to("#ck", {{ opacity: 0, y: -30, duration: 0.2 }}, T.clockOut);
// curator chat
tl.fromTo("#cu", {{ opacity: 0, y: -40 }}, {{ opacity: 1, y: 0, duration: 0.25, ease: "power3.out" }}, T.cur);
[T.b1, T.b2, T.b3, T.b4, T.b5].forEach((t, i) => {{
  tl.fromTo("#u" + i, {{ opacity: 0, y: 24, scale: 0.85 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.18, ease: "back.out(2.2)" }}, t);
}});
tl.to("#cu", {{ opacity: 0, y: -30, duration: 0.2 }}, T.curOut);
// ТЕГІН
tl.fromTo("#fr", {{ opacity: 0, scale: 2.4, rotation: -14 }}, {{ opacity: 1, scale: 1, rotation: -6, duration: 0.16, ease: "power4.in" }}, T.free);
tl.fromTo("#white", {{ opacity: 0 }}, {{ opacity: 0.3, duration: 0.03 }}, T.free + 0.16);
tl.to("#white", {{ opacity: 0, duration: 0.25 }}, T.free + 0.2);
tl.fromTo("#fr .shn", {{ x: 0 }}, {{ x: 800, duration: 0.45, ease: "power2.inOut", immediateRender: false }}, T.free + 0.25);
tl.to("#fr", {{ opacity: 0, scale: 0.85, duration: 0.2 }}, T.freeOut);
// what you avoid
tl.fromTo("#nl", {{ opacity: 0, y: -40 }}, {{ opacity: 1, y: 0, duration: 0.22 }}, T.x0 - 0.1);
[T.x0, T.x1, T.x2].forEach((t, i) => {{
  tl.fromTo("#n" + i, {{ opacity: 0, x: -50 }}, {{ opacity: 1, x: 0, duration: 0.2, ease: "power3.out" }}, t);
  tl.fromTo("#n" + i + " .tx", {{ "--s": 0 }}, {{ "--s": 1, duration: 0.18, ease: "power2.out", immediateRender: false }}, t + 0.5);
}});
tl.to("#nl", {{ opacity: 0, y: -30, duration: 0.2 }}, T.xOut);
// 0 ₸
tl.fromTo("#zr", {{ opacity: 0, scale: 0.5 }}, {{ opacity: 1, scale: 1, duration: 0.25, ease: "back.out(2.4)" }}, T.zero);
tl.to("#zr", {{ opacity: 0, y: -30, duration: 0.18 }}, T.zeroOut);
// Telegram channel card
tl.fromTo("#tgc", {{ opacity: 0, y: -80, scale: 0.9 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.35, ease: "back.out(1.6)" }}, T.tg);
tl.fromTo("#tgc .arr", {{ y: 0 }}, {{ x: 0, y: 16, duration: 0.3, yoyo: true, repeat: 7, ease: "sine.inOut", immediateRender: false }}, T.tg + 0.5);
tl.fromTo("#tgc .btn", {{ scale: 1 }}, {{ scale: 0.92, duration: 0.08, yoyo: true, repeat: 1, immediateRender: false }}, T.tap);
tl.fromTo("#tgc .rip", {{ opacity: 0.9, scale: 0.3 }}, {{ opacity: 0, scale: 3.6, duration: 0.5, ease: "power2.out", immediateRender: false }}, T.tap);
'''
