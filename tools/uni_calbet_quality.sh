#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
: "${GF_SIMULATOR_UDID:?Use the factory simulator pool}"
platform="${1:?Specify iphone or ipad}"
qa_root="QA/uni-calbet-quality"
run="$(mktemp -d "$qa_root/$platform.XXXXXX")"
xcrun simctl boot "$GF_SIMULATOR_UDID" || true
xcrun simctl bootstatus "$GF_SIMULATOR_UDID" -b > "$run/boot.log" 2>&1
args=(-project AnalyticsSchool.xcodeproj -scheme AsterCourse -configuration Debug
  -destination "id=$GF_SIMULATOR_UDID" -parallel-testing-enabled NO
  -derivedDataPath Artifacts/UniCalbetSimulator -jobs 2 ONLY_ACTIVE_ARCH=YES
  CODE_SIGNING_ALLOWED=NO COMPILER_INDEX_STORE_ENABLE=NO)
status=0
selection=(-only-testing:AsterChecks/UniCalbetLabChecks/test01EqualShotCountsAndHistory)
action=test-without-building
if [[ "$platform" == iphone ]]; then
  action=test
  selection+=(-only-testing:AsterChecks/UniCalbetLabChecks/test03RequestedLocales
    -only-testing:AsterChecks/qH8z1_26/test01FullCourseCertificateAndPersistence)
elif [[ "$platform" == course ]]; then
  action=test
  selection=(-only-testing:AsterChecks/qH8z1_26/test01FullCourseCertificateAndPersistence)
fi
xcodebuild "${args[@]}" -resultBundlePath "$run/Run.xcresult" "${selection[@]}" "$action" \
  > "$run/tests.log" 2>&1 || status=$?
if [[ -d "$run/Run.xcresult" ]]; then
  xcrun xcresulttool export attachments --path "$run/Run.xcresult" --output-path "$run/attachments" \
    > "$run/attachments.log" 2>&1
fi
printf '%s\n' "$status" > "$run/exit-status.txt"
app_id=com.analyticsschool.app
if container="$(xcrun simctl get_app_container "$GF_SIMULATOR_UDID" "$app_id" data 2>/dev/null)"; then
  certificate="$container/tmp/Uni Calbet - Certificate.pdf"
  if [[ -f "$certificate" ]]; then cp "$certificate" "$run/course-certificate.pdf"; fi
fi

if [[ "$platform" == iphone ]]; then
  date +%s > "$run/recording-start.txt"
  xcrun simctl io "$GF_SIMULATOR_UDID" recordVideo --codec=h264 "$run/onboarding.mov" > "$run/recording.log" 2>&1 &
  recorder=$!
  finish_recording() {
    kill -INT "$recorder" 2>/dev/null || true
    wait "$recorder" || true
  }
  trap finish_recording EXIT
  morph_status=0
  xcodebuild "${args[@]}" -resultBundlePath "$run/Morph.xcresult" \
    -only-testing:AsterChecks/UniCalbetLabChecks/test05OnboardingMorphAndEpisode test-without-building \
    > "$run/morph.log" 2>&1 || morph_status=$?
  finish_recording
  trap - EXIT
  if [[ -d "$run/Morph.xcresult" ]]; then
    xcrun xcresulttool export attachments --path "$run/Morph.xcresult" --output-path "$run/morph-attachments" \
      > "$run/morph-attachments.log" 2>&1
  fi
  printf '%s\n' "$morph_status" > "$run/morph-exit-status.txt"
  xcrun simctl shutdown "$GF_SIMULATOR_UDID"
  tablet_status=0
  python3 ../../../../gf/genesis/simulator_pool.py 4671120C-F54F-4008-A170-413F94D007D6 \
    bash "$PWD/tools/uni_calbet_quality.sh" ipad || tablet_status=$?
  if [[ "$morph_status" != 0 ]]; then exit "$morph_status"; fi
  if [[ "$tablet_status" != 0 ]]; then exit "$tablet_status"; fi
fi
exit "$status"
