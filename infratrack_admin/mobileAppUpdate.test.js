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
      fetchImpl: async (url) => {
        if (
          url.toString() ===
          "https://api.github.com/repos/Satoshi999k/InfraTrack/releases/latest"
        ) {
          return githubResponse(invalidRelease);
        }
        return {
          ok: true,
          status: 200,
          text: async () => '<feed xmlns="http://www.w3.org/2005/Atom"></feed>',
        };
      },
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
    fetchImpl: async (url) => {
      fetchCount++;
      if (
        url.toString() ===
        "https://api.github.com/repos/Satoshi999k/InfraTrack/releases/latest"
      ) {
        return { ok: false, status: 404 };
      }
      return {
        ok: true,
        status: 200,
        text: async () => '<feed xmlns="http://www.w3.org/2005/Atom"></feed>',
      };
    },
  });

  await getResponse();
  const requestCountAfterFirstLookup = fetchCount;
  currentTime += 60_000;
  await getResponse();

  assert.equal(requestCountAfterFirstLookup, 2);
  assert.equal(fetchCount, requestCountAfterFirstLookup);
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

test("falls back to the public release feed when GitHub's API is rate-limited", async () => {
  const requested = [];
  const loggedErrors = [];
  const originalConsoleError = console.error;
  const feed = `<?xml version="1.0" encoding="UTF-8"?>
    <feed xmlns="http://www.w3.org/2005/Atom">
      <entry>
        <link href="https://github.com/Satoshi999k/InfraTrack/releases/tag/v1.0.5"/>
        <content type="html">&lt;p&gt;Refactor code structure&lt;/p&gt;</content>
      </entry>
      <entry>
        <link href="https://github.com/Satoshi999k/InfraTrack/releases/tag/v1.0.4-rc.1"/>
        <content type="html">&lt;p&gt;Preview&lt;/p&gt;</content>
      </entry>
      <entry>
        <link href="https://github.com/Satoshi999k/InfraTrack/releases/tag/v1.0.4"/>
        <content type="html">&lt;h2&gt;What&#39;s new&lt;/h2&gt;&lt;ul&gt;&lt;li&gt;Updated mobile app.&lt;/li&gt;&lt;/ul&gt;</content>
      </entry>
    </feed>`;
  const getResponse = createMobileAppUpdateFetcher({
    fetchImpl: async (url, options = {}) => {
      const requestUrl = url.toString();
      const method = options.method ?? "GET";
      requested.push([requestUrl, method]);

      if (
        requestUrl ===
        "https://api.github.com/repos/Satoshi999k/InfraTrack/releases/latest"
      ) {
        return { ok: false, status: 403 };
      }
      if (
        requestUrl === "https://github.com/Satoshi999k/InfraTrack/releases.atom"
      ) {
        return { ok: true, status: 200, text: async () => feed };
      }
      if (
        requestUrl ===
        "https://raw.githubusercontent.com/Satoshi999k/InfraTrack/v1.0.5/infratrack_mobile/pubspec.yaml"
      ) {
        return {
          ok: true,
          status: 200,
          text: async () => "name: infatrack\nversion: 1.0.4+5\n",
        };
      }
      if (
        requestUrl ===
        "https://raw.githubusercontent.com/Satoshi999k/InfraTrack/v1.0.4/infratrack_mobile/pubspec.yaml"
      ) {
        return {
          ok: true,
          status: 200,
          text: async () => "name: infatrack\nversion: 1.0.4+5\n",
        };
      }
      if (
        requestUrl ===
          "https://github.com/Satoshi999k/InfraTrack/releases/download/v1.0.4/app-release.apk" &&
        method === "HEAD"
      ) {
        return { ok: true, status: 200 };
      }
      throw new Error(
        `Unexpected release lookup request: ${method} ${requestUrl}`,
      );
    },
  });

  console.error = (...args) => loggedErrors.push(args);
  let result;
  try {
    result = await getResponse();
  } finally {
    console.error = originalConsoleError;
  }

  assert.deepEqual(requested, [
    [
      "https://api.github.com/repos/Satoshi999k/InfraTrack/releases/latest",
      "GET",
    ],
    ["https://github.com/Satoshi999k/InfraTrack/releases.atom", "GET"],
    [
      "https://raw.githubusercontent.com/Satoshi999k/InfraTrack/v1.0.5/infratrack_mobile/pubspec.yaml",
      "GET",
    ],
    [
      "https://raw.githubusercontent.com/Satoshi999k/InfraTrack/v1.0.4/infratrack_mobile/pubspec.yaml",
      "GET",
    ],
    [
      "https://github.com/Satoshi999k/InfraTrack/releases/download/v1.0.4/app-release.apk",
      "HEAD",
    ],
  ]);
  assert.deepEqual(result, {
    status: 200,
    body: {
      version: "1.0.4",
      buildNumber: 5,
      apkUrl:
        "https://github.com/Satoshi999k/InfraTrack/releases/download/v1.0.4/app-release.apk",
      releaseNotes: "What's new\n- Updated mobile app.",
    },
  });
  assert.equal(loggedErrors.length, 1);
  assert.match(loggedErrors[0][0], /HTTP 403/);
});

test("falls back to the feed when the API's latest release has no compatible APK", async () => {
  const feed = `<feed xmlns="http://www.w3.org/2005/Atom">
    <entry>
      <link href="https://github.com/Satoshi999k/InfraTrack/releases/tag/v1.0.4"/>
      <content type="html">&lt;p&gt;Updated mobile app.&lt;/p&gt;</content>
    </entry>
  </feed>`;
  const getResponse = createMobileAppUpdateFetcher({
    fetchImpl: async (url, options = {}) => {
      const requestUrl = url.toString();
      if (
        requestUrl ===
        "https://api.github.com/repos/Satoshi999k/InfraTrack/releases/latest"
      ) {
        return githubResponse({ ...release, tag_name: "v1.0.5+6", assets: [] });
      }
      if (
        requestUrl === "https://github.com/Satoshi999k/InfraTrack/releases.atom"
      ) {
        return { ok: true, status: 200, text: async () => feed };
      }
      if (
        requestUrl ===
        "https://raw.githubusercontent.com/Satoshi999k/InfraTrack/v1.0.4/infratrack_mobile/pubspec.yaml"
      ) {
        return {
          ok: true,
          status: 200,
          text: async () => "name: infatrack\nversion: 1.0.4+5\n",
        };
      }
      if (
        requestUrl ===
          "https://github.com/Satoshi999k/InfraTrack/releases/download/v1.0.4/app-release.apk" &&
        options.method === "HEAD"
      ) {
        return { ok: true, status: 200 };
      }
      throw new Error(`Unexpected release lookup request: ${requestUrl}`);
    },
  });

  assert.deepEqual(await getResponse(), {
    status: 200,
    body: {
      version: "1.0.4",
      buildNumber: 5,
      apkUrl:
        "https://github.com/Satoshi999k/InfraTrack/releases/download/v1.0.4/app-release.apk",
      releaseNotes: "Updated mobile app.",
    },
  });
});
