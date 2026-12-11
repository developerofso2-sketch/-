#!/usr/bin/env bash
# Headless functional tests (80+ checks) and, with --screens, visual QA screenshots.
set -uo pipefail
cd "$(dirname "$0")/.."
godot --headless --path . --import >/dev/null 2>&1 || true
timeout 400 godot --headless --path . res://tests/test_runner.tscn 2>&1 | grep -E "PASS|FAIL|RESULT|--|missing|reached"
code=${PIPESTATUS[0]}
if [ "${1:-}" = "--screens" ]; then
  out=${2:-/tmp/crossfire_qa}; mkdir -p "$out"
  for r in 2400x1080:phone20x9 1920x1080:phone16x9 2048x1536:tablet4x3; do
    xvfb-run -a -s "-screen 0 ${r%%:*}x24" godot --rendering-driver opengl3 --path . --resolution ${r%%:*} \
      res://tests/qa_screens.tscn -- "$out" "${r##*:}" >/dev/null 2>&1
  done
  echo "screenshots in $out"
fi
exit $code
