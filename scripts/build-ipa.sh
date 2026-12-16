#!/usr/bin/env bash
# Build the personal iOS fork on a GitHub-hosted Mac. No Apple account is used
# by this script: AltStore signs the resulting IPA locally on Windows.
set -Eeuo pipefail

root="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
project="$root/apps/ios/another-iptv-player.xcodeproj"
derived="$root/.build-ios"
packages="$derived/SourcePackages"
out="$root/output"
mkdir -p "$out" "$derived"
rm -f "$out/NovaStream.ipa"
exec > >(tee "$out/build.log") 2>&1

cd "$root"
echo "=== Toolchain ==="
xcodebuild -version
xcodebuild -showsdks

echo "=== Build iOS ARM64 (original pinned Swift packages) ==="
xcodebuild \
  -project "$project" \
  -scheme another-iptv-player \
  -configuration Release \
  -destination 'generic/platform=iOS' \
  -sdk iphoneos \
  -derivedDataPath "$derived" \
  -clonedSourcePackagesDirPath "$packages" \
  -disableAutomaticPackageResolution \
  ARCHS=arm64 \
  CODE_SIGNING_ALLOWED=NO \
  CODE_SIGNING_REQUIRED=NO \
  CODE_SIGN_IDENTITY= \
  DEVELOPMENT_TEAM= \
  build

app="$derived/Build/Products/Release-iphoneos/another-iptv-player.app"
plist="$app/Info.plist"
test -d "$app"
test -f "$plist"
display_name=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleDisplayName' "$plist")
bundle_id=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleIdentifier' "$plist")
executable=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleExecutable' "$plist")
platform=$(/usr/libexec/PlistBuddy -c 'Print :CFBundleSupportedPlatforms:0' "$plist")
test "$display_name" = "NovaStream"
test "$bundle_id" = "com.novastream.personalplayer"
test "$platform" = "iPhoneOS"
test -x "$app/$executable"
/usr/bin/lipo -archs "$app/$executable" | grep -qw arm64
test ! -f "$app/embedded.mobileprovision"

echo "=== Assemble unsigned IPA (Payload/) ==="
stage="$(mktemp -d)"
trap 'rm -rf "$stage"' EXIT
mkdir "$stage/Payload"
/usr/bin/ditto "$app" "$stage/Payload/NovaStream.app"
(
  cd "$stage"
  /usr/bin/zip -qry -y "$out/NovaStream.ipa" Payload
)
/usr/bin/unzip -tq "$out/NovaStream.ipa"
ls -lh "$out/NovaStream.ipa"
shasum -a 256 "$out/NovaStream.ipa"
echo "IPA built successfully. Sign with AltStore Classic before installation."
