# Active implementation state

Product code is complete. This file is internal QA continuity information; it is not included in the source delivery archive.

## Pending work

The user interrupted the waiting turn. Neither QA script started; no Analytics School QA processes remain. To resume, enqueue tools/qa.sh again through the factory pool. Do not bypass the pool or terminate other jobs.

- Historical phone exec session (no longer running): `60471`, template `AE9C227D-E14A-432A-A75E-3B92932BEBA2`, script label `phone`.
- Historical iPad exec session (no longer running): `79877`, template `4671120C-F54F-4008-A170-413F94D007D6`, label `pad`.
- Poll with write_stdin. These are exec_command sessions, not functions.wait cell IDs.
- The scripts have not yet created QA/phone or QA/pad as of the most recent check. Once they start, inspect tests.log periodically.
- Script tools/qa.sh runs entirely inside simulator_pool.py. All device commands use GF_SIMULATOR_UDID. It runs prepared tests with a separate result bundle per device and exports attachments, preferences, cold-start screenshot, deep-link screenshot and Certificate.pdf before leaving the owned temporary simulator.
- If tests fail, the script creates QA/<label>/needs-retry and waits 120 seconds for retry-ready. During that interval fix the issue, rebuild Artifacts/PreparedSimulator, then touch retry-ready. The script uninstalls only this app on its own disposable device and reruns, retaining previous results. At most three attempts.
- Pad runs only AsterChecks/qH8z1_26/test04AdaptiveLayout; phone runs all five tests. A guard rejects a zero-test result by checking the test04 pass line.
- Inspect screenshot attachments with view_image, fix actual layout issues. Use pdfinfo and pdftoppm on the real QA/phone/Certificate.pdf, then view the page PNG. PDF skill was read; this is read-only PDF review. Bundled Poppler binaries are in PATH and work.
- After actual QA, update REPORT.md accurately, rerun tools/audit.py, tools/identity.py, tools/models.py as appropriate, rebuild only if sources changed, and run tools/package.py. Validate the newest binaries/source archive for personal paths and excluded caches. Provide final project/report/artifact links. Do not claim physical iCloud sync tested.

## Project

Project AnalyticsSchool.xcodeproj, scheme AsterCourse, app ID org.asterhaven.studygraph, widget org.asterhaven.studygraph.cards, group group.org.asterhaven.studygraph, CloudKit iCloud.org.asterhaven.studygraph. Version 1.3.0 build 1647, iOS 17+, iPhone + iPad. No watch/mac/TV.

Five product Swift files:
- Aster/FolioNacre7.swift — models and shared language/date helpers.
- Aster/LedgerSedge9.swift — state, persistence, CloudKit, notifications, PDF.
- Aster/AtriumVellum3.swift — app, course, lessons, match lab, glossary.
- Aster/ProofCairn6.swift — quizzes, final/certificate, settings.
- Cards/LentilFacet8.swift — all widget families and in-app previews.

One UI-test source Checks/TraverseQuill4.swift. Types use qH8z1_0...28; UI test class is qH8z1_26. Own functions use zM6p_0...23. These replaced short common names to meet the requirement for distinct file/type/function vocabularies across all 84 apps. UUIDs were not regenerated during this rename.

Course: six chapters, two questions each; three explicitly fictional match studies; twelve searchable terms; final twelve questions sorted by question ID, pass threshold 10; certificate requires all six chapters, all three studies and final >=10. Names are local only, limited to 55 characters and scaled to fit PDF width. EN/DE/ES/IT/PT-BR/EL include all content, UI, widget text, certificate and ASO. Original icon already exists in Assets and Artifacts/Icon.png; temporary icon drawing Swift script was removed so delivery contains exactly six Swift files including the UI test.

## Completed checks

- Device Release and arm64 Simulator build-for-testing succeeded repeatedly; newest logs QA/build-device.log and QA/build-simulator.log reflect the current code.
- Simulator build uses Artifacts/PreparedSimulator; device Release uses Artifacts/DeviceDerivedData. Old Artifacts/DerivedData is an earlier failed sandbox build and is never delivered.
- Model tests pass for union merge, idempotence, max scores, attempt deduplication, current/yesterday/expired streak, certificate threshold, JSON round trip, equal-time attempt ordering. An equal-time merge bug was reproduced and fixed using ID as secondary sort key; previous failure retained in QA/model-before-order-fix.log.
- QA/audit.json: six locales, 78 keys, 64 referenced literal keys, matching content/question IDs, ASO limits, forbidden-lexicon checks, unique bundle IDs and all 84 PBX object IDs compared against 83 other projects; no issues.
- QA/source-identity.json: all 29 types, all 24 custom functions and six source filenames are distinct from the other apps.
- Source/package privacy scans found no personal path strings; must refresh package validation after final rebuilds/report updates.
- Tools support scripts parse and are project-local. Common factory sources, launch registry and other apps were not edited. No git checkout/commit/reset/clean.

## Important implementation decisions

- One app target plus mandatory Widget Extension plus test target. Individual brief explicitly excludes Live Activity; NSSupportsLiveActivities is not declared. Rationale and current primary Apple docs in Support/SDK-DECISIONS.md.
- Product has no external sports API, server, tracking, ads, purchases or account creation. Bundled authored teaching content is honest about fictional cases.
- CloudKit device branch is real: accountStatus, private database StudyRecord/course-record-v1 payload, read/merge/conditional save, per-record errors, conflict retries. Removed the incorrect iCloud Drive ubiquityIdentityToken gate per Apple docs. Atomically=false is appropriate for the default zone/single record. Simulator intentionally stays local because no signed CloudKit account/container is provided. Physical two-device sync remains unverified and needs real signing/provisioning.
- Locale cache keeps raw "auto" choice so widgets follow system-language changes.
- Notifications are local, explicit opt-in only in settings. Daily repeat uses generic text; one-shot 20:30 streak reminder is today or tomorrow depending on actual study dates. Denied permission leaves every learning function available. Remote-notification background mode and aps capability are declared per user requirement, with no APNs registration/server or real-time promise.

## Final artifacts

Artifacts/AnalyticsSchool-source.zip and Artifacts/AnalyticsSchool-device-unsigned.zip are produced by tools/package.py. Re-run after final changes. Source zip excludes DerivedData, xcuserdata and system junk and includes exactly 5 product + 1 UI-test Swift files, asset catalog, localizations, support metadata and validation tooling. Device zip is unsigned and requires a team/provisioning to install on physical hardware; no publication is authorized.
