#!/usr/bin/env bash
set -euo pipefail
: "${APPLE_TEAM_ID:?Provide the studio Apple Developer team.}"
[[ "$APPLE_TEAM_ID" =~ ^[A-Z0-9]{10}$ ]]
VERSION="${APP_VERSION:-0.1.38}"
BUILD="${APP_BUILD_NUMBER:-39}"
[[ "$VERSION" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ && "$BUILD" =~ ^[1-9][0-9]{0,9}$ ]]
GODOT_BIN="${GODOT_BIN:-godot}"
root="$(cd "$(dirname "$0")/.." && pwd)"
out="${1:-$root/build/ios}"
mkdir -p "$out"; out="$(cd "$out" && pwd)"
# Export the full Godot project, not a subset of the scripts and art.
temp="$(mktemp -d)"
trap 'rm -rf -- "$temp"' EXIT
tar -C "$root" --exclude=.git --exclude=.github --exclude=.godot --exclude=build --exclude=android --exclude=.touch-uploads -cf - . | tar -C "$temp" -xf -
python3 - "$temp/export_presets.cfg" <<PY
import re,sys
p=sys.argv[1]
s=open(p).read()
start=s.index("[preset.1.options]")
values={"application/app_store_team_id":"$APPLE_TEAM_ID","application/short_version":"$VERSION","application/version":"$BUILD"}
for k,v in values.items():
 s=s[:start]+re.sub(r"(?m)^"+re.escape(k)+r'=.*$',lambda _: k+'="'+v+'"',s[start:],count=1)
open(p,'w').write(s)
PY
"$GODOT_BIN" --headless --path "$temp" --editor --import --quit
"$GODOT_BIN" --headless --path "$temp" --script res://tests/play.gd || exit $?
"$GODOT_BIN" --headless --path "$temp" --script res://tests/polish_qa.gd || exit $?
if [[ "$(uname -s)" == Darwin ]]; then
  "$GODOT_BIN" --headless --path "$temp" --export-release iOS "$out/TouchFairways.ipa"
  test -s "$out/TouchFairways.xcodeproj/project.pbxproj"
else
  "$GODOT_BIN" --headless --path "$temp" --export-release iOS "$out/TouchFairways.zip"
  test -s "$out/TouchFairways.zip" || test -s "$out/TouchFairways.xcodeproj/project.pbxproj"
fi
