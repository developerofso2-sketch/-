import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from zh_lib import DATA_HEAD, CSS as BASE, JS_HELPERS, tg_card, items, CHK, XX

DATA = DATA_HEAD + r'''
CAPS = [
    (0.90, 1.98, "ДОСТАР, БІЛЕСІЗДЕР", None),
    (1.98, 2.54, "БІЗДЕ КЕШЕ", None),
    (2.54, 3.54, "*4-НШІ ДЕКАБРЬ* КҮНІ", Y),
    (3.54, 4.64, "ЯҒНИ РЫНОКТА ӨТЕ", None),
    (4.64, 5.36, "*ҮЛКЕН МАҢЫЗДЫ*", Y),
    (5.36, 5.94, "ЖАҢАЛЫҚ ШЫҚТЫ", None),
    (5.94, 7.30, "ЯҒНИ *NFP*-ҒА БАЙЛАНЫСТЫ", Y),
    (7.70, 8.34, "СОЛ СЕБЕПТІ", None),
    (8.34, 9.26, "РЫНОК *ЖАҚСЫ*", G),
    (9.26, 10.45, "*КӨТЕРІЛІП* БЕРГЕН БОЛАТЫН", G),
    (11.00, 12.26, "НЕГІЗІ АЙТАЙЫН ДЕГЕНІМ", None),
    (12.60, 13.58, "КЕЙБІР АДАМДАР БОЛАДЫ", None),
    (13.58, 15.04, "МЫСАЛЫ *КҮНДЕЛІКТІ* ТРЕЙД ЖАСАП", Y),
    (15.04, 16.58, "ЯҒНИ КҮНДЕЛІКТІ *ТАБЫСЫН*", G),
    (16.58, 16.94, "ТАУЫП ОТЫРАДЫ", None),
    (17.22, 18.00, "АЛ ЕНДІ КЕЛЕСІ", None),
    (18.00, 18.70, "*1 КІСІ* БОЛАДЫ", Y),
    (18.82, 19.78, "ОЛ АДАМ ЯҒНИ МЫСАЛЫ", None),
    (21.44, 22.43, "ЕНДІ *ЕКІ-ҮШ*", Y),
    (22.43, 23.27, "КҮНДЕ 1 МАҢЫЗДЫ", None),
    (23.27, 24.16, "*ЖАҢАЛЫҚ* ШЫҒАДЫ ҒОЙ", Y),
    (24.16, 25.62, "СОЛ КЕЗДЕ ЯҒНИ РЫНОККА КІРЕДІ", None),
    (25.62, 26.61, "ЖАҢАЛЫҚ ШЫҚҚАН КЕЗДЕ", None),
    (26.61, 27.37, "РЫНОККА КІРЕДІ", None),
    (27.74, 28.84, "СОЛАЙЫНАН АРЫ ҚАРАЙ ОЛ", None),
    (28.84, 29.98, "ӨЗ *ПАЙДАСЫН* АЛЫП ОТЫРАДЫ", G),
    (30.38, 31.50, "*ЕКІ ТҮРЛІ* НЕГІЗІ", Y),
    (32.00, 33.59, "СОЛ ҮШІН АЙТАЙЫН ДЕГЕНІМ", None),
    (33.59, 34.45, "ЖАЛПЫ БҰЛ ЕКЕУІ", None),
    (34.45, 35.10, "*ЖАМАН ЕМЕС*", G),
    (35.42, 36.12, "ЖАЛПЫ ӨЗІҢІЗГЕ", None),
    (36.12, 36.56, "*ҚАЙСЫСЫ ЖАҚЫН*", Y),
    (36.56, 37.97, "ӨЗІҢІЗ ҚАЙСЫСЫМЕН", None),
    (37.97, 39.47, "ЖАҚСЫ ЖҰМЫС ІСТЕЙТІНІҢІЗ КЕЛЕДІ", None),
    (39.47, 40.65, "СОНЫ АЛДЫН АЛА БІЛІП АЛҒАНЫҢЫЗ", None),
    (40.65, 41.00, "*ДҰРЫС*", G),
    (41.23, 42.34, "АРЫ ҚАРАЙ УЖЕ СОЛ БОЙЫНША", None),
    (42.34, 43.48, "ӨЗ *СДЕЛКАЛАРЫҢЫЗДЫ* АШЫП", Y),
    (43.60, 45.25, "САУДАЛАРЫҢЫЗДЫ ЖАСАЙ БЕРЕТІН БОЛАСЫЗДАР", None),
    (45.64, 46.27, "МЫСАЛЫ МАҒАН", None),
    (46.27, 47.12, "*ЕКЕУІ ДЕ* ЖАҚСЫ КЕЛЕДІ", G),
    (47.12, 48.84, "СЕБЕБІ ЕКЕУІН ДЕ ЖАҚСЫ ҰСТАЙМЫН", None),
    (49.24, 50.02, "КЕШЕ БІЗДЕ ЖАҚСЫ", None),
    (50.02, 50.77, "*ЖАҢАЛЫҚ* ШЫҚТЫ ҒОЙ", Y),
    (51.02, 52.12, "СОЛ КЕЗДЕ НОРМАЛЬНО ЖАҚСЫ", None),
    (52.12, 52.72, "*ПАЙДАҒА* ШЫҚҚАН", G),
    (52.72, 54.08, "БОЛАТЫНБЫЗ ОҚУШЫЛАРМЕН БІРГЕ", None),
    (54.69, 55.85, "ЖӘНЕ ДЕ ӘРИНЕ ОЛ", None),
    (55.85, 56.85, "*КҮНДЕЛІКТІ* ӨЗІМНІҢ", Y),
    (56.85, 58.31, "ТРЕЙДИНГІМДІ ЯҒНИ ЖАСАП", None),
    (58.67, 60.00, "ЯҒНИ СДЕЛКАМДЫ АШЫП", None),
    (60.39, 61.13, "КҮНДЕЛІКТІ САУДАМДЫ", None),
    (61.13, 61.92, "ЖАСАП ОТЫРАМЫН", None),
    (62.31, 63.15, "БҰЛ ДА МЕН ҮШІН *ЫҢҒАЙЛЫ*", G),
    (63.48, 64.30, "ӨЗІМЕ", None),
    (64.92, 66.64, "СОЛ ҮШІН СІЗДЕРГЕ АЙТАЙЫН ДЕГЕНІМ", None),
    (67.02, 67.94, "ЕГЕР СІЗ", None),
    (67.94, 69.05, "*НОВИЧОК* БОЛСАҢЫЗ ЖАЛПЫ", R),
    (69.38, 70.39, "ЖАҢАЛЫҚ ШЫҚҚАН КҮНІ", None),
    (70.39, 71.44, "РЫНОККА *КІРІП КЕРЕК ЕМЕС*", R),
    (71.44, 72.44, "СЕБЕБІ РЫНОКТА ҚАТТЫ", None),
    (72.44, 73.00, "*ВОЛАТИЛЬНОСТЬ*", R),
    (73.00, 73.78, "ЖОҒАРЫ БОЛАДЫ", None),
    (74.12, 75.17, "ҚАТТЫ *МАНИПУЛЯЦИЯ*", R),
    (75.17, 75.91, "БОЛУЫ МҮМКІН", None),
    (75.91, 76.89, "БАҒА *ТЕЗ ҚҰЛАУЫ* МҮМКІН", R),
    (76.89, 77.81, "НЕМЕСЕ *ИМПУЛЬСПЕН*", Y),
    (77.81, 78.70, "ҚАТТЫ *ҰШУЫ* МҮМКІН", G),
    (79.13, 80.44, "СОЛ СЕБЕПТІ МЕН *КЕҢЕС*", Y),
    (80.44, 81.47, "БЕРЕМІН СІЗДЕРГЕ НОВИЧОК", None),
    (81.47, 82.57, "БОЛСАҢЫЗДАР РЫНОККА *КІРМЕУГЕ*", R),
    (83.16, 84.34, "ЖАЛПЫ МЕНІҢ ӨЗІМНІҢ", None),
    (84.34, 85.39, "*TELEGRAM* КАНАЛЫМ БАР", B),
    (85.39, 86.56, "ОСЫ ТРЕЙДИНГКЕ ҚАТЫСТЫ", None),
    (86.56, 87.52, "*АЛТЫНҒА* ҚАТЫСТЫ", Y),
    (87.94, 89.34, "СОЛ ЖАҚТА БІЗ БАРЛЫҒЫН ҮЙРЕТЕТІН БОЛАМЫЗ", None),
    (89.34, 90.72, "ӘРИНЕ *ТЕГІН* ТҮРДЕ", Y),
    (90.98, 91.92, "МЕНІҢ КАНАЛЫМА *ТІРКЕЛІП*", Y),
    (91.92, 92.53, "ЖАЗЫЛЫП АЛЫҢЫЗДАР", None),
    (92.53, 93.80, "СОЛ ЖАҚТА СІЗДЕРДІ КҮТЕТІН БОЛАМЫН", None),
]
HI = []
CAM = [K(0.90, 1.06), K(2.54, 1.18), K(3.54, 1.06), K(4.64, 1.2), K(5.94, 1.08), K(7.70, 1.0), K(7.70, 1.08, "push"),
       K(11.00, 1.04), K(13.58, 1.14), K(15.04, 1.06), K(17.22, 1.04), K(18.00, 1.18), K(18.82, 1.06), K(21.44, 1.16),
       K(23.27, 1.06), K(24.16, 1.04), K(24.16, 1.1, "push"), K(28.84, 1.2), K(30.38, 1.06), K(32.00, 1.04),
       K(34.45, 1.22), K(35.42, 1.06), K(36.12, 1.16), K(36.56, 1.04), K(39.47, 1.08), K(40.65, 1.24), K(41.23, 1.06),
       K(42.34, 1.16), K(43.60, 1.04), K(45.64, 1.06), K(46.27, 1.18), K(47.12, 1.06), K(49.24, 1.04), K(50.02, 1.14),
       K(52.12, 1.22), K(52.72, 1.06), K(54.69, 1.04), K(54.69, 1.1, "push"), K(62.31, 1.18), K(63.48, 1.06),
       K(64.92, 1.04), K(67.94, 1.22), K(69.38, 1.06), K(70.39, 1.2), K(71.44, 1.06), K(72.44, 1.18), K(74.12, 1.06),
       K(75.91, 1.2), K(76.89, 1.08), K(77.81, 1.2), K(79.13, 1.06), K(81.47, 1.2), K(83.16, 1.04), K(83.16, 1.12, "push")]
T = {k: tm(v) for k, v in dict(
    dt=2.54, nfp=5.94, up=8.34, upOut=10.45,
    tA=13.58, tB=18.00, tB2=21.44, tBin=24.98, tBin2=26.61, tOut=27.37, prof=28.84, prOut=30.00, two=30.38, ok=34.45, twoOut=35.10,
    pick=36.12, pick2=38.37, pickOk=40.65, pickOut=41.10, sd=42.34, sdOut=45.25, both=46.27, bothOut=48.84, news=50.02, prof2=52.12, newsOut=54.08,
    daily=55.85, dailyOut=61.92, easy=62.31, easyOut=64.30, say=64.92,
    warn=67.94, w0=72.44, w1=74.12, w2=75.91, w3=77.81, wOut=78.70, adv=79.13, noIn=81.47, advOut=82.57,
    tg=84.34, gold=86.56, free=89.34, tap=90.98).items()}
'''

