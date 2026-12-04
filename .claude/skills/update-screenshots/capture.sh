#!/usr/bin/env bash
# Capture a store/docs screenshot from an emulator.
#
#   capture.sh <adb-serial> <output.png>
#
# Waits a few seconds first so the "MCP controlling" banner shown by the
# remote-control MCP server during an action has faded out of the frame,
# then writes a full-resolution PNG plus a 25% preview JPEG next to it
# (<output>.preview.jpg) to check the shot without loading the full image.
set -euo pipefail

serial="$1"
out="$2"

mkdir -p "$(dirname "$out")"
sleep 4
adb -s "$serial" exec-out screencap -p > "$out"
magick "$out" -resize 25% "${out%.png}.preview.jpg"
magick identify -format '%f %wx%h\n' "$out"
