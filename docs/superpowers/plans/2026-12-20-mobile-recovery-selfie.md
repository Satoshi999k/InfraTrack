# Mobile Recovery and Selfie UX Implementation Plan

> **For agentic workers:** REQUIRED SUB-SKILL: Use superpowers:subagent-driven-development (recommended) or superpowers:executing-plans to implement this plan task-by-task. Steps use checkbox (`- [ ]`) syntax for tracking.

**Goal:** Improve mobile password recovery and selfie verification with the supplied reset artwork, complete dark-theme styling, a full-width camera preview, and a horizontally mirrored captured selfie upload.

**Architecture:** Keep password recovery on its existing page route and style it from the active theme. Add a small `dart:ui` image-transform helper that returns mirrored PNG bytes; use the raw camera file for local detection and send the mirrored bytes through the existing verification multipart field. Rework only the selfie page's layout and colors, leaving the camera plugin's live preview and liveness logic intact.

**Tech Stack:** Flutter/Dart, `dart:ui`, `camera`, `http`, `flutter_test`.

**Spec:** [2026-12-20-mobile-recovery-selfie-design.md](../specs/2026-12-20-mobile-recovery-selfie-design.md)

Run Flutter commands from `infratrack_mobile`.

## Global Constraints

- Keep password recovery as a normal full-screen route, with the page-style form surface shown in the supplied reference; do not present it as a dialog.
- Keep camera analysis on the original capture. Mirror the captured review and the image copy sent to the existing verification endpoint, but leave the live preview as provided by the camera plugin.
- Do not change the reset API, liveness challenges, face-detection rules, or verification submission contract.
- Preserve safe-area handling and vertical scrolling on short devices.
- Do not copy Facebook's screen design or redesign the rest of registration.
- Leave changes uncommitted for the user.

## Review Focus

- Invalid or undecodable camera image bytes must fail explicitly and must not be uploaded; Task 2 tests this.
- A selfie upload must use the mirrored PNG bytes, `.png` filename, and `image/png` media type; Task 3 tests this through the multipart request.
- Dark mode must give reset form, selfie status, and progress readable dark surfaces; Tasks 1 and 4 assert the resulting theme colors.
- Narrow devices must retain vertical scrolling while the camera viewport reaches the screen's full width; Task 4 checks the viewport bounds.
- When camera support is unavailable, the screen must preserve liveness guidance and not expose frame-debug text; Task 4 checks its fallback UI.

---

### Task 1: Password Recovery Artwork and Dark Theme

**Files:**
- Create: `infratrack_mobile/assets/icons/password_reset.png`
- Modify: `infratrack_mobile/pubspec.yaml`
- Modify: `infratrack_mobile/lib/main.dart` (`PasswordResetPage`)
- Test: `infratrack_mobile/test/password_reset_test.dart`

**Interfaces:**
- Consumes: Existing `PasswordResetPage` route, `buildInfraTheme`, and shared `_LoginField`.
- Produces: The reset icon asset at `assets/icons/password_reset.png`; password recovery colors derived from `Theme.of(context)`.

- [ ] **Step 1: Write the failing widget test**

Add a test named `password recovery uses the supplied icon and dark surfaces`. Pump `PasswordResetPage` in InfraTrack dark theme and assert the supplied `AssetImage` is present, the page and form use dark surfaces, and no `Dialog` is rendered. Preserve the existing email/code/reset success flow test.

- [ ] **Step 2: Run the test to verify it fails**

Run: `D:\flutter\bin\flutter.bat test test/password_reset_test.dart --plain-name "password recovery uses the supplied icon and dark surfaces"`

Expected: FAIL because the page still uses `Icons.lock_reset_outlined` and hard-coded light backgrounds.

- [ ] **Step 3: Add the image and theme the page**

Copy the supplied lock-reset image to `assets/icons/password_reset.png` and register that exact asset in `pubspec.yaml`. Replace the initial/reset-code icon with `Image.asset`; retain the success check icon. Derive scaffold, app bar, form surface, heading, supporting text, and messages from the active theme while leaving the route and reset actions unchanged.

- [ ] **Step 4: Run password recovery tests**

Run: `D:\flutter\bin\flutter.bat test test/password_reset_test.dart`

Expected: PASS, including the existing reset request and completion behavior.

### Task 2: Horizontal Image Transform

**Files:**
- Create: `infratrack_mobile/lib/selfie_image_transformer.dart`
- Create: `infratrack_mobile/test/selfie_image_transformer_test.dart`

**Interfaces:**
- Produces: `Future<Uint8List> mirrorImageHorizontally(Uint8List sourceBytes)` returning PNG bytes.
- Consumes: Flutter's `dart:ui` image codec; no additional package dependency.

- [ ] **Step 1: Write failing transform tests**

Add `mirrors image pixels horizontally` using a two-color test image and assert the output's left and right pixels are swapped while dimensions remain unchanged. Add `rejects invalid image bytes` and assert a clear `FormatException` is thrown.

- [ ] **Step 2: Run the tests to verify they fail**

Run: `D:\flutter\bin\flutter.bat test test/selfie_image_transformer_test.dart`

Expected: FAIL because `mirrorImageHorizontally` does not exist.

- [ ] **Step 3: Implement the transform**