CSS = BASE + r'''
.cap{{top:1330px}}
#dt{{left:50%;top:150px;width:620px;height:250px;margin-left:-310px;opacity:0;display:flex;align-items:center;gap:30px;padding:0 34px}}
#dt .pg{{width:170px;height:190px;border-radius:22px;background:#fff;overflow:hidden;text-align:center;flex:none}}
#dt .pg .t{{height:50px;background:#e5484d;font:800 30px/50px "Golos KZ";color:#fff}}
#dt .pg .n{{font:700 110px/1.25 "Oswald KZ";color:#111}}
#dt .nf{{font:700 90px/1 "Oswald KZ";color:#FFD23F;opacity:0}}
#dt .nf small{{display:block;font:800 34px "Golos KZ";color:#fff;margin-top:6px}}
#up{{left:50%;top:430px;width:620px;height:200px;margin-left:-310px;opacity:0}}
#up svg{{position:absolute;left:30px;top:20px;width:560px;height:160px;overflow:visible}}
#up .ln{{fill:none;stroke:#3DFF8C;stroke-width:10;stroke-linecap:round;stroke-linejoin:round;stroke-dasharray:900;stroke-dashoffset:900;filter:drop-shadow(0 0 12px rgba(61,255,140,.6))}}
.ty{{position:absolute;top:150px;width:470px;height:390px;border-radius:32px;opacity:0;background:rgba(9,13,22,.88);box-shadow:0 20px 50px rgba(0,0,0,.45);text-align:center;padding-top:26px}}
.ty .ic{{font:700 100px/1 "Oswald KZ"}}
.ty .t{{font:800 46px/1.1 "Golos KZ";color:#fff;margin-top:14px}}
.ty .s{{font:700 32px "Golos KZ";color:#9fb3d1;margin-top:10px}}
.ty .bars{{display:flex;gap:10px;justify-content:center;margin-top:20px;height:90px;align-items:flex-end}}
.ty .bars i{{width:30px;border-radius:6px;background:#3DFF8C;transform-origin:bottom}}
#ta{{left:40px;border:4px solid #3DFF8C}} #ta .ic{{color:#3DFF8C}}
#tb{{left:570px;border:4px solid #FFD23F}} #tb .ic{{color:#FFD23F}}
#tb .bars i{{background:#FFD23F}}
#ok2{{position:absolute;left:50%;top:560px;transform:translateX(-50%);opacity:0;background:#17b26a;color:#fff;font:800 46px "Golos KZ";padding:12px 30px;border-radius:20px;white-space:nowrap}}
#pk{{top:190px}}
#sd{{top:190px}}
#bo{{top:190px}}
#nw{{top:190px}}
#dl{{top:190px}}
#ez{{top:190px}}
#sy{{top:190px}}
#wr{{left:50%;top:120px;width:740px;height:600px;margin-left:-370px;opacity:0;border:3px solid #e5484d}}
#wr .hd{{position:absolute;left:30px;right:30px;top:24px;font:800 48px "Golos KZ";color:#ff6b6f;text-align:center}}
#wl{{position:absolute;left:0;right:0;top:120px;height:460px}}
'''

