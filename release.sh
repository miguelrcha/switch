#!/bin/zsh
# Gera dist/Switch.zip (app universal: Apple Silicon + Intel) para publicar nos Releases.
set -e
cd "$(dirname "$0")"

swift build -c release --arch arm64
swift build -c release --triple x86_64-apple-macosx14.0

rm -rf dist && mkdir -p dist/Switch.app/Contents/MacOS dist/Switch.app/Contents/Resources
APP=dist/Switch.app
lipo -create .build/arm64-apple-macosx/release/Switch .build/x86_64-apple-macosx/release/Switch \
     -output "$APP/Contents/MacOS/Switch"
cp Info.plist "$APP/Contents/Info.plist"
cp Assets/AppIcon.icns "$APP/Contents/Resources/AppIcon.icns"
codesign --force --sign - "$APP"   # ad-hoc (o app não é notarizado)

ditto -c -k --keepParent "$APP" dist/Switch.zip
lipo -archs "$APP/Contents/MacOS/Switch"
echo "Pronto: dist/Switch.zip"
