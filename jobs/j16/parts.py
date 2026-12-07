import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from zh_lib import DATA_HEAD, CSS as BASE, JS_HELPERS, tg_card, items, CHK, XX

DATA = DATA_HEAD + r'''
CAPS = [
    (1.17, 1.86, "МЫСАЛЫ СІЗ", None),
    (1.86, 2.56, "*БАЗАРҒА* БАРЫП", Y),
    (2.56, 3.68, "1 ЗАТТЫ САТЫП", None),
    (3.68, 4.60, "*АЛМАЙСЫЗ ҒОЙ СРАЗУ*", R),
    (4.90, 6.08, "СІЗ БАСҚА *ДҮКЕНДЕРДІ*", Y),
    (6.08, 7.10, "ҚАРАЙСЫЗ, АРАЛАЙСЫЗ", None),
    (7.10, 8.24, "ОНЫҢ *САПАСЫН* ҚАРАЙСЫЗ", Y),
    (8.75, 9.78, "СОДАН КЕЙІН ҒАНА ОЛ ЗАТТЫ", None),
    (9.78, 11.10, "СІЗ НЕ ІСТЕЙСІЗ? *САТЫП АЛАСЫЗ*", G),
    (11.54, 12.18, "ЖАЛПЫ ТРЕНДТЕ ДЕ", None),
    (12.18, 12.84, "*ТУРА СОЛАЙ*", Y),
    (12.84, 13.52, "БАҒА *ҚАТТЫ*", R),
    (13.52, 14.93, "ҰШЫП ЖАТҚАНДА СРАЗУ", None),
    (15.26, 16.11, "РЫНОККА *КІРМЕУ* КЕРЕК", R),
    (16.56, 18.40, "ЖАЛПЫ СІЗ", None),
    (18.77, 19.95, "РЫНОККА КІРЕТІН КЕЗДЕ", None),
    (20.23, 21.43, "НАҚТЫ ҚАЙ ЖЕРДЕН *КІРІП* ЖАТСЫЗ", G),
    (21.43, 22.46, "НАҚТЫ ҚАЙ ЖЕРДЕН *ШЫҒЫП* ЖАТСЫЗ", Y),
    (22.46, 23.70, "ОНЫ БІЛУ *ӨТЕ МАҢЫЗДЫ*", Y),
    (24.20, 25.64, "ЯҒНИ СІЗ ОНЫ БІЛМЕЙ", None),
    (25.64, 26.94, "РЫНОККА КІРУДІҢ *ҚАЖЕТІ ЖОҚ*", R),
    (27.38, 28.66, "СОЛ ҮШІН РЫНОККА КІРЕТІН КЕЗДЕ", None),
    (28.66, 29.94, "АЛДЫН АЛА *НАҚТЫЛАП*", Y),
    (30.10, 31.98, "ЖАҚСЫЛАП 1 *АНАЛИЗ* ЖАСАП АЛУ КЕРЕК", G),
    (31.98, 32.62, "СОДАН КЕЙІН ҒАНА", None),
    (32.62, 34.10, "*СДЕЛКА* АШУҒА БОЛАДЫ", G),
    (34.64, 35.28, "ЖАЛПЫ МЕНІҢ ӨЗІМНІҢ", None),
    (35.28, 36.10, "*TELEGRAM* КАНАЛЫМ БАР", B),
    (36.10, 37.37, "СОЛ ЖАҚТА БІЗ ТРЕЙДИНГКЕ ҚАТЫСТЫ", None),
    (37.37, 38.78, "*АҚПАРАТТАРМЕН* БӨЛІСЕТІН БОЛАМЫЗ", Y),
    (39.08, 39.87, "ЖӘНЕ ӘРИНЕ *ҮЛКЕН ПЛЮС*", G),
    (39.87, 40.81, "ОЛ БІЗДЕ КҮНДЕЛІКТІ", None),
    (40.98, 41.92, "*ТЕГІН СИГНАЛДАР*", G),
    (42.14, 43.37, "СОЛ КАНАЛҒА", None),
    (43.37, 44.28, "*ТІРКЕЛІП* ЖАЗЫЛЫП АЛЫҢЫЗДАР", Y),
    (44.28, 45.40, "СІЗДЕРДІ КАНАЛДА КҮТЕТІН БОЛАМЫЗ", None),
]
HI = []
CAM = [K(1.10, 1.06), K(1.86, 1.16), K(3.68, 1.26), K(4.90, 1.04), K(4.90, 1.1, "push"), K(7.10, 1.18), K(8.75, 1.04),
       K(9.78, 1.2), K(11.54, 1.04), K(12.18, 1.2), K(12.84, 1.06), K(15.26, 1.26), K(16.56, 1.04), K(16.56, 1.1, "push"),
       K(20.23, 1.16), K(21.43, 1.06), K(22.46, 1.22), K(24.20, 1.04), K(25.64, 1.24), K(27.38, 1.04), K(28.66, 1.14),
       K(30.10, 1.06), K(31.98, 1.04), K(32.62, 1.2), K(34.64, 1.04), K(34.64, 1.1, "push"), K(39.08, 1.2), K(39.87, 1.06),
       K(40.98, 1.2), K(42.14, 1.04), K(42.14, 1.1, "push")]
T = {k: tm(v) for k, v in dict(
    bz=1.86, no=3.68, bzOut=4.70, s1=5.30, s2=6.08, s3=6.48, q=7.24, buy=9.78, shOut=11.20,
    same=12.18, fly=13.22, stop=15.30, flyOut=16.20,
    inP=20.45, outP=21.64, imp=22.91, ioOut=23.75, no2=26.39, no2Out=27.00,
    an0=28.66, an1=30.17, an2=32.62, anOut=34.10,
    tg=35.28, sig=40.98, tap=43.37).items()}
'''

