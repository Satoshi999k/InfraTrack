# Mobile Recovery and Selfie Screen Design

## Intent

Make password recovery and live selfie verification clear and usable in
InfraTrack's light and dark themes. Use the supplied lock-reset illustration and
give the selfie camera the full available screen width.

## Goals

- Keep password recovery as a normal full-screen route, with the page-style
  form surface shown in the supplied reference; do not present it as a dialog.
- Replace the reset icon with the supplied lock-reset artwork. Respect the
  selected theme across the page, including its app bar, form surface, text,
  fields, and messages.
- Remove the visible camera-frame diagnostic. Keep liveness instructions and
  progress, but let the camera preview reach both horizontal screen edges.
- Make the captured selfie review match the live preview by mirroring it
  horizontally, and upload a horizontally mirrored copy of the captured selfie,
  as selected by the user. Keep the camera plugin's live preview and the
  original camera file untouched for local face analysis.
- Apply dark theme colors throughout selfie verification, including progress,
  step indicators, status, and surrounding surfaces.

## Non-goals

- Do not copy Facebook's screen design or redesign the rest of registration.
- Do not change the reset API, liveness challenges, face-detection rules, or
  verification submission contract.
- Do not add a separate camera-only flow that hides the registration context.

## Approaches

- **Recovery layout:** Keep a full-screen route with the centered form surface,
  or remove the surface and place the form directly on the page. The selected
  approach is the page-style surface: it matches the supplied InfraTrack
  recovery reference while remaining a route, not a modal.
- **Camera layout:** Keep the preview inset inside the current card, make only
  the preview edge-to-edge while retaining instructions and status, or turn the
  entire page into an immersive camera screen. The selected approach is an
  edge-to-edge preview with the surrounding guidance preserved.
- **Selfie mirroring:** Mirror only the on-screen preview/review, or mirror the
  submitted image as well. The user selected mirroring the submitted image too.
  Create a transformed copy for upload rather than modifying the original
  capture used by local face analysis.

## Visual direction

- **Color:** Use the existing InfraTrack palette: Sand `#F3EFE6`, Navy
  `#0E3A4C`, Teal `#1B8A83`, and Clay `#C1592B` in light mode; Infra Night
  `#18191A`, Surface `#242526`, Control `#3A3B3C`, Text `#E4E6EB`, and Aqua
  `#75D5CF` in dark mode.
- **Type:** Keep the app's selected typeface through `infraHeading` and existing
  theme text styles. Do not introduce a new font.
- **Recovery layout:** A back app bar above a centered, bounded form surface:

  ```text
  [<  Password recovery]

        [lock-reset image]
        Forgot your password?
        Short explanation
        [email / code / password fields]
        [primary action]
  ```

- **Selfie layout:** Keep instructions and progress in the normal page flow;
  make only the camera viewport span the display width, then return to padded
  status and actions:

  ```text
  [<]
  [registration progress, title, liveness guidance]
  |                camera preview                 |
  [status and retake action]
  ```

- **Principles:** The provided lock artwork is the distinctive recovery mark.
  Keep surrounding UI quiet, use existing theme tokens consistently, and let
  the live camera dominate without hiding what the user must do.

## Constraints and implementation calls

- The existing reset route already uses `MaterialPageRoute`; preserve that
  navigation and remove any modal-like overlay behavior rather than adding a
  new route or dialog.
- Keep camera analysis on the original capture. Mirror the captured review and
  the image copy sent to the existing verification endpoint, but leave the live
  preview as provided by the camera plugin.
- Preserve safe-area handling and vertical scrolling on short devices. Keep
  existing registration and password-reset actions unchanged.
