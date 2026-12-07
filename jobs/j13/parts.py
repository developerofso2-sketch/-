import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from zh_lib import DATA_HEAD, CSS as BASE, JS_HELPERS, tg_card, items, CHK, XX

DATA = DATA_HEAD + r'''
CAPS = [
    (0.80, 1.86, "ТРЕЙДИНГТЕ НЕГІЗІ", None),
    (1.86, 3.10, "ЕҢ *ҚИЫН* НӘРСЕ", R),
    (3.10, 4.50, "ОЛ *ГРАФИКТІ* ТҮСІНУ ЕМЕС", Y),
    (4.50, 5.42, "ЖАЛПЫ *ӨЗІҢДІ ТОҚТАТА*", G),
    (5.42, 6.05, "*БІЛУ*", G),
    (6.20, 7.28, "СЕБЕБІ СЕН", None),
    (7.28, 8.04, "*1* СДЕЛКА АШТЫҢ", Y),
    (8.04, 8.56, "*ПАЙДА* КӨРДІҢ", G),
    (8.56, 9.44, "*2-НШІ* СДЕЛКА АШТЫҢ", Y),
    (9.44, 10.16, "ТАҒЫ *ПАЙДА* КӨРДІҢ", G),
    (10.16, 10.86, "*ҮШІНШІСІН*", Y),
    (10.86, 11.64, "ТАҒЫ *ПАЙДА* КӨРДІҢ", G),
    (11.64, 12.52, "ЯҒНИ СЕНДЕ", None),
    (12.52, 13.54, "*ОЙ* ҚАЛЫПТАСАДЫ", Y),
    (13.54, 14.40, "ИӘ, МЕН ҚАЗІР", None),
    (14.40, 15.20, "*КӨП СДЕЛКА* АШҚАН САЙЫН", Y),
    (16.30, 18.02, "ДЕГЕН ОЙЫНДА ҚАЛУЫ МҮМКІН", None),
    (18.02, 18.89, "СОЛАЙЫНАН СЕН", None),
    (18.89, 19.79, "КЕЛЕСІ СДЕЛКАҢДЫ", None),
    (19.79, 20.85, "*ТҮНГЕ* ҚАЛДЫРЫП", Y),
    (21.13, 22.25, "КЕЛЕСІ КҮНДІ КҮТЕСІҢ", None),
    (22.25, 22.96, "*ҰЙЫҚТАП* ҚАЛАСЫҢ", Y),
    (22.96, 24.77, "ПОТОМ КЕЛЕСІ КҮНІ ҚАРАЙСЫҢ", None),
    (24.77, 26.12, "БОЛМАСА ТҮНДЕ ҚАРАУЫ МҮМКІН", None),
    (26.40, 27.82, "ЯҒНИ СЕН КӨРУІ МҮМКІН", None),
    (28.09, 29.11, "ОЛ ЖЕРДЕ ОСЫҒАН", None),
    (29.11, 30.25, "ДЕЙІНГІ ТАПҚАН БАРЛЫҚ", None),
    (30.25, 31.00, "*ДЕПОЗИТІҢДІ*", R),
    (31.00, 31.77, "*ЖОҒАЛТУЫ* МҮМКІН", R),
    (32.07, 33.27, "СЕНДЕ *ҮЛКЕН МИНУС* БОЛУЫ МҮМКІН", R),
    (33.27, 34.62, "СОЛ СЕБЕПТІ ЖАЛПЫ", None),
    (34.62, 36.38, "НЕГІЗІ *МАҢЫЗДЫСЫ*", Y),
    (36.38, 37.23, "ЖАЛПЫ ТРЕЙДИНГКЕ", None),
    (37.23, 38.69, "ҚАНША РЕТ КІРІП ШЫҒУДЫҢ", None),
    (38.69, 40.50, "*ПАЙДАСЫ ЖОҚ*", R),
    (40.91, 41.90, "ТЕК ҚАНА НАҚТЫ ҚАЙ ЖЕРДЕН", None),
    (41.90, 42.76, "*КІРІП*, НАҚТЫ ҚАЙ ЖЕРДЕН", G),
    (42.76, 43.59, "*ШЫҒУ* КЕРЕКТІГІН БІЛСЕҢ", G),
    (43.59, 44.42, "БОЛДЫ", None),
    (44.70, 45.58, "ТЕК *ӨЗ-ӨЗІҢДІ*", Y),
    (45.58, 46.41, "*ҰСТАЙ БІЛУ* КЕРЕКСІҢ", G),
    (46.41, 47.41, "*КӨП ОТПЕН*", R),
    (47.41, 48.63, "КІРМЕУ КЕРЕКСІҢ", None),
    (48.85, 49.76, "ӘРИНЕ СОЛ ҮШІН", None),
    (50.07, 51.31, "*1 КҮН* БОЛСА ДА", Y),
    (51.31, 52.58, "ТРЕНДКЕ КІРМЕЙ ҚАЛУ", None),
    (52.58, 53.62, "ЖАЛПЫ ОЛ ЕШҚАНДАЙ", None),
    (53.62, 54.30, "*ЗИЯНЫ ЖОҚ*", G),
    (54.55, 55.41, "*НАОБОРОТ* ОЛ СЕН ҮШІН", Y),
    (55.41, 56.26, "*ПАЙДАЛЫ* БОЛУЫ МҮМКІН", G),
    (56.26, 58.20, "ЖАЛПЫ ӨЗІМНІҢ *TELEGRAM* КАНАЛЫМ", B),
    (58.20, 59.13, "БАР, ТРЕЙДИНГКЕ ҚАТЫСТЫ", None),
    (59.13, 60.23, "ЯҒНИ *АЛТЫНҒА* ҚАТЫСТЫ", Y),
    (60.52, 61.31, "СОЛ ЖАҚТА БІЗ КӨПТЕГЕН", None),
    (61.31, 61.72, "*АҚПАРАТТАРМЕН*", Y),
    (61.72, 62.48, "БӨЛІСЕТІН БОЛАМЫЗ", None),
    (62.48, 63.23, "ЖӘНЕ ӘРИНЕ", None),
    (63.23, 64.18, "*ҮЛКЕН ПЛЮС*", G),
    (64.47, 65.19, "ОЛ БІЗДЕ КҮНДЕЛІКТІ", None),
    (65.19, 65.80, "*ТҰРАҚТЫ*", G),
    (65.80, 67.28, "ӨЗІМНІҢ *СИГНАЛДАРЫМДЫ*", G),
    (67.28, 68.28, "БЕРЕТІН БОЛАМЫН", None),
    (68.61, 69.28, "МЕНІҢ КАНАЛЫМА", None),
    (69.28, 70.30, "*ТІРКЕЛІП* ЖАЗЫЛЫП АЛЫҢЫЗДАР", Y),
    (70.30, 71.64, "МЕН СІЗДЕРДІ КАНАЛДА КҮТЕТІН БОЛАМЫН", None),
]
HI = []
CAM = [K(0.72, 1.06), K(1.86, 1.2), K(3.10, 1.06), K(4.50, 1.22), K(6.20, 1.04), K(6.20, 1.1, "push"), K(10.16, 1.2),
       K(11.64, 1.06), K(12.52, 1.18), K(13.54, 1.06), K(14.40, 1.2), K(16.30, 1.06), K(18.02, 1.0), K(18.02, 1.08, "push"),
       K(22.25, 1.22), K(22.96, 1.06), K(26.40, 1.1), K(28.09, 1.04), K(30.25, 1.26), K(32.07, 1.12), K(33.27, 1.04),
       K(34.62, 1.18), K(36.38, 1.06), K(38.69, 1.24), K(40.91, 1.06), K(42.76, 1.16), K(44.70, 1.06), K(45.58, 1.2),
       K(46.41, 1.06), K(48.85, 1.04), K(50.07, 1.16), K(51.31, 1.06), K(53.62, 1.24), K(54.55, 1.06), K(55.41, 1.18),
       K(56.26, 1.04), K(56.26, 1.12, "push"), K(63.23, 1.22), K(64.47, 1.06), K(68.61, 1.04), K(68.61, 1.12, "push")]
T = {k: tm(v) for k, v in dict(
    hk=0.80, hX=3.10, hOk=4.50, hOut=6.10,
    s1=7.28, s2=8.56, s3=10.16, think=14.40, sOut=18.00,
    night=19.79, sleep=22.25, look=24.77, see=26.40, crash=30.25, minus=32.07, crashOut=33.25,
    mz=36.38, mzX=38.69, mzOut=40.55, inout=41.00, inP=41.90, outP=42.76, ioOut=44.45, stop=45.58, lot=46.41, stopOut=48.60,
    day=50.07, ok=53.62, plus=55.41, dayOut=56.20,
    tg=56.26, gt=59.13, inf=61.31, plus2=63.23, sig=65.80, tap=69.28).items()}
'''

