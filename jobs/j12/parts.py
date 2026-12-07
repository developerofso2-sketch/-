import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from zh_lib import DATA_HEAD, CSS as BASE, JS_HELPERS, tg_card, items, CHK, XX

DATA = DATA_HEAD + r'''
CAPS = [
    (0.83, 1.74, "СІЗДЕРГЕ *1 СҰРАҚ* ҚОЯЙЫНШЫ", Y),
    (2.10, 3.24, "ЖАЛПЫ *ТРЕЙДИНГТІ* СІЗДЕР", Y),
    (3.72, 4.28, "ӨЗДЕРІҢІЗДІҢ ЯҒНИ", None),
    (4.28, 5.72, "*ТҰРАҚТЫ ТАБЫС* ТАБУ ҮШІН", G),
    (5.72, 6.44, "ПАЙДАЛАНАСЫЗДАР МА?", None),
    (6.44, 7.40, "ӘЛДЕ *ЖҰМЫСТАН ШАРШАП*", R),
    (7.40, 8.46, "КЕЛГЕНДІКТЕН", None),
    (8.89, 10.38, "ЯҒНИ *ТЕЗ АҚША*", R),
    (10.38, 11.25, "ТАПҚЫЛАРЫҢЫЗ КЕЛІП", None),
    (11.72, 12.52, "СОЛ СЕБЕПТІ СІЗДЕР", None),
    (12.52, 13.24, "*РЫНОККА* КІРЕСІЗДЕР МЕ?", Y),
    (13.66, 14.16, "НЕГІЗІ БҰЛ", None),
    (14.16, 15.10, "*ӨТЕ ҚАТЕ* ПІКІР", R),
    (15.10, 15.92, "СЕБЕБІ СІЗДЕР ЖҰМЫСТАН", None),
    (15.92, 16.57, "ШАРШАП КЕЛІП", None),
    (16.98, 17.96, "РЫНОККА КІРЕТІН БОЛСАҢЫЗДАР", None),
    (17.96, 19.14, "ӨТЕ *АСЫҒЫС* ШЕШІМ", R),
    (19.14, 19.98, "ҚАБЫЛДАП", None),
    (20.22, 20.98, "СДЕЛКА АШАСЫЗДАР", None),
    (21.38, 22.60, "ЯҒНИ СДЕЛКА СІЗГЕ", None),
    (22.60, 24.22, "*КЕРІ ӘСЕРІН* АЛЫП КЕЛУІ МҮМКІН", R),
    (24.64, 25.04, "НЕ БОЛМАСА", None),
    (25.04, 26.77, "*АҚШАҢЫЗДЫ ЖОҒАЛТУҒА* ӨЗІНІҢ", R),
    (27.16, 28.24, "БІР СЕПТІГІН ТИГІЗУІ МҮМКІН", None),
    (28.67, 29.70, "СОЛ ҮШІН НАҚТЫ", None),
    (29.70, 30.68, "ӨЗІҢІЗДІҢ *ТҰРАҚТЫ ЖҰМЫС*", G),
    (30.68, 31.50, "РЕТІНДЕ ҚАРАСАҢЫЗ", None),
    (31.50, 32.41, "ӘРИНЕ ОЛ *ӨТЕ ДҰРЫС*", G),
    (32.41, 33.23, "СЕБЕБІ ЯҒНИ ӨЗІҢІЗДІҢ", None),
    (33.23, 34.09, "*ҚАТЕЛІКТЕРІҢІЗБЕН*", Y),
    (34.09, 34.95, "ЖҰМЫС ЖАСАУҒА", None),
    (35.38, 36.17, "УАҚЫТ БЕРЕСІЗ", None),
    (36.58, 37.40, "ЖӘНЕ ДЕ ҚАЙ ЖЕР СІЗГЕ", None),
    (37.40, 38.22, "*ҚИЫНДЫҚ* ТУДЫРЫП ЖАТЫР", R),
    (38.22, 38.72, "ОСЫ ТРЕЙДИНГТЕ", None),
    (38.72, 39.81, "ЖАЛПЫ ҚАНДАЙ ЖЕРІ *ДҰРЫС*", G),
    (40.22, 40.90, "*ҚАТЕЛЕСІП* ЖАТСЫЗ", R),
    (41.26, 41.80, "СОНЫҢ БАРЛЫҒЫМЕН", None),
    (41.80, 42.48, "ЖҰМЫС ЖАСАУ ҮШІН", None),
    (42.48, 43.79, "СІЗ ҮШІН ҮЛКЕН 1", None),
    (44.34, 45.63, "ӨЗІНДІК *УАҚЫТЫ* БОЛАДЫ", Y),
    (46.13, 46.88, "ЖАЛПЫ *ТРЕЙДИНГТІ*", Y),
    (46.88, 48.02, "БАСТАМАС БҰРЫН, ӘРИНЕ", None),
    (48.50, 49.44, "*СРАЗУ* ҮЙРЕНІП", R),
    (49.44, 50.15, "КЕТЕ АЛМАЙСЫЗ ДА", None),
    (50.37, 51.27, "ОҒАН ДА *УАҚЫТ* КЕРЕК", Y),
    (51.27, 52.62, "ОҒАН ДА ҮЛКЕН ЖАҢАҒЫНДАЙ", None),
    (53.14, 53.55, "*КӨҢІЛ* КЕРЕК", Y),
    (54.16, 55.20, "КӨҢІЛ БӨЛІНУ КЕРЕК", None),
    (55.20, 56.20, "ТРЕЙДИНГТІ ДА", None),
    (56.27, 57.82, "СОЛ СЕБЕПТІ ЖАЛПЫ", None),
    (58.20, 59.51, "НЕ НӘРСЕНІ БАСТАМАС БҰРЫН", None),
    (59.51, 60.42, "КІШКЕНЕ *АҚЫЛМЕН*", Y),
    (60.42, 61.27, "*САБЫРМЕН* ОЙЛАНЫП", Y),
    (61.27, 61.77, "АЛҒАН ДҰРЫС", None),
    (62.25, 63.56, "МЕН ӨЗІМНІҢ *TELEGRAM* КАНАЛЫМДА", B),
    (63.56, 64.39, "ОСЫНДАЙ *АҚПАРАТТАРМЕН*", Y),
    (64.39, 65.31, "БӨЛІСЕТІН БОЛАМЫН", None),
    (65.31, 65.89, "ТРЕЙДИНГКЕ ҚАТЫСТЫ", None),
    (66.10, 67.25, "КАНАЛЫМА *ТІРКЕЛІП*", Y),
    (67.25, 67.93, "ЖАЗЫЛЫП АЛЫҢЫЗДАР", None),
]
HI = []
CAM = [K(0.83, 1.06), K(0.83, 1.14, "push"), K(4.28, 1.06), K(6.44, 1.18), K(8.89, 1.06), K(9.14, 1.2), K(11.72, 1.06),
       K(14.16, 1.28), K(15.10, 1.06), K(17.96, 1.2), K(20.22, 1.06), K(22.60, 1.22), K(24.64, 1.06), K(25.04, 1.2),
       K(27.16, 1.06), K(28.67, 1.0), K(28.67, 1.08, "push"), K(31.50, 1.22), K(32.41, 1.06), K(33.23, 1.18),
       K(35.38, 1.06), K(37.40, 1.2), K(38.72, 1.06), K(40.22, 1.2), K(41.26, 1.06), K(44.34, 1.18), K(46.13, 1.04),
       K(46.13, 1.12, "push"), K(48.50, 1.26), K(50.37, 1.06), K(53.14, 1.24), K(54.16, 1.06), K(56.27, 1.0),
       K(56.27, 1.08, "push"), K(59.51, 1.18), K(60.42, 1.26), K(62.25, 1.04), K(62.25, 1.12, "push")]
T = {k: tm(v) for k, v in dict(
    q=0.85, a=4.28, b=8.89, bX=14.16, qOut=15.05,
    rush=17.96, down=22.60, lose=25.04, lossOut=28.20,
    job=29.70, jobOk=31.50, jobOut=33.10, c0=33.23, c1=37.40, c2=38.72, c3=40.22, cOut=43.70,
    own=44.34, ownOut=45.63, fast=48.50, fastOut=50.15, n0=50.37, n1=53.14, nOut=56.25, calm=59.51, calm2=60.42, calmOut=61.75,
    tg=62.25, tap=66.30).items()}
'''

