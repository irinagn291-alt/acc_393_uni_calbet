#!/bin/bash
set -euo pipefail
cd "$(dirname "$0")/.."
: "${GF_SIMULATOR_UDID:?Run this script through simulator_pool.py}"
label="${1:?Specify the test device label}"
run="QA/uni-calbet-${label}"
if [[ -e "$run/Run.xcresult" ]]; then
  run="$(mktemp -d "$run.XXXXXX")"
else
  mkdir -p "$run"
fi
xcrun simctl boot "$GF_SIMULATOR_UDID" || true
xcrun simctl bootstatus "$GF_SIMULATOR_UDID" -b > "$run/boot.log" 2>&1
selection=(-only-testing:AsterChecks/UniCalbetLabChecks -skip-testing:AsterChecks/UniCalbetLabChecks/test05OnboardingMorphAndEpisode)
if [[ "$label" == ipad* ]]; then selection+=(-skip-testing:AsterChecks/UniCalbetLabChecks/test03RequestedLocales); fi
test_args=(-project AnalyticsSchool.xcodeproj -scheme AsterCourse -configuration Debug
  -destination "id=$GF_SIMULATOR_UDID" -parallel-testing-enabled NO
  -derivedDataPath Artifacts/UniCalbetSimulator -jobs 2 ONLY_ACTIVE_ARCH=YES CODE_SIGNING_ALLOWED=NO COMPILER_INDEX_STORE_ENABLE=NO)
if [[ "$label" == ipad-capture-retry ]]; then
  status=0
  xcodebuild "${test_args[@]}" -resultBundlePath "$run/Run.xcresult" \
    -only-testing:AsterChecks/UniCalbetLabChecks/test01EqualShotCountsAndHistory test-without-building \
    > "$run/tests.log" 2>&1 || status=$?
  xcrun xcresulttool export attachments --path "$run/Run.xcresult" --output-path "$run/attachments" \
    > "$run/attachments.log" 2>&1
  printf '%s\n' "$status" > "$run/exit-status.txt"
  exit "$status"
fi

if [[ "$label" == iphone-morph-retry || "$label" == iphone-morph-final ]]; then
  date +%s > "$run/recording-start.txt"
  xcrun simctl io "$GF_SIMULATOR_UDID" recordVideo --codec=h264 "$run/onboarding-full.mov" > "$run/recording.log" 2>&1 &
  recorder=$!
  finish_retry_recording() {
    kill -INT "$recorder" 2>/dev/null || true
    wait "$recorder" || true
  }
  trap finish_retry_recording EXIT
  retry_status=0
  retry_selection=(-only-testing:AsterChecks/UniCalbetLabChecks/test05OnboardingMorphAndEpisode)
  if [[ "$label" == iphone-morph-retry ]]; then
    retry_selection+=(-only-testing:AsterChecks/UniCalbetLabChecks/test01EqualShotCountsAndHistory
      -only-testing:AsterChecks/UniCalbetLabChecks/test03RequestedLocales)
  fi
  xcodebuild "${test_args[@]}" -resultBundlePath "$run/Run.xcresult" "${retry_selection[@]}" test \
    > "$run/tests.log" 2>&1 || retry_status=$?
  finish_retry_recording
  trap - EXIT
  if [[ -d "$run/Run.xcresult" ]]; then
    xcrun xcresulttool export attachments --path "$run/Run.xcresult" --output-path "$run/attachments" \
      > "$run/attachments.log" 2>&1
  fi
  printf '%s\n' "$retry_status" > "$run/exit-status.txt"
  if [[ "$label" == iphone-morph-final ]]; then exit "$retry_status"; fi
  xcrun simctl shutdown "$GF_SIMULATOR_UDID"
  tablet_status=0
  UNI_CALBET_PAIRED_CHILD=1 python3 ../../../../gf/genesis/simulator_pool.py 4671120C-F54F-4008-A170-413F94D007D6 \
    bash "$PWD/tools/uni_calbet_qa.sh" ipad-capture-retry || tablet_status=$?
  if [[ "$retry_status" != 0 ]]; then exit "$retry_status"; fi
  exit "$tablet_status"
