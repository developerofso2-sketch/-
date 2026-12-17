"""Batch 6 redo engine (2026-12-14, after the user called j36–j42 monotonous: same triads, the same boomy whoosh everywhere).
Each reel gets its own visual language (style) and a hand-placed list of moments; every moment owns a DIFFERENT real
sound from sfx_user/ (no file repeats inside a reel unless asked), mixed by tools/sfx_mix_simple.py.
Styles (from the user's refs/src/b6 r1–r4):
  glow  — word chunks in warm glowing caps, line icons drawn on per keyword, light-leak cuts, dark grid cards (r2)
  type  — mixed typography: huge condensed white words + red serif words, red-circle card, stacked colour boxes (r3)
  cards — lowercase captions, full-screen white/blue word cards, check list panel, white-flash cuts (r1/r4)
"""
import json, os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "b5")); import lib5
import lib6

ICONS = {
 "key": '<circle cx="7.5" cy="15.5" r="4.5"/><path d="M10.7 12.3 L21 2 M17 6 l3 3 M14.5 8.5 l2.2 2.2"/>',
 "package": '<path d="M21 8 L12 3 L3 8 V16 L12 21 L21 16 Z"/><path d="M3 8 L12 13 L21 8 M12 13 V21"/>',
 "sparkle": '<path d="M12 2.5 L14 9.5 L21 11.5 L14 13.5 L12 20.5 L10 13.5 L3 11.5 L10 9.5 Z"/><path d="M19 2 v4 M17 4 h4"/>',
 "home": '<path d="M3 11 L12 3 L21 11 V21 H14 V15 H10 V21 H3 Z"/>',
 "users": '<circle cx="9" cy="7" r="4"/><path d="M2 21 v-2 a5 5 0 0 1 5-5 h4 a5 5 0 0 1 5 5 v2"/><circle cx="18" cy="8.5" r="2.8"/><path d="M22 21 v-1.5 a4 4 0 0 0-3-3.8"/>',
 "chartup": '<path d="M3 3 V21 H21"/><path d="M7 15 L11 11 L14 14 L20 7 M15.5 7 H20 V11.5"/>',
 "chartdown": '<path d="M3 3 V21 H21"/><path d="M7 8 L11 12 L14 9 L20 16 M15.5 16 H20 V11.5"/>',
 "bookx": '<path d="M4 19.5 A2.5 2.5 0 0 1 6.5 17 H20 V2 H6.5 A2.5 2.5 0 0 0 4 4.5 Z M4 19.5 A2.5 2.5 0 0 0 6.5 22 H20 V17"/><path d="M9.5 6.5 L15 12 M15 6.5 L9.5 12"/>',
 "gift": '<path d="M3 8 H21 V12 H3 Z M5 12 V21 H19 V12 M12 8 V21"/><path d="M12 8 C10 3.5 5.5 4 7.5 7 C8.5 8 12 8 12 8 C12 8 15.5 8 16.5 7 C18.5 4 14 3.5 12 8"/>',
 "bell": '<path d="M6 8 a6 6 0 0 1 12 0 c0 7 3 9 3 9 H3 s3-2 3-9"/><path d="M10.3 21 a1.94 1.94 0 0 0 3.4 0"/>',
 "signal": '<circle cx="12" cy="12" r="2"/><path d="M16.2 7.8 a6 6 0 0 1 0 8.4 M7.8 16.2 a6 6 0 0 1 0-8.4 M19.1 4.9 a10 10 0 0 1 0 14.2 M4.9 19.1 a10 10 0 0 1 0-14.2"/>',
 "clock": '<circle cx="12" cy="12" r="10"/><path d="M12 6 V12 L16 14"/>',
 "lock": '<rect x="3" y="11" width="18" height="11" rx="2"/><path d="M7 11 V7 a5 5 0 0 1 10 0 v4"/>',
 "tap": '<path d="M9 13 V4.5 a1.5 1.5 0 0 1 3 0 V12 M12 10.5 a1.5 1.5 0 0 1 3 0 V12 M15 11 a1.5 1.5 0 0 1 3 0 V15 a6 6 0 0 1-6 6 h-1.5 a6 6 0 0 1-4.6-2.2 L3.6 15 a1.5 1.5 0 0 1 2.4-1.8 L9 16"/>',
 "xcircle": '<circle cx="12" cy="12" r="10"/><path d="M15 9 L9 15 M9 9 L15 15"/>',
 "check": '<circle cx="12" cy="12" r="10"/><path d="M7.5 12.5 L10.5 15.5 L16.5 9"/>',
 "calendar": '<rect x="3" y="4" width="18" height="18" rx="2"/><path d="M16 2 V6 M8 2 V6 M3 10 H21"/>',
 "cake": '<path d="M4 21 V13 a2 2 0 0 1 2-2 H18 a2 2 0 0 1 2 2 V21 M2 21 H22"/><path d="M4 16 c2 1.5 4 1.5 6 0 s4-1.5 6 0 4 1.5 4 0 M12 11 V7"/><path d="M12 3.5 c1 1 1 2 0 2.6 c-1-.6-1-1.6 0-2.6"/>',
 "brain": '<path d="M12 5 a3 3 0 1 0-6 .1 a4 4 0 0 0-2.5 5.8 a4 4 0 0 0 .6 6.6 A4 4 0 1 0 12 18 Z"/><path d="M12 5 a3 3 0 1 1 6 .1 a4 4 0 0 1 2.5 5.8 a4 4 0 0 1-.6 6.6 A4 4 0 1 1 12 18 Z"/><path d="M12 5 V18"/>',
 "plane": '<path d="M17.8 19.2 L16 11 l3.5-3.5 C21 6 21.5 4 21 3 c-1-.5-3 0-4.5 1.5 L13 8 L4.8 6.2 c-.5-.1-.9.1-1.1.5 l-.3.5 c-.2.5-.1 1 .3 1.3 L9 12 l-2 3 H4 l-1 1 3 2 2 3 1-1 v-3 l3-2 3.5 5.3 c.3.4.8.5 1.3.3 l.5-.2 c.4-.3.6-.7.5-1.2 Z"/>',
 "car": '<path d="M5 17 H3 V12 L5.5 7 H18.5 L21 12 V17 H19 M9 17 H15 M3 12 H21"/><circle cx="7" cy="17" r="2"/><circle cx="17" cy="17" r="2"/>',
 "warning": '<path d="M10.3 3.9 L1.8 18 a2 2 0 0 0 1.7 3 H20.5 a2 2 0 0 0 1.7-3 L13.7 3.9 a2 2 0 0 0-3.4 0 Z"/><path d="M12 9 V13 M12 17 h.01"/>',
 "question": '<circle cx="12" cy="12" r="10"/><path d="M9.1 9 a3 3 0 0 1 5.8 1 c0 2-3 3-3 3 M12 17 h.01"/>',
 "crown": '<path d="M2 18 L4 7 L9 12 L12 4 L15 12 L20 7 L22 18 Z M2 21 H22"/>',
 "video": '<rect x="2" y="6" width="14" height="12" rx="2"/><path d="M16 10 L22 7 V17 L16 14"/>',
}


