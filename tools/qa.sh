#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
export DEVELOPER_DIR=/Applications/Xcode.app/Contents/Developer
: "${GF_SIMULATOR_UDID:?Run this entire script through simulator_pool.py}"
LABEL="${1:-phone}"
mkdir -p "QA/$LABEL"
xcrun simctl boot "$GF_SIMULATOR_UDID" || true
xcrun simctl bootstatus "$GF_SIMULATOR_UDID" -b
xcrun simctl status_bar "$GF_SIMULATOR_UDID" override --time '9:41' --dataNetwork wifi --wifiMode active --wifiBars 3 --batteryState charged --batteryLevel 100
SELECT=()
if [[ "$LABEL" == pad* ]]; then SELECT=(-only-testing:AsterChecks/qH8z1_26/test04AdaptiveLayout); fi
STATUS=1
for RUN in 1 2 3; do
  NAME=Run
  LOG=tests
  if [ "$RUN" -gt 1 ]; then NAME="Retry$RUN"; LOG="retry$RUN"; fi
  set +e
  xcodebuild -project AnalyticsSchool.xcodeproj -scheme AsterCourse -configuration Debug -destination "id=$GF_SIMULATOR_UDID" -parallel-testing-enabled NO -derivedDataPath Artifacts/PreparedSimulator -resultBundlePath "QA/$LABEL/$NAME.xcresult" -jobs 2 CODE_SIGNING_ALLOWED=NO ONLY_ACTIVE_ARCH=YES "${SELECT[@]}" test-without-building > "QA/$LABEL/$LOG.log" 2>&1
  STATUS=$?
  set -e
  if [ "$STATUS" -eq 0 ] && ! grep -q "test04AdaptiveLayout.*passed" "QA/$LABEL/$LOG.log"; then STATUS=1; fi
  xcrun xcresulttool export attachments --path "QA/$LABEL/$NAME.xcresult" --output-path "QA/$LABEL/attachments-$NAME" > "QA/$LABEL/attachments-$NAME.log" 2>&1 || true
  if [ "$STATUS" -eq 0 ]; then break; fi
  touch "QA/$LABEL/needs-retry"
  for SECOND in {1..120}; do
    if [ -f "QA/$LABEL/retry-ready" ]; then break; fi
    sleep 1
  done
  if [ ! -f "QA/$LABEL/retry-ready" ]; then break; fi
  rm -f "QA/$LABEL/retry-ready" "QA/$LABEL/needs-retry"
  xcrun simctl uninstall "$GF_SIMULATOR_UDID" com.analyticsschool.app || true
done
xcrun simctl terminate "$GF_SIMULATOR_UDID" com.analyticsschool.app || true
xcrun simctl launch "$GF_SIMULATOR_UDID" com.analyticsschool.app -AppleLanguages '(en)' -AppleLocale en_US > "QA/$LABEL/launch.txt"
sleep 2
xcrun simctl io "$GF_SIMULATOR_UDID" screenshot "QA/$LABEL/cold-start.png"
xcrun simctl openurl "$GF_SIMULATOR_UDID" astercourse://today
sleep 2
xcrun simctl io "$GF_SIMULATOR_UDID" screenshot "QA/$LABEL/deeplink-today.png"
CONTAINER="$(xcrun simctl get_app_container "$GF_SIMULATOR_UDID" com.analyticsschool.app data)"
if [ -f "$CONTAINER/tmp/Uni Calbet - Certificate.pdf" ]; then cp "$CONTAINER/tmp/Uni Calbet - Certificate.pdf" "QA/$LABEL/Certificate.pdf"; fi
if [ -f "$CONTAINER/Library/Preferences/com.analyticsschool.app.plist" ]; then cp "$CONTAINER/Library/Preferences/com.analyticsschool.app.plist" "QA/$LABEL/saved-preferences.plist"; fi
printf '%s\n' "$STATUS" > "QA/$LABEL/exit-status.txt"
exit "$STATUS"
