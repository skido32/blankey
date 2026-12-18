#!/bin/sh
set -e
cd "$(dirname "$0")"
rm -rf Blankey.app
mkdir -p Blankey.app/Contents/MacOS
cp Info.plist Blankey.app/Contents/
swiftc -O -parse-as-library main.swift -o Blankey.app/Contents/MacOS/Blankey
echo "built: $(pwd)/Blankey.app"