HTML = r'''  <div class="layer clip" id="gfx" data-start="0" data-duration="{DUR}" data-track-index="2">
    <div class="panel" id="dt"><div class="pg"><div class="t">ДЕКАБРЬ</div><div class="n">4</div></div><div class="nf" id="nf">NFP<small>МАҢЫЗДЫ ЖАҢАЛЫҚ</small></div></div>
    <div class="panel" id="up"><svg viewBox="0 0 560 160"><path class="ln" d="M0 150 L70 130 L120 140 L190 100 L240 110 L320 60 L370 70 L450 25 L560 5"/></svg></div>
    <div class="ty" id="ta"><div class="ic">1</div><div class="t">КҮНДЕЛІКТІ<br>ТРЕЙД</div><div class="s">күн сайын табыс</div>
      <div class="bars"><i style="height:30px"></i><i style="height:45px"></i><i style="height:40px"></i><i style="height:60px"></i><i style="height:70px"></i><i style="height:85px"></i></div></div>
    <div class="ty" id="tb"><div class="ic">2</div><div class="t">ЖАҢАЛЫҚҚА<br>КІРУ</div><div class="s">айына 2-3 рет</div>
      <div class="bars"><i style="height:8px"></i><i style="height:8px"></i><i style="height:90px"></i><i style="height:8px"></i><i style="height:8px"></i><i style="height:80px"></i></div></div>
    <div id="ok2">ЕКЕУІ ДЕ ЖАМАН ЕМЕС ✓</div>
    <div class="chip" id="pk">ӨЗІҢІЗГЕ&nbsp;<b id="pkb">ҚАЙСЫСЫ ЖАҚЫН?</b></div>
    <div class="chip" id="sd">ӨЗ&nbsp;<b>СДЕЛКАЛАРЫҢЫЗ</b>&nbsp;→ САУДА</div>
    <div class="chip" id="bo">МАҒАН&nbsp;<b>ЕКЕУІ ДЕ ✓</b></div>
    <div class="chip" id="nw">КЕШЕ: ЖАҢАЛЫҚ →&nbsp;<b style="color:#3DFF8C">+ ПАЙДА</b></div>
    <div class="chip" id="ez">МЕН ҮШІН&nbsp;<b>ЫҢҒАЙЛЫ ✓</b></div>
    <div class="chip" id="sy">⚠&nbsp;<b>НОВИЧОКТАРҒА КЕҢЕС</b></div>
    <div class="chip" id="dl">КҮНДЕЛІКТІ&nbsp;<b>САУДА</b></div>
    <div class="panel" id="wr"><div class="hd">⚠ НОВИЧОК БОЛСАҢЫЗ</div><div id="wl">''' + items("w", "bad", ["ВОЛАТИЛЬНОСТЬ ЖОҒАРЫ", "МАНИПУЛЯЦИЯ", "БАҒА ТЕЗ ҚҰЛАУЫ", "ИМПУЛЬСПЕН ҰШУЫ"], "", 0, 110) + '''</div></div>
    ''' + tg_card(1, ["!ТЕГІН", "АЛТЫН", "НӨЛДЕН ҮЙРЕТЕМІЗ"], "КАНАЛҒА ЖАЗЫЛУ") + '''
  </div>
'''

