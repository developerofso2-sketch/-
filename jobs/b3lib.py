"""Batch 3 (j19-j28): talking-head trading reels. Generic pieces on top of tools/build_comp_tpl.py + zh_lib.

Per job, jobs/jN/spec.py defines (all times = SOURCE seconds):
  CAPS  = [(s, e, "TEXT with *KEY*", color|None), ...]       words exactly as spoken
  GFX   = [component dicts, see below]
  CAM_EMPH = [t, ...]                                          punch-in moments
  CTA   = dict(t=..., tap=..., title=..., tags=[...], button=...) or None
Components (one on screen at a time, validated):
  {"k": "chip",  "t": s, "out": e, "html": "TEXT <b>KEY</b>", "y": "top"|"body"}
  {"k": "big",   "t": s, "out": e, "num": "10 $", "sub": "ТАПТЫҢЫЗ", "color": "g|y|r", "count": (from, to, fmt) | None}
  {"k": "list",  "t": s, "out": e, "kind": "ok|bad", "title": "...", "rows": [(t, "TEXT"), ...]}
  {"k": "stamp", "t": s, "out": e, "text": "...", "color": "y|r|g"}
  {"k": "vs",    "t": s, "out": e, "a": ("TITLE", "sub"), "b": ("TITLE", "sub"), "x": t_cross | None, "ok": "a"|"b"|None}
  {"k": "chart", "t": s, "out": e, "dir": "up|down|wave", "label": "...", "val": ("$1 000", "$180") | None}
"""
import html as _h

FILLERS = {"ы", "ыы", "ыыы", "ыыыы", "і", "м", "мм", "ммм", "а", "мхм", "т", "аа", "ии", "э", "ээ"}
SAFE_TOP, BODY_TOP = 130, 1060           # graphic zones: above the head / on the sweater (face sits ~380-1000)
CAP_TOP = 1390                           # caption line top (single line, keeps out of the body zone)
COLORS = {"g": "#3DFF8C", "y": "#FFD23F", "r": "#FF4D4D", "b": "#4CC3FF"}


def esc(s):
    return _h.escape(s, quote=False)


def auto_segs(words, pad_in=0.07, pad_out=0.14, gap=0.32, drop=()):
    """Speech intervals from word timings: fillers removed, pauses > gap cut, keep natural breath."""
    keep = [w for i, w in enumerate(words) if w["w"].lower().strip(".,?!") not in FILLERS and i not in drop]
    segs = []
    for w in keep:
        s, e = max(0, w["s"] - pad_in), w["e"] + pad_out
        if segs and s - segs[-1][1] < gap:
            segs[-1][1] = max(segs[-1][1], e)
        else:
            segs.append([s, e])
    out = []
    for s, e in segs:
        if out and s < out[-1][1]:
            out[-1][1] = e
        else:
            out.append([round(s, 2), round(e, 2)])
    return out


def _cmap(name):
    from fontTools.ttLib import TTFont
    import os
    return TTFont(os.path.join(os.path.dirname(os.path.abspath(__file__)), "..", "assets", "fonts", name)).getBestCmap()


def check_glyphs(GFX, CAPS, CTA):
    import re
    gol, osw = _cmap("GolosText[wght].ttf"), _cmap("Oswald[wght].ttf")
    def chk(txt, cm, where):
        for ch in _h.unescape(re.sub("<[^>]+>", "", txt)):
            assert ch in " \n" or ord(ch) in cm, f"glyph {ch!r} missing in font for {where}: {txt}"
    for s, e, t, c in CAPS:
        chk(t.replace("*", ""), osw, "caption")
    for g in GFX:
        if g["k"] == "chip": chk(g["html"], gol, "chip")
        if g["k"] == "list":
            chk(g.get("title", ""), gol, "list title"); [chk(r, gol, "list row") for t, r in g["rows"]]
        if g["k"] == "big": chk(g["num"], osw, "big"); chk(g.get("sub", ""), gol, "big sub")
        if g["k"] == "stamp": chk(g["text"], osw, "stamp")
        if g["k"] == "vs": chk(g["a"][0] + g["b"][0], osw, "vs"); chk(g["a"][1] + g["b"][1], gol, "vs sub")
        if g["k"] == "chart": chk(g["label"], gol, "chart")
    if CTA:
        chk(CTA["title"] + "".join(CTA["tags"]) + CTA["button"], gol, "cta")