CSS = BASE + r'''
.cap{{top:1300px}}
#bz{{left:50%;top:150px;width:800px;height:300px;margin-left:-400px;opacity:0}}
#bz .bag{{position:absolute;left:40px;top:60px;width:180px;height:180px;border-radius:30px;background:#FFD23F;display:flex;align-items:center;justify-content:center;font-size:0}}
#bz .bag svg{{width:120px;height:120px}}
#bz .t{{position:absolute;left:250px;top:56px;white-space:nowrap;font:800 48px/1.15 "Golos KZ";color:#fff}}
#bz .x{{position:absolute;left:250px;top:200px;background:#e5484d;color:#fff;font:800 40px "Golos KZ";padding:8px 22px;border-radius:16px;opacity:0}}
#sh{{position:absolute;left:50%;top:150px;margin-left:-360px;width:720px;height:330px;opacity:0;display:flex;gap:20px;justify-content:center}}
.shop{{width:220px;height:300px;border-radius:26px;background:rgba(9,13,22,.88);border:2px solid rgba(255,255,255,.16);text-align:center;opacity:0;padding-top:24px}}
.shop .aw{{height:40px;margin:0 20px;border-radius:12px;background:repeating-linear-gradient(90deg,#e5484d 0 30px,#fff 30px 60px)}}
.shop .nm{{font:800 40px "Golos KZ";color:#fff;margin-top:20px}}
.shop .st{{font:700 44px "Noto Sans",sans-serif;color:#FFD23F;margin-top:14px}}
.shop.best{{border:4px solid #3DFF8C;box-shadow:0 0 40px rgba(61,255,140,.5)}}
.shop .ok{{display:inline-block;margin-top:14px;background:#17b26a;color:#fff;font:800 32px "Golos KZ";padding:6px 16px;border-radius:14px;opacity:0}}
#sm{{top:200px}}
#fl{{left:50%;top:150px;width:700px;height:330px;margin-left:-350px;opacity:0}}
#fl svg{{position:absolute;left:30px;top:30px;width:640px;height:270px;overflow:visible}}
#fl .ln{{fill:none;stroke:#3DFF8C;stroke-width:9;stroke-linecap:round;stroke-linejoin:round;stroke-dasharray:1100;stroke-dashoffset:1100}}
#fl .stop{{position:absolute;left:30px;top:24px;background:#e5484d;color:#fff;font:800 44px "Golos KZ";padding:10px 24px;border-radius:18px;opacity:0;box-shadow:0 0 30px rgba(229,72,77,.6)}}
#io{{left:50%;top:150px;width:720px;height:340px;margin-left:-360px;opacity:0}}
#io svg{{position:absolute;left:30px;top:30px;width:660px;height:280px;overflow:visible}}
#io .ln{{fill:none;stroke:#e9eef8;stroke-width:6;stroke-linecap:round;stroke-linejoin:round}}
.mk{{position:absolute;opacity:0;font:800 38px "Golos KZ";color:#fff;padding:10px 18px;border-radius:14px;white-space:nowrap}}
#mi{{left:60px;top:150px;background:#17b26a}} #mo{{left:430px;top:40px;background:#2AABEE}}
#io .imp{{position:absolute;left:50%;top:18px;transform:translateX(-50%);background:#FFD23F;color:#111;font:800 36px "Golos KZ";padding:8px 20px;border-radius:14px;opacity:0;white-space:nowrap}}
#nk{{top:200px}}
#an{{top:150px;height:370px}}
'''

