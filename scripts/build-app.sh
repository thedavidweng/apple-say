#!/bin/bash
set -euo pipefail

project_root="$(cd "$(dirname "$0")/.." && pwd)"
cd "$project_root"
swift build --configuration release -c release -Xswiftc -Osize -Xlinker -dead_strip
binary_directory="$(swift build --configuration release --show-bin-path)"
application="$project_root/build/Apple Say.app"
rm -rf "$application"
mkdir -p "$application/Contents/MacOS" "$application/Contents/Resources"
cp "$binary_directory/AppleSay" "$application/Contents/MacOS/AppleSay"
strip -x "$application/Contents/MacOS/AppleSay"
mkdir -p "$application/Contents/Frameworks"
ditto "$binary_directory/Sparkle.framework" "$application/Contents/Frameworks/Sparkle.framework"
# Sparkle's XPC services exist for sandboxed apps only.
rm -rf "$application/Contents/Frameworks/Sparkle.framework/XPCServices" \
  "$application/Contents/Frameworks/Sparkle.framework/Versions/B/XPCServices"
# Removing the XPC services invalidates Sparkle's own signature, so the
# remaining executables are ad-hoc re-signed innermost first.
sparkle_framework="$application/Contents/Frameworks/Sparkle.framework"
for component in "$sparkle_framework/Versions/B/Autoupdate" "$sparkle_framework/Versions/B/Updater.app" "$sparkle_framework"; do
  if [ -e "$component" ]; then
    codesign --force --sign - "$component"
  fi
done
cp "$project_root/Resources/Info.plist" "$application/Contents/Info.plist"
xcrun actool \
    --compile "$application/Contents/Resources" \
    --platform macosx \
    --minimum-deployment-target 14.0 \
    --target-device mac \
    --app-icon AppIcon \
    --output-partial-info-plist "$application/Contents/icon-info.plist" \
    "$project_root/Resources/AppIcon.icon"
/usr/libexec/PlistBuddy -c "Merge '$application/Contents/icon-info.plist'" "$application/Contents/Info.plist"
rm "$application/Contents/icon-info.plist"
for localization in "$project_root"/Resources/*.lproj; do
    ditto "$localization" "$application/Contents/Resources/$(basename "$localization")"
done
xattr -cr "$application"
codesign --force --sign - "$application"
printf '%s\n' "$application"
