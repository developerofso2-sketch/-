#!/usr/bin/env bash
# Headless test suite (exit 0 = all pass). Log: build/test.log
cd "$(dirname "$0")/.."
mkdir -p build
godot --headless --path . --import >/dev/null 2>&1
godot --headless --path . --fixed-fps 60 res://tests/test_runner.tscn > build/test.log 2>&1
code=$?
grep -E "FAIL|Results" build/test.log
exit $code