fi

status=0
test_action=test
if [[ "${UNI_CALBET_PAIRED_CHILD:-}" == 1 ]]; then test_action=test-without-building; fi
xcodebuild "${test_args[@]}" -resultBundlePath "$run/Run.xcresult" "${selection[@]}" "$test_action" > "$run/tests.log" 2>&1 || status=$?
if [[ -d "$run/Run.xcresult" ]]; then
  xcrun xcresulttool export attachments --path "$run/Run.xcresult" --output-path "$run/attachments" \
    > "$run/attachments.log" 2>&1
fi

if [[ "$label" == iphone-editorial* ]]; then
  date +%s > "$run/recording-start.txt"
  xcrun simctl io "$GF_SIMULATOR_UDID" recordVideo --codec=h264 "$run/onboarding-full.mov" > "$run/recording.log" 2>&1 &
  recorder=$!
  finish_recording() {
    kill -INT "$recorder" 2>/dev/null || true
    wait "$recorder" || true
  }
  trap finish_recording EXIT
  morph_status=0
  xcodebuild "${test_args[@]}" -resultBundlePath "$run/Morph.xcresult" \
    -only-testing:AsterChecks/UniCalbetLabChecks/test05OnboardingMorphAndEpisode test-without-building \
    > "$run/morph.log" 2>&1 || morph_status=$?
  finish_recording
  trap - EXIT
  if [[ -d "$run/Morph.xcresult" ]]; then
    xcrun xcresulttool export attachments --path "$run/Morph.xcresult" --output-path "$run/morph-attachments" \
      > "$run/morph-attachments.log" 2>&1
  fi
  printf '%s\n' "$morph_status" > "$run/morph-exit-status.txt"
  if [[ "$morph_status" != 0 ]]; then status="$morph_status"; fi
fi
printf '%s\n' "$status" > "$run/exit-status.txt"

# Keep the factory lease when both editorial captures are required. The
# inner pool owns its own device, and only starts after the outer one stops.
if [[ -z "${UNI_CALBET_PAIRED_CHILD:-}" ]]; then
  paired_label=""
  case "$label" in
    iphone-editorial)
      paired_label="ipad-editorial"
      paired_template="4671120C-F54F-4008-A170-413F94D007D6"
      ;;
    ipad-editorial)
      paired_label="iphone-editorial"
      paired_template="673151DF-EBDC-4638-9C41-2D8EF962F37D"
      ;;
  esac
  if [[ -n "$paired_label" && ! -f "QA/uni-calbet-$paired_label/exit-status.txt" ]]; then
    xcrun simctl shutdown "$GF_SIMULATOR_UDID"
    pair_status=0
    UNI_CALBET_PAIRED_CHILD=1 python3 ../../../../gf/genesis/simulator_pool.py "$paired_template" \
      bash "$PWD/tools/uni_calbet_qa.sh" "$paired_label" || pair_status=$?
    if [[ "$pair_status" != 0 ]]; then status="$pair_status"; fi
  fi
  if [[ -n "$paired_label" ]]; then
    phone="QA/uni-calbet-iphone-editorial/attachments"
    tablet="QA/uni-calbet-ipad-editorial/attachments"
    morph="QA/uni-calbet-iphone-editorial/morph-attachments"
    if [[ -f "$phone/manifest.json" && -f "$tablet/manifest.json" ]]; then
      visual_args=(--iphone "$phone" --ipad "$tablet")
      if [[ -f "$morph/manifest.json" ]] && rg -q 'onboarding-map_' "$morph/manifest.json"; then
        visual_args+=(--onboarding "$morph")
      fi
      python3 tools/uni_calbet_contact_sheet.py "${visual_args[@]}" > "$run/contact-sheet.log" 2>&1 || true
    fi
  fi
fi
exit "$status"