BAG = '<svg viewBox="0 0 24 24"><path d="M6 8h12l-1 12H7z" fill="#111"/><path d="M9 8V6a3 3 0 016 0v2" fill="none" stroke="#111" stroke-width="2"/></svg>'

HTML = r'''  <div class="layer clip" id="gfx" data-start="0" data-duration="{DUR}" data-track-index="2">
    <div class="panel" id="bz"><div class="bag">''' + BAG + '''</div><div class="t">БАЗАРДА<br>СРАЗУ АЛАСЫЗ БА?</div><div class="x">ЖОҚ ✗</div></div>
    <div id="sh"><div class="shop" id="p1"><div class="aw"></div><div class="nm">ДҮКЕН 1</div><div class="st">★★☆</div></div>
      <div class="shop" id="p2"><div class="aw"></div><div class="nm">ДҮКЕН 2</div><div class="st">★☆☆</div></div>
      <div class="shop" id="p3"><div class="aw"></div><div class="nm">ДҮКЕН 3</div><div class="st">★★★</div><div class="ok">САТЫП АЛУ ✓</div></div></div>
    <div class="chip" id="sm">ТРЕЙДИНГТЕ ДЕ&nbsp;<b>ТУРА СОЛАЙ</b></div>
    <div class="panel" id="fl"><svg viewBox="0 0 640 270"><path class="ln" d="M0 250 L120 240 L220 225 L320 195 L400 150 L470 90 L530 40 L600 10"/></svg><div class="stop">СРАЗУ КІРМЕ ✗</div></div>
    <div class="panel" id="io"><svg viewBox="0 0 660 280"><path class="ln" d="M0 240 L60 220 L110 250 L170 200 L230 210 L300 150 L350 165 L420 90 L470 100 L540 40 L600 60 L660 30"/></svg>
      <div class="mk" id="mi">● КІРУ</div><div class="mk" id="mo">● ШЫҒУ</div><div class="imp">ӨТЕ МАҢЫЗДЫ</div></div>
    <div class="chip" id="nk">БІЛМЕЙ КІРУ =&nbsp;<b style="color:#ff6b6f">ҚАЖЕТІ ЖОҚ ✗</b></div>
    <div class="panel lst" id="an">''' + items("k", "ok", ["АЛДЫН АЛА НАҚТЫЛАУ", "АНАЛИЗ ЖАСАУ", "СОДАН КЕЙІН СДЕЛКА"], "") + '''</div>
    ''' + tg_card(1, ["!ТЕГІН СИГНАЛ", "АҚПАРАТ", "КҮНДЕЛІКТІ"], "КАНАЛҒА ЖАЗЫЛУ") + '''
  </div>
'''