Decode the input with `dart:ui`, draw it onto a `PictureRecorder` using a horizontal canvas flip, encode as PNG, and dispose codec/image resources in `finally` blocks. Throw `FormatException` when the input cannot be decoded; never return untransformed bytes as a fallback.

- [ ] **Step 4: Run the transform tests**

Run: `D:\flutter\bin\flutter.bat test test/selfie_image_transformer_test.dart`

Expected: PASS for horizontal pixel order, preserved dimensions, invalid input, and source-buffer immutability.

### Task 3: Use Mirrored Bytes for Verification Upload

**Files:**
- Modify: `infratrack_mobile/lib/screens/create_account_page.dart` (`_captureSelfie` and captured review)
- Modify: `infratrack_mobile/lib/main.dart` (import the transformer for the `part` file)
- Modify: `infratrack_mobile/lib/api_service.dart` (`submitVerificationDocuments`)
- Create: `infratrack_mobile/test/verification_document_upload_test.dart`

**Interfaces:**
- Consumes: `mirrorImageHorizontally(Uint8List)` from Task 2.
- Produces: Captured review bytes from the mirrored PNG and an `XFile.fromData` with MIME type `image/png`, passed with `selfieFilename: 'selfie-mirrored.png'`; local face analysis continues to receive the original `XFile`.

- [ ] **Step 1: Write a failing multipart upload test**

Add `verification upload sends mirrored selfie bytes as PNG`. Use `ApiService.httpClientFactory` with a mock login and verification response; assert the verification multipart field remains named `selfieImage`, its filename is `selfie-mirrored.png`, its media type is `image/png`, and its payload is the provided mirrored PNG bytes.

- [ ] **Step 2: Run the test to verify it fails**

Run: `D:\flutter\bin\flutter.bat test test/verification_document_upload_test.dart`

Expected: FAIL because `submitVerificationDocuments` currently sends the selfie through `MultipartFile.fromPath` and directly calls `request.send()`.

- [ ] **Step 3: Integrate mirror bytes and the existing test client**

In `_captureSelfie`, keep the original capture for `_FaceVerificationService.detect`, create mirrored PNG bytes for review and upload, and do not submit if transformation fails. In `ApiService.submitVerificationDocuments`, send the data-backed selfie via `MultipartFile.fromBytes`, using the explicit optional `selfieFilename` for filename/extension when provided and otherwise `selfieImage.name`. `XFile.fromData` ignores its `name` argument on native platforms, so pass the filename separately. Send through `httpClientFactory()` and close the client in `finally`, matching the injectable client pattern already used elsewhere in `ApiService`.

- [ ] **Step 4: Run upload and transform tests**

Run: `D:\flutter\bin\flutter.bat test test/selfie_image_transformer_test.dart test/verification_document_upload_test.dart`

Expected: PASS, with the existing server endpoint, multipart field names, and original capture analysis unchanged.

### Task 4: Edge-to-Edge, Theme-Aware Selfie Screen

**Files:**
- Modify: `infratrack_mobile/lib/main.dart` (`AppScroll` optional horizontal padding)
- Modify: `infratrack_mobile/lib/screens/create_account_page.dart` (`SelfieVerificationPage`, `_LivenessSteps`, `_StepIcon`)
- Modify: `infratrack_mobile/test/selfie_verification_ui_test.dart`

**Interfaces:**
- Consumes: Mirrored review bytes and upload behavior from Task 3.
- Produces: A camera viewport keyed as `ValueKey('selfie-camera-viewport')` for layout verification; a theme-aware full-width selfie screen without the frame-debug label.

- [ ] **Step 1: Write failing selfie-screen widget tests**

Add tests that assert the keyed camera viewport fills a 390-pixel test screen, the page and status use dark theme colors in dark mode, the liveness guidance remains visible, and no visible `Debug:` text is rendered when camera support is unavailable.

- [ ] **Step 2: Run the tests to verify they fail**

Run: `D:\flutter\bin\flutter.bat test test/selfie_verification_ui_test.dart`

Expected: FAIL because the current viewport is inset by page and card padding and the screen uses hard-coded light colors.

- [ ] **Step 3: Rework selfie layout and remove frame diagnostics**

Keep the title, progress, instructions, status, and actions in the scrollable page flow. Remove horizontal insets around the camera viewport while retaining padding for surrounding content. Apply existing InfraTrack light/dark tokens to the scaffold, app bar, surface, heading, instructions, liveness steps, status, and controls. Remove `_processedFrameCount`, `_frameDiagnostic`, and their visible label; preserve actionable status messages and developer logs.

- [ ] **Step 4: Run selfie-screen widget tests**

Run: `D:\flutter\bin\flutter.bat test test/selfie_verification_ui_test.dart`

Expected: PASS for full-width preview, retained guidance, dark contrast, and the camera-unavailable fallback without debug text.

### Final Verification

- [ ] Run focused tests:

  `D:\flutter\bin\flutter.bat test test/password_reset_test.dart test/selfie_image_transformer_test.dart test/verification_document_upload_test.dart test/selfie_verification_ui_test.dart`

- [ ] Run static analysis:

  `D:\flutter\bin\flutter.bat analyze`

- [ ] Run the full Flutter suite and report any failures by test name. Do not expand scope to unrelated existing failures.
