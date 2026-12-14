#!/usr/bin/env bash
# Restore the whole reels toolchain in a fresh cloud container. Idempotent.
# Run:  bash bootstrap.sh        (takes ~5-8 min; logs to /tmp/bootstrap.log)
set -u
R="$(cd "$(dirname "$0")" && pwd)"; T=/home/user/tools; mkdir -p "$T" ~/.claude/skills
log(){ echo "== $*"; }
clone(){ [ -d "$2/.git" ] || [ -d "$2" ] || git clone -q --depth 1 "https://github.com/$1" "$2"; }

log "system packages"
(apt-get install -y -q rsync tesseract-ocr tesseract-ocr-kaz tesseract-ocr-rus >/dev/null 2>&1 || (apt-get update -q >/dev/null && apt-get install -y -q rsync tesseract-ocr tesseract-ocr-kaz tesseract-ocr-rus >/dev/null)) || true
pip3 install -q fonttools brotli openai-whisper "opencv-python<5" pillow yt-dlp scipy soundfile 2>/dev/null || true

log "1/5 ffmpeg-skill"
clone kajisho5/ffmpeg-skill "$T/ffmpeg-skill"; (cd "$T/ffmpeg-skill" && node bin/install.js setup --no-ffmpeg >/dev/null) || true

log "2/5 claude-shorts (skill: shorts)"
clone AgriciDaniel/claude-shorts "$T/claude-shorts"
if [ ! -d ~/.claude/skills/shorts/remotion/node_modules ]; then
  (cd "$T/claude-shorts" && bash install.sh >/dev/null) || true
  cp -r "$T/claude-shorts/remotion/." ~/.claude/skills/shorts/remotion/ && (cd ~/.claude/skills/shorts/remotion && npm install --no-audit --no-fund --silent) || true
fi
if [ ! -x ~/.shorts-skill/bin/python ]; then
  ~/.local/bin/uv venv -q -p 3.12 /root/.shorts-skill-312 && VIRTUAL_ENV=/root/.shorts-skill-312 ~/.local/bin/uv pip install -q faster-whisper "mediapipe==0.10.21" numpy "opencv-python<5" && ln -sfn /root/.shorts-skill-312 ~/.shorts-skill
fi

log "3/5 hyperframes skills"
[ -d ~/.claude/skills/hyperframes ] || (cd ~ && npx -y hyperframes skills update >/dev/null 2>&1) || true

