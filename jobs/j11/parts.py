import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from zh_lib import DATA_HEAD, CSS as BASE, JS_HELPERS, tg_card, items

DATA = DATA_HEAD + r'''
CAPS = [
    (3.78, 4.48, "ЖАЛПЫ ӨЗІМ ОСЫ", None),
    (4.48, 5.60, "*ТРЕЙДИНГ* САЛАСЫНДА ЖҮРГЕНІМЕ", Y),
    (5.76, 7.00, "*4-НШІ ЖЫЛҒА* ЖАҚЫН", Y),
    (2.40, 3.42, "МЕНІҢ ЕСІМІМ *ЖАУДІР*", Y),
    (7.54, 9.40, "ЖАЛПЫ МЕН ТРЕЙДИНГ САЛАСЫНДА", None),
    (9.40, 10.18, "КӨПТЕГЕН", None),
    (10.18, 11.28, "МЕНДЕ *МИНУСТАР* ДА", R),
    (11.28, 12.30, "*ПЛЮСТАР* ДА БОЛДЫ", G),
    (12.30, 13.54, "ӘРИНЕ *МИНУС* ЖАҒЫ", R),
    (13.54, 14.04, "*ӨТЕ АЗ*", G),
    (14.04, 14.85, "ДЕСЕМ БОЛАДЫ", None),
    (14.78, 15.96, "ӘРИНЕ ОЛ", None),
    (15.96, 16.78, "БАРЛЫҚ *БІЛІМНІҢ*", Y),
    (16.78, 17.86, "ТОЛЫҚ *ЖЕТКІЛІКТІ*", Y),
    (17.86, 18.90, "БОЛҒАНЫНАН ДЕП ОЙЛАЙМЫН", None),
    (19.52, 20.92, "ЖАЛПЫ СІЗДЕРГЕ ОСЫ ТРЕЙДИНГ", None),
    (20.92, 22.10, "САЛАСЫ *ҚЫЗЫҚ*", Y),
    (22.43, 23.77, "ЕГЕР ҮЙРЕНГІЛЕРІҢІЗ КЕП", None),
    (23.77, 24.64, "ЕГЕР *НОВИЧОК* БОЛЫП", Y),
    (24.64, 25.70, "ҚЫЗЫҒЫП ЖҮРГЕН БОЛСАҢЫЗДАР", None),
    (25.66, 27.14, "МЕНІҢ *TELEGRAM* КАНАЛЫМ БАР", B),
    (27.14, 27.60, "*ТЕГІН*", Y),
    (27.93, 29.10, "СОЛ КАНАЛҒА СІЗДЕРДІ ШАҚЫРАМЫН", None),
    (29.40, 30.93, "ЖАЛПЫ БІЗДЕ ОЛ КАНАЛДА", None),
    (30.93, 32.34, "НЕГІЗІ *НОВИЧОКТАРҒА*", Y),
    (32.34, 33.09, "АРНАЛҒАН КҮНДЕЛІКТІ", None),
    (33.09, 34.02, "ЯҒНИ *ТЕГІН САБАҚТАР*", G),
    (34.02, 35.00, "ҮЙРЕТІЛЕТІН БОЛАДЫ", None),
    (35.30, 36.24, "БАРЛЫҒЫ *ТЕГІН* ТҮРДЕ", Y),
    (36.24, 37.20, "БАРЛЫҒЫН *НӨЛДЕН* БАСТАП", Y),
    (37.20, 38.10, "ҮЙРЕТЕТІН БОЛАМЫЗ", None),
    (38.45, 39.52, "ЖӘНЕ ӘРИНЕ КҮНДЕЛІКТІ", None),
    (39.80, 40.99, "*ТЕГІН СИГНАЛДАР*", G),
    (40.99, 42.10, "БЕРЕТІН БОЛАМЫЗ СІЗДЕРГЕ", None),
    (42.45, 43.63, "ЯҒНИ СОЛ *СИГНАЛДЫ*", G),
    (43.63, 44.52, "*ҚАЙТАЛАП*", Y),
    (44.52, 45.80, "ЯҒНИ ӨЗДЕРІҢІЗДІҢ КҮНДЕЛІКТІ", None),
    (45.80, 46.98, "*ПАЙДАЛАРЫҢЫЗДЫ*", G),
    (46.98, 48.00, "ТАУЫП ОТЫРСАҢЫЗДАР БОЛАДЫ", None),
    (47.98, 49.15, "ЯҒНИ *САУДА* ЖАСАУ АРҚЫЛЫ", G),
    (49.65, 50.26, "БІЗДЕ БАРЛЫҒЫ", None),
    (50.26, 51.50, "*АЛТЫН* БОЙЫНША ЖҰМЫС", Y),
    (51.90, 53.10, "СІЗДЕРДІ ӨЗІМНІҢ КАНАЛЫМДА", None),
    (53.10, 53.90, "*КҮТЕТІН БОЛАМЫН*", Y),
]
HI = []
CAM = [K(3.77, 1.0), K(3.77, 1.08, "push"), K(5.76, 1.22), K(2.30, 1.06), K(7.54, 1.0), K(7.54, 1.06, "push"),
       K(10.18, 1.16), K(11.28, 1.06), K(13.54, 1.26), K(14.04, 1.08), K(15.96, 1.16), K(17.86, 1.06),
       K(19.52, 1.0), K(19.52, 1.06, "push"), K(22.43, 1.12), K(23.77, 1.22), K(24.64, 1.08), K(25.66, 1.06),
       K(27.14, 1.28), K(27.93, 1.08), K(29.40, 1.0), K(29.40, 1.06, "push"), K(33.09, 1.18), K(34.02, 1.06),
       K(36.24, 1.22), K(37.20, 1.06), K(39.80, 1.18), K(40.99, 1.06), K(43.63, 1.24), K(44.52, 1.06),
       K(45.80, 1.18), K(46.98, 1.06), K(50.26, 1.18), K(51.90, 1.04), K(51.90, 1.12, "push")]
T = {k: tm(v) for k, v in dict(
    yr=3.80, yrOut=7.05, nm=2.40, nmOut=3.45, mp=10.18, mpP=11.28, mpLow=13.54, mpOut=14.85,
    kn=15.96, knOut=18.90, nov=23.77, novOut=25.62, tg=25.66, tgFree=27.14, tgOut=29.10,
    l0=31.23, l1=33.09, l2=36.24, l3=39.80, lOut=42.20, sig=42.45, sigCopy=43.63, sigOut=44.50,
    up=45.80, upOut=48.00, gold=50.26, goldOut=51.55, tg2=51.90, tap2=53.20).items()}
'''

