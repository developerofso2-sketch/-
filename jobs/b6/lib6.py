"""Batch 6 — «new car» series for the trader (7 reels). One authored look, per-video beats.
KB techniques: T0038 hook punch-in snap, T0001 typographic triad, T0019 blur-in word build, T0020 defocus transition,
T0016 footage shrinks into a card, T0013 stacked pills one by one, T0034/T0037 sound rules.
Config per job (build_comp.py): TEXT (captions, lib5 syntax), BEATS, CTA, DEFOCUS anchors."""
import json, os, sys
sys.path.insert(0, os.path.join(os.path.dirname(__file__), "..", "b5"))
import lib5
lib5.ASR = os.path.join(lib5.ROOT, "jobs", "b6asr")

IVORY, GOLD, INK, GREEN, RED = "#F4EFE6", "#F2D08F", "#17161A", "#3CC77E", "#E5484D"
PLANE = '<svg viewBox="0 0 24 24" width="{s}" height="{s}"><path d="M3.5 11.4l15.6-6.3c.8-.3 1.5.4 1.3 1.2l-2.7 12.6c-.2.9-1.2 1.2-1.9.7l-4.3-3.2-2.2 2.1c-.3.3-.8.1-.8-.3v-3l7-6.4-8.7 5.4-3.6-1.2c-.8-.3-.8-1.4.3-1.6z" fill="#fff"/></svg>'
CHECK = '<svg viewBox="0 0 24 24" width="{s}" height="{s}"><path d="M5 12.5l4.5 4.5L19 7" fill="none" stroke="{c}" stroke-width="3.4" stroke-linecap="round" stroke-linejoin="round"/></svg>'
WA = ('<svg viewBox="0 0 24 24" width="{s}" height="{s}"><path d="M12 3a9 9 0 0 0-7.7 13.6L3 21l4.6-1.2A9 9 0 1 0 12 3z" fill="none" stroke="#fff" stroke-width="1.8"/>'
      '<path d="M9 8.2c.3-.6.6-.6.9-.6h.6c.2 0 .4.1.5.4l.7 1.6c.1.2 0 .5-.1.7l-.5.6c-.1.1-.1.3 0 .5.6 1 1.4 1.8 2.4 2.4.2.1.4.1.5 0l.6-.6c.2-.2.4-.2.6-.1l1.6.7c.3.1.4.3.4.5v.6c0 .3 0 .6-.6.9-.6.3-1.7.5-3.6-.6-1.9-1.1-3.4-2.9-4-4.4-.5-1.4-.3-2.3 0-2.6z" fill="#fff"/></svg>')


