import test from "node:test";
import assert from "node:assert/strict";

import { createMobileAppUpdateFetcher } from "./mobileAppUpdate.js";

const release = {
  tag_name: "v1.0.2+3",
  body: "Improved reporting.",
  assets: [
    {
      name: "checksums.txt",
      browser_download_url:
        "https://github.com/Satoshi999k/InfraTrack/releases/download/v1.0.2%2B3/checksums.txt",
    },
    {
      name: "app-release.apk",
      browser_download_url:
        "https://github.com/Satoshi999k/InfraTrack/releases/download/v1.0.2%2B3/app-release.apk",
    },
  ],
};

function githubResponse(json) {
  return {
    ok: true,
    status: 200,
    json: async () => json,
  };
}

test("maps the latest published GitHub release to mobile update metadata", async () => {
  let requestUrl;
  let requestOptions;
  const getResponse = createMobileAppUpdateFetcher({
    fetchImpl: async (url, options) => {
      requestUrl = url;
      requestOptions = options;
      return githubResponse(release);
    },
  });

  const result = await getResponse();

  assert.equal(
    requestUrl,
    "https://api.github.com/repos/Satoshi999k/InfraTrack/releases/latest",
  );
  assert.equal(requestOptions.headers.Accept, "application/vnd.github+json");
  assert.deepEqual(result, {
    status: 200,
    body: {
      version: "1.0.2",
      buildNumber: 3,
      apkUrl: release.assets[1].browser_download_url,
      releaseNotes: "Improved reporting.",
    },
  });
});

test("reads the build number from pubspec when a release tag contains only the version", async () => {
  const requestedUrls = [];
  const getResponse = createMobileAppUpdateFetcher({
    fetchImpl: async (url) => {
      const requestUrl = url.toString();
      requestedUrls.push(requestUrl);
      if (requestUrl.endsWith("/releases/latest")) {
        return githubResponse({ ...release, tag_name: "v1.0.2" });
      }
      return {
        ok: true,
        status: 200,
        text: async () => "name: infatrack\nversion: 1.0.2+3\n",
      };
    },
  });

  const result = await getResponse();

  assert.deepEqual(requestedUrls, [
    "https://api.github.com/repos/Satoshi999k/InfraTrack/releases/latest",
    "https://raw.githubusercontent.com/Satoshi999k/InfraTrack/v1.0.2/infratrack_mobile/pubspec.yaml",
  ]);
  assert.deepEqual(result, {
    status: 200,
    body: {
      version: "1.0.2",
      buildNumber: 3,
      apkUrl: release.assets[1].browser_download_url,
      releaseNotes: "Improved reporting.",
    },
  });
});

test("returns unavailable when the release tag has no build number or APK", async () => {
  for (const invalidRelease of [
    { ...release, tag_name: "v1.0.2-rc.1" },
    { ...release, assets: [release.assets[0]] },
  ]) {
    const getResponse = createMobileAppUpdateFetcher({
      fetchImpl: async () => githubResponse(invalidRelease),
    });

    assert.equal((await getResponse()).status, 503);
  }
});

test("caches and shares concurrent GitHub release lookups", async () => {
  let fetchCount = 0;
  const getResponse = createMobileAppUpdateFetcher({
    fetchImpl: async () => {
      fetchCount++;
      await new Promise((resolve) => setTimeout(resolve, 5));
      return githubResponse(release);
    },
  });

  const [first, concurrent] = await Promise.all([getResponse(), getResponse()]);
  const cached = await getResponse();

  assert.deepEqual(first, concurrent);
  assert.deepEqual(cached, first);
  assert.equal(fetchCount, 1);
});

test("caches unavailable GitHub results for five minutes", async () => {
  let fetchCount = 0;
  let currentTime = 1_000;
  const getResponse = createMobileAppUpdateFetcher({
    now: () => currentTime,
    fetchImpl: async () => {
      fetchCount++;
      return { ok: false, status: 404 };
    },
  });

  await getResponse();
  currentTime += 60_000;
  await getResponse();

  assert.equal(fetchCount, 1);
});

test("returns unavailable when GitHub cannot be reached", async () => {
  const loggedErrors = [];
  const originalConsoleError = console.error;
  console.error = (...args) => loggedErrors.push(args);
  const getResponse = createMobileAppUpdateFetcher({
    fetchImpl: async () => {
      throw new Error("network unavailable");
    },
  });

  try {
    assert.deepEqual(await getResponse(), {
      status: 503,
      body: {
        error: "No compatible published Android APK release is available.",
      },
    });
  } finally {
    console.error = originalConsoleError;
  }
  assert.equal(loggedErrors.length, 1);
});