log "4/5 ghost-editor + Kazakh font patch"
clone kurbaitaev/ghost-editor ~/.claude/skills/ghost-editor
G=~/.claude/skills/ghost-editor
cp "$R"/patches/ghost-editor/templates/fonts/*.woff2 "$G/templates/fonts/"
cp "$R"/patches/ghost-editor/recipes/news-package/fonts/*.woff2 "$G/recipes/news-package/fonts/"
grep -rl 'U+0301, U+0400-045F, U+0490-0491, U+04B0-04B1, U+2116' "$G/scripts" "$G/recipes" 2>/dev/null | xargs -r sed -i 's/U+0301, U+0400-045F, U+0490-0491, U+04B0-04B1, U+2116/U+0301, U+0400-04FF, U+2116/g'
[ -d "$G/library/sfx" ] && [ "$(ls "$G/library/sfx" | wc -l)" -gt 20 ] || (cd "$G" && python3 scripts/library_restore.py --sfx-only >/dev/null; python3 scripts/library_restore.py --music-only >/dev/null) || true

log "5/5 OpenMontage (project, not a skill)"
clone calesthio/OpenMontage /home/user/OpenMontage
[ -x /home/user/OpenMontage/.venv/bin/python ] || (cd /home/user/OpenMontage && make setup PYTHON_VERSION=3.12 >/dev/null 2>&1) || true

log "6/8 Real SFX (Clipwing/skills/real-sfx) + uisfx + yamnet ears"
clone Clipwing/skills "$T/clipwing-skills"
if [ ! -f ~/.claude/skills/real-sfx/config.json ]; then
  cp -r "$T/clipwing-skills/skills/real-sfx" ~/.claude/skills/real-sfx
  (cd ~/.claude/skills/real-sfx && python3 scripts/setup.py init --uisfx >/dev/null && python3 scripts/listen.py install --yes >/dev/null) || true
fi
RSX=~/.claude/skills/real-sfx/scripts
# the user's own SFX collection (Google Drive, ~200 files) is the MAIN library since 2026-12-12; ours + Mixkit are extra
if [ ! -f "$R/sfx_user/catalog.json" ]; then
  command -v gdown >/dev/null || pip install -q gdown >/dev/null 2>&1 || true
  [ -d "$R/sfx_drive" ] && [ "$(ls "$R/sfx_drive" | wc -l)" -gt 150 ] || gdown https://drive.google.com/drive/folders/1VBARoQFH9cbmTuvJLPF2h2HKE0iU-YFC -O "$R/sfx_drive" >/dev/null 2>&1 || true
  python3 "$R/tools/sfx_user_build.py" "$R/sfx_drive" "$R/sfx_user" >/dev/null 2>&1 || true
fi
grep -q user_drive ~/.claude/skills/real-sfx/config.json || python3 $RSX/setup.py add-library user_drive "$R/sfx_user" --tier main >/dev/null
grep -q ghost_mixkit ~/.claude/skills/real-sfx/config.json || python3 $RSX/setup.py add-library ghost_mixkit ~/.claude/skills/ghost-editor/library/sfx --tier extra >/dev/null
grep -q kz_library ~/.claude/skills/real-sfx/config.json || python3 $RSX/setup.py add-library kz_library "$R/sfx_library" --tier extra >/dev/null
python3 - <<'PY'
import json, os
p = os.path.expanduser("~/.claude/skills/real-sfx/config.json"); c = json.load(open(p))
for L in c["libraries"]: L["tier"] = "main" if L["name"] == "user_drive" else "extra"
if "99_music_tracks" not in c.setdefault("skip_dir_names", []): c["skip_dir_names"].append("99_music_tracks")
json.dump(c, open(p, "w"), indent=2)
PY
python3 $RSX/build_index.py >/dev/null 2>&1 || true

# visual-intelligence agent + Remotion kit (research/AGENT.md)
mkdir -p "$R/research_cache"
[ -e "$R/remotion/node_modules" ] || ln -s /home/user/OpenMontage/remotion-composer/node_modules "$R/remotion/node_modules" 2>/dev/null || true
python3 -c "import cv2, sklearn" 2>/dev/null || pip install -q opencv-python-headless scikit-learn >/dev/null 2>&1 || true

log "7/8 earshot (CLI + MCP + skills; listening models ~1.1 GB)"
command -v earshot >/dev/null || ~/.local/bin/uv tool install --python 3.12 --index https://download.pytorch.org/whl/cpu --index-strategy unsafe-best-match "earshot[listen,measure,images,mcp] @ git+https://github.com/Leonxlnx/earshot" >/dev/null 2>&1
clone Leonxlnx/earshot "$T/earshot"
[ -d ~/.claude/skills/earshot ] || cp -r "$T/earshot/skills/earshot" "$T/earshot/skills/real-sound" ~/.claude/skills/
claude mcp list 2>/dev/null | grep -q '^earshot' || claude mcp add earshot --scope user -e EARSHOT_THREADS=3 -- "$(command -v earshot || echo ~/.local/bin/earshot)" mcp >/dev/null 2>&1 || true
earshot doctor --fetch >/dev/null 2>&1 || true

log "8/8 Openverse client (public API; repo itself is a web service, not installed)"
python3 -c "import urllib.request" && echo "use: python3 tools/openverse_sfx.py fetch|plan|search (set OPENVERSE_CLIENT_ID/SECRET for a personal quota)"

log "verify"
python3 "$R/tools/kk_font_check.py" "$R"/assets/fonts/static/*.ttf | grep -c '^OK' | sed 's/^/kk static fonts OK: /'
python3 "$R/tools/kk_font_check.py" "$G"/templates/fonts/{inter,inter-tight,montserrat,oswald}-cyrillic.woff2 | sed 's/^/ghost-editor: /'
ls ~/.claude/skills
earshot doctor 2>/dev/null | grep -E "^(extras|problems|models_cached)" || echo "earshot missing"
python3 ~/.claude/skills/real-sfx/scripts/setup.py check 2>/dev/null | grep -E "index|uisfx|librar"
echo "Restart the session (or start a new one) so new skills are listed."
