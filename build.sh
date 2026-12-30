#!/bin/zsh
# Builds the app. `./build.sh install` also moves it to the Applications folder and opens it.
# `./build.sh release` makes a zip to share, for both Apple Silicon and Intel Macs.
# Needs only the Xcode command line tools: xcode-select --install
set -e
cd "$(dirname "$0")"

APP_NAME="ClawdNook"
BUNDLE_ID="io.github.mx-huntr.clawdnook"
VERSION="1.0"

APP="$APP_NAME.app"
WORK=$(mktemp -d)
trap 'rm -rf "$WORK"' EXIT

# The macOS 27 command line tools lack the SwiftUI macros, so use the macOS 26 SDK that comes with them.
SDK26="/Library/Developer/CommandLineTools/SDKs/MacOSX26.sdk"
if [[ -z "$SDKROOT" && "$(xcode-select -p)" == */CommandLineTools && -d "$SDK26" ]]; then
  export SDKROOT="$SDK26"
fi

echo "Compiling…"
compile() {
  swiftc -O -swift-version 5 -target "$1-apple-macos13.0" Sources/**/*.swift -o "$2"
}
if [[ "$1" == "release" ]]; then
  compile arm64 "$WORK/arm64"
  compile x86_64 "$WORK/x86_64"
  lipo -create "$WORK/arm64" "$WORK/x86_64" -output "$WORK/$APP_NAME"
else
  compile "$(uname -m)" "$WORK/$APP_NAME"
fi

echo "Drawing the icon…"
"$WORK/$APP_NAME" --icon "$WORK/icon.png"
mkdir "$WORK/icon.iconset"
for size in 16 32 128 256 512; do
  sips -z $size $size "$WORK/icon.png" --out "$WORK/icon.iconset/icon_${size}x${size}.png" >/dev/null
  sips -z $((size * 2)) $((size * 2)) "$WORK/icon.png" --out "$WORK/icon.iconset/icon_${size}x${size}@2x.png" >/dev/null
done

echo "Packaging…"
mkdir -p "$APP/Contents/MacOS" "$APP/Contents/Resources"
mv -f "$WORK/$APP_NAME" "$APP/Contents/MacOS/$APP_NAME"
iconutil -c icns "$WORK/icon.iconset" -o "$APP/Contents/Resources/AppIcon.icns"
cat > "$APP/Contents/Info.plist" <<PLIST
<?xml version="1.0" encoding="UTF-8"?>
<!DOCTYPE plist PUBLIC "-//Apple//DTD PLIST 1.0//EN" "http://www.apple.com/DTDs/PropertyList-1.0.dtd">
<plist version="1.0"><dict>
<key>CFBundleName</key><string>$APP_NAME</string>
<key>CFBundleExecutable</key><string>$APP_NAME</string>
<key>CFBundleIdentifier</key><string>$BUNDLE_ID</string>
<key>CFBundleIconFile</key><string>AppIcon</string>
<key>CFBundlePackageType</key><string>APPL</string>
<key>CFBundleShortVersionString</key><string>$VERSION</string>
<key>CFBundleVersion</key><string>1</string>
<key>LSApplicationCategoryType</key><string>public.app-category.entertainment</string>
<key>LSMinimumSystemVersion</key><string>13.0</string>
<key>LSUIElement</key><true/>
<key>NSHighResolutionCapable</key><true/>
</dict></plist>
PLIST
# A logo picked in the app is stored next to Contents, which cannot be signed. The app puts it back.
rm -f "$APP/Icon"$'\r'
xattr -c "$APP"
codesign --force --sign - "$APP"

if [[ "$1" == "install" ]]; then
  INSTALLED="/Applications/$APP"
  pkill -x "$APP_NAME" && sleep 1 || true
  rm -rf "$INSTALLED"
  mv "$APP" "$INSTALLED"
  open "$INSTALLED"
  echo "Installed: $INSTALLED"
elif [[ "$1" == "release" ]]; then
  rm -f "$APP_NAME.zip"
  ditto -c -k --keepParent "$APP" "$APP_NAME.zip"
  rm -rf "$APP"
  echo "Done: $PWD/$APP_NAME.zip"
else
  echo "Done: $PWD/$APP"
fi
