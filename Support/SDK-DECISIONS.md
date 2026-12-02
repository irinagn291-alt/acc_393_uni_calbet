# SDK decisions · 15 November 2026

The product uses an authored, bundled course. There is no sports feed, API key, remote content, account creation, advertising, purchase code, or custom service. All match studies are explicitly fictional educational examples.

## Targets and activities

Five Swift source files implement the app and widgets. One separate Swift file contains UI acceptance tests. A WidgetKit extension is required by Apple's app extension model, so the project contains one application target, one widget extension target, and one test target. This resolves the brief's one-target constraint while retaining every required widget family. Small, medium, large, accessory inline, accessory circular and accessory rectangular families are declared. Timeline reads are entirely local, with the next date change requested at local midnight.

Live Activities are omitted because the individual specification explicitly states there is no timer or live process. `NSSupportsLiveActivities` is therefore not declared. No unrelated sensitive permissions are declared. The notification permission prompt occurs only after the user chooses study reminders and reads the explanation in settings.

## Persistence and iCloud

UserDefaults stores a Codable course record immediately. The app publishes a second snapshot to its own App Group for widgets. It retains the language choice, including automatic device language, so the widget resolves the current system language when loading its local timeline. Equal-time attempts use their unique IDs as a deterministic secondary sort key during merges. The name used on a certificate is stored only locally and is excluded from the CloudKit record. CloudKit uses a single `StudyRecord` in the user's private database, record name `course-record-v1`, binary `payload` field. It merges chapter and match-study sets, study dates, maximum chapter scores, and uniquely identified final attempts. It checks account availability, reads before saving, uses `ifServerRecordUnchanged`, inspects individual save results and retries conflicts. A subsequent read verifies the merged result. The operation is not atomic across records: only one record exists, and the default zone does not require custom atomic-zone support.

The unprovisioned simulator build intentionally uses the local path and explains iCloud availability in settings. The actual CloudKit implementation compiles in the device build. End-to-end iCloud testing requires a signed device app, an iCloud account and ownership of the declared container. Development schema is created on first successful save; the same record type and Data field must be deployed to Production before a public release. No release or production deployment is part of this work.

`UIBackgroundModes: remote-notification` and `aps-environment` are present to satisfy the supplied capability requirement. There is no APNs registration, server, token collection or promise of server pushes. All study notifications are local calendar requests. The daily reminder repeats at the chosen local time with a generic message. A separate one-shot reminder at 20:30 is planned only when a current learning streak exists, for today if not studied, or tomorrow after today's study; finishing a chapter check or studying a case cancels/replaces that reminder. iOS controls final delivery.

## Current primary documentation checked

- [Required-reason API categories](https://developer.apple.com/documentation/bundleresources/app-privacy-configuration/nsprivacyaccessedapitypes/nsprivacyaccessedapitype) — UserDefaults reasons CA92.1 for app-only data and 1C8F.1 for App Group data.
- [Creating a widget extension](https://developer.apple.com/documentation/WidgetKit/Creating-a-Widget-Extension) — widget extension target and timeline model.
- [CKContainer](https://developer.apple.com/documentation/cloudkit/ckcontainer) — private data requires an active iCloud account and correct container entitlement.
- [iCloud Drive identity token](https://developer.apple.com/documentation/foundation/filemanager/ubiquityidentitytoken) — this Drive-specific token is deliberately not used to gate CloudKit; only CloudKit accountStatus determines availability.
- [Checking account status](https://developer.apple.com/documentation/cloudkit/ckcontainer/accountstatus(completionhandler:)) — availability checks before access.
- [Modifying CloudKit records](https://developer.apple.com/documentation/cloudkit/ckdatabase/modifyrecords(saving:deleting:savepolicy:atomically:)) — save policies, per-record results and atomic-zone restrictions.
- [Requesting notification permission](https://developer.apple.com/documentation/usernotifications/asking-permission-to-use-notifications) — explicit contextual authorization.
- [Scheduling local notifications](https://developer.apple.com/documentation/usernotifications/scheduling-a-notification-locally-from-your-app) — calendar triggers on the device.

There are no external API availability or rate limits to depend on. Optional iCloud availability depends on Apple's service, account storage and provisioning. A failure leaves local progress intact and displays an explicit retryable status.