def validate(GFX, CAPS, CTA):
    check_glyphs(GFX, CAPS, CTA)
    spans = sorted([(g["t"], g["out"], g["k"]) for g in GFX] + ([(CTA["t"], CTA.get("out", 9e9), "cta")] if CTA else []))
    for (a, b, k), (c, d, k2) in zip(spans, spans[1:]):
        assert c >= b - 0.05, f"graphics overlap: {k} {a}-{b} and {k2} {c}-{d}"
    for g in GFX:
        assert g["out"] - g["t"] >= 0.9, f"graphic too short to read: {g}"
        if g["k"] == "chip":
            n = len(_h.unescape(__import__("re").sub("<[^>]+>", "", g["html"])))
            assert n <= 36, f"chip text too long ({n}): {g['html']}"
        if g["k"] == "stamp":
            assert len(g["text"]) <= 13, f"stamp too wide: {g['text']}"
        if g["k"] == "list":
            for t, r in g["rows"]:
                assert len(r) <= 22, f"list row too long: {r}"
                assert g["t"] - 0.05 <= t <= g["out"], f"row outside its list: {r}"
    for s, e, t, c in CAPS:
        assert e - s >= 0.3, f"caption too short: {t}"
    for a, b in zip(CAPS, CAPS[1:]):
        assert b[0] >= a[1] - 0.02, f"captions overlap: {a[2]} / {b[2]}"