CSS = BASE + r'''
.cap{{top:1390px}}
.cap.hi{{top:1390px}}
#hk{{left:50%;top:150px;width:760px;height:330px;margin-left:-380px;opacity:0}}
#hk .q{{position:absolute;left:30px;top:24px;font:800 44px "Golos KZ";color:#fff}}
#hk .q b{{color:#ff6b6f}}
.hr{{position:absolute;left:30px;right:30px;height:100px;display:flex;align-items:center;gap:22px;opacity:0;font:800 50px "Golos KZ";color:#fff;padding:0 20px;border-radius:20px;background:#1a2236}}
.hr .ic{{width:66px;height:66px;border-radius:16px;display:flex;align-items:center;justify-content:center;flex:none}}
.hr .ic svg{{width:44px;height:44px;fill:none;stroke:#fff;stroke-width:4;stroke-linecap:round;stroke-linejoin:round}}
#h1{{top:100px}} #h1 .ic{{background:#e5484d}} #h1 span{{text-decoration:line-through;text-decoration-color:#ff5a5f;text-decoration-thickness:6px}}
#h2{{top:212px;border:3px solid #17b26a}} #h2 .ic{{background:#17b26a}}
#tr{{position:absolute;left:50%;top:160px;width:740px;height:220px;margin-left:-370px;opacity:0;display:flex;gap:18px;justify-content:center;align-items:center}}
.td{{width:210px;height:160px;border-radius:24px;background:#0f3a26;border:3px solid #3DFF8C;opacity:0;text-align:center;padding-top:14px}}
.td b{{display:block;font:700 70px/1 "Oswald KZ";color:#3DFF8C}}
.td span{{font:800 34px "Golos KZ";color:#fff}}
#th{{position:absolute;left:50%;top:400px;margin-left:-330px;width:660px;opacity:0;text-align:center;background:#fff;color:#1b2338;font:800 46px "Golos KZ";padding:22px 0;border-radius:40px;
  box-shadow:0 14px 30px rgba(0,0,0,.4)}}
#th:after{{content:"";position:absolute;left:50%;bottom:-24px;margin-left:-20px;border-left:20px solid transparent;border-right:20px solid transparent;border-top:26px solid #fff}}
#nt{{left:50%;top:150px;width:700px;height:380px;margin-left:-350px;opacity:0;background:linear-gradient(180deg,#0b1230,#121a40)}}
#nt .moon{{position:absolute;left:40px;top:40px;width:120px;height:120px;border-radius:50%;box-shadow:-26px 14px 0 0 #FFD23F;transform:rotate(-20deg)}}
#nt .tx{{position:absolute;left:190px;top:56px;width:340px;font:800 50px "Golos KZ";color:#fff}}
#nt .zz{{position:absolute;right:40px;top:40px;font:700 56px "Oswald KZ";color:#9fb3d1;opacity:0}}
#nt .dep{{position:absolute;left:40px;right:40px;bottom:40px;height:120px;border-radius:22px;background:#1a2236;display:flex;align-items:center;justify-content:space-between;padding:0 30px}}
#nt .dep span{{font:800 40px "Golos KZ";color:#9fb3d1}}
#nt .dep b{{font:700 84px "Oswald KZ";color:#3DFF8C}}
#io{{left:50%;top:150px;width:720px;height:340px;margin-left:-360px;opacity:0}}
#io svg{{position:absolute;left:30px;top:30px;width:660px;height:280px;overflow:visible}}
#io .ln{{fill:none;stroke:#e9eef8;stroke-width:6;stroke-linecap:round;stroke-linejoin:round}}
.mk{{position:absolute;opacity:0;font:800 38px "Golos KZ";color:#fff;padding:10px 18px;border-radius:14px;white-space:nowrap}}
#mi{{left:90px;top:250px;background:#17b26a}} #mo{{left:440px;top:40px;background:#2AABEE}}
#st{{top:190px}}
#mz{{top:190px}}
#dy{{top:190px}}
'''