JS = JS_HELPERS + r'''
pop("#dt", T.dt);
tl.fromTo("#nf", {{ opacity: 0, x: 40 }}, {{ opacity: 1, x: 0, duration: 0.25, ease: "back.out(2)" }}, T.nfp);
pop("#up", T.up - 0.1);
tl.fromTo("#up .ln", {{ strokeDashoffset: 900 }}, {{ strokeDashoffset: 0, duration: 1.2, ease: "power2.out", immediateRender: false }}, T.up);
out(["#dt", "#up"], T.upOut);
pop("#ta", T.tA, {{ opacity: 0, y: 40, scale: 0.85 }});
tl.fromTo("#ta .bars i", {{ scaleY: 0 }}, {{ scaleY: 1, duration: 0.15, stagger: 0.1, immediateRender: false }}, T.tA + 0.2);
pop("#tb", T.tB, {{ opacity: 0, y: 40, scale: 0.85 }});
tl.fromTo("#tb .bars i", {{ scaleY: 0 }}, {{ scaleY: 1, duration: 0.15, stagger: 0.1, immediateRender: false }}, T.tB2);
[T.tBin, T.tBin2].forEach(t => tl.fromTo("#tb", {{ scale: 1, boxShadow: "0 0 0 rgba(255,210,63,0)" }}, {{ scale: 1.06, boxShadow: "0 0 50px rgba(255,210,63,.7)", duration: 0.15, yoyo: true, repeat: 1, immediateRender: false }}, t));
tl.fromTo("#tb", {{ scale: 1 }}, {{ scale: 1.05, duration: 0.15, yoyo: true, repeat: 1, immediateRender: false }}, T.prof);
pop("#ok2", T.ok, {{ opacity: 0, scale: 0.5, y: 0 }});
out(["#ta", "#tb", "#ok2"], T.twoOut);
pop("#pk", T.pick);
tl.set("#pkb", {{ textContent: "1 немесе 2?" }}, T.pick2);
tl.fromTo("#pk", {{ scale: 1 }}, {{ scale: 1.06, duration: 0.12, yoyo: true, repeat: 1, immediateRender: false }}, T.pick2);
tl.set("#pkb", {{ textContent: "АЛДЫН АЛА БІЛІҢІЗ ✓" }}, T.pickOk);
out("#pk", T.pickOut);
pop("#sd", T.sd); out("#sd", T.sdOut);
pop("#bo", T.both); out("#bo", T.bothOut);
pop("#nw", T.news);
tl.fromTo("#nw b", {{ scale: 1 }}, {{ scale: 1.2, duration: 0.14, yoyo: true, repeat: 1, immediateRender: false }}, T.prof2);
out("#nw", T.newsOut);
pop("#dl", T.daily); out("#dl", T.dailyOut);
pop("#ez", T.easy); out("#ez", T.easyOut);
pop("#sy", T.say); out("#sy", T.warn - 0.25);
pop("#wr", T.warn);
[T.w0, T.w1, T.w2, T.w3].forEach((t, i) => row("#w" + i, t));
tl.fromTo("#flash", {{ opacity: 0 }}, {{ opacity: 0.5, duration: 0.05 }}, T.w2);
tl.to("#flash", {{ opacity: 0, duration: 0.4 }}, T.w2 + 0.06);
tl.fromTo("#wr", {{ x: -10 }}, {{ x: 10, duration: 0.05, yoyo: true, repeat: 5, immediateRender: false }}, T.noIn);
out("#wr", T.advOut);
pop("#tg1", T.tg, {{ opacity: 0, y: -80, scale: 0.9 }});
tl.fromTo("#tg1 .tags span:nth-child(2)", {{ scale: 1 }}, {{ scale: 1.2, duration: 0.14, yoyo: true, repeat: 1, immediateRender: false }}, T.gold);
tl.fromTo("#tg1 .tags span:nth-child(1)", {{ scale: 1 }}, {{ scale: 1.2, duration: 0.14, yoyo: true, repeat: 1, immediateRender: false }}, T.free);
tap("#tg1", T.tap);
'''

