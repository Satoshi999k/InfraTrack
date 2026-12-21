# Android APK Update Prompt Implementation Plan

> **Status:** Historical plan for the initial environment-backed updater. The current GitHub-release design is documented in [the updated spec](../specs/2026-12-21-android-apk-update-prompt-design.md); follow that spec for future changes.

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Notify InfraTrack Android users when a newer signed APK is available and let them open its download link.

**Architecture:** Add a public, configuration-backed update metadata endpoint to the existing Express API. The Flutter app checks it without blocking startup, compares Android build numbers, and presents an optional localized update dialog once the destination screen is ready.

**Tech Stack:** Node.js/Express, Flutter/Dart, `http`, `package_info_plus`, `url_launcher`, Flutter ARB localization, Node test runner, Flutter tests.

**Spec:** `docs/superpowers/specs/2026-12-21-android-apk-update-prompt-design.md`

## Global Constraints

- Check for a newer Android build during app startup without delaying access to the app when the check is slow or unavailable.
- Show an optional, dismissible prompt with **Update now** / **Later** actions.
- Open the release's public HTTPS APK URL in the system browser; Android remains responsible for confirming and installing the APK.
- The API provides metadata only; the APK must live at a stable public HTTPS URL, not on ephemeral server storage.
- Preserve the application ID and release signing key, and increment the build number for each release.
- If update metadata cannot be fetched, the app continues normally and does not show an update prompt.
- Do not add a forced update, Play Store integration, iOS updater, or APK-upload interface.

## Review Focus

- Missing server configuration must produce an explicit unavailable API response and no client prompt; cover in the API and Flutter service tests.
- Equal or lower build numbers must not prompt even if the version-name text differs; cover in the client service test.
- Malformed metadata and non-HTTPS APK URLs must be rejected before attempting to open a download; cover in API and client parsing tests.
- Network failure or a slow update check must not delay startup or prevent the normal app destination; cover in the startup-flow test.
- Dismissing an update must not reopen it during the same app session; cover in the prompt-flow test.

---

### Task 1: Publish validated Android update metadata from the API

**Files:**
- Create: `infratrack_admin/mobileAppUpdate.js`
- Create: `infratrack_admin/mobileAppUpdate.test.js`
- Modify: `infratrack_admin/server.js`

**Interfaces:**
- Produces `getMobileAppUpdateConfig(env)`, returning either validated metadata `{ version: string, buildNumber: number, apkUrl: string, releaseNotes: string }` or `null` when configuration is absent or invalid.
- The public `GET /api/mobile/app-update` response is that metadata object; missing/invalid configuration returns HTTP 503 with an explicit JSON error.
- Configuration keys are `MOBILE_APP_VERSION`, `MOBILE_APP_BUILD_NUMBER`, `MOBILE_APP_APK_URL`, and optional `MOBILE_APP_RELEASE_NOTES`.

- [ ] **Step 1: Write focused failing tests** in `mobileAppUpdate.test.js` for valid configuration, missing fields, non-positive/non-integer build numbers, and non-HTTPS or malformed APK URLs.
- [ ] **Step 2: Run the tests and confirm they fail** because `getMobileAppUpdateConfig` does not yet exist.

  Run from `infratrack_admin`: `npm test -- mobileAppUpdate.test.js`

- [ ] **Step 3: Implement `getMobileAppUpdateConfig(env)`** in `mobileAppUpdate.js`. Return `null` rather than inventing defaults when required configuration is absent or invalid; accept only public HTTPS URLs.
- [ ] **Step 4: Add `GET /api/mobile/app-update`** in `server.js`, allow unauthenticated GET access in the existing public-mobile-route middleware, set `Cache-Control: no-store`, and respond with 503 when configuration is unavailable.
- [ ] **Step 5: Run the focused API tests** and confirm all metadata validation cases pass.

  Run from `infratrack_admin`: `npm test -- mobileAppUpdate.test.js`

### Task 2: Add a testable Flutter update checker

**Files:**
- Create: `infratrack_mobile/lib/app_update_service.dart`
- Create: `infratrack_mobile/test/app_update_service_test.dart`
- Modify: `infratrack_mobile/pubspec.yaml`