CSS = r'''
.cap{top:1390px;white-space:nowrap;-webkit-text-stroke:10px #0d0d0d;paint-order:stroke fill;text-shadow:0 8px 24px rgba(0,0,0,.45)}
.cap.hi{top:1390px}
.kw.y,.kw.g,.kw.r,.kw.b{-webkit-text-stroke:10px #0d0d0d;paint-order:stroke fill}
.g-chip{position:absolute;left:50%;opacity:0;display:block;text-align:center;white-space:nowrap;
  background:rgba(10,13,20,.9);border:3px solid rgba(255,210,63,.55);border-radius:34px;font:800 50px "Golos KZ";color:#fff;padding:20px 38px;
  box-shadow:0 18px 44px rgba(0,0,0,.35);transform:translateX(-50%)}
.g-chip b{color:#FFD23F}
.g-big{position:absolute;left:0;right:0;text-align:center;opacity:0;font:700 210px/1 "Oswald KZ";-webkit-text-stroke:12px #0d0d0d;paint-order:stroke fill}
.g-big small{display:block;font:900 58px "Golos KZ";color:#fff;letter-spacing:.04em;margin-top:8px;-webkit-text-stroke:8px #0d0d0d;paint-order:stroke fill}
.g-panel{position:absolute;left:50%;width:820px;margin-left:-410px;opacity:0;background:rgba(10,13,20,.9);border:2px solid rgba(255,255,255,.16);
  border-radius:34px;box-shadow:0 22px 54px rgba(0,0,0,.4);padding:22px 32px 24px}
.g-panel .hd{font:800 40px "Golos KZ";color:#FFD23F;margin-bottom:8px}
.g-row{display:flex;align-items:center;gap:20px;height:0;overflow:hidden;opacity:0;font:800 44px "Golos KZ";color:#fff;white-space:nowrap}
.g-row .ic{width:56px;height:56px;border-radius:18px;display:flex;align-items:center;justify-content:center;flex:none}
.g-row .ic svg{width:42px;height:42px;fill:none;stroke:#fff;stroke-width:3.6;stroke-linecap:round;stroke-linejoin:round}
.g-row.ok .ic{background:#17b26a} .g-row.bad .ic{background:#e5484d}
.g-stamp{position:absolute;left:50%;opacity:0;overflow:hidden;white-space:nowrap;padding:6px 54px 12px;border-radius:28px;font:700 128px/1.1 "Oswald KZ";
  color:#111;transform:translateX(-50%) rotate(-5deg);box-shadow:0 0 70px rgba(255,210,63,.5)}
.g-stamp .shn{position:absolute;top:-20%;bottom:-20%;width:110px;left:-150px;background:linear-gradient(90deg,transparent,rgba(255,255,255,.85),transparent);transform:skewX(-20deg)}
.g-vs{position:absolute;left:50%;width:960px;margin-left:-480px;height:300px;opacity:0}
.g-vs .o{position:absolute;top:0;width:450px;height:300px;border-radius:32px;background:rgba(10,13,20,.9);padding:26px 84px 26px 28px;opacity:0;overflow:hidden}
.g-vs .a{padding-right:28px}
.g-vs .o .t{font:700 60px/1.04 "Oswald KZ";color:#fff}
.g-vs .o .s{font:800 32px/1.18 "Golos KZ";color:#cfd6df;margin-top:12px}
.g-vs .a{left:0;border:4px solid #e5484d} .g-vs .b{left:510px;border:4px solid #17b26a}
.g-vs .vv{position:absolute;left:50%;top:110px;width:84px;height:84px;margin-left:-42px;border-radius:50%;background:#FFD23F;color:#111;
  font:700 40px/84px "Oswald KZ";text-align:center;opacity:0;z-index:2}
.g-vs .x{position:absolute;inset:0;display:flex;align-items:center;justify-content:center;opacity:0}
.g-vs .x svg{width:190px;height:190px;fill:none;stroke:#FF3030;stroke-width:3;stroke-linecap:round;filter:drop-shadow(0 0 10px rgba(255,48,48,.8))}
.g-vs .ok{position:absolute;right:20px;top:20px;width:66px;height:66px;border-radius:18px;background:#17b26a;opacity:0;display:flex;align-items:center;justify-content:center}
.g-vs .ok svg{width:44px;height:44px;fill:none;stroke:#fff;stroke-width:3.4;stroke-linecap:round;stroke-linejoin:round}
.g-chart{position:absolute;left:50%;width:820px;height:300px;margin-left:-410px;opacity:0;background:rgba(10,13,20,.9);border-radius:34px;
  border:2px solid rgba(255,255,255,.16);box-shadow:0 22px 54px rgba(0,0,0,.4)}
.g-chart .hd{position:absolute;left:32px;top:22px;font:800 42px "Golos KZ";color:#fff}
.g-chart .val{position:absolute;right:32px;top:14px;font:700 62px "Oswald KZ"}
.g-chart svg{position:absolute;left:32px;top:92px;width:756px;height:180px;overflow:visible}
.g-chart .ln{fill:none;stroke-width:9;stroke-linecap:round;stroke-linejoin:round;stroke-dasharray:1400;stroke-dashoffset:1400}
.g-cta{position:absolute;left:50%;width:840px;margin-left:-420px;opacity:0;border-radius:38px;background:#121923;border:2px solid rgba(255,210,63,.45);
  box-shadow:0 30px 70px rgba(0,0,0,.55);padding:22px 30px 24px}
.g-cta .tt{font:900 48px/1.1 "Golos KZ";color:#fff}
.g-cta .tags{display:flex;gap:10px;margin-top:12px;flex-wrap:wrap}
.g-cta .tags span{background:#232d3a;color:#e6edf3;font:800 30px "Golos KZ";padding:6px 16px;border-radius:12px}
.g-cta .tags span.f{background:#FFD23F;color:#111}
.g-cta .bt{margin-top:16px;text-align:center;background:#17b26a;color:#fff;font:900 48px "Golos KZ";padding:12px 0 16px;border-radius:26px;position:relative}
.g-cta .bt.tgb{background:#2AABEE}
.g-cta .rip{position:absolute;left:50%;top:50%;width:150px;height:150px;margin:-75px;border-radius:50%;border:6px solid #fff;opacity:0}
'''
CHK = '<svg viewBox="0 0 24 24"><path d="M5 12.5l4.5 4.5L19 7"/></svg>'
XX = '<svg viewBox="0 0 24 24"><path d="M6 6l12 12M18 6L6 18"/></svg>'
PATHS = {"up": "M0 200 L80 170 L140 185 L220 130 L290 145 L370 90 L440 105 L520 55 L600 70 L680 25 L756 10",
         "down": "M0 15 L70 40 L120 30 L190 90 L240 80 L310 140 L360 130 L430 180 L480 170 L560 205 L756 225",
         "wave": "M0 120 L60 60 L120 150 L180 40 L240 170 L300 70 L360 160 L420 50 L480 140 L560 90 L640 160 L756 80"}


def ypos(g, h=0):
    return SAFE_TOP if g.get("y") == "top" else BODY_TOP if g.get("y", "body") == "body" else int(g["y"])


