#!/bin/bash
# Prepares all that filming needs in $PROMO_DIR. Needs blood, swiftc, ffmpeg,
# ImageMagick, git and gh.
set -euo pipefail
kit=$(cd "$(dirname "$0")" && pwd)
repo=$(cd "$kit/../.." && pwd)
# Without /private the title bar shows the long path instead of ~/Notes.
dir=${PROMO_DIR:-/private/tmp/barkdown-promo}
rfcs=8d5464536b47165c6ddc2d51e5667a482b5c164a
mkdir -p "$dir"/{app,home,notes0,out,cap,src}

# The app draws 1.714 times bigger here, so its window is 1920x1200 points, as
# large as in the film: sharp on any display. Only a copy is changed.
mkdir -p "$dir/src/app"
git -C "$repo" archive HEAD | tar -x -C "$dir/src/app"
patch -s -d "$dir/src/app" -p1 < "$kit/bigger.patch"
(cd "$dir/src/app" && "$(command -v blood || echo "$HOME/.blood/bin/blood")" build --release -o "$dir/app/Barkdown")
cp -R "$repo/assets" "$dir/app/"

cp "$kit"/notes/*.md "$dir/notes0/"
magick -background none "$kit/art/tatras.svg" "$dir/notes0/tatras.png"
if [ ! -d "$dir/src/rfcs" ]; then
    git init -q "$dir/src/rfcs"
    git -C "$dir/src/rfcs" fetch -q --depth 1 https://github.com/rust-lang/rfcs.git "$rfcs"
    git -C "$dir/src/rfcs" checkout -q FETCH_HEAD
fi
# The caption of the long file names its size: change both together.
python3 "$kit/rfcs.py" "$dir/src/rfcs" "$dir/notes0/rust-rfcs.md"

cp "$kit"/art/buttons-*.png "$dir/cap/"
gh api -H "Accept: application/vnd.github.raw" repos/anomalyco/blood/contents/docs/assets/blood.svg > "$dir/cap/blood.svg"
magick -background none -density 600 "$dir/cap/blood.svg" -resize 1200x "$dir/cap/blood-logo.png"
for tool in rec captions pointer; do swiftc -O "$kit/$tool.swift" -o "$dir/$tool"; done
cd "$dir"
./captions app/assets/fonts cap app/assets/Barkdown.icns
./pointer
echo "Ready in $dir"