CSS = BASE + r'''
#qq{{top:150px}}
.opt{{position:absolute;top:290px;width:460px;height:240px;border-radius:30px;opacity:0;padding:26px 30px;background:rgba(9,13,22,.86);box-shadow:0 20px 50px rgba(0,0,0,.45)}}
.opt .l{{font:700 70px/1 "Oswald KZ"}}
.opt .t{{font:800 44px/1.1 "Golos KZ";color:#fff;margin-top:12px}}
#oa{{left:50px;border:4px solid #17b26a}} #oa .l{{color:#3DFF8C}}
#ob{{left:570px;border:4px solid #e5484d}} #ob .l{{color:#ff6b6f}}
#ob .x{{position:absolute;inset:0;display:flex;align-items:center;justify-content:center;opacity:0}}
#ob .x svg{{width:200px;height:200px;fill:none;stroke:#FF3030;stroke-width:3;stroke-linecap:round;filter:drop-shadow(0 0 12px rgba(255,48,48,.8))}}
#oa .ok{{position:absolute;right:22px;top:22px;width:64px;height:64px;border-radius:18px;background:#17b26a;opacity:0;display:flex;align-items:center;justify-content:center}}
#oa .ok svg{{width:44px;height:44px;fill:none;stroke:#fff;stroke-width:3.4;stroke-linecap:round;stroke-linejoin:round}}
#ls{{left:50%;top:150px;width:720px;height:360px;margin-left:-360px;opacity:0}}
#ls .hd{{position:absolute;left:30px;top:24px;font:800 42px "Golos KZ";color:#ff6b6f}}
#ls svg{{position:absolute;left:30px;top:90px;width:660px;height:240px;overflow:visible}}
#ls .ln{{fill:none;stroke:#ff5a5f;stroke-width:9;stroke-linecap:round;stroke-linejoin:round;stroke-dasharray:1200;stroke-dashoffset:1200;filter:drop-shadow(0 0 12px rgba(255,90,95,.6))}}
#ls .bal{{position:absolute;right:30px;top:18px;font:700 64px "Oswald KZ";color:#ff6b6f}}
#jb{{top:200px}}
#cl{{top:150px;height:470px}}
#ow{{top:200px}}
#ft{{top:200px;border-color:#e5484d}}
#nl{{top:170px;height:250px}}
#cm{{top:200px}}
'''

