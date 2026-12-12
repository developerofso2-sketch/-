#!/usr/bin/env bash
# All headless test suites (exit 0 = all pass). Logs in build/.
cd "$(dirname "$0")/.."
mkdir -p build
godot --headless --path . --import >/dev/null 2>&1
code=0
for t in test_runner test_menu_flow test_campaign test_combat test_missions; do
  godot --headless --path . --fixed-fps 60 res://tests/$t.tscn > build/$t.log 2>&1 || code=1
  grep -E "FAIL|Results|passed," build/$t.log | tail -3
done
exit $code
