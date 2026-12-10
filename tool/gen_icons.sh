#!/usr/bin/env bash
# Regenerates the application icons for Linux, Windows and macOS from the SVG
# sources. Run from anywhere:
#
#   nix shell nixpkgs#librsvg nixpkgs#imagemagick nixpkgs#libicns -c tool/gen_icons.sh
set -euo pipefail
cd "$(dirname "$0")/.."

id=dev.leogouveia.Seaman
full=linux/packaging/icons/$id.svg
small=packaging/icon/seaman-small.svg
hicolor=linux/packaging/icons/hicolor
iconset=packaging/macos/AppIcon.appiconset

tmp=$(mktemp -d)
trap 'rm -rf "$tmp"' EXIT

# render <size> <output> [viewBox]
# Sizes up to 32 px use the simplified drawing. A viewBox changes the margin
# around the shape.
render() {
  local src=$full
  if (($1 <= 32)); then src=$small; fi
  if [[ -n ${3:-} ]]; then
    sed "s/viewBox=\"0 0 128 128\"/viewBox=\"$3\"/" "$src" >"$tmp/source.svg"
    src=$tmp/source.svg
  fi
  rsvg-convert -w "$1" -h "$1" "$src" -o "$2"
}

# Linux: hicolor theme PNGs next to the scalable SVG.
for size in 16 24 32 48 64 128 256 512; do
  mkdir -p "$hicolor/${size}x$size/apps"
  render "$size" "$hicolor/${size}x$size/apps/$id.png"
done

# Windows: one multi-resolution .ico, with less margin than on Linux.
mkdir -p packaging/windows
ico=()
for size in 16 20 24 32 40 48 64 256; do
  render "$size" "$tmp/win-$size.png" "4 4 120 120"
  ico+=("$tmp/win-$size.png")
done
magick "${ico[@]}" packaging/windows/app_icon.ico

# macOS: the shape covers 824 of 1024 px, as in Apple's icon grid (the system
# does not add the margin). File names match the Flutter macOS runner.
# The two drawings have different body sizes, hence one viewBox for each.
mac_box="-5.6 -5.6 139.2 139.2"
mac_box_small="-10.6 -10.6 149.2 149.2"
mkdir -p "$iconset"
for size in 16 32 64 128 256 512 1024; do
  box=$mac_box
  if ((size <= 32)); then box=$mac_box_small; fi
  render "$size" "$iconset/app_icon_$size.png" "$box"
done

{
  printf '{\n  "images": [\n'
  separator=''
  for points in 16 32 128 256 512; do
    for scale in 1 2; do
      printf '%b    { "idiom": "mac", "size": "%sx%s", "scale": "%sx", "filename": "app_icon_%s.png" }' \
        "$separator" "$points" "$points" "$scale" "$((points * scale))"
      separator=',\n'
    done
  done
  printf '\n  ],\n  "info": { "version": 1, "author": "xcode" }\n}\n'
} >"$iconset/Contents.json"

# png2icns picks the icon type from the pixel size; 64 px has none.
png2icns packaging/macos/AppIcon.icns \
  "$iconset"/app_icon_{16,32,128,256,512,1024}.png
