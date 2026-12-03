#!/bin/bash
# Regenerates Vital.xcodeproj from project.yml. Only needed after editing project.yml.
# The generated project (and Vital/Info.plist, VitalWidgets/Info.plist) are committed.
set -euo pipefail
cd "$(dirname "$0")/.."
if ! command -v xcodegen >/dev/null; then
  echo "XcodeGen not found. Install it with: brew install xcodegen" >&2
  exit 1
fi
xcodegen generate --spec project.yml
echo "Done. Open Vital.xcodeproj"
