import test from "node:test";
import assert from "node:assert/strict";

import {
  getMobileAppUpdateConfig,
  getMobileAppUpdateResponse,
} from "./mobileAppUpdate.js";

const validEnv = {
  MOBILE_APP_VERSION: "1.0.2",
  MOBILE_APP_BUILD_NUMBER: "3",
  MOBILE_APP_APK_URL: "https://downloads.example.test/InfraTrack-1.0.2.apk",
  MOBILE_APP_RELEASE_NOTES: "Improved reporting.",
};

test("returns normalized mobile update metadata from valid configuration", () => {
  assert.deepEqual(getMobileAppUpdateConfig(validEnv), {
    version: "1.0.2",
    buildNumber: 3,
    apkUrl: "https://downloads.example.test/InfraTrack-1.0.2.apk",
    releaseNotes: "Improved reporting.",
  });
});

test("returns null when required update configuration is missing", () => {
  assert.equal(getMobileAppUpdateConfig({}), null);
  assert.equal(
    getMobileAppUpdateConfig({
      ...validEnv,
      MOBILE_APP_APK_URL: " ",
    }),
    null,
  );
});

test("rejects build numbers that are not positive integers", () => {
  for (const buildNumber of ["0", "-1", "2.5", "2abc"]) {
    assert.equal(
      getMobileAppUpdateConfig({
        ...validEnv,
        MOBILE_APP_BUILD_NUMBER: buildNumber,
      }),
      null,
      `build number ${buildNumber} should be rejected`,
    );
  }
});

test("rejects malformed or non-HTTPS APK URLs", () => {
  for (const apkUrl of [
    "not-a-url",
    "http://downloads.example.test/app.apk",
    "javascript:alert(1)",
  ]) {
    assert.equal(
      getMobileAppUpdateConfig({ ...validEnv, MOBILE_APP_APK_URL: apkUrl }),
      null,
      `APK URL ${apkUrl} should be rejected`,
    );
  }
});

test("release notes are optional and normalized to an empty string", () => {
  const { MOBILE_APP_RELEASE_NOTES: _releaseNotes, ...env } = validEnv;

  assert.equal(getMobileAppUpdateConfig(env).releaseNotes, "");
});

test("available update metadata is returned with an HTTP success status", () => {
  assert.deepEqual(getMobileAppUpdateResponse(validEnv), {
    status: 200,
    body: {
      version: "1.0.2",
      buildNumber: 3,
      apkUrl: "https://downloads.example.test/InfraTrack-1.0.2.apk",
      releaseNotes: "Improved reporting.",
    },
  });
});

test("unconfigured update metadata returns an explicit unavailable response", () => {
  assert.deepEqual(getMobileAppUpdateResponse({}), {
    status: 503,
    body: { error: "Mobile app update is not configured." },
  });
});
