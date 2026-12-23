#!/usr/bin/env bash
# Project only. No signing credentials, provisioning profiles or IPA.
set -euo pipefail
out="$PWD/build/ios"
mkdir -p "$out"
if test -e "$out/OneMillionLeft.xcodeproj"; then
  echo "Use a clean project output directory for iOS." >&2
  exit 1
fi
saved=$(mktemp)
cp export_presets.cfg "$saved"
trap 'cp "$saved" export_presets.cfg; unlink "$saved"' EXIT
# Godot validates a nonempty team even for a project-only export on Linux.
sed 's/application\/app_store_team_id=""/application\/app_store_team_id="LOCALBUILD"/' "$saved" > export_presets.cfg
godot --headless --export-release iOS "$out/OneMillionLeft.zip"
pbx="$out/OneMillionLeft.xcodeproj/project.pbxproj"
test -s "$pbx" && test -s "$out/OneMillionLeft.pck"
sed -i '/DevelopmentTeam = LOCALBUILD;/d;s/DEVELOPMENT_TEAM = LOCALBUILD;/DEVELOPMENT_TEAM = "";/' "$pbx"
if grep -q LOCALBUILD "$pbx"; then exit 1; fi
