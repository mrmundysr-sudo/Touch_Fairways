#!/usr/bin/env bash
set -euo pipefail
if [ "$(uname -s)" != "Darwin" ] || ! xcodebuild -version >/dev/null 2>&1; then
  echo "Use macOS with Xcode and Godot 4.7.2 export templates."; exit 1
fi
: "${APPLE_TEAM_ID:?Set APPLE_TEAM_ID to your Apple Developer team ID.}"
if [[ ! "$APPLE_TEAM_ID" =~ ^[A-Z0-9]{10}$ ]]; then echo "Invalid Apple Team ID"; exit 2; fi
GODOT_BIN="${GODOT_BIN:-godot}"
root="$(cd "$(dirname "$0")/.." && pwd)"
out="${1:-$root/build/ios}"
mkdir -p "$out"
out="$(cd "$out" && pwd)"
temporary="$(mktemp -d)"
trap 'rm -rf -- "$temporary"' EXIT
cp "$root"/{project.godot,main.tscn,fairways.gd,round.gd,icon.svg,export_presets.cfg} "$temporary/"
sed -i '' "s|application/app_store_team_id=\"\"|application/app_store_team_id=\"$APPLE_TEAM_ID\"|" "$temporary/export_presets.cfg"
"$GODOT_BIN" --headless --path "$temporary" --editor --import
"$GODOT_BIN" --headless --path "$temporary" --export-release iOS "$out/TouchFairways.xcodeproj"
test -f "$out/TouchFairways.xcodeproj/project.pbxproj"
xcodebuild -project "$out/TouchFairways.xcodeproj" -scheme TouchFairways -sdk iphoneos \
  -configuration Release -derivedDataPath "$out/DerivedData" CODE_SIGNING_ALLOWED=NO CODE_SIGNING_REQUIRED=NO build
echo "Unsigned iPhone build verified. Open TouchFairways.xcodeproj in Xcode for signing and installation."