MOONLESS = ""

HTML = r'''  <div class="layer clip" id="gfx" data-start="0" data-duration="{DUR}" data-track-index="2">
    <div class="panel" id="hk"><div class="q">ТРЕЙДИНГТЕ <b>ЕҢ ҚИЫН</b>:</div>
      <div class="hr" id="h1"><div class="ic">''' + XX + '''</div><span>ГРАФИКТІ ТҮСІНУ</span></div>
      <div class="hr" id="h2"><div class="ic">''' + CHK + '''</div>ӨЗІҢДІ ТОҚТАТА БІЛУ</div></div>
    <div id="tr"><div class="td" id="d1"><b>1</b><span>+ ПАЙДА</span></div><div class="td" id="d2"><b>2</b><span>+ ПАЙДА</span></div><div class="td" id="d3"><b>3</b><span>+ ПАЙДА</span></div></div>
    <div id="th">КӨП СДЕЛКА = КӨП АҚША?</div>
    <div class="panel" id="nt"><div class="moon"></div><div class="tx">СДЕЛКА ТҮНГЕ ҚАЛДЫ</div><div class="zz" id="zz">z z z</div>
      <div class="dep"><span>ДЕПОЗИТ</span><b id="dep">$1 000</b></div></div>
    <div class="panel" id="io"><svg viewBox="0 0 660 280"><path class="ln" d="M0 240 L60 220 L110 250 L170 200 L230 210 L300 150 L350 165 L420 90 L470 100 L540 40 L600 60 L660 30"/></svg>
      <div class="mk" id="mi">● КІРУ</div><div class="mk" id="mo">● ШЫҒУ</div></div>
    <div class="chip" id="mz">КӨП СДЕЛКА&nbsp;<b id="mzb">= КӨП ПАЙДА?</b></div>
    <div class="chip" id="st"><b style="color:#ff6b6f">STOP</b>&nbsp;· ӨЗІҢДІ ҰСТА</div>
    <div class="chip" id="dy">1 КҮН ДЕМАЛУ =&nbsp;<b id="dyb">ЗИЯНЫ ЖОҚ</b></div>
    ''' + tg_card(1, ["!ТЕГІН", "АЛТЫН", "АҚПАРАТ", "КҮНДЕЛІКТІ СИГНАЛ"], "КАНАЛҒА ЖАЗЫЛУ") + '''
  </div>
'''