def icon_svg(name, size, color, sw=1.6, glow=None):
    body = ICONS[name].replace("<path ", '<path pathLength="1" ').replace("<circle ", '<circle pathLength="1" ').replace("<rect ", '<rect pathLength="1" ')
    flt = f"filter:drop-shadow(0 0 10px {glow}) drop-shadow(0 0 26px {glow});" if glow else "filter:drop-shadow(0 6px 18px rgba(0,0,0,.45));"
    return (f'<svg viewBox="0 0 24 24" width="{size}" height="{size}" fill="none" stroke="{color}" stroke-width="{sw}" '
            f'stroke-linecap="round" stroke-linejoin="round" style="{flt}overflow:visible">{body}</svg>')


# the user's favourite text-appearance sound (b10 refs: soft round «chat message» bubble pop); variants keep it alive
POPS = ["03_pop/es-pops-wobble-bloop-pops.wav", "03_pop/es-pops-wobble-bloop-pops.wav@1.06", "03_pop/pops1.wav@0.9",
        "03_pop/es-pops-wobble-bloop-pops.wav@0.94", "03_pop/pops6.wav@0.8"]

STYLES = {
 "glow": dict(fonts=["oswald", "golos", "playfair-i"], cap_top=1300, maxc=14, css="""
.cap .in{display:inline-block;font:600 66px/1.08 "Oswald KZ";text-transform:uppercase;color:#FFE2B0;letter-spacing:.01em;
  text-shadow:0 0 10px rgba(255,150,40,.9),0 0 28px rgba(255,120,20,.55),0 3px 3px rgba(0,0,0,.45)}
.cap .a{color:#fff}
.card{background:radial-gradient(ellipse at 50% 45%,#3a2410 0%,#140c06 55%,#070504 100%)}
.card .grid{position:absolute;inset:0;opacity:.18;background-image:linear-gradient(rgba(255,190,110,.5) 1px,transparent 1px),linear-gradient(90deg,rgba(255,190,110,.5) 1px,transparent 1px);background-size:90px 90px}
.card .t{font:700 230px/1 "Oswald KZ";color:#FFE2B0;text-shadow:0 0 18px rgba(255,160,50,.9),0 0 70px rgba(255,120,20,.6)}
.card .s{font:600 54px/1.1 "Oswald KZ";text-transform:uppercase;color:#fff;letter-spacing:.08em;opacity:.9}
.lbl{font:600 46px/1 "Oswald KZ";text-transform:uppercase;color:#FFE2B0;letter-spacing:.04em;text-shadow:0 0 14px rgba(255,150,40,.9),0 2px 4px rgba(0,0,0,.6)}
""", inn='(k) => [{ opacity: 0, y: 14, scale: 0.88 }, { opacity: 1, y: 0, scale: 1, duration: 0.18, ease: "back.out(2)" }]',
     icon=dict(color="#FFE7C2", glow="rgba(255,150,40,.95)", sw=1.5)),
 "type": dict(fonts=["oswald", "golos", "playfair-i"], cap_top=1420, maxc=16, css="""
.cap .in{display:inline-block;font:500 48px/1.1 "Oswald KZ";text-transform:uppercase;color:#fff;letter-spacing:.03em;
  text-shadow:0 2px 2px rgba(0,0,0,.7),0 0 18px rgba(0,0,0,.45)}
.cap .a{color:#FF3B3B}
.big{position:absolute;left:0;right:0;text-align:center;opacity:0;white-space:nowrap}
.big .w{display:inline-block;font:700 190px/.9 "Oswald KZ";color:#fff;text-transform:uppercase;letter-spacing:-.01em;text-shadow:0 12px 40px rgba(0,0,0,.35)}
.big .r{display:inline-block;font:italic 600 118px/1 "Playfair KZ";margin-top:-6px;color:#E3252B;text-shadow:0 6px 24px rgba(0,0,0,.25)}
.card{background:#050505}
.card .ring{position:absolute;left:140px;top:560px;width:800px;height:800px;border-radius:50%;background:radial-gradient(circle,#ff2a2a 0%,#d4141b 55%,#7a0a0e 72%,rgba(0,0,0,0) 73%);
  box-shadow:0 0 160px 40px rgba(220,20,27,.45)}
.card .t{font:700 190px/1 "Oswald KZ";color:#fff;letter-spacing:.01em;text-shadow:0 0 30px rgba(255,255,255,.55)}
.card .s{font:500 60px/1 "Oswald KZ";text-transform:uppercase;color:#fff;letter-spacing:.06em}
.box{position:absolute;left:470px;width:470px;height:124px;border-radius:22px;display:flex;align-items:center;justify-content:center;
  font:700 64px/1 "Oswald KZ";color:#111;text-transform:uppercase;opacity:0;box-shadow:0 20px 50px rgba(0,0,0,.25)}
""", inn='(k) => [{ opacity: 0, y: 8 }, { opacity: 1, y: 0, duration: 0.12, ease: "power2.out" }]',
     icon=dict(color="#fff", glow=None, sw=1.7)),
 "pro": dict(fonts=["golos", "oswald", "playfair-i"], cap_top=1330, maxc=18, css="""
.cap .in{display:inline-block;font:600 58px/1.12 "Golos KZ";color:#fff;letter-spacing:-.015em;text-shadow:0 2px 3px rgba(0,0,0,.55),0 0 18px rgba(0,0,0,.5),0 6px 22px rgba(0,0,0,.35)}
.cap .a{font:italic 600 1.14em/1 "Playfair KZ";color:#F2D08F;letter-spacing:0;text-shadow:0 2px 4px rgba(0,0,0,.7),0 0 18px rgba(0,0,0,.6),0 6px 22px rgba(0,0,0,.45)}
.big{position:absolute;left:0;right:0;text-align:center;opacity:0;white-space:nowrap}
.big .w,.bh .w{display:inline-block;font:700 170px/.92 "Oswald KZ";color:#F4EFE6;letter-spacing:.005em;text-shadow:0 10px 40px rgba(0,0,0,.25)}
.big .r,.bh .r{display:inline-block;font:italic 600 96px/1 "Playfair KZ";color:#F2D08F;text-shadow:0 2px 4px rgba(0,0,0,.6),0 6px 24px rgba(0,0,0,.45)}
.list .ln{font:600 60px/1.25 "Golos KZ";color:#fff;text-shadow:0 2px 3px rgba(0,0,0,.5),0 8px 26px rgba(0,0,0,.4);opacity:0}
.list .ln b{display:inline-block;width:64px;font:700 56px "Golos KZ";color:#F2D08F}
""", inn='(k) => [{ opacity: 0, y: 12 }, { opacity: 1, y: 0, duration: 0.22, ease: "power2.out" }]',
     icon=dict(color="#fff", glow=None, sw=1.6)),
 "pop": dict(fonts=["golos", "oswald", "playfair-i"], cap_top=1180, maxc=14, css="""
.cap .in{display:inline-block;font:700 56px/1.05 "Golos KZ";color:#fff;letter-spacing:-.02em;text-shadow:0 3px 4px rgba(0,0,0,.45),0 0 22px rgba(0,0,0,.35)}
.cap .a{display:block;font:700 128px/0.95 "Oswald KZ";letter-spacing:.005em;text-transform:uppercase;margin-top:4px;text-shadow:none;
  background:linear-gradient(180deg,#FFE9A8 0%,#FFC24A 45%,#FF8A1F 100%);-webkit-background-clip:text;background-clip:text;color:transparent;
  filter:drop-shadow(0 4px 0 rgba(120,50,0,.55)) drop-shadow(0 10px 22px rgba(0,0,0,.45))}
.big{position:absolute;left:0;right:0;text-align:center;opacity:0;white-space:nowrap}
.big .w,.bh .w{display:inline-block;font:700 190px/.92 "Oswald KZ";letter-spacing:.01em;text-transform:uppercase;
  background:linear-gradient(180deg,#FFF3C9 0%,#FFC24A 50%,#F07A12 100%);-webkit-background-clip:text;background-clip:text;color:transparent;
  filter:drop-shadow(0 5px 0 rgba(120,50,0,.6)) drop-shadow(0 14px 30px rgba(0,0,0,.45))}
.big .r,.bh .r{display:inline-block;font:italic 600 84px/1 "Playfair KZ";color:#fff;text-shadow:0 3px 14px rgba(0,0,0,.6)}
.title{position:absolute;left:0;right:0;text-align:center;white-space:nowrap}
.title i{display:inline-block;font-style:normal;font:700 210px/.9 "Oswald KZ";text-transform:uppercase;opacity:0;
  background:linear-gradient(180deg,#FFF3C9 0%,#FFC24A 50%,#F07A12 100%);-webkit-background-clip:text;background-clip:text;color:transparent;
  filter:drop-shadow(0 6px 0 rgba(120,50,0,.6)) drop-shadow(0 16px 34px rgba(0,0,0,.5))}
.title small{display:block;font:italic 600 80px/1 "Playfair KZ";color:#fff;opacity:0;margin-top:-6px;text-shadow:0 3px 14px rgba(0,0,0,.6)}
.emo{position:absolute;left:0;right:0;display:flex;justify-content:center;opacity:0}
.emo img{width:170px;height:170px;filter:drop-shadow(0 14px 24px rgba(0,0,0,.45))}
.list .ln{font:700 58px/1.25 "Golos KZ";color:#fff;text-shadow:0 2px 3px rgba(0,0,0,.5),0 8px 26px rgba(0,0,0,.4);opacity:0}
.list .ln b{display:inline-block;width:70px;font:700 56px "Golos KZ";color:#FFC24A}
.list .ln b.ok{color:#5BE38A}
""", inn='(k) => [{ opacity: 0, scale: 0.6, y: 18 }, { opacity: 1, scale: 1, y: 0, duration: 0.24, ease: "back.out(2.4)" }]',
     icon=dict(color="#fff", glow=None, sw=1.6)),
 "cards": dict(fonts=["golos", "oswald", "playfair-i"], cap_top=1260, maxc=18, css="""
.cap .in{display:inline-block;font:500 56px/1.12 "Golos KZ";color:#fff;letter-spacing:-.01em;text-shadow:0 2px 3px rgba(0,0,0,.55),0 8px 26px rgba(0,0,0,.45)}
.cap .a{font:italic 600 1.2em/1 "Playfair KZ";color:#FF3D3D;text-shadow:0 2px 4px rgba(0,0,0,.6)}
.card{background:#fff}
.card.blue{background:radial-gradient(ellipse at 30% 20%,#ffffff 0%,#dbe9ff 35%,#8fb6f5 75%,#5a8fe6 100%)}
.card.red{background:radial-gradient(ellipse at 50% 40%,#ffffff 0%,#ffe1e1 40%,#ff8f8f 85%)}
.card.gold{background:radial-gradient(ellipse at 50% 40%,#fffaf0 0%,#f6e3b8 50%,#d9b56e 100%)}
.card .t{font:600 124px/1.05 "Golos KZ";color:#111;letter-spacing:-.03em}
.card .s{font:italic 600 84px/1 "Playfair KZ";color:#E3252B}
.panel{position:absolute;left:90px;right:150px;top:1000px;background:rgba(255,255,255,.94);border-radius:36px;padding:34px 40px;opacity:0;
  box-shadow:0 30px 80px rgba(0,0,0,.25)}
.row{display:flex;align-items:center;gap:24px;font:600 56px/1.15 "Golos KZ";color:#111;opacity:0;padding:12px 0}
.big{position:absolute;left:0;right:0;text-align:center;opacity:0;white-space:nowrap}
.big .w,.bh .w{display:inline-block;font:700 168px/.92 "Oswald KZ";color:#fff;letter-spacing:.005em;text-shadow:0 10px 40px rgba(0,0,0,.2)}
.big .r,.bh .r{display:inline-block;font:italic 600 96px/1 "Playfair KZ";color:#E3252B}
.list .ln{font:500 60px/1.25 "Golos KZ";color:#fff;text-shadow:0 2px 3px rgba(0,0,0,.55),0 8px 26px rgba(0,0,0,.4);opacity:0}
.list .ln b{display:inline-block;width:64px;font:700 56px "Golos KZ";color:#FF4A4A}
.list .ln b.ok{color:#5BE38A}
""", inn='(k) => [{ opacity: 0, y: 12 }, { opacity: 1, y: 0, duration: 0.2, ease: "power2.out" }]',
     icon=dict(color="#111", glow=None, sw=1.6)),
}


