#!/bin/bash
# Builds the Mac App Store package for the checked-out commit and uploads it to
# App Store Connect: no Sparkle, no GitHub update check, signed with the Apple
# Distribution and Mac Installer Distribution identities and the installed Mac
# App Store profiles. Run from apps/mobile on the build Mac as the signed-in
# user with the login keychain unlocked, in a throwaway checkout: it edits
# Release.entitlements and Info.plist in place.
#
#   tool/release_mac_app_store.sh <telemetry.env> <build.env> <asc-key.p8> <key-id> <issuer> <team-id> [--no-upload]
#
# Writes build/mac-app-store/export/OwnTalk.pkg.
set -euo pipefail

telemetry=${1:?telemetry.env}
build_env=${2:?build.env with PUSH_GATEWAY_ORIGIN}
key=${3:?App Store Connect API key}
key_id=${4:?key id}
issuer=${5:?issuer id}
team=${6:?team id}
upload=${7:-upload}
# shellcheck disable=SC1090
source "$build_env"
: "${PUSH_GATEWAY_ORIGIN:?build.env must set PUSH_GATEWAY_ORIGIN}"
auth=(-allowProvisioningUpdates -authenticationKeyPath "$key" -authenticationKeyID "$key_id" -authenticationKeyIssuerID "$issuer")
out=$PWD/build/mac-app-store
rm -rf "$out"
mkdir -p "$out"

# Read by the Podfile: the store build installs no Sparkle pod.
export MAC_APP_STORE=1
# Sparkle's installer services and feed settings do not belong in a store build.
/usr/libexec/PlistBuddy -c 'Delete :com.apple.security.temporary-exception.mach-lookup.global-name' \
  macos/Runner/Release.entitlements
for key_name in SUFeedURL SUPublicEDKey SURequireSignedFeed SUEnableInstallerLauncherService \
  SUEnableAutomaticChecks SUAllowsAutomaticUpdates SUVerifyUpdateBeforeExtraction; do
  /usr/libexec/PlistBuddy -c "Delete :$key_name" macos/Runner/Info.plist
done

# A placeholder licence left by an earlier run would hide whether the pod is gone.
rm -rf macos/Pods/Sparkle
flutter build macos --release --config-only --dart-define-from-file="$telemetry" \
  --dart-define="PUSH_GATEWAY_ORIGIN=$PUSH_GATEWAY_ORIGIN" --dart-define=MAC_APP_STORE=true
test ! -d macos/Pods/Sparkle
# The Runner target copies Sparkle's licence as a resource. Give the copy phase
# a file and drop it from the archived app before the export re-signs it.
mkdir -p macos/Pods/Sparkle
: > macos/Pods/Sparkle/LICENSE

# shortcut: Apple silicon only. Flutter 3.44 checks a universal framework with
# one `lipo -verify_arch arm64 x86_64` call, which Xcode 27's lipo rejects;
# drop ARCHS once the project is on Flutter 3.47, which checks one arch at a time.
# Xcode 27 builds for macOS 12 and later only; several pods still ask for 10.x.
xcodebuild -workspace macos/Runner.xcworkspace -scheme Runner -configuration Release \
  -destination 'generic/platform=macOS' -archivePath "$out/OwnTalk.xcarchive" archive \
  ARCHS=arm64 MACOSX_DEPLOYMENT_TARGET=12.0 DEVELOPMENT_TEAM="$team" "${auth[@]}" > "$out/archive.log" 2>&1 \
  || { grep -E "error" "$out/archive.log" | tail -20; exit 1; }
archived="$out/OwnTalk.xcarchive/Products/Applications/nextcloudtalk.app"
rm -f "$archived/Contents/Resources/Sparkle-LICENSE.txt"
test ! -e "$archived/Contents/Frameworks/Sparkle.framework"

# Mac App Store profiles name no devices and do not provision all of them,
# which tells them apart from the development and Developer ID profiles.
python3 - "$team" "$out/export.plist" <<'PY'
import glob, os, plistlib, subprocess, sys
team, target = sys.argv[1], sys.argv[2]
best = {}
for folder in ("~/Library/MobileDevice/Provisioning Profiles", "~/Library/Developer/Xcode/UserData/Provisioning Profiles"):
    for path in glob.glob(os.path.join(os.path.expanduser(folder), "*.provisionprofile")):
        raw = subprocess.run(["security", "cms", "-D", "-i", path], capture_output=True).stdout
        if not raw:
            continue
        info = plistlib.loads(raw)
        app_id = info.get("Entitlements", {}).get("com.apple.application-identifier", "")
        if info.get("ProvisionsAllDevices") or info.get("ProvisionedDevices") or not app_id.startswith(team + "."):
            continue
        bundle = app_id[len(team) + 1:]
        if bundle not in best or info["CreationDate"] > best[bundle]["CreationDate"]:
            best[bundle] = info
wanted = ["com.nkshub.nextcloudtalk", "com.nkshub.nextcloudtalk.NotificationService"]
missing = [b for b in wanted if b not in best]
if missing:
    sys.exit(f"no Mac App Store profile installed for {missing}")
plistlib.dump({"method": "app-store-connect", "destination": "export", "signingStyle": "manual",
               "teamID": team, "signingCertificate": "Apple Distribution",
               "installerSigningCertificate": "3rd Party Mac Developer Installer",
               "provisioningProfiles": {b: best[b]["UUID"] for b in wanted}}, open(target, "wb"))
for b in wanted:
    print(f"profile {b}: {best[b]['Name']}")
PY
xcodebuild -exportArchive -archivePath "$out/OwnTalk.xcarchive" -exportPath "$out/export" \
  -exportOptionsPlist "$out/export.plist" "${auth[@]}" | tail -3
pkg=$(ls "$out"/export/*.pkg)
# Captured first: grep -q closing the pipe early would fail under pipefail.
signature=$(pkgutil --check-signature "$pkg")
grep -q '3rd Party Mac Developer Installer' <<<"$signature"

# Check what the store will receive, not what the archive held.
pkgutil --expand-full "$pkg" "$out/expanded"
app=$(find "$out/expanded" -type d -name nextcloudtalk.app -print -quit)
test -d "$app"
test ! -e "$app/Contents/Frameworks/Sparkle.framework"
signature=$(codesign -dvv "$app" 2>&1)
grep -q '^Authority=Apple Distribution' <<<"$signature"
codesign -d --entitlements - --xml "$app" > "$out/app.entitlements"
grep -q 'com.apple.security.app-sandbox' "$out/app.entitlements"
if grep -q 'temporary-exception' "$out/app.entitlements"; then
  echo "temporary entitlement exception left in the store build" >&2
  exit 1
fi
/usr/libexec/PlistBuddy -c 'Print :CFBundleShortVersionString' -c 'Print :CFBundleVersion' "$app/Contents/Info.plist"
rm -rf "$out/expanded"

if [ "$upload" != "--no-upload" ]; then
  xcrun altool --upload-app -t macos -f "$pkg" --apiKey "$key_id" --apiIssuer "$issuer"
fi
echo "== MAC_APP_STORE_READY $pkg"