JS = JS_HELPERS + r'''
pop("#hk", T.hk);
row("#h1", T.hk + 0.25); row("#h2", T.hOk);
tl.fromTo("#h1", {{ opacity: 1 }}, {{ opacity: 0.6, duration: 0.2, immediateRender: false }}, T.hX + 0.5);
tl.fromTo("#h2", {{ scale: 1 }}, {{ scale: 1.05, duration: 0.15, yoyo: true, repeat: 1, immediateRender: false }}, T.hOk + 0.3);
out("#hk", T.hOut);
tl.set("#tr", {{ opacity: 1 }}, T.s1 - 0.05);
[T.s1, T.s2, T.s3].forEach((t, i) => tl.fromTo("#d" + (i + 1), {{ opacity: 0, y: 40, scale: 0.7 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.22, ease: "back.out(2.4)" }}, t));
pop("#th", T.think, {{ opacity: 0, scale: 0.6, y: 0 }});
tl.to(["#tr", "#th"], {{ opacity: 0, y: -30, duration: 0.2 }}, T.sOut);
pop("#nt", T.night);
tl.fromTo("#zz", {{ opacity: 0, x: 0 }}, {{ opacity: 1, x: 30, duration: 0.6, yoyo: true, repeat: 3, immediateRender: false }}, T.sleep);
tl.fromTo("#nt .dep", {{ x: -12 }}, {{ x: 12, duration: 0.05, yoyo: true, repeat: 7, immediateRender: false }}, T.see);
tl.fromTo("#nt .moon", {{ scale: 1 }}, {{ scale: 1.15, duration: 0.2, yoyo: true, repeat: 1, immediateRender: false }}, T.look);
count("dep", 1000, 0, T.crash, 1.0, v => "$" + Math.round(v));
tl.to("#dep", {{ color: "#ff5a5f", duration: 0.1 }}, T.crash);
tl.fromTo("#flash", {{ opacity: 0 }}, {{ opacity: 0.6, duration: 0.05 }}, T.minus);
tl.to("#flash", {{ opacity: 0, duration: 0.4 }}, T.minus + 0.06);
out("#nt", T.crashOut);
pop("#mz", T.mz);
tl.set("#mzb", {{ textContent: "≠ ПАЙДА ✗", color: "#ff6b6f" }}, T.mzX);
tl.fromTo("#mz", {{ x: -10 }}, {{ x: 10, duration: 0.05, yoyo: true, repeat: 5, immediateRender: false }}, T.mzX);
out("#mz", T.mzOut);
pop("#io", T.inout);
tl.fromTo("#mi", {{ opacity: 0, scale: 0.5 }}, {{ opacity: 1, scale: 1, duration: 0.2, ease: "back.out(3)" }}, T.inP);
tl.fromTo("#mo", {{ opacity: 0, scale: 0.5 }}, {{ opacity: 1, scale: 1, duration: 0.2, ease: "back.out(3)" }}, T.outP);
out("#io", T.ioOut);
pop("#st", T.stop);
tl.fromTo("#st", {{ x: -10 }}, {{ x: 10, duration: 0.05, yoyo: true, repeat: 5, immediateRender: false }}, T.lot);
out("#st", T.stopOut);
pop("#dy", T.day);
tl.fromTo("#dyb", {{ scale: 1 }}, {{ scale: 1.15, duration: 0.14, yoyo: true, repeat: 1, immediateRender: false }}, T.ok);
tl.set("#dyb", {{ textContent: "ПАЙДАЛЫ ✓" }}, T.plus);
tl.fromTo("#dyb", {{ scale: 1 }}, {{ scale: 1.15, duration: 0.14, yoyo: true, repeat: 1, immediateRender: false }}, T.plus);
out("#dy", T.dayOut);
pop("#tg1", T.tg, {{ opacity: 0, y: -80, scale: 0.9 }});
[[2, T.gt], [3, T.inf], [4, T.sig]].forEach(([n, t]) => tl.fromTo("#tg1 .tags span:nth-child(" + n + ")", {{ opacity: 0, scale: 0.4 }}, {{ opacity: 1, scale: 1, duration: 0.2, ease: "back.out(3)" }}, t));
tl.fromTo("#tg1 .tags span:nth-child(1)", {{ scale: 1 }}, {{ scale: 1.2, duration: 0.14, yoyo: true, repeat: 1, immediateRender: false }}, T.plus2);
tl.fromTo("#tg1 .bt", {{ scale: 1 }}, {{ scale: 1.05, duration: 0.3, yoyo: true, repeat: 3, ease: "sine.inOut", immediateRender: false }}, T.plus2 + 0.5);
tap("#tg1", T.tap);
'''