def build(HERE, style, TEXT_ARGS, moments, cta, framing=None, hold=1.8, cta_style=None, cap_top=None):
    """moments: list of dicts, each with t (edit s), type, and sfx=[(file under sfx_user/, dB, opt len)].
    cta: dict(t, theme args...)."""
    S = STYLES[style]
    P, B = os.path.join(HERE, "hf"), os.path.join(HERE, "build")
    font_css = lib5.setup(P, B, S["fonts"])
    pieces = json.load(open(os.path.join(B, "map.json")))
    EDIT = round(pieces[-1]["t1"], 3); DUR = round(EDIT + hold, 3)
    TEXT_ARGS = dict(TEXT_ARGS)
    if TEXT_ARGS.get("asr"):
        lib5.ASR = TEXT_ARGS.pop("asr")
    text = TEXT_ARGS.pop("text", None) or lib6.auto_text(B, maxc=S["maxc"], **TEXT_ARGS)
    caps, W = lib5.captions(B, text)
    # a chunk shorter than its own entrance (0.2 s) would end before it finished appearing and stay on screen: merge it
    merged = []
    for c in caps:
        if merged and c["e"] - c["s"] < 0.3 and c["s"] - merged[-1]["e"] < 0.05 and len(merged[-1]["text"]) + len(c["text"]) <= S["maxc"] + 6:
            merged[-1]["text"] += " " + c["text"]; merged[-1]["e"] = c["e"]
        else:
            merged.append(dict(c))
    caps = merged
    for c in caps:
        assert c["e"] - c["s"] >= 0.25 or c is caps[-1], f"caption too short: {c}"
    html, js, sfx = [], [], []
    hide = []  # caption-hiding windows (cards)
    cam_extra = []  # elements living inside #cam (behind-subject type and cutouts)
    ic = S["icon"]

    for k, m in enumerate(moments):
        t = float(m["t"]); u = float(m.get("until", t + 1.6)); mid = f"m{k}"; ty = m["type"]
        for s in m.get("sfx", []):
            sfx.append(dict(t=round(t + (s[3] if len(s) > 3 else 0), 3), file=s[0], db=s[1], len=s[2] if len(s) > 2 else None, note=f"{ty} {m.get('text', m.get('name', ''))}"))
        if ty == "icon":
            x, y, sz = m.get("x", 760), m.get("y", 760), m.get("size", 190)
            lbl = f'<div class="lbl" style="margin-top:18px">{m["label"]}</div>' if m.get("label") else ""
            html.append(f'<div id="{mid}" style="position:absolute;left:{x - 260}px;width:520px;top:{y - sz // 2}px;display:flex;flex-direction:column;align-items:center;opacity:0">'
                        f'{icon_svg(m["name"], sz, m.get("color", ic["color"]), ic["sw"], ic["glow"])}{lbl}</div>')
            js.append(f'tl.set("#{mid}", {{ opacity: 1 }}, {t});'
                      f'tl.fromTo("#{mid} svg *", {{ strokeDasharray: 1, strokeDashoffset: 1 }}, {{ strokeDashoffset: 0, duration: 0.5, ease: "power2.out", stagger: 0.06, immediateRender: false }}, {t});'
                      f'tl.fromTo("#{mid}", {{ scale: 0.6, y: 20 }}, {{ scale: 1, y: 0, duration: 0.45, ease: "back.out(1.8)", immediateRender: false }}, {t});'
                      f'tl.to("#{mid}", {{ y: -8, duration: {max(u - t - 0.7, 0.3):.2f}, ease: "sine.inOut" }}, {t + 0.45});'
                      f'tl.to("#{mid}", {{ opacity: 0, scale: 0.85, filter: "blur(8px)", duration: 0.22, ease: "power2.in" }}, {u - 0.22});')
            if m.get("label"):
                js.append(f'tl.fromTo("#{mid} .lbl", {{ opacity: 0, y: 10 }}, {{ opacity: 1, y: 0, duration: 0.25, immediateRender: false }}, {t + 0.2});')
        elif ty == "big":  # one or two lines of huge type; parts: [(text, cls 'w'|'r', at)]
            y = m.get("y", 200); parts = m["parts"]
            spans = "".join(f'<div style="overflow:visible"><span class="{c}" id="{mid}_{i}" style="{("font-size:%dpx;" % p[1]) if len(p) > 1 else ""}opacity:0">{tx}</span></div>' for i, (tx, c, *p) in enumerate((q[0], q[1], *q[2:]) for q in parts))
            html.append(f'<div class="big" id="{mid}" style="top:{y}px">{spans}</div>')
            js.append(f'tl.set("#{mid}", {{ opacity: 1 }}, {t});')
            for i, q in enumerate(parts):
                at_ = float(q[2]) if len(q) > 2 else t
                if q[1] == "w":
                    js.append(f'tl.fromTo("#{mid}_{i}", {{ opacity: 0, scale: 1.35, filter: "blur(14px)" }}, {{ opacity: 1, scale: 1, filter: "blur(0px)", duration: 0.28, ease: "expo.out", immediateRender: false }}, {at_});')
                else:
                    js.append(f'tl.fromTo("#{mid}_{i}", {{ opacity: 0, x: -40, clipPath: "inset(0 100% 0 0)" }}, {{ opacity: 1, x: 0, clipPath: "inset(0 0% 0 0)", duration: 0.45, ease: "power3.out", immediateRender: false }}, {at_});')
            if m.get("strike"):
                html[-1] = html[-1].replace(f'id="{mid}_0" style="', f'id="{mid}_0" style="position:relative;', 1).replace('</span>', f'<i id="{mid}_k" style="position:absolute;left:-4%;width:108%;top:46%;height:20px;border-radius:10px;background:#E3252B;transform:scaleX(0);transform-origin:0 50%"></i></span>', 1)
                js.append(f'tl.to("#{mid}_k", {{ scaleX: 1, duration: 0.28, ease: "power3.inOut" }}, {float(m["strike"])});')
            js.append(f'tl.to("#{mid}", {{ opacity: 0, y: -20, filter: "blur(10px)", duration: 0.2, ease: "power2.in" }}, {u - 0.2});')
        elif ty == "card":  # full-screen interrupt card; captions hidden while it is up
            theme = m.get("theme", ""); hide.append((t, u))
            inner = ""
            if style == "glow":
                inner = '<div class="grid"></div>'
            if style == "type" and m.get("ring", True):
                inner = '<div class="ring"></div>'
            icon = icon_svg(m["icon"], m.get("icon_size", 200), m.get("icon_color", ic["color"]), ic["sw"], ic["glow"]) if m.get("icon") else ""
            ty_ = m.get("ty", 760)
            html.append(f'<div class="card {theme}" id="{mid}" style="position:absolute;inset:0;opacity:0">{inner}'
                        f'<div id="{mid}_i" style="position:absolute;left:0;right:0;top:{ty_ - 300}px;display:flex;justify-content:center">{icon}</div>'
                        f'<div class="t" id="{mid}_t" style="position:absolute;left:60px;right:60px;top:{ty_}px;text-align:center">{m.get("text", "")}</div>'
                        f'<div class="s" id="{mid}_s" style="position:absolute;left:60px;right:60px;top:{ty_ + m.get("sub_dy", 250)}px;text-align:center">{m.get("sub", "")}</div></div>')
            js.append(f'tl.fromTo("#{mid}", {{ opacity: 0, scale: 1.08 }}, {{ opacity: 1, scale: 1, duration: 0.18, ease: "power2.out", immediateRender: false }}, {t});'
                      f'tl.fromTo("#{mid}_t", {{ opacity: 0, y: 40, filter: "blur(12px)" }}, {{ opacity: 1, y: 0, filter: "blur(0px)", duration: 0.32, ease: "expo.out", immediateRender: false }}, {t + 0.06});'
                      f'tl.fromTo("#{mid}_s", {{ opacity: 0, y: 16 }}, {{ opacity: 1, y: 0, duration: 0.3, immediateRender: false }}, {float(m.get("sub_at", t + 0.25))});'
                      f'tl.to("#{mid}_t", {{ scale: 1.05, duration: {max(u - t - 0.3, 0.2):.2f}, ease: "none" }}, {t + 0.3});'
                      f'tl.to("#{mid}", {{ opacity: 0, scale: 0.96, duration: 0.16, ease: "power2.in" }}, {u - 0.16});')
            if icon:
                js.append(f'tl.fromTo("#{mid}_i svg *", {{ strokeDasharray: 1, strokeDashoffset: 1 }}, {{ strokeDashoffset: 0, duration: 0.5, stagger: 0.05, ease: "power2.out", immediateRender: false }}, {t + 0.05});')
            if style == "type" and m.get("ring", True):
                js.append(f'tl.fromTo("#{mid} .ring", {{ scale: 0.2, opacity: 0 }}, {{ scale: 1, opacity: 1, duration: 0.4, ease: "expo.out", immediateRender: false }}, {t});')
            if m.get("count"):
                a, b2 = m["count"]
                for i, v in enumerate(range(a, b2 + 1)):
                    js.append(f'tl.set("#{mid}_t", {{ textContent: "{v}{m.get("suffix", "")}" }}, {t + 0.1 + i * 0.12:.3f});')
        elif ty == "stack":
            for i, (at_, tx, col) in enumerate(m["items"]):
                bid = f"{mid}_{i}"
                if m.get("grid"):
                    pos = f"top:{m.get('y', 60) + (i // 2) * 132}px;left:{70 + (i % 2) * 470}px;width:440px;font-size:58px;height:116px"
                else:
                    pos = f"top:{m.get('y', 230) + i * 142}px"
                html.append(f'<div class="box" id="{bid}" style="{pos};background:{col}">{tx}</div>')
                js.append(f'tl.fromTo("#{bid}", {{ opacity: 0, x: {-140 if i % 2 else 140}, rotate: {-4 if i % 2 else 4} }}, {{ opacity: 0.93, x: 0, rotate: 0, duration: 0.34, ease: "back.out(1.6)", immediateRender: false }}, {at_});')
            js.append(f'tl.to("#{mid}_0, ' + ", ".join(f"#{mid}_{i}" for i in range(1, len(m["items"]))) + f'", {{ opacity: 0, y: -30, stagger: 0.04, duration: 0.2 }}, {u - 0.3});')
        elif ty == "checks":
            hide.append((t, u))
            rows = "".join(f'<div class="row" id="{mid}_{i}">{icon_svg("check" if ok else "xcircle", 72, "#16a34a" if ok else "#E3252B", 2.0)}<span>{tx}</span></div>' for i, (_, tx, ok) in enumerate(m["rows"]))
            html.append(f'<div class="panel" id="{mid}">{rows}</div>')
            js.append(f'tl.fromTo("#{mid}", {{ opacity: 0, y: -40, scale: 0.95 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.35, ease: "back.out(1.4)", immediateRender: false }}, {t});')
            for i, (at_, _, _) in enumerate(m["rows"]):
                js.append(f'tl.fromTo("#{mid}_{i}", {{ opacity: 0, x: -30 }}, {{ opacity: 1, x: 0, duration: 0.28, ease: "power3.out", immediateRender: false }}, {at_});'
                          f'tl.fromTo("#{mid}_{i} svg *", {{ strokeDasharray: 1, strokeDashoffset: 1 }}, {{ strokeDashoffset: 0, duration: 0.4, immediateRender: false }}, {at_});')
            js.append(f'tl.to("#{mid}", {{ opacity: 0, y: -30, duration: 0.22 }}, {u - 0.22});')
        elif ty == "trans":  # cut transition
            kind = m["kind"]
            if kind == "leak":
                html.append(f'<div id="{mid}" style="position:absolute;inset:0;opacity:0;mix-blend-mode:screen;background:radial-gradient(ellipse at 20% 30%,rgba(255,120,170,.95),rgba(255,160,80,.6) 35%,rgba(80,140,255,.5) 70%,rgba(0,0,0,0) 100%)"></div>')
                js.append(f'tl.fromTo("#{mid}", {{ opacity: 0, x: -200 }}, {{ opacity: 1, x: 0, duration: 0.18, ease: "power2.in", immediateRender: false }}, {t - 0.18});'
                          f'tl.to("#{mid}", {{ opacity: 0, x: 200, duration: 0.4, ease: "power2.out" }}, {t});'
                          f'tl.fromTo("#cam", {{ filter: "blur(0px) brightness(1)" }}, {{ filter: "blur(8px) brightness(1.4)", duration: 0.16, immediateRender: false }}, {t - 0.16});'
                          f'tl.to("#cam", {{ filter: "blur(0px) brightness(1)", duration: 0.3 }}, {t});')
            elif kind == "whip":
                js.append(f'tl.fromTo("#cwrap", {{ x: 0, filter: "blur(0px)" }}, {{ x: -150, scale: 1.3, filter: "blur(16px)", duration: 0.12, ease: "power3.in", immediateRender: false }}, {t - 0.12});'
                          f'tl.fromTo("#cwrap", {{ x: 150, scale: 1.3, filter: "blur(16px)" }}, {{ x: 0, scale: 1, filter: "blur(0px)", duration: 0.2, ease: "power3.out", immediateRender: false }}, {t});')
            elif kind == "zoom":  # zoom-blur through the cut, like an AE transform + motion blur
                js.append(f'tl.fromTo("#cwrap", {{ scale: 1, filter: "blur(0px)" }}, {{ scale: 1.12, filter: "blur(10px)", duration: 0.14, ease: "power2.in", immediateRender: false }}, {t - 0.14});'
                          f'tl.fromTo("#cwrap", {{ scale: 1.12, filter: "blur(10px)" }}, {{ scale: 1, filter: "blur(0px)", duration: 0.32, ease: "expo.out", immediateRender: false }}, {t});')
            elif kind == "white":
                html.append(f'<div id="{mid}" style="position:absolute;inset:0;opacity:0;background:#fff"></div>')
                js.append(f'tl.fromTo("#{mid}", {{ opacity: 0 }}, {{ opacity: 0.92, duration: 0.14, ease: "power2.in", immediateRender: false }}, {t - 0.14});'
                          f'tl.to("#{mid}", {{ opacity: 0, duration: 0.32, ease: "power2.out" }}, {t});'
                          f'tl.fromTo("#cam", {{ filter: "blur(0px)" }}, {{ filter: "blur(10px)", duration: 0.14, immediateRender: false }}, {t - 0.14});'
                          f'tl.to("#cam", {{ filter: "blur(0px)", duration: 0.3 }}, {t});')
        elif ty == "behind":  # big type in the world, the speaker cut out in front of it (both inside #cam: they move together)
            y = m.get("y", 300); bid = f"{mid}b"
            lines = "".join(f'<div><span class="{c}" id="{bid}_{i}" style="position:relative;{("font-size:%dpx;" % sz) if sz else ""}">{tx}</span></div>' for i, (tx, c, sz) in enumerate([(q[0], q[1], q[2] if len(q) > 2 else None) for q in m["lines"]]))
            al = m.get("align", "center"); pad = f"padding-right:{m.get('pad', 50)}px;" if al == "right" else ""
            cam_extra.append(f'<div class="bh" id="{bid}" style="position:absolute;left:0;right:0;top:{y}px;text-align:{al};{pad}opacity:0;white-space:nowrap">{lines}</div>')
            seg = m["seg"]
            cam_extra.append(f'<video class="clip" src="assets/cut_{seg[0]}.webm" data-start="{seg[1]}" data-duration="{seg[2] - seg[1]:.3f}" data-track-index="{8 + len(cam_extra)}" muted '
                             f'style="position:absolute;left:0;top:0;width:1080px;height:1920px;object-fit:cover"></video>')
            js.append(f'tl.fromTo("#{bid}", {{ opacity: 0, y: 60, scale: 1.08 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.6, ease: "expo.out", immediateRender: false }}, {t});'
                      f'tl.to("#{bid}", {{ scale: 1.04, duration: {max(u - t - 0.8, 0.3):.2f}, ease: "none" }}, {t + 0.6});'
                      f'tl.to("#{bid}", {{ opacity: 0, y: -30, duration: 0.3, ease: "power2.in" }}, {u - 0.3});')
            if m.get("strike"):
                k = f'<i id="{bid}k" style="position:absolute;left:-4%;width:108%;top:46%;height:18px;border-radius:9px;background:{m.get("strike_color", "#E3252B")};transform:scaleX(0);transform-origin:0 50%"></i>'
                cam_extra[-2] = cam_extra[-2].replace('</span>', k + '</span>', 1)
                js.append(f'tl.to("#{bid}k", {{ scaleX: 1, duration: 0.32, ease: "power3.inOut" }}, {float(m["strike"])});')
        elif ty == "list":  # clean text list, no panel
            rows = "".join(f'<div class="ln" id="{mid}_{i}"><b class="{"ok" if ok is True else ""}">{ok if isinstance(ok, str) else ("✓" if ok else "✕")}</b>{tx}</div>' for i, (_, tx, ok) in enumerate(m["rows"]))
            html.append(f'<div class="list" id="{mid}" style="position:absolute;left:{m.get("x", 520)}px;top:{m.get("y", 300)}px">{rows}</div>')
            for i, (at_, _, _) in enumerate(m["rows"]):
                js.append(f'tl.fromTo("#{mid}_{i}", {{ opacity: 0, x: 40 }}, {{ opacity: 1, x: 0, duration: 0.35, ease: "power3.out", immediateRender: false }}, {at_});')
            js.append(f'tl.to("#{mid} .ln", {{ opacity: 0, x: -20, stagger: 0.05, duration: 0.22 }}, {u - 0.3});')
        elif ty == "emoji":  # a 3D icon pops under the caption (Fluent Emoji 3D, MIT)
            name = m["name"]; os.makedirs(os.path.join(P, "assets", "emoji"), exist_ok=True)
            src = os.path.join(lib5.ROOT, "assets", "emoji3d", name + ".png"); dst = os.path.join(P, "assets", "emoji", name + ".png")
            if not os.path.exists(dst):
                import shutil; shutil.copy(src, dst)
            html.append(f'<div class="emo" id="{mid}" style="top:{m.get("y", 1330)}px"><img src="assets/emoji/{name}.png" alt=""></div>')
            js.append(f'tl.set("#{mid}", {{ opacity: 1 }}, {t});'
                      f'tl.fromTo("#{mid} img", {{ scale: 0, rotate: -18 }}, {{ scale: 1, rotate: 0, duration: 0.42, ease: "back.out(2.6)", immediateRender: false }}, {t});'
                      f'tl.to("#{mid} img", {{ y: -10, rotate: 4, duration: {max(u - t - 0.6, 0.3):.2f}, ease: "sine.inOut" }}, {t + 0.42});'
                      f'tl.to("#{mid} img", {{ scale: 0, opacity: 0, duration: 0.2, ease: "back.in(2)" }}, {u - 0.2});')
            if not m.get("sfx") and m.get("pop", True):
                sfx.append(dict(t=round(t, 3), file=POPS[k % len(POPS)], db=m.get("pop_db", -9), len=None, note=f"emoji {name}"))
        elif ty == "title":  # letter-by-letter gold title (ref r3 «MUSTANG»)
            letters = "".join(f'<i>{ch if ch != " " else "&nbsp;"}</i>' for ch in m["text"])
            sm = f'<small>{m["sub"]}</small>' if m.get("sub") else ""
            html.append(f'<div class="title" id="{mid}" style="top:{m.get("y", 150)}px;{("font-size:%dpx" % m["size"]) if m.get("size") else ""}">{letters}{sm}</div>')
            js.append(f'tl.fromTo("#{mid} i", {{ opacity: 0, y: 60, scale: 1.4, filter: "blur(10px)" }}, {{ opacity: 1, y: 0, scale: 1, filter: "blur(0px)", duration: 0.35, ease: "expo.out", stagger: 0.06, immediateRender: false }}, {t});'
                      f'tl.fromTo("#{mid} small", {{ opacity: 0, y: 14 }}, {{ opacity: 1, y: 0, duration: 0.35, immediateRender: false }}, {t + 0.06 * len(m["text"]) + 0.1});'
                      f'tl.to("#{mid}", {{ scale: 1.04, duration: {max(u - t - 0.8, 0.3):.2f}, ease: "none" }}, {t + 0.6});'
                      f'tl.to("#{mid}", {{ opacity: 0, y: -20, filter: "blur(8px)", duration: 0.25 }}, {u - 0.25});')
        elif ty == "punch":
            sc = m.get("scale", 1.14)
            js.append(f'tl.fromTo("#cwrap", {{ scale: {sc + 0.06} }}, {{ scale: {sc}, duration: 0.3, ease: "expo.out", immediateRender: false }}, {t});'
                      f'tl.to("#cwrap", {{ scale: 1, duration: 0.4, ease: "power2.inOut" }}, {u});')

    # camera framing per piece: alternate wide / medium / close so cuts read as designed angle changes
    fr = framing or [(1.0, "50% 40%"), (1.16, "35% 32%"), (1.06, "45% 38%"), (1.24, "30% 30%")]
    c_at = float(cta["t"])
    for i, p in enumerate(pieces):
        if p["t0"] >= c_at:
            break
        sc, org = fr[i % len(fr)]; d = min(p["t1"], c_at) - p["t0"]
        js.insert(0, f'tl.set("#cam", {{ scale: {sc}, transformOrigin: "{org}" }}, {p["t0"]}); tl.to("#cam", {{ scale: {sc + 0.04}, duration: {max(d, 0.1):.2f}, ease: "sine.inOut" }}, {p["t0"]});')

    # captions: hidden under cards and after the CTA
    for a, b in hide:
        js.append(f'tl.set("#cl", {{ opacity: 0 }}, {a}); tl.set("#cl", {{ opacity: 1 }}, {b});')
    js.append(f'tl.to("#cl", {{ opacity: 0, duration: 0.15 }}, {c_at});')

    # CTA
    cs_ = cta_style or (style if style in CTA_CSS else "pro")
    ch, cj, cs = cta_block(cs_, cta, EDIT, DUR)
    html.append(ch); js.append(cj); sfx += cs

    css = "#g{z-index:5} #cl{z-index:6}\n" + S["css"] + f"\n.cap{{top:{cap_top or S['cap_top']}px}}\n.card .t,.card .s{{white-space:normal}}\n" + CTA_CSS[cs_]
    layers = f"""
  <div class="layer clip" id="g" data-start="0" data-duration="{DUR}" data-track-index="3">
{chr(10).join(html)}
  </div>
  <div class="layer clip" id="cl" data-start="0" data-duration="{DUR}" data-track-index="4">
{fit_accents(lib5.cap_html(caps), style)}
  </div>"""
    jsall = "\n".join(js) + "\n" + lib5.caps_js(caps, S["inn"])
    page = lib5.page(os.path.basename(HERE), DUR, EDIT, font_css, css, "\n".join(cam_extra), layers, jsall)
    page = page.replace('<div id="cam">', '<div id="cwrap" style="position:absolute;inset:0;overflow:hidden;transform-origin:540px 900px;z-index:2"><div id="cam">', 1)
    page = page.replace('\n  </div>\n\n  <div class="layer clip" id="g"', '\n  </div></div>\n\n  <div class="layer clip" id="g"', 1)
    open(os.path.join(P, "index.html"), "w", encoding="utf-8").write(page)
    open(os.path.join(P, "meta.json"), "w").write('{"name":"%s"}' % os.path.basename(HERE))
    os.makedirs(os.path.join(B, "sfx"), exist_ok=True)
    if style == "pop":  # every accent caption pops in with the soft bubble pop, unless another sound already owns that moment
        n = 0
        for c in caps:
            if "*" in c["text"] and c["s"] < c_at - 0.3 and all(abs(c["s"] - x["t"]) > 0.35 for x in sfx):
                sfx.append(dict(t=round(c["s"], 3), file=POPS[n % len(POPS)], db=-9, len=None, note=f"pop {c['text']}")); n += 1
    sfx.sort(key=lambda x: x["t"])
    json.dump(sfx, open(os.path.join(B, "sfx_cues7.json"), "w"), ensure_ascii=False, indent=1)
    files = [s["file"] for s in sfx]
    rep = {f for f in files if files.count(f) > 1}
    gaps = [round(b - a, 2) for a, b in zip([s["t"] for s in sfx], [s["t"] for s in sfx][1:])]
    json.dump({"dur": DUR, "cta": c_at, "caps": caps}, open(os.path.join(B, "timing.json"), "w"), ensure_ascii=False, indent=1)
    print("dur", DUR, "caps", len(caps), "moments", len(moments), "sfx", len(sfx), "repeated files", rep or "none", "max sfx gap", max(gaps) if gaps else 0)


