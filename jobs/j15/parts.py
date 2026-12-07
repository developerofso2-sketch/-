import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from zh_lib import DATA_HEAD, CSS as BASE, JS_HELPERS, tg_card, items, CHK, XX

DATA = DATA_HEAD + r'''
CAPS = [
    (26.57, 27.50, "ҚАРАСАҢЫЗДАР, МІНЕ БІЗДЕ", None),
    (27.50, 28.48, "*НӘТИЖЕ*, ЯҒНИ", Y),
    (28.74, 29.73, "ОБЩИЙ *168 ДОЛЛАР*", G),
    (29.73, 30.56, "АЛЫП КЕЛГЕН БОЛАТЫН", None),
    (2.64, 3.33, "МЕН СІЗДЕРГЕ ҚАЗІР", None),
    (3.33, 4.30, "НӘРСЕНІ КӨРСЕТЕЙІН ДЕП", None),
    (4.30, 5.44, "*МАҢЫЗДЫ*, ҚАРАП ЖІБЕРІҢІЗДЕРШІ", Y),
    (6.02, 7.04, "БІЗДЕ ҚАРАП ОТЫРҒАНДАРЫҢЫЗДАЙ", None),
    (7.04, 7.86, "*4-НШІ ДЕКАБРЬ*", Y),
    (7.86, 9.34, "БІЗДЕ СИГНАЛ БЕРІЛГЕН БОЛАТЫН", None),
    (9.34, 10.20, "*VIP* КАНАЛ БОЙЫНША", Y),
    (10.60, 11.28, "КӨРІП ТҰРҒАНДАРЫҢЫЗДАЙ", None),
    (11.28, 12.64, "БАРЛЫҚ *TAKE PROFIT* БЕРІЛДІ", G),
    (12.64, 13.74, "СИГНАЛДАР БЕРІЛДІ", None),
    (14.08, 15.38, "БІЗДЕ АЛҒАШҚЫ", None),
    (15.38, 16.34, "*TAKE PROFIT* ОРЫНДАЛДЫ", G),
    (16.34, 17.28, "КӨРІП ТҰРСЫЗДАР", None),
    (17.86, 18.47, "МІНЕ *2-НШІ*", Y),
    (18.77, 20.00, "БІЗДЕГІ БЕРІЛГЕН TAKE PROFIT", None),
    (20.00, 21.29, "БОЙЫНША ТОЖЕ *ОРЫНДАЛДЫ*", G),
    (21.80, 22.52, "МІНЕ КӨРІП ТҰРСЫЗДАР ҒОЙ", None),
    (22.63, 23.45, "*3-НШІ* БЕРІЛГЕН", Y),
    (23.45, 24.39, "СИГНАЛДА БОЙЫНША ДА", None),
    (24.39, 26.02, "*TAKE PROFIT* ОРЫНДАЛЫП ТҰР", G),
    (31.66, 32.80, "ЖӘНЕ БІЗДЕ КЕШЕ БІЛЕСІЗДЕР", None),
    (32.80, 33.85, "*МАҢЫЗДЫ ЖАҢАЛЫҚ*", Y),
    (33.85, 34.52, "*NFP*-ҒА БАЙЛАНЫСТЫ", Y),
    (34.52, 36.10, "СОЛ КЕЗДЕ ЯҒНИ БІЗДІҢ", None),
    (36.42, 37.35, "*ДЕГЕНІМІЗ* БОЛЫП, ЯҒНИ", G),
    (37.35, 38.45, "БАҒА *ЖОҒАРЫ ҚАРАЙ ҰШТЫ*", G),
    (39.50, 40.66, "ЖӘНЕ БІЗДЕ БҰЛ ЖЕРДЕ", None),
    (40.66, 41.98, "*ҮЛКЕН КӨЛЕМДЕ ПАЙДА*", G),
    (41.98, 42.26, "*ПИПС* ҰСТАДЫҚ", Y),
    (42.48, 43.05, "ДЕСЕМ БОЛАДЫ", None),
    (43.98, 45.02, "ЖӘНЕ БҰЛ ЖЕРДЕ ЖАЛҒЫЗ", None),
    (45.02, 45.67, "МЕН ҒАНА ЕМЕС", None),
    (46.40, 46.81, "БІЗДІҢ", None),
    (47.14, 48.34, "ЯҒНИ ОСЫ *VIP* КАНАЛДА", Y),
    (48.34, 49.30, "ОТЫРҒАН ҚАНШАМА", None),
    (49.30, 50.79, "*ОҚУШЫЛАР* БІРГЕ ПАЙДАҒА", G),
    (51.03, 52.17, "ШЫҚТЫҚ ДЕСЕМ БОЛАДЫ", None),
    (52.76, 53.98, "ЖАЛПЫ АЛДАҒЫ УАҚЫТТА", None),
    (53.98, 54.34, "СІЗДЕРГЕ ДЕ ОСЫНДАЙ", None),
    (54.34, 55.69, "*СИГНАЛДАР* КЕРЕК БОЛЫП ЖАТСА", G),
    (56.10, 56.85, "МЕНІҢ *VIP* КАНАЛЫМА", Y),
    (56.85, 57.47, "ТІРКЕЛІП АЛЫҢЫЗДАР", None),
    (57.65, 58.12, "БІЗДЕ ТІРКЕЛУ", None),
    (58.30, 58.63, "*БАРЛЫҒЫ ТЕГІН*", Y),
    (59.22, 60.66, "БАРЛЫҒЫН ЯҒНИ КАНАЛДА", None),
    (60.66, 61.41, "*ТОЛЫҒЫМЕН* ҮЙРЕТЕТІН", G),
    (61.73, 61.95, "БОЛАМЫЗ", None),
    (62.44, 63.36, "КАНАЛДА СІЗДЕРДІ КҮТЕТІН БОЛАМЫН", None),
]
HI = [(5.9, 47.0), (26.4, 31.0)]

_SCR = (540, 760)
def KS(t, s, kind="snap"):
    return (t, s, _SCR[0], _SCR[1], kind)

CAM = [KS(26.49, 1.0), KS(26.49, 1.08, "push"), KS(28.74, 1.14), K(2.60, 1.04), K(2.60, 1.1, "push"), K(4.30, 1.2),
       KS(5.94, 1.0), KS(5.94, 1.06, "push"), KS(10.60, 1.0), KS(10.60, 1.06, "push"), KS(14.08, 1.0), KS(14.08, 1.06, "push"),
       KS(17.86, 1.0), KS(17.86, 1.06, "push"), KS(21.80, 1.0), KS(21.80, 1.06, "push"), KS(31.58, 1.0), KS(31.58, 1.06, "push"),
       KS(36.42, 1.0), KS(36.42, 1.06, "push"), KS(39.50, 1.0), KS(39.50, 1.06, "push"), KS(43.98, 1.0), KS(43.98, 1.06, "push"),
       K(47.14, 1.04), K(49.30, 1.16), K(51.03, 1.04), K(52.76, 1.04), K(54.34, 1.16), K(56.10, 1.04), K(56.10, 1.1, "push"),
       K(58.30, 1.24), K(59.22, 1.04), K(59.22, 1.1, "push")]
T = {k: tm(v) for k, v in dict(
    pnl=28.74, pnlOut=30.50, dec=7.04, vip=9.34, decOut=10.30,
    tp1=15.38, tp2=20.30, tp3=24.39, tpOut=26.00,
    nfp=33.85, up=37.35, upOut=38.45, pip=41.98, pipOut=43.05,
    stu=48.34, stuOut=50.79, sig=54.34, sigOut=55.69,
    tg=56.10, free=58.30, tap=60.66).items()}
'''

