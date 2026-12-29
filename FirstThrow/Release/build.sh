#!/bin/bash
# Builds the game for Mac, Windows, Linux and the browser.
#   Release/build.sh                  all four, with Godot 4.7.2 on your PATH
#   Release/build.sh browser          only one of them: mac, windows, linux or browser
#   GODOT=/path/to/godot Release/build.sh
# Godot needs its export templates for this (Editor > Manage Export Templates).
# Each app lands in Release/out as one file. The browser version goes to docs/play, where the website finds it.
# On Linux, the Mac file also needs mkfs.hfsplus (the package hfsprogs) and the tools hfsplus and dmg,
# which Firefox is packed with: https://github.com/mozilla/libdmg-hfsplus
set -e
cd "$(dirname "$0")"
godot="${GODOT:-godot}"
game=../Game
out="$PWD/out"
site="$(cd ../../docs && pwd)/play"
name="The Sun Is Loaded"
file="$out/The-Sun-Is-Loaded"
mkdir -p "$out"
"$godot" --headless --path $game --import > /dev/null 2>&1

for one in ${*:-mac windows linux browser}; do
  echo "Building for $one"
  case $one in
    mac)
      "$godot" --headless --path $game --export-release macOS "$out/app.zip" > "$out/mac.log" 2>&1
      # What the window shows: the game, a way into Applications and the picture behind them.
      disk="$out/disk"
      rm -rf "$disk" "$out/disk.hfs" "$file.dmg"
      mkdir -p "$disk/.background"
      unzip -q "$out/app.zip" -d "$disk"
      mv "$disk"/*.app "$disk/$name.app"
      ln -s /Applications "$disk/Applications"
      cp mac/background.tiff "$disk/.background/"
      cp mac/DS_Store "$disk/.DS_Store"
      cp "$disk/$name.app/Contents/Resources/icon.icns" "$disk/.VolumeIcon.icns"
      if command -v hdiutil > /dev/null; then
        hdiutil create -quiet -volname "$name" -srcfolder "$disk" -fs HFS+ -format UDZO "$file.dmg"
      else
        truncate -s "$(($(du -sm "$disk" | cut -f1)+12))M" "$out/disk.hfs"
        mkfs.hfsplus -v "$name" "$out/disk.hfs" > /dev/null
        hfsplus "$out/disk.hfs" addall "$disk" --symlinks clone_link > /dev/null
        hfsplus "$out/disk.hfs" attr / C > /dev/null
        dmg --compression zlib --level 9 build "$out/disk.hfs" "$file.dmg" > /dev/null
      fi
      rm -rf "$disk" "$out/disk.hfs" "$out/app.zip" ;;
    windows)
      "$godot" --headless --path $game --export-release Windows "$file.exe" > "$out/windows.log" 2>&1 ;;
    linux)
      "$godot" --headless --path $game --export-release Linux "$file.x86_64" > "$out/linux.log" 2>&1 ;;
    browser)
      rm -rf "$site"
      mkdir -p "$site"
      "$godot" --headless --path $game --export-release Browser "$site/index.html" > "$out/browser.log" 2>&1
      # The engine travels packed. The models are in packs of their own, one for each dimension, in pieces of 40 MiB,
      # because GitHub takes no file above 100. page.html puts them together again. A pack only changes when its models do.
      # index.png is Godot's own picture, which nothing shows.
      gzip -9 -n -c "$site/index.wasm" > "$site/engine.bin"
      rm -f "$site/index.wasm" "$site/index.png"
      rm -rf "$out/packs"
      mkdir -p "$out/packs"
      "$godot" --headless --path $game --script "$PWD/packs.gd" -- "$out/packs" > "$out/packs.log" 2>&1
      list=""
      for pack in "$site/index.pck" $(sed -n 's/^\([a-z]*\): .*bytes$/\1/p' "$out/packs.log" | sed "s#.*#$out/packs/&.pck#"); do
        one="$(basename "$pack" .pck)"
        [ "$one" = index ] || split -b 40m "$pack" "$site/$one-"
        list="$list${list:+, }\"$one\": [$(wc -c < "$pack" | tr -d ' '), \"$( (md5sum "$pack" 2>/dev/null || md5 -q "$pack") | cut -c1-8)\"]"
      done
      sed -i.old "s#/\*PACKS\*/{}#{ $list }#" "$site/index.html"
      rm -rf "$site/index.html.old" "$out/packs"
      "$godot" --headless --path $game --script "$PWD/licenses.gd" -- "$site/licenses.txt" > /dev/null ;;
    *)
      echo "I know mac, windows, linux and browser, but not $one"; exit 1 ;;
  esac
done
ls -lh "$out"
if [ -d "$site" ]; then ls -lh "$site"; fi
