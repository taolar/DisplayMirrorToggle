#!/usr/bin/env bash
set -euo pipefail

REPO_DIR="$(cd "$(dirname "$0")/.." && pwd)"
DIST_DIR="$REPO_DIR/dist"
APP_BUNDLE="$DIST_DIR/屏幕镜像开关.app"

mkdir -p "$DIST_DIR"
rm -rf "$APP_BUNDLE"

echo "Building AppleScript app wrapper..."
osacompile -o "$APP_BUNDLE" "$REPO_DIR/ScreenMirrorToggle.applescript"

echo "Compiling DisplayMirrorToggle Swift helper..."
swiftc -O "$REPO_DIR/DisplayMirrorToggle.swift" -o "$APP_BUNDLE/Contents/Resources/DisplayMirrorToggle"
chmod +x "$APP_BUNDLE/Contents/Resources/DisplayMirrorToggle"

echo "Built: $APP_BUNDLE"
