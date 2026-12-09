#!/usr/bin/env bash
# bash tools/b3_render.sh jN MUSIC START  -> render + finish (sound, QA) for a batch-3 job
set -e
cd /home/user/-/jobs/$1 && python3 ../zh_sfx.py
cd hf && node $HOME/.claude/skills/hyperframes/scripts/plugin-cli.mjs render --quality delivery --sdr --workers 3 -o ../build/visual.mp4 > ../build/render.log 2>&1
cd /home/user/- && python3 tools/finish_job.py jobs/$1 --music $2 --music-start $3 --ceiling -2.5 > jobs/$1/build/finish.log 2>&1
grep -E "PASS|FAIL|black|voice to|DONE|speech \||lowest" jobs/$1/build/finish.log
