#!/usr/bin/env python3
"""Assemble jobs/jN/build_comp.py from tools/build_comp_tpl.py + jobs/jN/parts.py, run it, lint.
parts.py defines DATA (SEGS, tm, CAPS, HI, optional TOPCAP, CAM, T), CSS, HTML, JS.
python3 tools/make_comp.py jobs/jN"""
import importlib.util, os, subprocess, sys
J = os.path.abspath(sys.argv[1]); root = os.path.dirname(os.path.dirname(os.path.abspath(__file__)))
spec = importlib.util.spec_from_file_location("parts", os.path.join(J, "parts.py")); p = importlib.util.module_from_spec(spec); spec.loader.exec_module(p)
t = open(os.path.join(root, "tools", "build_comp_tpl.py")).read()
data = p.DATA if "TOPCAP" in p.DATA else p.DATA + "\nTOPCAP = []\n"
t = t.replace("@@DATA@@", data).replace("@@GFXCSS@@", p.CSS).replace("@@GFXHTML@@", p.HTML).replace("@@GFXJS@@", p.JS)
t = t.replace('"""HyperFrames composition for j2', f'"""HyperFrames composition for {os.path.basename(J)}')
t = t.replace('    cls = " hi" if any(a <= st < b for a, b in HI) else ""', '    cls = " hi" if any(a <= st < b for a, b in HI) else (" tp" if any(a <= st < b for a, b in TOPCAP) else "")')
t = t.replace('if not os.path.exists(os.path.join(P, "assets", "edit.mp4")):', 'if not os.path.exists(os.path.join(P, "assets", "edit.mp4")) or os.path.getmtime(os.path.join(P, "assets", "edit.mp4")) < os.path.getmtime(os.path.join(HERE, "build", "edit.mov")):')
open(os.path.join(J, "build_comp.py"), "w").write(t)
print(subprocess.run(["python3", os.path.join(J, "build_comp.py")], capture_output=True, text=True).stdout.strip())
os.makedirs(os.path.join(J, "hf"), exist_ok=True)
open(os.path.join(J, "hf", "meta.json"), "w").write('{"name":"%s"}' % os.path.basename(J))
r = subprocess.run(["node", os.path.expanduser("~/.claude/skills/hyperframes/scripts/plugin-cli.mjs"), "lint"], cwd=os.path.join(J, "hf"), capture_output=True, text=True)
print([l for l in (r.stdout + r.stderr).splitlines() if "error(s)" in l or "✗" in l])
