#!/bin/sh
# Builds Barkdown.app next to this file. It holds all it needs, so it can be
# moved to /Applications. With "zip" it also packs it for others to download.
set -eu
cd "$(dirname "$0")"
blood=$(command -v blood || echo "$HOME/.blood/bin/blood")

# Put together aside, so that a failed build leaves the old app alone.
new=$(mktemp -d)
trap 'rm -rf "$new"' EXIT
app="$new/Barkdown.app/Contents"
mkdir -p "$app/MacOS" "$app/Resources/assets"
"$blood" build --release -o "$app/MacOS/Barkdown"
cp -R assets/fonts "$app/Resources/assets/"
cp assets/Barkdown.icns LICENSE "$app/Resources/"
cp -R assets/licenses "$app/Resources/"
cat > "$app/Info.plist" <<'PLIST'
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
  <key>CFBundleExecutable</key><string>Barkdown</string>
  <key>CFBundleIconFile</key><string>Barkdown</string>
  <key>CFBundleIdentifier</key><string>local.barkdown.editor</string>
  <key>CFBundleName</key><string>Barkdown</string>
  <key>CFBundlePackageType</key><string>APPL</string>
  <key>CFBundleShortVersionString</key><string>0.0.1</string>
  <key>LSMinimumSystemVersion</key><string>15.0</string>
  <key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
codesign --force --sign - "$new/Barkdown.app"
rm -rf Barkdown.app
mv "$new/Barkdown.app" .
echo "Built $(pwd)/Barkdown.app"
[ "${1:-}" = zip ] || exit 0

version=$(plutil -extract CFBundleShortVersionString raw Barkdown.app/Contents/Info.plist)
# `ditto` keeps the signature whole, which plain `zip` can break.
ditto -c -k --keepParent Barkdown.app "Barkdown-$version.zip"
echo "Packed $(pwd)/Barkdown-$version.zip"
shasum -a 256 "Barkdown-$version.zip"
