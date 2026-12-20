# Dark-Mode Polish for Verification and Reporting Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Make identity verification and report submission readable in dark mode, center the Electric Poles category in its final row, and keep the existing light theme and behavior intact.

**Architecture:** Keep the change local to `IdentityVerificationPage` and `ReportPage`, using the existing `infraDark*` palette and brightness-aware widget styles. Add widget tests for visible surfaces, text contrast, dialogs, and the final category position; do not change global theme behavior.

**Tech Stack:** Flutter, Dart, Flutter widget tests, `appearance_preferences.dart` theme colors.

**Spec:** `docs/superpowers/specs/2026-12-19-dark-mode-report-verification-design.md`

## Global Constraints

- Preserve the existing light-mode appearance.
- Reuse existing dark palette values: background `#18191A`, surface `#242526`, control `#3A3B3C`, border `#3E4042`, text `#E4E6EB`, muted text `#B0B3B8`, accent `#75D5CF`.
- Keep report submission, location, media, and identity-verification behavior unchanged.
- Do not redesign unrelated screens or change global theme behavior.
- Do not build a release APK or commit changes.

## Review Focus

- Dark versus light theme: each screen must use contrasting text and surfaces in both modes. Test in Tasks 1 and 2.
- Verification status variations: verified, pending, and rejected states must retain readable status content. Test in Task 1.
- Empty or unavailable location and missing evidence: location status, refresh affordance, and add-evidence placeholder must stay readable. Test in Task 2.
- Odd category count: the fifth category must be centered while the first four remain in their current two-column order. Test in Task 2.
- Dark modal surfaces: camera/video picker, location-permission prompt, and report-submission progress dialog must use readable dark colors. Test in Task 2.

---

### Task 1: Theme the Identity Verification Screen

**Files:**
- Modify: `infratrack_mobile/lib/screens/profile_page.dart`
- Modify: `infratrack_mobile/test/profile_page_design_test.dart`

**Interfaces:**
- Consumes: `infraDarkSurface`, `infraDarkControl`, `infraDarkBorder`, `infraDarkText`, `infraDarkMutedText`, and `infraDarkAccent` from `appearance_preferences.dart`.
- Produces: a brightness-aware `IdentityVerificationPage`; no public API changes.

- [ ] **Step 1: Write failing widget tests** named `identity verification uses readable dark surfaces` and `identity verification statuses stay readable in light and dark modes`. Render `IdentityVerificationPage` through `infraLocalizedTestApp` with `buildInfraTheme` for both brightnesses and mocked `/mobile/profile` responses for verified, pending, and rejected statuses. Assert the app-bar foreground, checklist surface, checklist title/subtitle, privacy-note text, and status content use visible theme colors.
- [ ] **Step 2: Run the tests and verify the current hardcoded colors fail.**

Run: `Set-Location infratrack_mobile; flutter test test/profile_page_design_test.dart`
Expected: FAIL on the hardcoded navy/white/teal surfaces or text in dark mode.

- [ ] **Step 3: Update `IdentityVerificationPage` and `_IdentityStep` in `profile_page.dart`.** Derive colors from `Theme.of(context).brightness`; use the existing dark surface/control/border/text/muted/accent tokens for the app bar, checklist, row labels, and privacy notice. Keep status colors and the existing light colors.
- [ ] **Step 4: Run the identity verification tests and confirm they pass in both brightness modes.**

Run: `Set-Location infratrack_mobile; flutter test test/profile_page_design_test.dart`
Expected: PASS.

### Task 2: Theme the Report Form and Center Its Final Category

**Files:**
- Modify: `infratrack_mobile/lib/screens/report_page.dart`
- Modify: `infratrack_mobile/test/report_submission_test.dart`

**Interfaces:**
- Consumes: the existing theme tokens listed in Global Constraints and the verified report-page test setup from `report_submission_test.dart`.
- Produces: brightness-aware report form cards, controls, and dialogs; centered fifth category; no report-flow API changes.

- [ ] **Step 1: Write failing widget tests** named `report form surfaces and labels follow dark theme`, `electric poles is centered in the final category row`, and `report camera location and progress dialogs use dark surfaces`. Extend the existing verified-profile and fake-geolocation setup in `report_submission_test.dart`; render through `infraLocalizedTestApp` with `buildInfraTheme`. Assert contrast for headings, add-evidence placeholder, category buttons, location card, description field, assessment/privacy notes, camera/video picker, location prompt, and submission progress dialog. Assert the Electric Poles button center aligns with the grid center.
- [ ] **Step 2: Run the tests and verify the current hardcoded colors and fifth-item placement fail.**

Run: `Set-Location infratrack_mobile; flutter test test/report_submission_test.dart`
Expected: FAIL on the light-only surfaces/text and left-aligned Electric Poles button.

- [ ] **Step 3: Update `ReportPage` and its private report widgets in `report_page.dart`.** Use theme brightness to select existing dark palette colors for headings, evidence, categories, location, description, assessment/privacy cards, camera/video bottom sheet, location prompt, and submission dialog. Keep current light colors. Center the final category in its own row without changing category order or tap behavior.
- [ ] **Step 4: Run the report-page tests in dark and light modes and confirm they pass.**

Run: `Set-Location infratrack_mobile; flutter test test/report_submission_test.dart`
Expected: PASS.

### Task 3: Verify the Combined Change

**Files:**
- Test: `infratrack_mobile/test/profile_page_design_test.dart`
- Test: `infratrack_mobile/test/report_submission_test.dart`

- [ ] **Step 1: Run both focused widget test files.**

Run: `Set-Location infratrack_mobile; flutter test test/profile_page_design_test.dart test/report_submission_test.dart`
Expected: PASS.

- [ ] **Step 2: Run Flutter analysis and patch whitespace validation.**

Run: `Set-Location infratrack_mobile; flutter analyze`
Expected: `No issues found!`

Run: `git diff --check`
Expected: no output and exit code 0.

- [ ] **Step 3: Confirm no release build or commit was created.**