def build(HERE, TEXT, BEATS, CTA, DEFOCUS=(), HOOK_PUNCH=True, END=None, HOLD=1.9):
    P, B = os.path.join(HERE, "hf"), os.path.join(HERE, "build")
    font_css = lib5.setup(P, B, ["golos", "oswald", "onest", "playfair-i"])
    pieces = json.load(open(os.path.join(B, "map.json")))
    EDIT = round(pieces[-1]["t1"], 3); DUR = round(EDIT + HOLD, 3)
    caps, W = lib5.captions(B, TEXT)

    def at(spec):
        if isinstance(spec, (int, float)):
            return float(spec)
        word, n = (spec if isinstance(spec, (list, tuple)) else (spec, 1))
        hits = [x for x in W if x["w"] == word]
        if len(hits) < n:
            raise SystemExit(f"anchor word not found: {word} #{n}")
        return hits[n - 1]["s"]

    def fs(c):
        n = len(c["text"].replace("*", "")); return min(70, int(900 / (max(n, 1) * 0.6)))

    css = f"""
#bg{{z-index:1}} #g{{z-index:5}} #cl{{z-index:6}} #en{{z-index:7}}
.cap{{top:1300px}}
.cap .in{{display:inline-block;font:600 66px/1.12 "Golos KZ";color:#fff;letter-spacing:-.02em;text-shadow:0 2px 3px rgba(0,0,0,.45),0 8px 28px rgba(0,0,0,.45)}}
.cap .a{{font:italic 500 1.16em/1 "Playfair KZ";color:{GOLD};letter-spacing:0;text-shadow:0 2px 4px rgba(0,0,0,.8),0 8px 30px rgba(0,0,0,.7)}}
.tri{{position:absolute;left:0;right:0;top:150px;text-align:center;opacity:0}}
.tri .s{{display:block;font:700 40px/1 "Golos KZ";color:#fff;letter-spacing:.08em;text-transform:uppercase;text-shadow:0 3px 16px rgba(0,0,0,.45)}}
.tri .b{{display:block;font:700 200px/0.92 "Oswald KZ";color:{IVORY};letter-spacing:-.012em;margin-top:8px;padding-bottom:.14em;white-space:nowrap;
  text-shadow:0 10px 40px rgba(0,0,0,.35)}}
.tri .p{{display:block;font:italic 500 82px/1 "Playfair KZ";color:{GOLD};margin:-34px 0 0 240px;text-shadow:0 2px 4px rgba(0,0,0,.85),0 6px 26px rgba(0,0,0,.75)}}
.pills{{position:absolute;left:0;right:0;top:130px;display:flex;flex-direction:column;align-items:center;gap:12px}}
.pill{{display:flex;align-items:center;gap:18px;background:rgba(23,22,26,.78);border:1px solid rgba(217,183,122,.45);border-radius:60px;padding:14px 32px 16px 16px;
  font:600 44px "Golos KZ";color:#fff;opacity:0;box-shadow:0 18px 50px rgba(0,0,0,.3);backdrop-filter:blur(6px)}}
.pill .ic{{width:60px;height:60px;border-radius:50%;background:{GOLD};display:flex;align-items:center;justify-content:center;flex:none}}
.pill.x .ic{{background:{RED}}}
.strike{{position:absolute;left:0;right:0;top:170px;text-align:center;opacity:0}}
.strike b{{position:relative;display:inline-block;font:700 190px/1 "Oswald KZ";color:{IVORY};text-shadow:0 10px 40px rgba(0,0,0,.35)}}
.strike i{{position:absolute;left:-4%;top:54%;width:108%;height:20px;border-radius:10px;background:{RED};transform-origin:0 50%;transform:scaleX(0)}}
.strike small{{display:block;font:italic 500 76px/1 "Playfair KZ";color:{GOLD};margin-top:-6px;opacity:0;text-shadow:0 2px 4px rgba(0,0,0,.85),0 6px 26px rgba(0,0,0,.75)}}
.chart{{position:absolute;left:120px;top:150px;width:840px;height:360px;opacity:0}}
.chart .lb{{position:absolute;font:700 40px "Golos KZ";padding:10px 22px 14px;border-radius:16px;color:#fff;opacity:0}}
#cta{{position:absolute;inset:0;opacity:0}}
#cta .h{{position:absolute;left:84px;top:150px;font:700 46px "Golos KZ";color:{INK};letter-spacing:.06em;text-transform:uppercase}}
#cta .t{{position:absolute;left:72px;top:205px;font:700 230px/1 "Oswald KZ";color:{INK};letter-spacing:-.015em}}
#cta .sp{{position:absolute;left:84px;top:470px;font:italic 500 78px/1 "Playfair KZ";color:#A47F3E}}
#cta .steps{{position:absolute;left:84px;right:84px;top:1450px;display:flex;flex-direction:column;gap:18px}}
#cta .st{{display:flex;align-items:center;gap:22px;background:{INK};color:#fff;border-radius:28px;padding:22px 30px 24px 22px;font:600 48px "Golos KZ";opacity:0}}
#cta .st .n{{width:64px;height:64px;border-radius:50%;background:{GOLD};color:{INK};display:flex;align-items:center;justify-content:center;font:700 38px "Onest KZ";flex:none}}
#ctabg{{position:absolute;inset:0;background:{IVORY};opacity:0}}
#end{{position:absolute;inset:0;background:{INK};opacity:0}}
#end .g{{position:absolute;inset:0;background:radial-gradient(ellipse at 50% 42%,rgba(217,183,122,.18),transparent 62%)}}
#end .s{{position:absolute;left:0;right:0;top:600px;text-align:center;font:700 44px "Golos KZ";color:#fff;opacity:.8;letter-spacing:.1em;text-transform:uppercase}}
#end .b{{position:absolute;left:0;right:0;top:660px;text-align:center;font:700 300px/1 "Oswald KZ";color:{IVORY};letter-spacing:-.015em}}
#end .p{{position:absolute;left:0;right:0;top:960px;text-align:center;font:italic 500 96px/1 "Playfair KZ";color:{GOLD}}}
#end .go{{position:absolute;left:50%;top:1150px;transform:translateX(-50%);background:{GOLD};color:{INK};border-radius:30px;padding:30px 70px 34px;
  font:700 54px "Onest KZ";white-space:nowrap;overflow:hidden}}
#end .go .sh{{position:absolute;top:-20%;bottom:-20%;width:120px;left:-160px;background:linear-gradient(90deg,transparent,rgba(255,255,255,.5),transparent);transform:skewX(-20deg)}}
"""
    html_beats, js_beats, ev = [], [], []
    for k, b in enumerate(BEATS):
        a, e = at(b["at"]), at(b["until"]) if "until" in b else None
        bid = f"bt{k}"
        if b["type"] == "triad":
            size = min(200, int(930 / (len(b["big"]) * 0.56)))
            html_beats.append(f'<div class="tri" id="{bid}"><span class="s">{b["label"]}</span><span class="b" style="font-size:{size}px">{b["big"]}</span>'
                              f'<span class="p">{b.get("script", "")}</span></div>')
            js_beats.append(f"""tl.set("#{bid}", {{ opacity: 1 }}, {a});
tl.fromTo("#{bid} .s", {{ opacity: 0, y: 12 }}, {{ opacity: 1, y: 0, duration: 0.24, ease: "power3.out", immediateRender: false }}, {a});
tl.fromTo("#{bid} .b", {{ clipPath: "inset(100% 0 0 0)", y: 46, filter: "blur(6px)" }}, {{ clipPath: "inset(0% 0 0 0)", y: 0, filter: "blur(0px)", duration: 0.42, ease: "expo.out", immediateRender: false }}, {a + 0.08});
tl.fromTo("#{bid} .p", {{ opacity: 0, x: -30, rotate: -4 }}, {{ opacity: 1, x: 0, rotate: 0, duration: 0.4, ease: "power3.out", immediateRender: false }}, {a + 0.32});
tl.to("#{bid} .b", {{ letterSpacing: "0.01em", duration: {max(0.5, (e or a + 2) - a - 0.6):.2f}, ease: "none" }}, {a + 0.5});
tl.to("#{bid}", {{ opacity: 0, y: -16, filter: "blur(6px)", duration: 0.22, ease: "power2.in" }}, {(e or a + 2.2) - 0.22});""")
            ev += [(a + 0.08, b.get("sfx", "whoosh_short"), 0.45, f"triad {b['big']}")]
        elif b["type"] == "pills":
            items = "".join(f'<div class="pill{" x" if it.get("x") else ""}" id="{bid}_{i}"><span class="ic">{CHECK.format(s=34, c="#fff") if not it.get("x") else "✕"}</span>{it["text"]}</div>'
                            for i, it in enumerate(b["items"]))
            html_beats.append(f'<div class="pills" id="{bid}">{items}</div>')
            for i, it in enumerate(b["items"]):
                t = at(it["at"])
                js_beats.append(f'tl.fromTo("#{bid}_{i}", {{ opacity: 0, x: -50, scale: 0.92 }}, {{ opacity: 1, x: 0, scale: 1, duration: 0.32, ease: "back.out(1.6)", immediateRender: false }}, {t});')
                ev.append((t, ["pop", "pop3", "pop4", "pop2"][i % 4], 0.55, f"pill {it['text']}"))
            js_beats.append(f'tl.to("#{bid} .pill", {{ opacity: 0, x: 40, filter: "blur(6px)", duration: 0.25, stagger: 0.05, ease: "power2.in" }}, {(e or a + 3) - 0.3});')
        elif b["type"] == "strike":
            html_beats.append(f'<div class="strike" id="{bid}"><b>{b["big"]}<i></i></b><small>{b.get("script", "")}</small></div>')
            s_at = at(b["strike_at"])
            js_beats.append(f"""tl.fromTo("#{bid}", {{ opacity: 0, y: 40 }}, {{ opacity: 1, y: 0, duration: 0.35, ease: "power3.out" }}, {a});
tl.to("#{bid} i", {{ scaleX: 1, duration: 0.3, ease: "power3.inOut" }}, {s_at});
tl.fromTo("#{bid} small", {{ opacity: 0, y: 10 }}, {{ opacity: 1, y: 0, duration: 0.3, immediateRender: false }}, {s_at + 0.2});
tl.to("#{bid}", {{ opacity: 0, y: -16, duration: 0.22 }}, {(e or a + 2.5) - 0.22});""")
            ev += [(a, "whoosh_short", 0.4, f"{b['big']} in"), (s_at, "slap", 0.55, f"{b['big']} struck")]
        elif b["type"] == "chart":
            up, dn = at(b["up_at"]), at(b["down_at"])
            html_beats.append(f"""<div class="chart" id="{bid}"><svg viewBox="0 0 840 360" width="840" height="360">
  <path id="{bid}u" d="M10 320 L120 280 L190 300 L290 200 L360 230 L470 90" fill="none" stroke="{GREEN}" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/>
  <path id="{bid}d" d="M470 90 L560 170 L620 140 L720 270 L830 330" fill="none" stroke="{RED}" stroke-width="14" stroke-linecap="round" stroke-linejoin="round"/></svg>
  <div class="lb" id="{bid}lu" style="left:380px;top:0;background:{GREEN}">▲ {b['up']}</div><div class="lb" id="{bid}ld" style="left:560px;top:300px;background:{RED}">▼ {b['down']}</div></div>""")
            js_beats.append(f"""tl.set("#{bid}u", {{ strokeDasharray: 700, strokeDashoffset: 700 }}, 0); tl.set("#{bid}d", {{ strokeDasharray: 500, strokeDashoffset: 500 }}, 0);
tl.fromTo("#{bid}", {{ opacity: 0 }}, {{ opacity: 1, duration: 0.2, immediateRender: false }}, {a});
tl.to("#{bid}u", {{ strokeDashoffset: 0, duration: 0.7, ease: "power2.inOut" }}, {up - 0.3});
tl.fromTo("#{bid}lu", {{ opacity: 0, y: 14 }}, {{ opacity: 1, y: 0, duration: 0.25, immediateRender: false }}, {up + 0.3});
tl.to("#{bid}d", {{ strokeDashoffset: 0, duration: 0.55, ease: "power2.inOut" }}, {dn - 0.2});
tl.fromTo("#{bid}ld", {{ opacity: 0, y: -14 }}, {{ opacity: 1, y: 0, duration: 0.25, immediateRender: false }}, {dn + 0.3});
tl.to("#{bid}", {{ opacity: 0, duration: 0.22 }}, {(e or dn + 1.5) - 0.22});""")
            ev += [(up - 0.3, "riser", 0.3, "line up", 0.7), (up + 0.3, "pop", 0.5, "▲"), (dn + 0.3, "pop4", 0.5, "▼")]

    # CTA: footage shrinks into a card on ivory, headline + numbered steps
    c_at, steps = at(CTA["at"]), CTA["steps"]
    steps_html = "".join(f'<div class="st" id="st{i}"><span class="n">{i + 1}</span>{s["text"]}</div>' for i, s in enumerate(steps))
    cta_html = f'<div id="cta"><div class="h">{CTA["label"]}</div><div class="t">{CTA["big"]}</div><div class="sp">{CTA.get("script", "")}</div><div class="steps">{steps_html}</div></div>'
    end = END or dict(s="бүгін кешкі", b="20:00", p="бірге сауда", go="Подробнее ↓")
    js_cta = f"""tl.fromTo("#ctabg", {{ opacity: 0 }}, {{ opacity: 1, duration: 0.3, immediateRender: false }}, {c_at});
tl.fromTo("#camwrap", {{ scale: 1, borderRadius: 0, y: 0 }}, {{ scale: 0.42, borderRadius: 54, y: 52, duration: 0.6, ease: "expo.inOut", immediateRender: false }}, {c_at});
tl.set("#camwrap", {{ boxShadow: "0 40px 90px rgba(0,0,0,.35)" }}, {c_at});
tl.set("#cta", {{ opacity: 1 }}, {c_at});
tl.fromTo("#cta .h", {{ opacity: 0, x: -40 }}, {{ opacity: 1, x: 0, duration: 0.4, ease: "power3.out", immediateRender: false }}, {c_at + 0.25});
tl.fromTo("#cta .t", {{ opacity: 0, x: -120 }}, {{ opacity: 1, x: 0, duration: 0.55, ease: "power3.out", immediateRender: false }}, {c_at + 0.3});
tl.fromTo("#cta .sp", {{ opacity: 0, x: -30, rotate: -4 }}, {{ opacity: 1, x: 0, rotate: 0, duration: 0.4, ease: "power3.out", immediateRender: false }}, {c_at + 0.55});
""" + "\n".join(f'tl.fromTo("#st{i}", {{ opacity: 0, y: 30 }}, {{ opacity: 1, y: 0, duration: 0.32, ease: "back.out(1.5)", immediateRender: false }}, {at(s["at"])});' for i, s in enumerate(steps))
    ev += [(c_at, "whoosh", 0.5, "footage shrinks into card", 0.45)] + [(at(s["at"]), ["tap", "t1", "t2", "t3"][i % 4], 0.6, f"step {i + 1}") for i, s in enumerate(steps)]
    card = EDIT - 0.25
    js_end = f"""tl.fromTo("#end", {{ opacity: 1, clipPath: "inset(100% 0 0 0)" }}, {{ clipPath: "inset(0% 0 0 0)", duration: 0.55, ease: "expo.inOut", immediateRender: false }}, {card});
tl.set("#end", {{ opacity: 0 }}, 0);
tl.from("#end .s", {{ opacity: 0, y: 12, duration: 0.3 }}, {card + 0.3});
tl.from("#end .b", {{ clipPath: "inset(100% 0 0 0)", y: 60, duration: 0.5, ease: "expo.out" }}, {card + 0.35});
tl.from("#end .p", {{ opacity: 0, x: -30, rotate: -4, duration: 0.4, ease: "power3.out" }}, {card + 0.6});
tl.from("#end .go", {{ opacity: 0, y: 30, duration: 0.4, ease: "power3.out" }}, {card + 0.75});
tl.fromTo("#end .b", {{ scale: 1 }}, {{ scale: 1.04, duration: {DUR - card - 0.9:.2f}, ease: "sine.inOut", immediateRender: false }}, {card + 0.9});
tl.fromTo("#end .go .sh", {{ x: 0 }}, {{ x: 900, duration: 0.9, ease: "power2.inOut", immediateRender: false }}, {card + 1.05});"""
    ev += [(card, "whoosh", 0.5, "end card", 0.45), (card + 1.05, "glass", 0.35, "button shine")]

    # camera: AE-style eased drift per piece, alternating scale on every cut (jump cuts read as intentional), hook snap
    cam = []
    for i, p in enumerate(pieces):
        if p["t0"] >= c_at:
            break
        s0 = 1.0 if i % 2 == 0 else 1.08; d = min(p["t1"], c_at) - p["t0"]
        cam.append(f'tl.set("#cam", {{ scale: {s0} }}, {p["t0"]}); tl.to("#cam", {{ scale: {s0 + 0.035}, duration: {max(d, 0.1):.2f}, ease: "sine.inOut" }}, {p["t0"]});')
    if HOOK_PUNCH:
        cam.append(f'tl.fromTo("#cam", {{ scale: 1.16 }}, {{ scale: 1.035, duration: 0.5, ease: "expo.out", immediateRender: false }}, 0);')
    for d in DEFOCUS:
        t = at(d)
        cam.append(f'tl.to("#cam", {{ filter: "blur(14px)", duration: 0.18, ease: "power2.in" }}, {t - 0.18}); tl.to("#cam", {{ filter: "blur(0px)", duration: 0.3, ease: "power2.out" }}, {t});')
        ev.append((t - 0.12, "whoosh", 0.45, "defocus transition", 0.35))
    ev.append((0.0, "subdrop", 0.5, "hook"))

    # rhythm pass (user, 2026-12-14): every graphic owns a sound, and no stretch before the CTA runs > ~5 s without an
    # event. 1) gold accent captions get a soft tick; 2) a gap still longer than 5 s gets a motivated snap-zoom on the
    # caption nearest its middle, with a short whoosh. Never closer than 1.6 s to another sound.
    def free(t, gap=1.6):
        return all(abs(t - e[0]) >= gap for e in ev)
    ticks = ["pop2", "tap", "pop3", "t1"]
    for k, c in enumerate(x for x in caps if "*" in x["text"] and x["s"] < c_at - 0.5):
        if free(c["s"]):
            ev.append((c["s"], ticks[k % 4], 0.38, f"accent {c['text']}"))
    for _ in range(12):
        ts = sorted([e[0] for e in ev if e[0] < c_at] + [c_at])
        gaps = [(b - a, a, b) for a, b in zip(ts, ts[1:]) if b - a > 5.0]
        if not gaps:
            break
        _, a, b = max(gaps); mid = (a + b) / 2
        cand = [c["s"] for c in caps if a + 1.6 <= c["s"] <= b - 1.6] or [mid]
        t = min(cand, key=lambda x: abs(x - mid))
        cam.append(f'tl.fromTo("#camwrap", {{ scale: 1.075 }}, {{ scale: 1.0, duration: 0.55, ease: "expo.out", immediateRender: false }}, {t:.3f});')
        ev.append((t - 0.06, "whoosh_short", 0.32, "snap zoom (rhythm)"))

    layers = f"""
  <div class="layer clip" id="bg" data-start="0" data-duration="{DUR}" data-track-index="2"><div id="ctabg"></div></div>
  <div class="layer clip" id="g" data-start="0" data-duration="{DUR}" data-track-index="3">
{chr(10).join(html_beats)}
{cta_html}
  </div>
  <div class="layer clip" id="cl" data-start="0" data-duration="{DUR}" data-track-index="4">
{lib5.cap_html(caps, fs)}
  </div>
  <div class="layer clip" id="en" data-start="0" data-duration="{DUR}" data-track-index="5">
    <div id="end"><div class="g"></div><div class="s">{end['s']}</div><div class="b">{end['b']}</div><div class="p">{end['p']}</div>
      <div class="go">{end['go']}<div class="sh"></div></div></div>
  </div>"""
    js = "\n".join(cam) + "\n" + lib5.caps_js(caps, '(k) => [{ opacity: 0, y: 10, filter: "blur(8px)" }, { opacity: 1, y: 0, filter: "blur(0px)", duration: 0.22, ease: "power2.out" }]') + \
        f'\ntl.to("#cl", {{ opacity: 0, duration: 0.2 }}, {c_at});\n' + "\n".join(js_beats) + "\n" + js_cta + "\n" + js_end
    html = lib5.page(os.path.basename(HERE), DUR, EDIT, font_css, css, "", layers, js)
    # the cam div must sit inside a wrapper that can become the CTA card
    html = html.replace('<div id="cam">', f'<div id="camwrap" style="position:absolute;inset:0;overflow:hidden;transform-origin:540px 960px;z-index:3"><div id="cam">', 1)
    html = html.replace('\n  </div>\n\n  <div class="layer clip" id="bg"', '\n  </div></div>\n\n  <div class="layer clip" id="bg"', 1)
    open(os.path.join(P, "index.html"), "w", encoding="utf-8").write(html)
    open(os.path.join(P, "meta.json"), "w").write('{"name":"%s"}' % os.path.basename(HERE))
    lib5.write_sfx(B, ev)
    json.dump({"dur": DUR, "cta": c_at, "caps": caps}, open(os.path.join(B, "timing.json"), "w"), ensure_ascii=False, indent=1)
    print("dur", DUR, "caps", len(caps), "beats", len(BEATS))


