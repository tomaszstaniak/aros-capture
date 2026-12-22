#!/bin/sh
# Builds the Workbench icons, each with a normal and a selected picture, from
# assets/icon with scripts/mkicon.py. Output: build/icon/
set -eu
repo=$(CDPATH= cd -- "$(dirname -- "$0")/.." && pwd)
src="$repo/assets/icon"
out="$repo/build/icon"
mkdir -p "$out"
icon() { # picture output options...
  picture=$1; info=$2; shift 2
  python3 "$repo/scripts/mkicon.py" "$src/$picture.png" "$src/$picture-selected.png" "$out/$info.info" "$@"
}
icon AROSCapture AROSCapture --stack 65536
icon AddToDockbar AddToDockbar --stack 32768
icon ReadMe ReadMe --project SYS:Utilities/MultiView
icon drawer drawer --drawer 120,80,360,160
(cd "$out" && shasum -a 256 AROSCapture.info drawer.info ReadMe.info AddToDockbar.info)