HTML = r'''  <div class="layer clip" id="gfx" data-start="0" data-duration="{DUR}" data-track-index="2">
    <div class="chip" id="qq"><b>1 СҰРАҚ:</b>&nbsp;НЕ ҮШІН ТРЕЙДИНГ?</div>
    <div class="opt" id="oa"><div class="l">A</div><div class="t">ТҰРАҚТЫ<br>ТАБЫС</div><div class="ok">''' + CHK + '''</div></div>
    <div class="opt" id="ob"><div class="l">B</div><div class="t">ТЕЗ АҚША</div><div class="x">''' + XX + '''</div></div>
    <div class="panel" id="ls"><div class="hd">АСЫҒЫС ШЕШІМ</div><div class="bal" id="bal">$1 000</div>
      <svg viewBox="0 0 660 240"><path class="ln" d="M0 20 L70 40 L120 30 L190 90 L240 80 L310 140 L360 130 L430 180 L480 170 L560 215 L660 235"/></svg></div>
    <div class="chip" id="jb">ТРЕЙДИНГ =&nbsp;<b>ТҰРАҚТЫ ЖҰМЫС ✓</b></div>
    <div class="panel lst" id="cl">''' + items("k", "ok", ["ҚАТЕЛІКТЕРІҢІЗ", "ҚИЫН ЖЕРЛЕРІ", "ДҰРЫС ЖЕРЛЕРІ", "ҚАТЕЛЕСКЕН ЖЕРЛЕР"], "") + '''</div>
    <div class="chip" id="ow">ӨЗІНДІК&nbsp;<b>УАҚЫТ</b></div>
    <div class="chip" id="ft"><b style="color:#ff6b6f">СРАЗУ ✗</b>&nbsp;ҮЙРЕНУ МҮМКІН ЕМЕС</div>
    <div class="panel lst" id="nl">''' + items("q", "ok", ["УАҚЫТ", "КӨҢІЛ БӨЛУ"], "КЕРЕК") + '''</div>
    <div class="chip" id="cm"><b>АҚЫЛ</b>&nbsp;+&nbsp;<b>САБЫР</b></div>
    ''' + tg_card(1, ["!ТЕГІН", "ТРЕЙДИНГ АҚПАРАТЫ"], "КАНАЛҒА ЖАЗЫЛУ") + '''
  </div>
'''

