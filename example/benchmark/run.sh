#!/usr/bin/env bash
# Builds the benchmark for macOS in profile mode, runs it and prints its table.
set -euo pipefail
cd "$(dirname "$0")/.."

# Flutter's macOS build rewrites these. Put them back as they were, with any
# edits the user had.
tmp=$(mktemp -d)
rewritten=(
  macos/Runner/AppDelegate.swift
  macos/Runner.xcodeproj/project.pbxproj
  macos/Runner.xcodeproj/xcshareddata/xcschemes/Runner.xcscheme
)
tar -cf "$tmp/macos.tar" "${rewritten[@]}"
trap 'tar -xf "$tmp/macos.tar"' EXIT

# Xcode 27 rejects the macOS 10.15 target the example asks for, and its lipo
# rejects the way Flutter 3.44 checks a universal build.
FLUTTER_XCODE_MACOSX_DEPLOYMENT_TARGET=12.0 FLUTTER_XCODE_ARCHS=$(uname -m) \
  ${FLUTTER:-fvm flutter} build macos --profile -t benchmark/frame_times.dart

# `open` succeeds even when the app fails, so look for the table.
open -W -n --stdout "$tmp/out" --stderr "$tmp/err" \
  build/macos/Build/Products/Profile/floating_bottom_bar.app
grep -q '^| bar ' "$tmp/out" || { cat "$tmp/err" >&2; exit 1; }
grep -v '^flutter:' "$tmp/out"
