"""Batch 5 shared engine: word-timed hand-written captions + HyperFrames page skeleton.

Captions: TEXT is the spoken words, written by hand, split into on-screen chunks with "|".
Every token consumes one ASR word in order (Kazakh CT2 model, jobs/b5asr/<src>.json) inside the cut pieces;
"1200{3}" consumes 3 ASR words for one token; "~" hides one ASR word (spoken, not shown);
"*word*" marks the accent word of a chunk; a chunk starting with "!" is a keyword chunk (class k).
Times come from the real words, mapped through build/map.json -> edit seconds.
"""
import json, os, re, shutil

ROOT = os.path.abspath(os.path.join(os.path.dirname(__file__), "..", ".."))
ASR = os.path.join(ROOT, "jobs", "b5asr")


def edit_words(B):
    """ASR words inside the cut, on the edit timeline."""
    out = []
    for p in json.load(open(os.path.join(B, "map.json"))):
        src = os.path.splitext(p["src"])[0]
        for w in json.load(open(os.path.join(ASR, src + ".json"))):
            ov = min(w["e"], p["e"]) - max(w["s"], p["s"])
            if ov >= min(0.1, 0.5 * (w["e"] - w["s"])):
                s = max(w["s"], p["s"]); e = min(w["e"], p["e"])
                out.append(dict(w=w["w"], s=round(p["t0"] + s - p["s"], 3), e=round(p["t0"] + e - p["s"], 3), piece=p["label"]))
    return out


def captions(B, text, tail=0.35, min_len=0.32):
    W = edit_words(B); i = 0; chunks = []
    for raw in [c.strip() for c in text.split("|") if c.strip()]:
        kind = "k" if raw.startswith("!") else "w"; raw = raw.lstrip("!").strip()
        toks = raw.split(); shown = []; s = None; e = None
        for tk in toks:
            n = 1; m = re.match(r"^(.*)\{(\d+)\}([.,!?»]*)$", tk)
            if m:
                tk = m.group(1) + m.group(3); n = int(m.group(2))
            if i + n > len(W):
                raise SystemExit(f"caption runs past the words at «{raw}»")
            ws = W[i:i + n]; i += n
            s = ws[0]["s"] if s is None else s; e = ws[-1]["e"]
            if tk != "~":
                shown.append(tk.replace("_", " "))
        if shown:
            chunks.append(dict(s=s, e=e, text=" ".join(shown), kind=kind))
        elif chunks:
            chunks[-1]["e"] = e
    if i != len(W):
        left = " ".join(w["w"] for w in W[i:i + 8])
        raise SystemExit(f"{len(W) - i} ASR words not covered, next: {left}")
    for a, b in zip(chunks, chunks[1:]):
        a["e"] = b["s"] if b["s"] - a["e"] < 0.6 else a["e"] + tail
    chunks[-1]["e"] += tail
    for c in chunks:
        c["e"] = max(c["e"], c["s"] + min_len)
    for a, b in zip(chunks, chunks[1:]):
        if a["e"] > b["s"]:
            a["e"] = b["s"]
    return chunks, W


def cap_html(chunks, fs=None):
    h = []
    for k, c in enumerate(chunks):
        t = c["text"].replace("&", "&amp;").replace("<", "&lt;")
        t = re.sub(r"\*(.+?)\*", r'<span class="a">\1</span>', t)
        st = f' style="font-size:{fs(c)}px"' if fs else ""
        h.append(f'<div class="cap {c["kind"]}" id="c{k}"><span class="in"{st}>{t}</span></div>')
    return "\n".join(h)


FONTS = {
    "oswald": "Oswald[wght].ttf", "golos": "GolosText[wght].ttf", "onest": "Onest[wght].ttf", "montserrat": "Montserrat[wght].ttf",
}
GE = os.path.expanduser("~/.claude/skills/ghost-editor/templates/fonts")


def setup(P, B, fonts):
    os.makedirs(os.path.join(P, "assets", "fonts"), exist_ok=True)
    css = []
    for f in fonts:
        if f == "playfair-i":
            shutil.copy(os.path.join(GE, "playfair-display-italic-cyrillic.woff2"), os.path.join(P, "assets", "fonts", "pfi-c.woff2"))
            shutil.copy(os.path.join(GE, "playfair-display-italic-latin.woff2"), os.path.join(P, "assets", "fonts", "pfi-l.woff2"))
            css.append('@font-face{font-family:"Playfair KZ";font-style:italic;src:url(assets/fonts/pfi-c.woff2) format("woff2");font-weight:400 900;font-display:block}')
            css.append('@font-face{font-family:"Playfair KZ";font-style:italic;src:url(assets/fonts/pfi-l.woff2) format("woff2");font-weight:400 900;'
                       'unicode-range:U+0000-00FF,U+2000-206F;font-display:block}')
            continue
        shutil.copy(os.path.join(ROOT, "assets", "fonts", FONTS[f]), os.path.join(P, "assets", "fonts", f + ".ttf"))
        css.append(f'@font-face{{font-family:"{f.capitalize()} KZ";src:url(assets/fonts/{f}.ttf) format("truetype");font-weight:100 900;font-display:block}}')
    ed = os.path.join(P, "assets", "edit.mp4")
    if not os.path.exists(ed) or os.path.getmtime(ed) < os.path.getmtime(os.path.join(B, "edit.mov")):
        os.system(f"ffmpeg -v error -y -i {B}/edit.mov -c:v libx264 -crf 12 -preset medium -g 30 -pix_fmt yuv420p -colorspace bt709 "
                  f"-color_trc bt709 -color_primaries bt709 -c:a aac -b:a 320k {ed}")
    return "\n".join(css)


