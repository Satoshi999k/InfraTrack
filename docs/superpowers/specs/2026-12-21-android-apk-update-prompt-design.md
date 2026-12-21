# Android APK Update Prompt Design

## Intent

Let InfraTrack residents who install shared APKs know when a newer Android
release is available and open its download link from the app.

## Goals

- Check for a newer Android build during app startup without delaying access to
  the app when the check is slow or unavailable.
- Show an optional, dismissible prompt with release notes and **Update now** /
  **Later** actions.
- Open the release's public HTTPS APK URL in the system browser; Android remains
  responsible for confirming and installing the APK.
- Keep release metadata centrally configurable through the existing API.

## Non-goals and constraints

- No silent installation, forced update, Play Store integration, iOS updater, or
  APK-upload interface.
- The API provides metadata only; the APK must live at a stable public HTTPS
  URL, not on ephemeral server storage.
- Android must accept the new APK as an update to the installed app. Preserve
  the application ID and release signing key, and increment the build number
  for each release.
- If update metadata cannot be fetched, the app continues normally and does not
  show an update prompt.

## Approaches

- **API-backed metadata (selected):** Add a public, unauthenticated API endpoint
  that returns the latest app version, Android build number, APK URL, and
  optional release notes. The mobile app compares the build number with its
  installed build and prompts only when the server's build is newer. This
  centralizes release metadata but requires an API deployment and updating
  server configuration for each release.
- **Static release manifest:** Host a JSON manifest alongside the release APK
  and have the app check that URL directly. This avoids backend changes, but
  release metadata is managed separately from the API.

The API-backed approach was selected because InfraTrack already uses the
production API from the mobile app and it gives one central place to publish
release metadata. The update prompt is optional, not mandatory.

## Proposed behavior

- Add a public Android update endpoint under `/api/mobile/` that returns the
  latest version/build, download URL, and release notes from server environment
  configuration. It does not depend on authentication or the database.
- On Android startup, fetch update metadata in the background and compare build
  numbers, not version-name strings.
- Once the main app screen is available, show a branded dialog only when a
  newer build exists. **Update now** opens the HTTPS APK URL; **Later** dismisses
  the dialog.
- Do not block sign-in, session restoration, or normal app use on network or
  configuration errors. Do not repeatedly show a dismissed prompt during the
  same app session.
- Configure the release values and APK URL in the API hosting environment.
  Publishing a release remains a manual step: upload the signed APK to durable
  public HTTPS storage, then update the API configuration and deploy it.

## Builder decisions

- Choose field names, validation, and error handling consistent with existing
  server and mobile API patterns.
- Use the project's existing dependencies where suitable; add only the
  maintained Flutter package(s) needed to read the installed build number and
  open the external APK URL.
- Add focused backend and Flutter tests for valid update metadata, no-update
  behavior, update prompting, dismissal, and non-blocking fetch failure.
