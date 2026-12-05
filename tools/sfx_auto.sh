#!/usr/bin/env bash
# Sound design pipeline: picture -> event map -> real SFX -> checked MP4 + separate SFX track.
#
#   bash tools/sfx_auto.sh draft VIDEO.mp4 JOB_DIR [--hf HYPERFRAMES_PROJECT] [--cues EVENTS.json]
#        1-2. look at the film (frames + spectrogram), share of voice/music, event map with timecodes and frames
#             -> JOB_DIR/look_*.png, JOB_DIR/moments/, JOB_DIR/cues.json (a DRAFT: Claude edits it from the frames)
#   bash tools/sfx_auto.sh mix   VIDEO.mp4 JOB_DIR [--music]
#        3-8. pick + place real sounds (voice-safe, music ducked when --music), critique, levels,
#             hard QA (picture identical, sync, original kept, no clipping)
#             -> JOB_DIR/result/<name>_sfx.mp4, <name>_sfx_sfx_track.wav, cue report, critique.txt, qa.json
# Missing sounds: make them with earshot (earshot make / earshot build) into sfx_library/<category>/, then
#   python3 ~/.claude/skills/real-sfx/scripts/build_index.py   and run `mix` again.
set -euo pipefail
RS=~/.claude/skills/real-sfx/scripts
ROOT="$(cd "$(dirname "$0")/.." && pwd)"
cmd=$1; video=$(realpath "$2"); job=$(realpath -m "$3"); shift 3
name=$(basename "${video%.*}")
mkdir -p "$job"
HF=""; CUES=""; MUSIC=""; TARGET=""
while [ $# -gt 0 ]; do case $1 in
  --hf) HF=$(realpath "$2"); shift 2;; --cues) CUES=$(realpath "$2"); shift 2;; --music) MUSIC=1; shift;; --lufs) TARGET=$2; shift 2;;
  *) echo "unknown $1"; exit 2;; esac; done

case $cmd in
draft)
  python3 "$RS/look.py" "$video" --out "$job/look" >/dev/null
  python3 "$RS/listen.py" voice "$video" | tee "$job/voice_music.json"
  if [ -n "$CUES" ]; then
    python3 "$RS/from_cues.py" "$CUES" --video "$video" --out "$job/cues.json"
  elif [ -n "$HF" ]; then
    python3 "$RS/from_hyperframes.py" "$HF" --out "$job/moments.json"
    python3 "$RS/suggest_cues.py" "$job/moments.json" --out "$job/cues.json"
  else
    python3 "$RS/find_moments.py" "$video" --out "$job/moments" --fine
    python3 "$RS/look.py" --moments "$job/moments/moments.json" --out "$job/moments.png" >/dev/null || true
    python3 "$RS/suggest_cues.py" "$job/moments/moments.json" --out "$job/cues.json"
  fi
  echo "DRAFT: $job/cues.json  — review against $job/look_*.png and the moment frames before mixing"
  ;;
mix)
  out="$job/result/${name}_sfx.mp4"; mkdir -p "$job/result"
  flags=(--voice-safe --ceiling-db -1.0 ${TARGET:+--target-lufs $TARGET}); [ -n "$MUSIC" ] && flags+=(--duck)
  python3 "$RS/mix.py" "$job/cues.json" --out "$out" "${flags[@]}" | tee "$job/mix.log"
  rc="$job/result/${name}_sfx_resolved_cues.json"; trk="$job/result/${name}_sfx_sfx_track.wav"
  python3 "$RS/critique.py" "$rc" "$trk" > "$job/critique.txt" 2>&1 || true
  python3 "$RS/levels.py" "$rc" "$trk" --json "$job/levels.json" >/dev/null 2>&1 || true
  grep -E "^\*\*(OK|FIX)|lowest axis" "$job/critique.txt" || true
  python3 "$ROOT/tools/sfx_qa.py" "$video" "$out" --sfx "$trk" --json "$job/qa.json"
  python3 "$ROOT/tools/sfx_credits.py" "$rc" -o "$job/result/credits.txt"
  echo "RESULT: $out"; echo "SFX TRACK: $trk"
  ;;
*) echo "usage: sfx_auto.sh draft|mix VIDEO JOB_DIR [...]"; exit 2;;
esac
