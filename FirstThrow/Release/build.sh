#!/bin/bash
# Builds the game for Mac, Windows, Linux and the browser.
#   Release/build.sh                  all four, with Godot 4.7.2 on your PATH
#   Release/build.sh browser          only one of them: mac, windows, linux or browser
#   GODOT=/path/to/godot Release/build.sh
# Godot needs its export templates for this (Editor > Manage Export Templates).
# The apps land in Release/out as zips. The browser version goes to docs/play, where the website finds it.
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
"$godot" --headless --path $game --script "$PWD/licenses.gd" -- "$out/Licenses.txt" > /dev/null

for one in ${*:-mac windows linux browser}; do
  echo "Building for $one"
  case $one in
    mac)
      "$godot" --headless --path $game --export-release macOS "$file-macOS.zip" > "$out/mac.log" 2>&1
      zip -qj "$file-macOS.zip" "Read me.txt" "$out/Licenses.txt" ;;
    windows)
      rm -f "$file-Windows.zip"
      "$godot" --headless --path $game --export-release Windows "$out/$name.exe" > "$out/windows.log" 2>&1
      zip -qj9m "$file-Windows.zip" "$out/$name.exe"
      zip -qj "$file-Windows.zip" "Read me.txt" "$out/Licenses.txt" ;;
    linux)
      rm -f "$file-Linux.zip"
      "$godot" --headless --path $game --export-release Linux "$out/$name.x86_64" > "$out/linux.log" 2>&1
      zip -qj9m "$file-Linux.zip" "$out/$name.x86_64"
      zip -qj "$file-Linux.zip" "Read me.txt" "$out/Licenses.txt" ;;
    browser)
      rm -rf "$site"
      mkdir -p "$site"
      "$godot" --headless --path $game --export-release Browser "$site/index.html" > "$out/browser.log" 2>&1
      # The engine travels packed, and page.html unpacks it again. The other file is Godot's own picture, which nothing shows.
      gzip -9 -n -c "$site/index.wasm" > "$site/engine.bin"
      rm -f "$site/index.wasm" "$site/index.png"
      cp "$out/Licenses.txt" "$site/licenses.txt" ;;
    *)
      echo "I know mac, windows, linux and browser, but not $one"; exit 1 ;;
  esac
done
ls -lh "$out"/*.zip "$site" 2>/dev/null