def fit_accents(h, style):
    """pop style: the accent word is a 128 px line of its own; shrink long words so they keep a margin inside 1080 px."""
    if style != "pop":
        return h
    import re
    def f(m):
        n = len(m.group(1))
        return f'<span class="a" style="font-size:{min(128, int(128 * 8.0 / n))}px">{m.group(1)}</span>' if n > 8 else m.group(0)
    return re.sub(r'<span class="a">(.*?)</span>', f, h)


CTA_CSS = {
 "pro": """
#cta{position:absolute;inset:0;opacity:0;background:linear-gradient(180deg,rgba(10,9,8,.55) 0%,rgba(10,9,8,.25) 45%,rgba(10,9,8,.7) 100%)}
#cta .h{position:absolute;left:0;right:0;top:330px;text-align:center;font:600 46px "Golos KZ";letter-spacing:.14em;color:#fff;text-transform:uppercase}
#cta .b{position:absolute;left:0;right:0;top:390px;text-align:center;font:700 260px/1 "Oswald KZ";color:#F4EFE6;text-shadow:0 12px 50px rgba(0,0,0,.4)}
#cta .p{position:absolute;left:0;right:0;top:660px;text-align:center;font:italic 600 92px/1 "Playfair KZ";color:#F2D08F;text-shadow:0 4px 20px rgba(0,0,0,.5)}
#cta .st{position:absolute;left:150px;right:150px;display:flex;align-items:center;gap:24px;border-radius:999px;padding:22px 36px;
  font:600 48px "Golos KZ";color:#111;background:rgba(255,255,255,.92);opacity:0;box-shadow:0 20px 50px rgba(0,0,0,.25)}
#ctav{display:none}
""",
 "glow": """
#cta{position:absolute;inset:0;opacity:0;background:radial-gradient(ellipse at 50% 30%,#3a2410 0%,#140c06 55%,#070504 100%)}
#cta .grid{position:absolute;inset:0;opacity:.16;background-image:linear-gradient(rgba(255,190,110,.5) 1px,transparent 1px),linear-gradient(90deg,rgba(255,190,110,.5) 1px,transparent 1px);background-size:90px 90px}
#cta .h{position:absolute;left:0;right:0;top:400px;text-align:center;font:600 50px "Oswald KZ";letter-spacing:.16em;color:#fff;text-transform:uppercase}
#cta .b{position:absolute;left:0;right:0;top:450px;text-align:center;font:700 250px/1 "Oswald KZ";color:#FFE2B0;text-shadow:0 0 18px rgba(255,160,50,.9),0 0 80px rgba(255,120,20,.6)}
#cta .p{position:absolute;left:0;right:0;top:720px;text-align:center;font:italic 500 80px/1 "Playfair KZ";color:#FFC46B}
#cta .st{position:absolute;left:110px;right:110px;display:flex;align-items:center;gap:26px;border:2px solid rgba(255,190,110,.6);border-radius:30px;padding:22px 30px;
  font:600 50px "Oswald KZ";text-transform:uppercase;color:#FFE2B0;background:rgba(40,24,10,.6);opacity:0;text-shadow:0 0 12px rgba(255,150,40,.7)}
#ctav{position:absolute;left:330px;top:1520px;width:420px;height:300px;border-radius:30px;overflow:hidden;opacity:0;box-shadow:0 0 60px rgba(255,140,30,.35)}
""",
 "type": """
#cta{position:absolute;inset:0;opacity:0;background:#060606}
#cta .h{position:absolute;left:0;right:0;top:250px;text-align:center;font:italic 600 120px/1 "Playfair KZ";color:#E3252B}
#cta .b{position:absolute;left:0;right:0;top:370px;text-align:center;font:700 300px/.9 "Oswald KZ";color:#fff;letter-spacing:-.01em}
#cta .p{position:absolute;left:0;right:0;top:680px;text-align:center;font:500 60px/1 "Oswald KZ";letter-spacing:.2em;color:#fff;text-transform:uppercase}
#cta .st{position:absolute;left:130px;right:130px;height:150px;border-radius:24px;display:flex;align-items:center;justify-content:center;gap:24px;
  font:700 60px "Oswald KZ";text-transform:uppercase;color:#fff;background:#E3252B;opacity:0}
#cta .st.w{background:#fff;color:#111}
#ctav{position:absolute;left:315px;top:1200px;width:450px;height:450px;border-radius:50%;overflow:hidden;opacity:0;border:6px solid #E3252B}
""",
 "cards": """
#cta{position:absolute;inset:0;opacity:0;background:radial-gradient(ellipse at 50% 20%,#ffffff 0%,#eef4ff 50%,#c9dcfb 100%)}
#cta .h{position:absolute;left:0;right:0;top:230px;text-align:center;font:500 60px "Golos KZ";color:#333}
#cta .b{position:absolute;left:0;right:0;top:300px;text-align:center;font:700 210px/1 "Golos KZ";color:#111;letter-spacing:-.04em}
#cta .p{position:absolute;left:0;right:0;top:520px;text-align:center;font:italic 600 100px/1 "Playfair KZ";color:#E3252B}
#cta .st{position:absolute;left:110px;right:110px;display:flex;align-items:center;gap:26px;background:#fff;border-radius:30px;padding:24px 32px;
  font:600 52px "Golos KZ";color:#111;opacity:0;box-shadow:0 20px 50px rgba(30,60,120,.18)}
#ctav{position:absolute;left:250px;top:700px;width:580px;height:620px;border-radius:40px;overflow:hidden;opacity:0;box-shadow:0 30px 80px rgba(30,60,120,.3)}
""",
}


