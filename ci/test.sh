#!/usr/bin/env bash
set -euo pipefail
# Godot can exit successfully after a script error. Check logs as well.
check() {
  local expected=$1 log="$RUNNER_TEMP/godot-test.log"
  shift
  timeout 180 godot --headless --path . "$@" 2>&1 | tee "$log"
  if grep -Eq 'ERROR:|^FAIL' "$log" || ! grep -Fq "$expected" "$log"; then
    echo "Godot did not pass $expected" >&2
    exit 1
  fi
}
check 'Godot Engine' --import
check 'PASS • route' --fixed-fps 60 res://tests/run_tests.tscn
for mode in write read; do
  check 'PASS session' --fixed-fps 60 res://tests/session.tscn -- "--$mode"
done
