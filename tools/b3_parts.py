#!/usr/bin/env python3
"""Write jobs/jN/parts.py from jobs/jN/spec.py using jobs/b3lib.py (batch 3).
python3 tools/b3_parts.py jobs/jN"""
import importlib.util, os, sys
J = os.path.abspath(sys.argv[1]); ROOT = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
sys.path.insert(0, os.path.join(ROOT, "jobs"))
import b3lib
spec = importlib.util.spec_from_file_location("spec", os.path.join(J, "spec.py")); S = importlib.util.module_from_spec(spec); spec.loader.exec_module(S)
CTA = getattr(S, "CTA", None)
b3lib.validate(S.GFX, S.CAPS, CTA)
html, js, sfx, T = b3lib.build(S.GFX, CTA)
for n, (t, kind, g, note) in enumerate(sfx):
    T[f"s{n}"] = t
segs = [tuple(map(float, p)) for p in zip(*[iter(open(os.path.join(J, "build", "segs.txt")).read().split())] * 2)]
CAM = []
for i, (s, e) in enumerate(segs):
    z = 1.0 if i % 2 == 0 else 1.07
    CAM.append(f"K({s + 0.001:.3f}, {z})")
    CAM.append(f'K({s + 0.04:.3f}, {z + 0.04:.2f}, "push")')
for t in [t for t in getattr(S, "CAM_EMPH", []) if not (CTA and CTA["t"] - 0.5 <= t)]:
    CAM.append(f"K({t:.3f}, 1.2)")
    CAM.append(f'K({t + 0.04:.3f}, 1.23, "push")')
    nxt = min([s for s, e in segs if s > t + 0.3] + [t + 1.6])
    CAM.append(f"K({nxt + 0.002:.3f}, 1.04)")
    CAM.append(f'K({nxt + 0.04:.3f}, 1.07, "push")')

import re as _re
def _norm(t):
    return _re.sub(r"\*([^*]+)\*", lambda m: " ".join(f"*{w}*" for w in m.group(1).split()), t)
def _fit(caps, lim=21):
    out = []
    for s0, e0, t0, c0 in caps:
        t0 = _norm(t0)
        if len(t0.replace("*", "")) <= lim or len(t0.split()) < 2:
            out.append((s0, e0, t0, c0)); continue
        w = t0.split(); best = min(range(1, len(w)), key=lambda h: abs(len(" ".join(w[:h])) - len(" ".join(w[h:]))))
        a_, b_ = " ".join(w[:best]), " ".join(w[best:])
        m = round(s0 + (e0 - s0) * len(a_) / (len(a_) + len(b_)), 3)
        out += _fit([(s0, m, a_, c0), (m, e0, b_, c0)], lim)
    return out
CAPS_FIT = _fit(S.CAPS)
for _s, _e, _t, _c in CAPS_FIT:
    assert len(_t.replace("*", "")) <= 21, f"caption cannot fit one line: {_t}"

DATA = f'''
CAPS = {CAPS_FIT!r}
HI = []
CAM = sorted([{", ".join(CAM)}], key=lambda c: tm(c[0]))
T = {{k: tm(v) for k, v in {T!r}.items()}}
'''
SFX = [(f"s{n}", 0, kind, g, note) for n, (t, kind, g, note) in enumerate(sfx)] + list(getattr(S, "SFX_EXTRA", []))
body = "".join(html)
out = f'''import os, sys
sys.path.insert(0, os.path.dirname(os.path.dirname(os.path.abspath(__file__))))
from zh_lib import DATA_HEAD, CSS as BASE, JS_HELPERS
import b3lib
Y, G, R, B = "y", "g", "r", "b"
DATA = DATA_HEAD + {DATA!r}
CSS = BASE + b3lib.CSS.replace("{{", "{{{{").replace("}}", "}}}}")
HTML = '  <div class="layer clip" id="gfx" data-start="0" data-duration="{{DUR}}" data-track-index="2">\\n' + {body.replace("{", "{{").replace("}", "}}")!r} + '\\n  </div>\\n'
JS = JS_HELPERS + b3lib.JS_EXTRA + {chr(10).join(js)!r}
SFX = {SFX!r}
CAPFIT = 'size = max(66, min(100, int(840 / (n * 0.62))))'
'''
open(os.path.join(J, "parts.py"), "w").write(out)
print("parts.py:", len(S.CAPS), "captions,", len(S.GFX), "graphics,", len(SFX), "sounds")