SFX = [
    ("dt", 0, "slap", 0.7, "calendar"), ("nfp", 0, "notif", 0.65, "NFP"), ("up", 0, "riser", 0.55, "market up"),
    ("tA", 0, "pop", 0.75, "type 1"), ("tB", 0, "pop2", 0.75, "type 2"), ("tB2", 0, "blip", 0.65, "news spikes"),
    ("tBin", 0, "k1", 0.75, "enters on news"), ("tBin2", 0, "k2", 0.75, "enters again"), ("prof", 0, "coin", 0.7, "profit"), ("ok", 0, "t1", 0.8, "both fine"), ("pick", 0, "radar", 0.7, "which one?"),
    ("pick2", 0, "k4", 0.7, "1 or 2"), ("pickOk", 0, "t4", 0.8, "біліп алу ✓"), ("sd", 0, "pop4", 0.7, "сделка chip"), ("both", 0, "t2", 0.8, "both ✓"), ("news", 0, "glass", 0.7, "yesterday"), ("prof2", 0, "cash", 0.75, "+ пайда"),
    ("daily", 0, "pop3", 0.7, "daily"), ("easy", 0, "t3", 0.8, "ыңғайлы"), ("say", 0, "notif", 0.6, "кеңес"), ("warn", 0, "stamp", 0.75, "warning"),
    ("w0", 0, "k1", 0.75, "w1"), ("w1", 0, "k2", 0.75, "w2"), ("w2", 0, "err2", 0.6, "w3 fall"), ("w3", 0, "k3", 0.75, "w4"),
    ("noIn", 0, "err", 0.6, "КІРМЕ"), ("tg", 0, "whoosh", 0.6, "TG"), ("gold", 0, "coin2", 0.6, "алтын"),
    ("free", 0, "drop2", 0.65, "тегін"), ("tap", 0, "tap", 1.0, "tap"),
]
