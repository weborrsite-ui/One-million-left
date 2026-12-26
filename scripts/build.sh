#!/usr/bin/env bash
set -euo pipefail
mkdir -p build
godot --headless --export-release Windows "$PWD/build/OneMillionLeft.exe"
file build/OneMillionLeft.exe | grep -q 'PE32+'
(cd build && sha256sum OneMillionLeft.exe > SHA256SUMS)
