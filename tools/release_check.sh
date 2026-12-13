#!/usr/bin/env bash
set -euo pipefail
cd "$(dirname "$0")/.."
command -v flutter >/dev/null || { echo 'Flutter SDK required (3.38.4+).'; exit 1; }
flutter --version
flutter pub get
flutter analyze
flutter test
if [[ "${1:-}" == '--apk' ]]; then
  [[ -d android ]] || { echo 'Use your existing Android scaffold/package ID before building.'; exit 1; }
  flutter build apk --debug
fi
printf '\nAutomated commands completed. Device acceptance, audio and linguistic review are separate.\n'
