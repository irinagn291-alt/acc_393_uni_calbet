# Uni Calbet quality audit

[Before: actual en-US iPhone home](home-en-US-before.png). This is the iPhone 18 Pro course home from the preceding acceptance run, with the original fictional match data visible. Its production home code had not changed when the image was preserved.

## Changes

- Replaced the low-contrast lime account glyph on the paper screens with a vermilion settings cog. The onboarding handoff uses the same accent for its closing control.
- Added an original direction mark below the shot map to show which way both teams attack. The pitch, data marks and onboarding animation remain native Canvas graphics. Analysis and navigation stay silent. There is no game soundtrack.
- Clarified the inclusive penalty-area calculation in Korean, the xG and possession annotation in Japanese, the goals module in Dutch, and the wording of two shot-analysis prompts and labels in Finnish.

## Review

Spot-checked the entry headline, danger question, possession normalization, onboarding action and course arithmetic in all 15 Tier-1 locales. French Canada and French France share the same substantive French wording. The English market variants share common text and use region-specific number formats. The compiled-bundle audit now checks all Tier-1 course prose and worksheet text for verbatim English copy, with explicit exceptions for shared terms, numbers and formatting templates.

## Device evidence

- [iPhone home after the update](visual/iPhone/entry.png), [shot map](visual/iPhone/action.png), [answer review](visual/iPhone/result.png)
- [iPad home](visual/iPad/entry.png), [shot map](visual/iPad/action.png), [answer review](visual/iPad/result.png)
- [Overview](visual/overview.png), [German](visual/Locales/de-DE.png), [Japanese](visual/Locales/ja-JP.png), [onboarding recording](visual/onboarding.mov)
- [Source language spot check](locale-spot-check.txt)

The worksheet passed on iPhone 18 Pro and iPad Pro 13-inch. The iPhone language test opened en-US, en-GB, de-DE, ja-JP, zh-Hant and ar-SA and captured the German and Japanese worksheets with B3 selected. The iPhone onboarding exercise passed the slow reverse swipe and opened B3 from the final scene. The delivered recording is 13.2 seconds with no audio track.

## Completion

The separate iPhone course run completed all six chapters, all three match studies, glossary search, a 12/12 final test and certificate creation. It verified that the score and learner name survived a restart. The first run encountered an inaccessible tab while the search keyboard was open. The glossary now dismisses the keyboard on scroll, and the final exam path was verified after relaunch. The certificate name field also dismisses the keyboard on Done.

- [Complete course test log](course.XF47De/tests.log)
- [Certificate produced by the app](course.XF47De/course-certificate.pdf) and [PDF text check](certificate.log)
- [Compiled Tier-1 audit](tier1.log), [name audit](brand.log), [100-answer model check](model.log)

Physical devices, notification delivery, and handing files to a third-party app through the share sheet were outside this run. System-wide Reduce Motion was not toggled. The preceding acceptance run exercised the app's reduced-motion branch using its QA override.