CSS = BASE + r'''
#yr{{top:170px}}
#nm{{position:absolute;left:60px;top:1060px;opacity:0;padding:14px 30px 18px;border-radius:22px;background:rgba(8,11,18,.86);border-left:10px solid #FFD23F}}
#nm b{{display:block;font:800 60px "Golos KZ";color:#fff}}
#nm span{{font:700 34px "Golos KZ";color:#FFD23F}}
#mp{{left:50%;top:150px;width:720px;height:330px;margin-left:-360px;opacity:0}}
.br{{position:absolute;left:40px;height:90px;border-radius:18px;transform-origin:left;transform:scaleX(0);display:flex;align-items:center;padding-left:26px;font:800 44px "Golos KZ";color:#fff}}
#mpm{{top:60px;width:300px;background:#e5484d}}
#mpp{{top:180px;width:620px;background:#17b26a}}
#kn{{top:160px}}
#nv{{top:200px}}
#cl{{top:150px;height:460px}}
#sg{{left:50%;top:170px;width:620px;height:260px;margin-left:-310px;opacity:0}}
#sg .hd{{position:absolute;left:30px;top:26px;font:800 44px "Golos KZ";color:#fff}}
#sg .hd i{{font-style:normal;color:#3DFF8C}}
#sg .rw{{position:absolute;left:30px;right:30px;top:110px;height:110px;border-radius:20px;background:#1a2236;display:flex;align-items:center;justify-content:space-between;padding:0 26px;
  font:700 54px "Oswald KZ";color:#fff}}
#sg .cp{{position:absolute;right:-20px;top:-30px;background:#2AABEE;color:#fff;font:800 36px "Golos KZ";padding:10px 22px;border-radius:18px;opacity:0;box-shadow:0 0 30px rgba(42,171,238,.6)}}
#up{{left:50%;top:150px;width:660px;height:330px;margin-left:-330px;opacity:0}}
#up svg{{position:absolute;left:30px;top:30px;width:600px;height:270px;overflow:visible}}
#up .ln{{fill:none;stroke:#3DFF8C;stroke-width:10;stroke-linecap:round;stroke-linejoin:round;stroke-dasharray:1000;stroke-dashoffset:1000;filter:drop-shadow(0 0 12px rgba(61,255,140,.6))}}
#gd{{top:200px}}
#gd .bar{{display:inline-block;width:150px;height:90px;border-radius:14px;background:linear-gradient(135deg,#ffe38a,#d4a21c 60%,#a5780a);transform:skewX(-12deg);
  box-shadow:0 0 40px rgba(255,210,63,.5);vertical-align:middle;margin-right:24px}}
'''