CSS = BASE + r'''
.cap{{top:1380px}}
.cap.hi{{top:1380px}}
.cap.hi .w{{background:rgba(8,11,18,.74);border-radius:14px;padding:2px 14px 6px;margin:0 .06em}}
#pnl{{position:absolute;left:50%;top:150px;margin-left:-330px;width:660px;text-align:center;opacity:0;padding:20px 0 26px;border-radius:34px;
  background:rgba(6,30,18,.9);border:3px solid #3DFF8C;box-shadow:0 0 60px rgba(61,255,140,.45)}}
#pnl .l{{font:800 40px "Golos KZ";color:#bff5d4;letter-spacing:.1em}}
#pnl .n{{font:700 150px/1 "Oswald KZ";color:#3DFF8C;text-shadow:0 0 40px rgba(61,255,140,.6)}}
#dc{{position:absolute;left:50%;top:150px;margin-left:-330px;width:660px;height:160px;opacity:0;display:flex;align-items:center;gap:26px;padding:0 30px;
  background:rgba(9,13,22,.9);border-radius:30px;border:2px solid rgba(255,255,255,.14)}}
#dc .pg{{width:110px;height:120px;border-radius:16px;background:#fff;overflow:hidden;text-align:center;flex:none}}
#dc .pg .t{{height:34px;background:#e5484d;font:800 20px/34px "Golos KZ";color:#fff}}
#dc .pg .n{{font:700 70px/1.2 "Oswald KZ";color:#111}}
#dc .tx{{font:800 50px "Golos KZ";color:#fff}}
#dc .vip{{margin-left:auto;background:#FFD23F;color:#111;font:700 56px "Oswald KZ";padding:4px 22px;border-radius:16px;opacity:0}}
#tp{{position:absolute;left:50%;top:140px;margin-left:-340px;width:680px;height:130px;opacity:0;display:flex;gap:16px;justify-content:center}}
.tpb{{width:210px;height:120px;border-radius:24px;background:rgba(9,13,22,.9);border:3px solid rgba(255,255,255,.2);text-align:center;opacity:.35}}
.tpb b{{display:block;font:700 58px/1.3 "Oswald KZ";color:#9fb3d1}}
.tpb span{{font:800 30px "Golos KZ";color:#9fb3d1}}
.tpb.on{{opacity:1;border-color:#3DFF8C;background:rgba(6,30,18,.92)}} .tpb.on b, .tpb.on span{{color:#3DFF8C}}
#nf{{position:absolute;left:50%;top:150px;margin-left:-330px;width:660px;height:170px;opacity:0;display:flex;align-items:center;gap:26px;padding:0 30px;
  background:rgba(9,13,22,.9);border-radius:30px;border:2px solid rgba(255,210,63,.5)}}
#nf .t{{font:700 90px "Oswald KZ";color:#FFD23F}}
#nf .s{{font:800 38px/1.15 "Golos KZ";color:#fff}}
#nf .ar{{margin-left:auto;width:110px;height:110px;opacity:0}}
#nf .ar svg{{width:110px;height:110px;fill:none;stroke:#3DFF8C;stroke-width:12;stroke-linecap:round;stroke-linejoin:round;filter:drop-shadow(0 0 14px rgba(61,255,140,.7))}}
#pp{{top:180px}}
#st{{top:160px}}
#st .ppl{{display:flex;gap:8px;margin-right:10px}}
#st .ppl i{{width:34px;height:34px;border-radius:50%;background:#3DFF8C;display:block}}
#sg{{top:180px}}
'''

