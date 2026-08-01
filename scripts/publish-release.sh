#!/usr/bin/env bash
# Publish a Phone Rental release to z1on3/phone-rental-releases with the 3 required assets.
#
# Usage (run from the phone-rental SOURCE repo root, after building APK + firmware):
#   scripts/publish-release.sh v1.1.0 ["release notes"]
#
# The desktop app (CV Rental Tools) pulls releases/latest, so whatever you publish here becomes
# the artifact the Automated Setup tab deploys. Assets must be named per the convention below.
set -euo pipefail

TAG="${1:-}"
NOTES="${2:-Automated release $TAG}"
REPO="z1on3/phone-rental-releases"

if [[ -z "$TAG" ]]; then
  echo "usage: $0 <tag> [notes]   e.g. $0 v1.1.0" >&2
  exit 2
fi

# Default artifact locations in the phone-rental source tree (override via env if needed).
APK="${APK:-app/build/app/outputs/flutter-apk/app-release.apk}"
FW="${FW:-firmware/.pio/build/nodemcuv2/firmware.bin}"
FS="${FS:-firmware/.pio/build/nodemcuv2/littlefs.bin}"

missing=0
for f in "$APK" "$FW" "$FS"; do
  if [[ ! -f "$f" ]]; then echo "MISSING: $f" >&2; missing=1; fi
done
if [[ $missing -ne 0 ]]; then
  echo "Build the missing artifacts first (flutter build apk --release / pio run)." >&2
  exit 1
fi

echo "Publishing $TAG to $REPO"
echo "  APK      $APK"
echo "  firmware $FW"
echo "  littlefs $FS"

# firmware.bin / littlefs.bin must land with those exact names regardless of source path.
gh release create "$TAG" \
  --repo "$REPO" \
  --title "$TAG" \
  --notes "$NOTES" \
  "$APK#app-release.apk" \
  "$FW#firmware.bin" \
  "$FS#littlefs.bin"

echo "Done. Desktop Automated Setup will now pull $TAG."