ATTACH = {"бе", "ма", "ме", "па", "пе", "ғой", "иә", "да", "де", "ғана", "ақ"}
BREAK_BEFORE = {"қазір", "мысалы", "оның", "және", "ал", "сондықтан", "себебі", "қалай", "сразу", "давайте", "қатысу", "ол", "осы", "тек", "бүгін", "сізге", "негізі", "яғни"}


def auto_text(B, fix=None, merge=None, accent=(), maxc=18, gap=0.28):
    """Caption TEXT (lib5 syntax) from the edit's own words: chunks of <= maxc chars, broken at pauses > gap s and at
    piece joins. fix: {asr_word: shown_word} ('~' hides it); merge: [(w1, w2, shown)] for two consecutive ASR words."""
    fix, merge = fix or {}, list(merge or []) + [("кез", "келген", "кез келген"), ("ала", "аламын", "ала аламын"), ("ала", "аласыз", "ала аласыз"), ("бес", "жыл", "бес жыл"), ("қай", "жерден", "қай жерден"), ("кешкі", "сағат", "кешкі сағат")]
    W = lib5.edit_words(B); toks, i = [], 0
    while i < len(W):
        w = W[i]
        m = next((mm for mm in merge if i + 1 < len(W) and W[i]["w"] == mm[0] and W[i + 1]["w"] == mm[1]), None)
        if m:
            toks.append(dict(t=m[2].replace(" ", "_") + "{2}", s=w["s"], e=W[i + 1]["e"], piece=w["piece"], n=len(m[2]))); i += 2; continue
        t = fix.get(w["w"], w["w"])
        toks.append(dict(t=t, s=w["s"], e=w["e"], piece=w["piece"], n=len(t))); i += 1
    chunks, cur = [], []
    for k, t in enumerate(toks):
        raw = W[[w["s"] for w in W].index(t["s"])]["w"] if t["s"] in [w["s"] for w in W] else ""
        glue = raw in ATTACH and cur and t["piece"] == cur[-1]["piece"] and t["s"] - cur[-1]["e"] < 0.5
        if cur and not glue and (sum(x["n"] + 1 for x in cur) + t["n"] > maxc or t["s"] - cur[-1]["e"] > gap or t["piece"] != cur[-1]["piece"]
                                 or (raw in BREAK_BEFORE and len(cur) >= 1)):
            chunks.append(cur); cur = []
        cur.append(t)
    if cur:
        chunks.append(cur)
    out = []
    for c in chunks:
        ws = []
        for x in c:
            plain = x["t"].split("{")[0].replace("_", " ").strip("«».,?!")
            ws.append(f"*{x['t']}*" if plain.lower() in accent and "{" not in x["t"] else x["t"])
        out.append(" ".join(ws))
    return " | ".join(out)
