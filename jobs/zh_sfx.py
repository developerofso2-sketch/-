"""Write build/events.json + build/sfx/map.json for a Жаудір reel from a compact spec.
python3 ../zh_sfx.py  (run inside jobs/jN; reads SFX list from parts.py)
SFX = [("key_or_seconds", offset, kind, gain, note), ...]  key = name in T (edit time) or a float (edit time)."""
import json, os, importlib.util
spec = importlib.util.spec_from_file_location("parts", "parts.py"); p = importlib.util.module_from_spec(spec); spec.loader.exec_module(p)
T = json.load(open("build/timing.json"))["T"]
M = {"pop": {"names": ["pop-2__ov7b1f829e"], "role": "pop"},
     "pop2": {"names": ["bubble-pop__ov54410e5a"], "role": "pop"},
     "pop3": {"names": ["single-water-drop"], "role": "pop"},
     "pop4": {"names": ["bubble-pop__es_1"], "role": "pop"},
     "glass": {"names": ["glass-tap__ov"], "role": "click"},
     "t1": {"names": ["check-tick__es_1"], "role": "click"}, "t2": {"names": ["check-tick__es_2"], "role": "click"},
     "t3": {"names": ["check-tick__es_3"], "role": "click"}, "t4": {"names": ["check-tick__es_4"], "role": "click"},
     "stamp": {"names": ["wood-hit"], "role": "hit"},
     "k1": {"names": ["metal-tick-1"], "role": "click"}, "k2": {"names": ["button-clicking-2-single"], "role": "click"},
     "k3": {"names": ["soft-ui-button-click"], "role": "click"}, "k4": {"names": ["videogame-menu-button-clicking-sound-18"], "role": "click"},
     "count": {"names": ["cash-register__ovdeafdf72"], "role": "coin"},
     "cash": {"names": ["cash-register-chching"], "role": "coin"},
     "coin": {"names": ["coin-get__ov"], "role": "coin"},
     "coin2": {"names": ["coin-clink__es_1"], "role": "coin"},
     "err": {"names": ["tech-ui-error"], "role": "error"},
     "err2": {"names": ["cc0-error-beep"], "role": "error"},
     "notif": {"names": ["notification-sound__ov63ef9260"], "role": "ui"},
     "tap": {"names": ["phone-button-press"], "role": "click"},
     "slap": {"names": ["card-slap__es_1"], "role": "foley"}, "slap2": {"names": ["card-slap__es_3"], "role": "foley"},
     "glitch": {"names": ["vhs-glitch"], "role": "glitch"},
     "sw": {"names": ["switch-click-5"], "role": "click"},
     "blip": {"names": ["reverse-blip"], "role": "pop"}, "radar": {"names": ["loading-chime"], "role": "pop"},
     "drop2": {"names": ["chime-notification"], "role": "pop"}, "spin": {"names": ["coin-drop-spin__es"], "role": "coin"},
     "whoosh": {"names": ["whoosh-cine", "whoosh-1", "send-swoosh", "whoosh-2"], "role": "whoosh"}}
ev = []
for key, off, kind, g, note in p.SFX:
    t = (T[key] if isinstance(key, str) else float(key)) + off
    d = {"t": round(t, 3), "type": kind, "g": g, "note": note}
    if kind in ("whoosh",):
        d["len"] = 0.35
    if kind == "riser":
        d["len"] = 0.9
    ev.append(d)
ev.sort(key=lambda d: d["t"])
os.makedirs("build/sfx", exist_ok=True)
json.dump(ev, open("build/events.json", "w"), ensure_ascii=False, indent=1)
json.dump({k: v for k, v in M.items() if any(e["type"] == k for e in ev)}, open("build/sfx/map.json", "w"), indent=1)
print(len(ev), "events")
