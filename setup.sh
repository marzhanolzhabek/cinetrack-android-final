#!/usr/bin/env bash
set -euo pipefail
SRC="$(cd "$(dirname "$0")" && pwd)"
TARGET="${1:-$SRC/../cinetrack_final}"
if [[ -e "$TARGET" ]]; then echo "Target already exists: $TARGET. Nothing overwritten."; exit 1; fi
flutter create --platforms=android,web --org kz.narxoz --project-name cinetrack_final "$TARGET"
cd "$TARGET"
rm -f test/widget_test.dart
cp -R "$SRC/lib/." lib/
cp -R "$SRC/assets" "$SRC/tools" .
cp -R "$SRC/test/." test/
cp "$SRC/pubspec.yaml" "$SRC/README.md" "$SRC/DEFENSE.md" .
python3 tools/configure_android.py
flutter pub get
dart run flutter_launcher_icons
dart run flutter_native_splash:create
dart format lib test
printf '\nCreated at %s\nRun: flutter analyze && flutter test\nWeb: flutter run -d web-server\nAndroid: flutter devices; flutter run -d DEVICE_ID\n' "$PWD"