SFX = [
    ("hk", 0, "pop", 0.75, "question panel"), ("hk", 0.25, "err", 0.55, "✗ график"), ("hOk", 0, "t1", 0.85, "✓ өзіңді тоқтату"),
    ("s1", 0, "coin", 0.7, "trade 1"), ("s2", 0, "coin2", 0.7, "trade 2"), ("s3", 0, "cash", 0.75, "trade 3"),
    ("think", 0, "pop3", 0.7, "thought bubble"), ("night", 0, "whoosh", 0.55, "night panel"),
    ("sleep", 0, "pop4", 0.6, "zzz"), ("look", 0, "k3", 0.7, "night check"), ("see", 0, "glitch", 0.6, "deposit shakes"), ("crash", 0, "riser", 0.6, "deposit falls"), ("minus", 0, "err2", 0.65, "big minus"),
    ("mz", 0, "pop4", 0.7, "көп сделка?"), ("mzX", 0, "err", 0.6, "пайдасы жоқ"), ("inout", 0, "glass", 0.7, "chart"), ("inP", 0, "k1", 0.8, "КІРУ"), ("outP", 0, "k2", 0.8, "ШЫҒУ"),
    ("stop", 0, "stamp", 0.75, "STOP"), ("day", 0, "pop2", 0.7, "1 күн"), ("ok", 0, "t2", 0.8, "зияны жоқ"),
    ("plus", 0, "spin", 0.65, "пайдалы"), ("tg", 0, "whoosh", 0.6, "TG card"), ("gt", 0, "blip", 0.7, "АЛТЫН tag"), ("inf", 0, "radar", 0.7, "АҚПАРАТ tag"), ("plus2", 0, "notif", 0.6, "үлкен плюс"), ("sig", 0, "drop2", 0.7, "СИГНАЛ tag"), ("tap", 0, "tap", 1.0, "tap"),
]