UP = '<svg viewBox="0 0 110 110"><path d="M14 96 L96 14 M46 14 H96 V64"/></svg>'

HTML = r'''  <div class="layer clip" id="gfx" data-start="0" data-duration="{DUR}" data-track-index="2">
    <div id="pnl"><div class="l">ОБЩИЙ НӘТИЖЕ</div><div class="n">+$<span id="pn">0</span></div></div>
    <div id="dc"><div class="pg"><div class="t">ДЕКАБРЬ</div><div class="n">4</div></div><div class="tx">СИГНАЛ</div><div class="vip">VIP</div></div>
    <div id="tp"><div class="tpb" id="b1"><b>TP 1</b><span>✓ ОРЫНДАЛДЫ</span></div><div class="tpb" id="b2"><b>TP 2</b><span>✓ ОРЫНДАЛДЫ</span></div><div class="tpb" id="b3"><b>TP 3</b><span>✓ ОРЫНДАЛДЫ</span></div></div>
    <div id="nf"><div class="t">NFP</div><div class="s">МАҢЫЗДЫ<br>ЖАҢАЛЫҚ</div><div class="ar">''' + UP + '''</div></div>
    <div class="chip" id="pp">ҮЛКЕН КӨЛЕМДЕ&nbsp;<b>ПИПС ✓</b></div>
    <div class="chip" id="st"><span class="ppl"><i></i><i></i><i></i><i></i></span>ОҚУШЫЛАР&nbsp;<b style="color:#3DFF8C">+ ПАЙДА</b></div>
    <div class="chip" id="sg">ОСЫНДАЙ&nbsp;<b>СИГНАЛДАР</b>&nbsp;КЕРЕК ПЕ?</div>
    ''' + tg_card(1, ["!ТІРКЕЛУ ТЕГІН", "VIP КАНАЛ", "СИГНАЛ"], "КАНАЛҒА ТІРКЕЛУ") + '''
  </div>
'''

