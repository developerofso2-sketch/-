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

log "verify"
python3 "$R/tools/kk_font_check.py" "$R"/assets/fonts/static/*.ttf | grep -c '^OK' | sed 's/^/kk static fonts OK: /'
python3 "$R/tools/kk_font_check.py" "$G"/templates/fonts/{inter,inter-tight,montserrat,oswald}-cyrillic.woff2 | sed 's/^/ghost-editor: /'
ls ~/.claude/skills
echo "Restart the session (or start a new one) so new skills are listed."
