#!/usr/bin/env bash
# One-time setup: fetches SDL2 + SDL2_mixer (not bundled) and SDL's Java glue.
# Needs curl and tar. Works on macOS / Linux / Git Bash on Windows.
set -euo pipefail
SDL_VER="${SDL_VER:-2.30.0}"        # needs >= 2.28.4 for Android 14
MIXER_VER="${MIXER_VER:-2.8.0}"
cd "$(dirname "$0")"
CPP=app/src/main/cpp
JAVA=app/src/main/java/org/libsdl/app
tmp="$(mktemp -d)"; trap 'rm -rf "$tmp"' EXIT

fetch() { # name url dest
  echo ">> $1"
  curl -fL --retry 3 -o "$tmp/$1.tgz" "$2"
  mkdir -p "$tmp/$1"
  # Skip the Xcode/VisualC folders: they hold macOS framework symlinks that Windows tar can't create.
  tar -xzf "$tmp/$1.tgz" -C "$tmp/$1" --strip-components=1 \
      --exclude='*/Xcode*' --exclude='*/VisualC*' --exclude='*/Xcode-iOS*' \
      || echo "   (tar reported non-fatal warnings, continuing)"
  [ -f "$tmp/$1/CMakeLists.txt" ] || { echo "extract failed for $1"; exit 1; }
  rm -rf "$3" && mv "$tmp/$1" "$3"
}

fetch SDL2 "https://github.com/libsdl-org/SDL/releases/download/release-$SDL_VER/SDL2-$SDL_VER.tar.gz" "$CPP/SDL2"
fetch SDL2_mixer "https://github.com/libsdl-org/SDL_mixer/releases/download/release-$MIXER_VER/SDL2_mixer-$MIXER_VER.tar.gz" "$CPP/SDL2_mixer"

mkdir -p "$JAVA"
cp "$CPP"/SDL2/android-project/app/src/main/java/org/libsdl/app/*.java "$JAVA"/
echo ">> SDL Java glue copied to $JAVA"

if command -v gradle >/dev/null 2>&1; then
  gradle wrapper --gradle-version 8.7 >/dev/null && echo ">> gradle wrapper created"
else
  echo ">> (no 'gradle' found: Android Studio will fetch Gradle itself; or run 'gradle wrapper' later)"
fi
echo "Done. Open this folder in Android Studio, or run: ./gradlew assembleDebug"
