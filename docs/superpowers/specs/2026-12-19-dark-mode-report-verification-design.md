# Dark-Mode Polish for Verification and Reporting

## Intent

Make the identity verification and report-submission screens readable and visually consistent when dark mode is enabled, while preserving their existing light-mode appearance. Center the Electric Poles category when it is the only item on its grid row.

## Goals

- Use the app's existing dark-theme palette for verification-screen text, checklist rows, and privacy notice.
- Make report headings, evidence placeholder, category buttons, location card, description field, assessment and privacy notes legible in dark mode.
- Theme the camera/video picker, location-permission prompt, and report-submission dialog for dark mode.
- Keep category selection behavior and all reporting/verification flows unchanged.
- Place the lone Electric Poles category button in the center of the final row.

## Non-goals

- Do not redesign unrelated screens or change global theme behavior.
- Do not change report submission, location, media, or identity-verification business logic.
- Do not build a release APK as part of this work.

## Approaches

- **Focused screen updates (chosen):** use the existing `infraDark*` colors in the affected widgets and dialogs, with local brightness-aware styling. This limits regressions and retains the current light design.
- **App-wide theme overhaul:** change shared theme rules to address all screens at once. This could affect unrelated pages and is broader than the reported issues.

## Scope and implementation notes

Update the identity verification screen in `infratrack_mobile/lib/screens/profile_page.dart` and the reporting screen in `infratrack_mobile/lib/screens/report_page.dart`. Prefer existing theme colors and local `Theme.of(context).brightness` checks; avoid adding dependencies or introducing a new global styling system. Preserve the existing category grid and center its last, single item without changing the order of categories.

## Verification

Add focused widget coverage for dark-mode surfaces/text and the centered final category, run the relevant report/verification tests and Flutter analysis, and check the light-mode tests for regressions. Do not run `flutter build` for this change.
