#!/usr/bin/env bash
# Add bridge AAR to the official Godot Gradle Android build template.
set -euo pipefail
umask 077
cd "$(dirname "$0")/.."
project="$PWD"
template="${GODOT_ANDROID_SOURCE:-${XDG_DATA_HOME:-$HOME/.local/share}/godot/export_templates/4.7.2.stable/android_source.zip}"
sdk="${ANDROID_HOME:-${ANDROID_SDK_ROOT:-$HOME/Android/Sdk}}"
platform="$sdk/platforms/android-36/android.jar"
test -f "$template" || { echo "GODOT_ANDROID_SOURCE must point to the Godot 4.7.2 android_source.zip template." >&2; exit 1; }
test -f "$platform" || { echo "Set ANDROID_HOME to the SDK containing platforms/android-36." >&2; exit 1; }
# Generated build location only. Do not overwrite existing developer files.
if [[ ! -e android/build ]]; then
    mkdir -p android/build
    unzip -q "$template" -d android/build
    touch android/build/.fairways-template-4.7.2
    printf '4.7.2.stable\n' > android/.build_version
    touch android/build/.gdignore
fi
test -e android/build/.fairways-template-4.7.2 || { echo "Use a clean worktree or an existing generated Fairways Android build." >&2; exit 1; }
# The template AAR already contains compiled native engine libraries. An installed NDK
# is only needed by AGP's packaging tasks; allow the known available NDK for that step.
if [[ -n "${ANDROID_PACKAGING_NDK:-}" ]]; then
    [[ "$ANDROID_PACKAGING_NDK" =~ ^[0-9]+\.[0-9]+\.[0-9]+$ ]]
    test -d "$sdk/ndk/$ANDROID_PACKAGING_NDK"
    sed -i -E "s/(ndkVersion[[:space:]]*:[[:space:]]*)'[0-9.]+',/\1'$ANDROID_PACKAGING_NDK',/" android/build/config.gradle
fi
test -f android/build/libs/debug/godot-lib.template_debug.aar
mkdir -p "${XDG_CACHE_HOME:-$HOME/.cache}/touch-fairways"
dep="${XDG_CACHE_HOME:-$HOME/.cache}/touch-fairways/zxing-core-3.5.3.jar"
scratch=$(mktemp -d "${TMPDIR:-/tmp}/fairways-media.XXXXXX")
trap 'rm -rf -- "$scratch"' EXIT
checksum=8d8064c1636fdaef7189dd9055c7d59950a8940a12f2293956446ec3c109fd82
if ! printf '%s  %s\n' "$checksum" "$dep" | sha256sum -c --status 2>/dev/null; then
    curl -fLsS --retry 3 --max-time 50 https://repo.maven.apache.org/maven2/com/google/zxing/core/3.5.3/core-3.5.3.jar -o "$scratch/zxing.jar"
    printf '%s  %s\n' "$checksum" "$scratch/zxing.jar" | sha256sum -c --status
    cp "$scratch/zxing.jar" "$dep"
fi
unzip -p android/build/libs/debug/godot-lib.template_debug.aar classes.jar > "$scratch/godot.jar"
mkdir -p "$scratch/classes" "$scratch/aar/libs" "$scratch/aar/assets/touch_media_licenses"
javac --release 17 -encoding UTF-8 -classpath "$scratch/godot.jar:$platform:$dep" \
    -d "$scratch/classes" platform/android/media/src/*.java
(cd "$scratch/classes"; zip -q -r "$scratch/aar/classes.jar" .)
cp platform/android/media/AndroidManifest.xml "$scratch/aar/"
cp "$dep" "$scratch/aar/libs/zxing-core-3.5.3.jar"
cp studio_licenses/ZXING-{APACHE-2.0,NOTICE}.txt "$scratch/aar/assets/touch_media_licenses/"
touch "$scratch/aar/R.txt"
(cd "$scratch/aar"; zip -q -r "$scratch/touch-media.aar" .)
for variant in debug release; do
    install -m 0644 "$scratch/touch-media.aar" "$project/android/build/libs/$variant/touch-media.aar"
done
printf 'Prepared Android bridge in %s/android/build\n' "$project"
