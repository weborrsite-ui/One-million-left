#!/usr/bin/env bash
set -euo pipefail
log=$(mktemp)
trap 'unlink "$log"' EXIT
timeout 120 godot --headless --script tests/suite.gd 2>&1 | tee "$log"
grep -q 'CHECKS .* FAILED 0' "$log"
if grep -qE 'SCRIPT ERROR|^ERROR:' "$log"; then exit 1; fi
timeout 100 godot --headless --script tests/economy.gd 2>&1 | tee "$log"
grep -q 'miss=0.003' "$log"
if grep -qE 'SCRIPT ERROR|^ERROR:' "$log"; then exit 1; fi