JS = JS_HELPERS + r'''
pop("#bz", T.bz);
tl.fromTo("#bz .x", {{ opacity: 0, scale: 2 }}, {{ opacity: 1, scale: 1, duration: 0.15, ease: "power4.in" }}, T.no);
out("#bz", T.bzOut);
tl.set("#sh", {{ opacity: 1 }}, T.s1 - 0.05);
[T.s1, T.s2, T.s3].forEach((t, i) => tl.fromTo("#p" + (i + 1), {{ opacity: 0, y: 40, scale: 0.8 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.22, ease: "back.out(2.2)" }}, t));
tl.set("#p3", {{ className: "shop best" }}, T.q);
tl.fromTo("#p3", {{ scale: 1 }}, {{ scale: 1.08, duration: 0.15, yoyo: true, repeat: 1, immediateRender: false }}, T.q);
tl.fromTo("#p3 .ok", {{ opacity: 0, scale: 0.4 }}, {{ opacity: 1, scale: 1, duration: 0.2, ease: "back.out(3)" }}, T.buy);
out("#sh", T.shOut);
pop("#sm", T.same); out("#sm", T.fly - 0.25);
pop("#fl", T.fly);
tl.fromTo("#fl .ln", {{ strokeDashoffset: 1100 }}, {{ strokeDashoffset: 0, duration: 0.9, ease: "power2.in", immediateRender: false }}, T.fly);
tl.fromTo("#fl .stop", {{ opacity: 0, scale: 2 }}, {{ opacity: 1, scale: 1, duration: 0.15, ease: "power4.in" }}, T.stop);
out("#fl", T.flyOut);
pop("#io", T.inP - 0.25);
tl.fromTo("#mi", {{ opacity: 0, scale: 0.5 }}, {{ opacity: 1, scale: 1, duration: 0.2, ease: "back.out(3)" }}, T.inP);
tl.fromTo("#mo", {{ opacity: 0, scale: 0.5 }}, {{ opacity: 1, scale: 1, duration: 0.2, ease: "back.out(3)" }}, T.outP);
tl.fromTo("#io .imp", {{ opacity: 0, y: 20 }}, {{ opacity: 1, y: 0, duration: 0.2, ease: "back.out(2)" }}, T.imp);
out("#io", T.ioOut);
pop("#nk", T.no2 - 0.6); out("#nk", T.no2Out);
pop("#an", T.an0 - 0.1);
[T.an0, T.an1, T.an2].forEach((t, i) => row("#k" + i, t));
out("#an", T.anOut);
pop("#tg1", T.tg, {{ opacity: 0, y: -80, scale: 0.9 }});
tl.fromTo("#tg1 .tags span:nth-child(1)", {{ scale: 1 }}, {{ scale: 1.2, duration: 0.14, yoyo: true, repeat: 1, immediateRender: false }}, T.sig);
tap("#tg1", T.tap);
'''

SFX = [
    ("bz", 0, "pop", 0.75, "bazaar"), ("no", 0, "err", 0.6, "сразу жоқ"),
    ("s1", 0, "k1", 0.75, "shop1"), ("s2", 0, "k2", 0.75, "shop2"), ("s3", 0, "k3", 0.75, "shop3"),
    ("q", 0, "glass", 0.7, "best quality"), ("buy", 0, "cash", 0.8, "buy"),
    ("same", 0, "pop2", 0.7, "same in trading"), ("fly", 0, "riser", 0.55, "price flies"), ("stop", 0, "stamp", 0.7, "STOP"),
    ("inP", 0, "t1", 0.8, "КІРУ"), ("outP", 0, "t2", 0.8, "ШЫҒУ"), ("imp", 0, "notif", 0.6, "маңызды"),
    ("no2", -0.6, "err2", 0.6, "білмей ✗"), ("an0", 0, "k4", 0.75, "an1"), ("an1", 0, "t3", 0.8, "an2"), ("an2", 0, "t4", 0.8, "an3"),
    ("tg", 0, "whoosh", 0.6, "card"), ("sig", 0, "drop2", 0.65, "тегін сигнал"), ("tap", 0, "tap", 1.0, "tap"),
]