JS = JS_HELPERS + r'''
pop("#pnl", T.pnl - 0.15, {{ opacity: 0, scale: 0.6, y: 0 }});
count("pn", 0, 168, T.pnl, 0.9, v => Math.round(v));
out("#pnl", T.pnlOut);
pop("#dc", T.dec);
tl.fromTo("#dc .vip", {{ opacity: 0, scale: 2 }}, {{ opacity: 1, scale: 1, duration: 0.16, ease: "power4.in" }}, T.vip);
out("#dc", T.decOut);
tl.fromTo("#tp", {{ opacity: 0, y: -30 }}, {{ opacity: 1, y: 0, duration: 0.25 }}, T.tp1 - 0.3);
[T.tp1, T.tp2, T.tp3].forEach((t, i) => {{
  tl.set("#b" + (i + 1), {{ className: "tpb on" }}, t);
  tl.fromTo("#b" + (i + 1), {{ scale: 1 }}, {{ scale: 1.12, duration: 0.14, yoyo: true, repeat: 1, immediateRender: false }}, t);
}});
out("#tp", T.tpOut);
pop("#nf", T.nfp);
tl.fromTo("#nf .ar", {{ opacity: 0, x: -30, y: 30 }}, {{ opacity: 1, x: 0, y: 0, duration: 0.25, ease: "back.out(2)" }}, T.up);
out("#nf", T.upOut);
pop("#pp", T.pip); out("#pp", T.pipOut);
pop("#st", T.stu);
tl.fromTo("#st .ppl i", {{ scale: 0 }}, {{ scale: 1, duration: 0.15, stagger: 0.12, ease: "back.out(3)", immediateRender: false }}, T.stu + 0.1);
out("#st", T.stuOut);
pop("#sg", T.sig); out("#sg", T.sigOut);
pop("#tg1", T.tg, {{ opacity: 0, y: -80, scale: 0.9 }});
tl.fromTo("#tg1 .tags span:nth-child(1)", {{ scale: 1 }}, {{ scale: 1.2, duration: 0.14, yoyo: true, repeat: 1, immediateRender: false }}, T.free);
tap("#tg1", T.tap);
'''

SFX = [
    ("pnl", -0.15, "glass", 0.7, "profit panel"), ("pnl", 0, "count", 0.6, "counter"), ("pnl", 0.9, "cash", 0.85, "+$168"),
    ("dec", 0, "slap", 0.7, "4 декабрь"), ("vip", 0, "stamp", 0.7, "VIP"),
    ("tp1", 0, "coin", 0.8, "TP1"), ("tp2", 0, "coin2", 0.8, "TP2"), ("tp3", 0, "spin", 0.8, "TP3"),
    ("nfp", 0, "notif", 0.6, "NFP"), ("up", 0, "riser", 0.55, "price up"), ("pip", 0, "t1", 0.8, "пипс"),
    ("stu", 0, "pop", 0.7, "students"), ("sig", 0, "radar", 0.65, "signals?"),
    ("tg", 0, "whoosh", 0.6, "card"), ("free", 0, "drop2", 0.65, "тегін"), ("tap", 0, "tap", 1.0, "tap"),
]
