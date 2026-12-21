# Android APK Update Prompt Design

## Intent

Let InfraTrack residents who install shared APKs know when a newer Android
release is available and open its download link from the app.

## Goals

- Discover the latest published stable InfraTrack release from GitHub without
  per-release API environment changes.
- Check during Android startup and present a full-screen, optional update page
  when the release is newer than the installed build.
- Open the release's public HTTPS APK URL in the system browser; Android
  remains responsible for confirming and installing the APK.
- Keep startup non-blocking when GitHub is unavailable or no valid release is
  published.

## Non-goals and constraints

- No silent installation, forced update, Play Store integration, iOS updater,
  or APK-upload interface.
- The GitHub repository must be public so the API can read its release
  metadata without credentials.
- Each release tag must match the release version in the form
  `vMAJOR.MINOR.PATCH`, such as `v1.0.2`; the matching tagged
  `infratrack_mobile/pubspec.yaml` provides the Android build number.
- The release must include a public GitHub APK asset named `app-release.apk`.
- Preserve the Android application ID and release signing key, and increment
  the build number for each release.
- If update metadata cannot be fetched, the app continues normally and does
  not show an update page.

## Approaches

- **API-backed GitHub lookup (selected):** The existing public mobile API
  endpoint reads GitHub's latest-release API and caches the result briefly.
  The mobile app continues using the same API route and compares build
  numbers. This preserves compatibility with already-installed app versions,
  while making GitHub Releases the source of truth.
- **Direct mobile GitHub lookup:** Each app installation reads GitHub itself.
  This would make every device share GitHub's unauthenticated API rate limit
  and would not help existing app versions that already check the API.

## Proposed behavior

- `GET /api/mobile/app-update` reads
  `https://api.github.com/repos/Satoshi999k/InfraTrack/releases/latest`.
- Parse the stable version from `tag_name`, fetch the tagged
  `infratrack_mobile/pubspec.yaml`, and require its version name to match the
  release tag. Select the `app-release.apk` asset and return the existing
  update metadata shape: version, build number, APK URL, and release notes.
- Cache successful and unavailable lookups for five minutes; concurrent
  requests share one GitHub fetch.
- On Android startup, the app checks update metadata in the background. When
  a newer build exists, show a full-screen page above the app with release
  notes, **Update now**, and **Later**.
- **Update now** opens the HTTPS APK URL externally; **Later** dismisses the
  page for the current app session.
- Do not block sign-in, session restoration, or normal app use when the check
  fails or no published stable release is available.
- Publishing a release requires uploading the signed APK and publishing the
  matching release tag. The API does not require per-release metadata
  configuration or redeployment.

## Builder decisions

- Use the existing Node.js `fetch`, Flutter dependencies, and API route; add no
  dependencies or release secrets.
- Validate the tag, matching tagged pubspec version/build, and HTTPS GitHub
  asset URL before returning update metadata.
- Test GitHub response mapping, cache behavior, invalid/missing release assets,
  full-screen layout, prompt dismissal, and non-blocking startup.