def build(GFX, CTA):
    """Returns (css, html, js, sfx, tkeys): js uses tm() via T dict filled in DATA."""
    html, js, sfx, T = [], [], [], {}
    for i, g in enumerate(GFX):
        k, gid = g["k"], f"g{i}"
        T[f"{gid}_in"], T[f"{gid}_out"] = g["t"], g["out"]
        y = ypos(g)
        if k == "chip":
            n = len(_h.unescape(__import__("re").sub("<[^>]+>", "", g["html"])))
            fs = min(50, int(900 / (max(n, 1) * 0.80)))
            html.append(f'<div class="g-chip" id="{gid}" style="top:{y}px;font-size:{fs}px">{g["html"]}</div>')
            js.append(f'pop("#{gid}", T.{gid}_in); out("#{gid}", T.{gid}_out - 0.2);')
            sfx.append((g["t"], g.get("snd", "pop"), 0.65, f"chip {gid}"))
        elif k == "big":
            col = COLORS[g.get("color", "y")]
            html.append(f'<div class="g-big" id="{gid}" style="top:{y}px;color:{col};text-shadow:0 0 60px {col}88"><span id="{gid}n">{esc(g["num"])}</span>'
                        f'<small>{esc(g.get("sub", ""))}</small></div>')
            js.append(f'pop("#{gid}", T.{gid}_in, {{{{ opacity: 0, scale: 0.4, y: 40 }}}}); out("#{gid}", T.{gid}_out - 0.2);')
            if g.get("count"):
                a, b, fmt = g["count"]
                js.append(f'count("{gid}n", {a}, {b}, T.{gid}_in, 0.7, v => {fmt});')
            sfx.append((g["t"], g.get("snd", "cash" if g.get("color", "y") != "r" else "err2"), 0.7, f"big {gid}"))
        elif k == "list":
            rows = "".join(f'<div class="g-row {g["kind"]}" id="{gid}r{j}"><div class="ic">{CHK if g["kind"] == "ok" else XX}</div><div>{esc(r)}</div></div>'
                           for j, (t, r) in enumerate(g["rows"]))
            hd = f'<div class="hd">{esc(g["title"])}</div>' if g.get("title") else ""
            html.append(f'<div class="g-panel" id="{gid}" style="top:{y}px">{hd}{rows}</div>')
            if not g.get("title"):
                T[f"{gid}_in"] = min(t for t, r in g["rows"]) - 0.12
            js.append(f'pop("#{gid}", T.{gid}_in); out("#{gid}", T.{gid}_out - 0.2);')
            sfx.append((T[f"{gid}_in"], "whoosh", 0.45, f"list {gid}"))
            for j, (t, r) in enumerate(g["rows"]):
                T[f"{gid}r{j}"] = t
                js.append(f'tl.fromTo("#{gid}r{j}", {{{{ opacity: 0, height: 0, x: -50 }}}}, {{{{ opacity: 1, height: 78, x: 0, duration: 0.22, ease: "power3.out", immediateRender: false }}}}, T.{gid}r{j});')
                sfx.append((t, (["t1", "t2", "t3", "t4"] if g["kind"] == "ok" else ["k1", "k2", "k3", "k4"])[j % 4], 0.8, f"row {r}"))
        elif k == "stamp":
            col = COLORS[g.get("color", "y")]
            sfs = min(128, int(820 / (max(len(g["text"]), 1) * 0.62)))
            html.append(f'<div class="g-stamp" id="{gid}" style="top:{y}px;background:{col};font-size:{sfs}px">{esc(g["text"])}<div class="shn"></div></div>')
            js.append(f'stampG("#{gid}", T.{gid}_in); out("#{gid}", T.{gid}_out - 0.2);')
            sfx.append((g["t"], "stamp", 0.8, f"stamp {g['text']}"))
        elif k == "vs":
            (at, as_), (bt, bs) = g["a"], g["b"]
            fa, fb = min(60, int(390 / (max(len(at), 1) * 0.72))), min(60, int(330 / (max(len(bt), 1) * 0.72)))
            html.append(f'<div class="g-vs" id="{gid}" style="top:{y}px"><div class="o a" id="{gid}a"><div class="t" style="font-size:{fa}px;white-space:nowrap">{esc(at)}</div><div class="s">{esc(as_)}</div>'
                        f'<div class="x">{XX}</div></div><div class="o b" id="{gid}b"><div class="t" style="font-size:{fb}px;white-space:nowrap">{esc(bt)}</div><div class="s">{esc(bs)}</div>'
                        f'<div class="ok">{CHK}</div></div><div class="vv">VS</div></div>')
            T[f"{gid}_b"] = g.get("tb", g["t"] + 0.6)
            js.append(f'tl.set("#{gid}", {{{{ opacity: 1 }}}}, T.{gid}_in); popX("#{gid}a", T.{gid}_in, -80);'
                      f'pop("#{gid} .vv", T.{gid}_b - 0.1, {{{{ opacity: 0, scale: 0 }}}}); popX("#{gid}b", T.{gid}_b, 80);'
                      f'tl.to("#{gid}", {{{{ opacity: 0, y: -30, duration: 0.2 }}}}, T.{gid}_out - 0.2);')
            sfx += [(g["t"], "slap", 0.7, "vs A"), (T[f"{gid}_b"], "slap2", 0.7, "vs B")]
            if g.get("x"):
                T[f"{gid}_x"] = g["x"]
                js.append(f'tl.fromTo("#{gid}a .x", {{{{ opacity: 0, scale: 1.8 }}}}, {{{{ opacity: 1, scale: 1, duration: 0.14, ease: "power4.in" }}}}, T.{gid}_x);'
                          f'tl.to("#{gid}a", {{{{ opacity: 0.6, duration: 0.2 }}}}, T.{gid}_x + 0.2);'
                          f'tl.fromTo("#{gid}b .ok", {{{{ opacity: 0, scale: 0 }}}}, {{{{ opacity: 1, scale: 1, duration: 0.18, ease: "back.out(3)" }}}}, Math.max(T.{gid}_x, T.{gid}_b) + 0.35);')
                sfx += [(g["x"], "err", 0.6, "A crossed"), (max(g["x"], T[f"{gid}_b"]) + 0.35, "t1", 0.8, "B ok")]
        elif k == "chart":
            col = COLORS["g" if g["dir"] == "up" else "r" if g["dir"] == "down" else "y"]
            val = g.get("val")
            vh = f'<div class="val" id="{gid}v" style="color:{col}">{esc(val[0])}</div>' if val else ""
            lfs = min(42, int((600 if val else 740) / (max(len(g["label"]), 1) * 0.80)))
            html.append(f'<div class="g-chart" id="{gid}" style="top:{y}px"><div class="hd" style="font-size:{lfs}px;white-space:nowrap">{esc(g["label"])}</div>{vh}'
                        f'<svg viewBox="0 0 756 230" preserveAspectRatio="none"><path class="ln" style="stroke:{col};filter:drop-shadow(0 0 10px {col}99)" d="{PATHS[g["dir"]]}"/></svg></div>')
            js.append(f'pop("#{gid}", T.{gid}_in); tl.fromTo("#{gid} .ln", {{{{ strokeDashoffset: 1400 }}}}, {{{{ strokeDashoffset: 0, '
                      f'duration: Math.min(2.2, T.{gid}_out - T.{gid}_in - 0.5), ease: "power1.inOut", immediateRender: false }}}}, T.{gid}_in + 0.15); out("#{gid}", T.{gid}_out - 0.2);')
            if val:
                T[f"{gid}_tv"] = g.get("tv", g["out"] - 0.9)
                js.append(f'tl.set("#{gid}v", {{{{ textContent: "{val[1]}" }}}}, T.{gid}_tv);')
                sfx.append((T[f"{gid}_tv"], "coin2", 0.5, "value changes"))
            sfx += [(g["t"], "whoosh", 0.45, "chart in"), (g["t"] + 0.2, "riser", 0.4, "line draws")]
        else:
            raise SystemExit(f"unknown component {k}")
    if CTA:
        T["cta_in"], T["cta_tap"] = CTA["t"], CTA["tap"]
        tags = "".join(f'<span class="{"f" if x.startswith("!") else ""}">{esc(x.lstrip("!"))}</span>' for x in CTA["tags"])
        bt = "bt tgb" if CTA.get("tg") else "bt"
        html.append(f'<div class="g-cta" id="cta" style="top:{CTA.get("y", 1065)}px"><div class="tt">{CTA["title"]}</div><div class="tags">{tags}</div>'
                    f'<div class="{bt}">{esc(CTA["button"])}<div class="rip"></div></div></div>')
        js.append('pop("#cta", T.cta_in, {{ opacity: 0, y: 90, scale: 0.92 }}); tap("#cta", T.cta_tap);')
        sfx += [(CTA["t"], "whoosh", 0.6, "CTA card"), (CTA["tap"], "tap", 1.0, "tap")]
    return html, js, sfx, T


JS_EXTRA = r'''
const popX = (sel, t, dx) => tl.fromTo(sel, {{ opacity: 0, x: dx }}, {{ opacity: 1, x: 0, duration: 0.25, ease: "back.out(2)" }}, t);
const stampG = (sel, t) => {{
  tl.fromTo(sel, {{ opacity: 0, scale: 2.4 }}, {{ opacity: 1, scale: 1, duration: 0.16, ease: "power4.in" }}, t);
  tl.fromTo("#white", {{ opacity: 0 }}, {{ opacity: 0.25, duration: 0.03 }}, t + 0.16);
  tl.to("#white", {{ opacity: 0, duration: 0.25 }}, t + 0.2);
  tl.fromTo(sel + " .shn", {{ x: 0 }}, {{ x: 1100, duration: 0.5, ease: "power2.inOut", immediateRender: false }}, t + 0.22);
}};
'''