CHK_JS = ""

JS = JS_HELPERS + r'''
pop("#qq", T.q);
pop("#oa", T.a, {{ opacity: 0, y: 40, scale: 0.8 }});
pop("#ob", T.b, {{ opacity: 0, y: 40, scale: 0.8 }});
tl.fromTo("#ob .x", {{ opacity: 0, scale: 1.8 }}, {{ opacity: 1, scale: 1, duration: 0.14, ease: "power4.in" }}, T.bX);
tl.to("#ob", {{ opacity: 0.55, duration: 0.2 }}, T.bX + 0.2);
tl.fromTo("#oa .ok", {{ opacity: 0, scale: 0 }}, {{ opacity: 1, scale: 1, duration: 0.18, ease: "back.out(3)" }}, T.bX + 0.35);
out(["#qq", "#oa", "#ob"], T.qOut);
pop("#ls", T.rush);
tl.fromTo("#ls .ln", {{ strokeDashoffset: 1200 }}, {{ strokeDashoffset: 0, duration: 2.6, ease: "power1.in", immediateRender: false }}, T.down - 1.2);
count("bal", 1000, 180, T.lose, 1.2, v => "$" + Math.round(v));
tl.fromTo("#flash", {{ opacity: 0 }}, {{ opacity: 0.55, duration: 0.05 }}, T.lose);
tl.to("#flash", {{ opacity: 0, duration: 0.4 }}, T.lose + 0.06);
out("#ls", T.lossOut);
pop("#jb", T.job);
tl.fromTo("#jb b", {{ scale: 1 }}, {{ scale: 1.12, duration: 0.14, yoyo: true, repeat: 1, immediateRender: false }}, T.jobOk);
out("#jb", T.jobOut);
pop("#cl", T.c0 - 0.1);
[T.c0, T.c1, T.c2, T.c3].forEach((t, i) => row("#k" + i, t));
out("#cl", T.cOut);
pop("#ow", T.own); out("#ow", T.ownOut);
pop("#ft", T.fast); out("#ft", T.fastOut);
pop("#nl", T.n0 - 0.1); row("#q0", T.n0); row("#q1", T.n1); out("#nl", T.nOut);
pop("#cm", T.calm);
tl.fromTo("#cm b", {{ scale: 1 }}, {{ scale: 1.15, duration: 0.14, yoyo: true, repeat: 1, stagger: 0.9, immediateRender: false }}, T.calm + 0.05);
out("#cm", T.calmOut);
pop("#tg1", T.tg, {{ opacity: 0, y: -80, scale: 0.9 }});
tap("#tg1", T.tap);
'''

SFX = [
    ("q", 0, "pop", 0.75, "question chip"), ("a", 0, "slap", 0.7, "option A"), ("b", 0, "slap2", 0.7, "option B"),
    ("bX", 0, "err", 0.65, "B crossed"), ("bX", 0.35, "t1", 0.8, "A ✓"),
    ("rush", 0, "whoosh", 0.5, "loss chart in"), ("down", -1.2, "riser", 0.45, "line falls"), ("lose", 0, "err2", 0.6, "balance drops"),
    ("job", 0, "stamp", 0.8, "ТҰРАҚТЫ ЖҰМЫС"), ("c0", 0, "k1", 0.8, "✓1"), ("c1", 0, "k2", 0.8, "✓2"), ("c2", 0, "k3", 0.8, "✓3"),
    ("c3", 0, "k4", 0.8, "✓4"), ("own", 0, "pop4", 0.7, "ӨЗІНДІК УАҚЫТ"), ("fast", 0, "err", 0.6, "СРАЗУ ✗"), ("n0", 0, "pop2", 0.7, "УАҚЫТ"), ("n1", 0, "pop3", 0.7, "КӨҢІЛ"),
    ("calm", 0, "glass", 0.7, "АҚЫЛ + САБЫР"), ("tg", 0, "whoosh", 0.6, "TG card"), ("tap", 0, "tap", 1.0, "tap"),
]