def page(name, dur, edit, font_css, css, cam_extra, layers, js, cam_origin="540px 820px"):
    return f"""<!doctype html>
<html lang="kk"><head><meta charset="UTF-8" /><meta name="viewport" content="width=1080, height=1920" />
<script src="https://cdn.jsdelivr.net/npm/gsap@3.15.0/dist/gsap.min.js"></script>
<style>
{font_css}
*{{margin:0;padding:0;box-sizing:border-box}}
html,body{{width:1080px;height:1920px;overflow:hidden;background:#000}}
#root{{position:relative;width:1080px;height:1920px;overflow:hidden}}
#cam{{position:absolute;inset:0;transform-origin:{cam_origin}}}
#cam video{{position:absolute;left:0;top:0;width:1080px;height:1920px;object-fit:cover}}
.layer{{position:absolute;inset:0;pointer-events:none}}
.cap{{position:absolute;left:70px;right:70px;text-align:center;opacity:0;white-space:nowrap}}
{css}
</style></head><body>
<div id="root" data-composition-id="main" data-start="0" data-duration="{dur}" data-width="1080" data-height="1920">
  <div id="cam">
    <video id="src" class="clip" src="assets/edit.mp4" data-start="0" data-duration="{edit}" data-track-index="0" data-has-audio="true"></video>
{cam_extra}
  </div>
{layers}
</div>
<script>
const tl = gsap.timeline({{ paused: true }});
{js}
window.__timelines = window.__timelines || {{}};
window.__timelines["main"] = tl;
tl.seek(0);
</script></body></html>"""


def caps_js(chunks, inn, out="{ opacity: 0, duration: 0.06 }"):
    """inn: JS object literal for fromTo [from, to] given kind; default per kind."""
    data = json.dumps([[round(c["s"], 3), round(c["e"], 3), c["kind"]] for c in chunks])
    return f"""const CAPS = {data};
CAPS.forEach(([s, e, k], i) => {{
  const id = "#c" + i; const [a, b] = ({inn})(k);
  tl.fromTo(id, a, Object.assign({{ immediateRender: false }}, b), s);
  tl.to(id, {out}, e - 0.06);
}});"""


SFX_MAP = {"pop": {"names": ["pop-2__ov7b1f829e"], "role": "pop"}, "pop2": {"names": ["bubble-pop__ov54410e5a"], "role": "pop"},
           "pop3": {"names": ["single-water-drop"], "role": "pop"}, "pop4": {"names": ["bubble-pop__es_1"], "role": "pop"},
           "glass": {"names": ["glass-tap__ov"], "role": "click"}, "t1": {"names": ["check-tick__es_1"], "role": "click"},
           "t2": {"names": ["check-tick__es_2"], "role": "click"}, "t3": {"names": ["check-tick__es_3"], "role": "click"},
           "t4": {"names": ["check-tick__es_4"], "role": "click"}, "stamp": {"names": ["wood-hit"], "role": "hit"},
           "k1": {"names": ["metal-tick-1"], "role": "click"}, "k3": {"names": ["soft-ui-button-click"], "role": "click"},
           "k4": {"names": ["videogame-menu-button-clicking-sound-18"], "role": "click"}, "cash": {"names": ["cash-register-chching"], "role": "coin"},
           "coin": {"names": ["coin-get__ov"], "role": "coin"}, "notif": {"names": ["notification-sound__ov63ef9260"], "role": "ui"},
           "tap": {"names": ["phone-button-press"], "role": "click"}, "slap": {"names": ["card-slap__es_1"], "role": "foley"},
           "sw": {"names": ["switch-click-5"], "role": "click"}, "drop2": {"names": ["chime-notification"], "role": "pop"},
           "whoosh": {"names": ["whoosh-cine", "whoosh-1", "send-swoosh", "whoosh-2"], "role": "whoosh"},
           "blip": {"names": ["reverse-blip"], "role": "pop"}, "ring": {"names": ["call-pair"], "role": "ui"}, "conn": {"names": ["call-connect"], "role": "ui"}}


def write_sfx(B, events):
    os.makedirs(os.path.join(B, "sfx"), exist_ok=True)
    json.dump(SFX_MAP, open(os.path.join(B, "sfx", "map.json"), "w"), indent=1)
    ev = []
    for e in sorted(events, key=lambda x: x[0]):
        d = dict(t=round(e[0], 3), type=e[1], g=e[2], note=e[3])
        if len(e) > 4: d["len"] = e[4]
        ev.append(d)
    json.dump(ev, open(os.path.join(B, "events.json"), "w"), ensure_ascii=False, indent=1)