def cta_block(style, c, EDIT, DUR):
    t = float(c["t"]); ic = STYLES[style]["icon"]
    steps = c["steps"]
    sh = ""
    for i, s in enumerate(steps):
        top = c.get("steps_top", 1000) + i * c.get("steps_gap", 190)
        icon = icon_svg(s["icon"], 80, "#111" if style in ("cards", "pro") or (style == "type" and s.get("w")) else ic["color"] if style == "glow" else "#fff", 1.8, ic["glow"]) if s.get("icon") else ""
        sh += f'<div class="st{" w" if s.get("w") else ""}" id="cs{i}" style="top:{top}px">{icon}<span>{s["text"]}</span></div>'
    grid = '<div class="grid"></div>' if style == "glow" else ""
    ic_html = f'<div id="cti" style="position:absolute;left:0;right:0;top:{c.get("icon_top", 170)}px;display:flex;justify-content:center">{icon_svg(c["icon"], 190, ic["color"], ic["sw"], ic["glow"])}</div>' if c.get("icon") else ""
    html = f'<div id="cta">{grid}{ic_html}<div class="h">{c["label"]}</div><div class="b">{c["big"]}</div><div class="p">{c.get("script", "")}</div>{sh}</div>'
    # the speaker keeps talking in a small window (a second copy of the same clip, muted)
    html += f'<div id="ctav"><video class="clip" src="assets/edit.mp4" data-start="{t}" data-duration="{EDIT - t:.3f}" data-media-start="{t}" data-track-index="7" muted style="width:100%;height:100%;object-fit:cover;object-position:{c.get("vpos", "35% 30%")}"></video></div>'
    js = [f'tl.set("#cta", {{ opacity: 1 }}, {t});',
          (f'tl.fromTo("#cta", {{ clipPath: "circle(0% at 50% 50%)" }}, {{ clipPath: "circle(75% at 50% 50%)", duration: 0.5, ease: "expo.inOut", immediateRender: false }}, {t});' if style != "pro" else
           f'tl.fromTo("#cta", {{ opacity: 0 }}, {{ opacity: 1, duration: 0.5, immediateRender: false }}, {t});'),
          f'tl.fromTo("#cta .h", {{ opacity: 0, y: 20 }}, {{ opacity: 1, y: 0, duration: 0.3, immediateRender: false }}, {t + 0.3});',
          f'tl.fromTo("#cta .b", {{ opacity: 0, scale: 1.3, filter: "blur(14px)" }}, {{ opacity: 1, scale: 1, filter: "blur(0px)", duration: 0.45, ease: "expo.out", immediateRender: false }}, {t + 0.4});',
          f'tl.fromTo("#cta .p", {{ opacity: 0, x: -40 }}, {{ opacity: 1, x: 0, duration: 0.4, ease: "power3.out", immediateRender: false }}, {t + 0.7});',
          f'tl.fromTo("#ctav", {{ opacity: 0, scale: 0.7 }}, {{ opacity: 1, scale: 1, duration: 0.4, ease: "back.out(1.5)", immediateRender: false }}, {t + 0.5});',
          f'tl.fromTo("#cta .b", {{ scale: 1 }}, {{ scale: 1.05, duration: {DUR - t - 1:.2f}, ease: "sine.inOut", immediateRender: false }}, {t + 0.9});',
          'tl.set("#cwrap", { opacity: 0 }, ' + f'{t + 0.5});' if style != "pro" else
          f'tl.fromTo("#cwrap", {{ filter: "blur(0px) brightness(1)", scale: 1 }}, {{ filter: "blur(14px) brightness(0.8)", scale: 1.06, duration: 0.7, ease: "power2.inOut", immediateRender: false }}, {t});'
          f'tl.to("#cwrap", {{ opacity: 0, duration: 0.5 }}, {EDIT - 0.5:.3f});',
          f'tl.to("#ctav", {{ opacity: 0, scale: 0.9, duration: 0.25 }}, {EDIT - 0.25:.3f});']
    if c.get("icon"):
        js.append(f'tl.fromTo("#cti svg *", {{ strokeDasharray: 1, strokeDashoffset: 1 }}, {{ strokeDashoffset: 0, duration: 0.6, stagger: 0.05, immediateRender: false }}, {t + 0.2});')
    for i, s in enumerate(steps):
        js.append(f'tl.fromTo("#cs{i}", {{ opacity: 0, y: 40, scale: 0.9 }}, {{ opacity: 1, y: 0, scale: 1, duration: 0.35, ease: "back.out(1.6)", immediateRender: false }}, {float(s["t"])});')
        if s.get("icon"):
            js.append(f'tl.fromTo("#cs{i} svg *", {{ strokeDasharray: 1, strokeDashoffset: 1 }}, {{ strokeDashoffset: 0, duration: 0.4, immediateRender: false }}, {float(s["t"]) + 0.05});')
    sfx = [dict(t=round(t, 3), file=c["sfx_in"][0], db=c["sfx_in"][1], len=c["sfx_in"][2] if len(c["sfx_in"]) > 2 else None, note="CTA in")]
    for s in steps:
        sfx.append(dict(t=round(float(s["t"]), 3), file=s["sfx"][0], db=s["sfx"][1], len=s["sfx"][2] if len(s["sfx"]) > 2 else None, note="step " + s["text"]))
    for e in c.get("extra_sfx", []):
        sfx.append(dict(t=e[0], file=e[1], db=e[2], len=e[3] if len(e) > 3 else None, note="cta extra"))
    return html, "\n".join(js), sfx