**Interfaces:**
- `AppUpdateInfo` parses `{version, buildNumber, apkUrl, releaseNotes}` and rejects invalid build numbers or non-HTTPS URLs.
- `AppUpdateService.checkForUpdate()` returns `AppUpdateInfo?`; it returns `null` when no newer build exists, configuration is unavailable, or the check fails.
- `AppUpdateService.openUpdate(AppUpdateInfo update)` opens the validated URL externally. Inject the HTTP client, installed-build-number loader, and URL opener so the behavior can be tested without platform services.

- [ ] **Step 1: Write failing tests** for newer/equal/older build numbers, valid and invalid response data, request failure, and external URL opening via injected dependencies.
- [ ] **Step 2: Run the focused Flutter test** and confirm it fails because the service does not yet exist.

  Run from `infratrack_mobile`: `flutter test test/app_update_service_test.dart`

- [ ] **Step 3: Add only the required Flutter dependencies** for reading the installed build number and opening an external HTTPS URL; run `flutter pub get`.
- [ ] **Step 4: Implement `AppUpdateInfo` and `AppUpdateService`** using the existing `apiBaseUrl`, compare numeric build numbers, and treat network/configuration errors as a non-blocking no-update result.
- [ ] **Step 5: Run the focused service tests** and confirm parsing, version comparison, failure handling, and URL opening pass.

  Run from `infratrack_mobile`: `flutter test test/app_update_service_test.dart`

### Task 3: Present a localized, non-blocking update prompt and document release setup

**Files:**
- Modify: `infratrack_mobile/lib/main.dart`
- Modify: `infratrack_mobile/lib/l10n/app_en.arb`
- Modify: `infratrack_mobile/lib/l10n/app_en_US.arb`
- Modify: `infratrack_mobile/lib/l10n/app_fil.arb`
- Modify: `infratrack_mobile/lib/l10n/app_fil_PH.arb`
- Modify: `infratrack_mobile/lib/l10n/app_ceb.arb`
- Modify: `infratrack_mobile/lib/l10n/app_ceb_PH.arb`
- Regenerate: `infratrack_mobile/lib/l10n/generated/`
- Create: `infratrack_mobile/test/app_update_prompt_test.dart`
- Create: `infratrack_mobile/test/app_update_prompt_test.dart`
- Modify: `README.md`

**Interfaces:**
- Startup starts `AppUpdateService.checkForUpdate()` in the background. It does not await the check before session restoration or navigation.
- A newer build is queued until the destination screen is ready, then shown once per app session using a localized dialog with release notes, **Update now**, and **Later**.
- **Update now** calls `AppUpdateService.openUpdate`; **Later** dismisses the prompt for the rest of the session.

- [ ] **Step 1: Write failing prompt and startup-flow tests** in `app_update_prompt_test.dart` for localized prompt content, update action opening the supplied URL, dismissal without reopening, and navigation completing while the update check is pending.
- [ ] **Step 2: Run the focused Flutter tests** and confirm the update prompt behavior is missing.

  Run from `infratrack_mobile`: `flutter test test/app_update_prompt_test.dart`

- [ ] **Step 3: Add translated update-dialog strings** to all six language and region-specific ARB sources and regenerate localization code with `flutter gen-l10n`.
- [ ] **Step 4: Integrate the background check and one-session dialog** into the startup flow without blocking session restoration or app navigation; make the service injectable for tests.
- [ ] **Step 5: Document release operations** in the root README: host each signed APK at a stable public HTTPS URL, configure the four API environment variables, deploy the API after changing metadata, preserve the signing key/application ID, and increment the build number for every release.
- [ ] **Step 6: Run the focused Flutter tests** and confirm the dialog, action, dismissal, and non-blocking startup cases pass.

  Run from `infratrack_mobile`: `flutter test test/app_update_prompt_test.dart`

- [ ] **Step 7: Verify the full affected projects** after the focused tests pass.

  Run from `infratrack_admin`: `npm test`

  Run from `infratrack_mobile`: `dart format --output=none --set-exit-if-changed .`; `flutter analyze`; `flutter test`

  Expected: analysis and focused tests pass; the full Flutter suite may retain the two approved pre-existing failures.