HTML = r'''  <div class="layer clip" id="gfx" data-start="0" data-duration="{DUR}" data-track-index="2">
    <div class="big" id="yr">~4 ЖЫЛ<small>ТРЕЙДИНГТЕ</small></div>
    <div id="nm"><b>Жаудір</b><span>трейдер · алтын (XAU/USD)</span></div>
    <div class="panel" id="mp"><div class="br" id="mpm">− МИНУС</div><div class="br" id="mpp">+ ПЛЮС</div></div>
    <div class="chip" id="kn">БІЛІМ = <b>НӘТИЖЕ</b></div>
    <div class="chip" id="nv"><b>НОВИЧОК</b>&nbsp;БОЛСАҢЫЗ ДА</div>
    ''' + tg_card(1, ["!ТЕГІН", "НОВИЧОКТАРҒА", "КҮНДЕЛІКТІ"]) + '''
    <div class="panel lst" id="cl">''' + items("k", "ok", ["НОВИЧОКТАРҒА", "ТЕГІН САБАҚТАР", "НӨЛДЕН БАСТАП", "ТЕГІН СИГНАЛДАР"], "0 ₸") + '''</div>
    <div class="panel" id="sg"><div class="hd">СИГНАЛ · <i>XAU/USD</i></div><div class="rw"><span>▲ BUY</span><span>TP ✓</span></div><div class="cp">ҚАЙТАЛА ↻</div></div>
    <div class="panel" id="up"><svg viewBox="0 0 600 270"><path class="ln" d="M0 250 L80 220 L140 230 L210 170 L270 185 L340 120 L400 130 L470 60 L530 70 L600 10"/></svg></div>
    <div class="chip" id="gd"><span class="bar"></span>АЛТЫН&nbsp;<b>XAU/USD</b></div>
    ''' + tg_card(2, ["!ТЕГІН", "САБАҚ", "СИГНАЛ"], "КАНАЛДА КҮТЕМІН") + '''
  </div>
'''

JS = JS_HELPERS + r'''
pop("#yr", T.yr, {{ opacity: 0, scale: 0.5, y: 0 }}); out("#yr", T.yrOut);
tl.fromTo("#nm", {{ opacity: 0, x: -80 }}, {{ opacity: 1, x: 0, duration: 0.25, ease: "power3.out" }}, T.nm); out("#nm", T.nmOut);
pop("#mp", T.mp - 0.05);
tl.fromTo("#mpm", {{ scaleX: 0 }}, {{ scaleX: 1, duration: 0.35, ease: "power2.out", immediateRender: false }}, T.mp);
tl.fromTo("#mpp", {{ scaleX: 0 }}, {{ scaleX: 1, duration: 0.45, ease: "power2.out", immediateRender: false }}, T.mpP);
tl.to("#mpm", {{ scaleX: 0.35, duration: 0.3, ease: "power2.inOut" }}, T.mpLow);
out("#mp", T.mpOut);
pop("#kn", T.kn); out("#kn", T.knOut);
pop("#nv", T.nov); out("#nv", T.novOut);
pop("#tg1", T.tg, {{ opacity: 0, y: -80, scale: 0.9 }});
tl.fromTo("#tg1 .tags .f", {{ scale: 1 }}, {{ scale: 1.15, duration: 0.14, yoyo: true, repeat: 1, immediateRender: false }}, T.tgFree);
out("#tg1", T.tgOut);
pop("#cl", T.l0 - 0.15);
[T.l0, T.l1, T.l2, T.l3].forEach((t, i) => row("#k" + i, t));
out("#cl", T.lOut);
pop("#sg", T.sig);
tl.fromTo("#sg .cp", {{ opacity: 0, scale: 0.4 }}, {{ opacity: 1, scale: 1, duration: 0.2, ease: "back.out(3)" }}, T.sigCopy);
tl.to("#sg .cp", {{ rotation: 360, duration: 0.6, ease: "power2.inOut" }}, T.sigCopy + 0.25);
out("#sg", T.sigOut);
pop("#up", T.up - 0.05);
tl.fromTo("#up .ln", {{ strokeDashoffset: 1000 }}, {{ strokeDashoffset: 0, duration: 1.4, ease: "power2.out", immediateRender: false }}, T.up);
out("#up", T.upOut);
pop("#gd", T.gold); out("#gd", T.goldOut);
pop("#tg2", T.tg2, {{ opacity: 0, y: -80, scale: 0.9 }});
tap("#tg2", T.tap2);
'''

SFX = [
    ("yr", 0, "stamp", 0.8, "~4 ЖЫЛ hook"), ("nm", 0, "whoosh", 0.5, "name lower-third"),
    ("mp", 0, "slap", 0.7, "minus bar"), ("mpP", 0, "coin", 0.8, "plus bar"), ("mpLow", 0, "err2", 0.5, "minus shrinks"),
    ("kn", 0, "pop", 0.7, "БІЛІМ = НӘТИЖЕ"), ("nov", 0, "pop2", 0.7, "НОВИЧОК chip"),
    ("tg", 0, "whoosh", 0.6, "TG card"), ("tgFree", 0, "notif", 0.6, "ТЕГІН tag"),
    ("l0", 0, "t1", 0.8, "✓1"), ("l1", 0, "t2", 0.8, "✓2"), ("l2", 0, "t3", 0.8, "✓3"), ("l3", 0, "t4", 0.8, "✓4"),
    ("sig", 0, "glass", 0.7, "signal card"), ("sigCopy", 0, "sw", 0.8, "ҚАЙТАЛА"),
    ("up", 0, "riser", 0.5, "profit line"), ("gold", 0, "coin2", 0.7, "gold"),
    ("tg2", 0, "whoosh", 0.6, "final TG card"), ("tap2", 0, "tap", 1.0, "button tap"),
]
