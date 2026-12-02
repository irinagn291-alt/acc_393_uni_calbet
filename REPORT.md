# Uni Calbet

Uni Calbet is an offline football analysis course for iPhone and iPad (iOS 17 and later). It belongs to Scratch account `acc_393`, request #424340, and retains bundle ID `com.analyticsschool.app`.

## The shot-analysis worksheet

Both teams appear on a single pitch. Circles and diamonds identify the teams, and mark size represents xG. Selecting a mark, a table row, or an example in the answer review highlights the matching event and shows its minute, coordinates, xG, outcome and margin annotation. Learners can add their own note to that event. Notes stay on the device.

In the starting exercise, both teams take four shots. Team A produces 0.22 xG and Team B produces 1.18 xG. The review explains the difference using B3 (52nd minute, 0.49 xG) and B1 (14th minute, 0.36 xG).

The lab contains 100 fictional exercises across ten modules. Practice total and average xG, shots inside the box, three match periods, equal possession time, accuracy, goals and the share attributable to the best chance. Period filters update the pitch and its table. Equal-time comparison expresses each team's xG per ten minutes of possession in the selected period.

The mastery profile counts correct first attempts by topic. Replaying a task adds a history entry. Three correct first attempts in a row on different maps award the achievement. The blind exercise changes each Monday at 00:00 UTC and opens the review after one submission. The original course, its six chapters, three match studies, glossary and final test remain available.

## First launch

Three SwiftUI and Canvas scenes turn a shot location into an xG contour, then into a pitch. Dragging changes the contour, palette and layer positions in either direction. Buttons provide access without a gesture. Reduce Motion makes the transition discrete. The last scene opens B3 in the real worksheet. Skipping and completing onboarding both persist across launches.

## Language coverage

English (United States) is the default when the device offers no supported language. The Tier-1 set is en-US, en-GB, en-CA, fr-CA, en-AU, de-DE, fr-FR, it-IT, nl-NL, ja-JP, ko-KR, sv-SE, da-DK, nb-NO and fi-FI. Existing ar-SA, zh-Hant, en, de, es, it, pt-BR and el remain available. French Canada and French France share the French translation, with market-specific terminology where appropriate. English market variants share common copy and use their regional number and date formats.

The app, onboarding, exercises, feedback, course chapters, quizzes, notes interface, settings, widgets and export labels use the selected language. Stable IDs and user-entered names and notes keep their original values. Arabic retains its right-to-left layout. There is no Russian translation.

The product name is **Uni Calbet**, including the native launch storyboard, onboarding, course navigation, settings, widget gallery, certificate and export filenames. Notification banners use the system application name. The project has no watchOS target.

## Acceptance checks

From the project directory:

```bash
python3 tools/verify_match_lab.py
python3 tools/verify_match_lab.py threat-01
python3 tools/verify_tier1.py path/to/AsterCourse.app
python3 tools/verify_brand.py path/to/AsterCourse.app
```

The exercise checker reproduces the 100 answer keys from the bundled events using the app's Swift model. To calculate an individual answer, pass its stable ID. The output shows each team’s events and exact score fraction. `chance` stores xG in hundredths. `possessionA` stores Team A’s possession seconds for the three 30-minute periods. Team B’s time equals 1,800 seconds minus A’s time for each period.

The Tier-1 checker uses the actual app and widget bundles. It verifies localization keys, stable IDs, numerical answer keys, widget text, the canonical name and language selection in the Swift resolver. Localized content is generated from the checked-in translation tables with `python3 tools/make_tier1.py`.

To run the paired simulator checks, use `python3 <factory-root>/gf/genesis/simulator_pool.py TEMPLATE_UDID bash <app-root>/tools/uni_calbet_qa.sh iphone-editorial` or `ipad-editorial`. The app uses silent QA launch arguments. Each foreground check receives its own temporary device from the factory pool. Screenshots, test bundles and recordings are saved outside the simulator in `QA/`.

## Device results

The current editorial and Tier-1 acceptance tests ran on disposable iPhone 18 Pro and iPad Pro 13-inch (M5) simulators with iOS 27.2. Seven iPhone checks and six iPad checks passed in the full suites. The follow-up on iPhone rechecked the first worksheet and six device-language launches. The iPad follow-up rechecked the first worksheet on the updated build. The final focused iPhone test completed the forward and slow reverse swipes and opened B3 from the pitch itself. The test also checked the marker's accessibility bounds. The recording is 14.9 seconds and has no audio track.

- [Overview sheet](QA/uni-calbet-visual/overview.png)
- iPhone: [entry](QA/uni-calbet-visual/iPhone/entry.png), [shot map](QA/uni-calbet-visual/iPhone/action.png), [answer review](QA/uni-calbet-visual/iPhone/result.png)
- iPad: [entry](QA/uni-calbet-visual/iPad/entry.png), [shot map](QA/uni-calbet-visual/iPad/action.png), [answer review](QA/uni-calbet-visual/iPad/result.png)
- [German shot analysis](QA/uni-calbet-visual/Locales/de-DE.png) and [Japanese shot analysis](QA/uni-calbet-visual/Locales/ja-JP.png)
- [Onboarding recording](QA/uni-calbet-visual/onboarding.mov) and [first scene with the product name](QA/uni-calbet-visual/Onboarding/point.png)
- [Tier-1 bundle audit](QA/uni-calbet-tier1.log), [exact-name audit](QA/uni-calbet-brand.log), [all 100 exercise answers](QA/uni-calbet-model.log)
- [Full iPhone tests](QA/uni-calbet-iphone-editorial/tests.log), [full iPad tests](QA/uni-calbet-ipad-editorial/tests.log), [final iPhone worksheet and locales](QA/uni-calbet-iphone-morph-retry/tests.log), [final iPad worksheet](QA/uni-calbet-ipad-capture-retry/tests.log), [final marker test](QA/uni-calbet-iphone-morph-final/tests.log)

The device runs covered an empty profile at large text sizes, period filtering, the table alternative, equal possession time, the first-attempt history after restart, the weekly blind exercise, the onboarding skip and relaunch, and the settings and widget name. Visual language checks covered en-US, en-GB, de-DE, ja-JP, zh-Hant and ar-SA. The remaining locales were checked in the compiled bundles and language resolver. Reduce Motion was exercised through the app’s QA override. The system-wide accessibility switch was outside this run. Physical devices, notification delivery, and the PDF and JSON sharing flows were also outside the run. The native launch name was checked in the compiled storyboard, with a readable name captured on the course entry and onboarding screens.

