const githubLatestReleaseUrl =
  "https://api.github.com/repos/Satoshi999k/InfraTrack/releases/latest";
const githubRequestTimeoutMs = 3_000;
const cacheDurationMs = 5 * 60 * 1_000;
const unavailableResponse = {
  status: 503,
  body: {
    error: "No compatible published Android APK release is available.",
  },
};

function getMobileAppUpdate(release) {
  if (!release || typeof release !== "object") return null;

  const tagName = release.tag_name;
  const match =
    typeof tagName === "string"
      ? /^v?(\d+\.\d+\.\d+)\+(\d+)$/.exec(tagName.trim())
      : null;
  if (!match) return null;

  const buildNumber = Number(match[2]);
  if (!Number.isSafeInteger(buildNumber) || buildNumber < 1) return null;

  const assets = Array.isArray(release.assets) ? release.assets : [];
  const apkAsset =
    assets.find(
      (asset) =>
        typeof asset?.name === "string" &&
        asset.name.toLowerCase() === "app-release.apk",
    ) ??
    assets.find(
      (asset) =>
        typeof asset?.name === "string" &&
        asset.name.toLowerCase().endsWith(".apk"),
    );
  if (!apkAsset || typeof apkAsset.browser_download_url !== "string") {
    return null;
  }

  let apkUrl;
  try {
    apkUrl = new URL(apkAsset.browser_download_url);
  } catch (error) {
    if (error instanceof TypeError) return null;
    throw error;
  }

  if (
    apkUrl.protocol !== "https:" ||
    apkUrl.hostname !== "github.com" ||
    apkUrl.username ||
    apkUrl.password
  ) {
    return null;
  }

  return {
    version: match[1],
    buildNumber,
    apkUrl: apkUrl.href,
    releaseNotes: typeof release.body === "string" ? release.body.trim() : "",
  };
}

export function createMobileAppUpdateFetcher({
  fetchImpl = globalThis.fetch,
  now = Date.now,
} = {}) {
  let cachedResponse;
  let cacheExpiresAt = 0;
  let pendingRequest;

  async function fetchLatestRelease() {
    const controller = new AbortController();
    const timeout = setTimeout(
      () => controller.abort(),
      githubRequestTimeoutMs,
    );

    let responseBody = unavailableResponse;
    try {
      if (typeof fetchImpl !== "function") {
        throw new TypeError("Fetch is not available in this Node.js runtime.");
      }

      const response = await fetchImpl(githubLatestReleaseUrl, {
        headers: {
          Accept: "application/vnd.github+json",
          "X-GitHub-Api-Version": "2022-11-28",
          "User-Agent": "InfraTrack-Mobile-App-Update",
        },
        signal: controller.signal,
      });

      if (!response.ok) {
        if (response.status !== 404) {
          console.error(
            `GitHub release lookup returned HTTP ${response.status}.`,
          );
        }
      } else {
        const release = await response.json();
        const update = getMobileAppUpdate(release);
        if (update) responseBody = { status: 200, body: update };
      }
    } catch (error) {
      console.error("Could not retrieve the latest InfraTrack release.", error);
    } finally {
      clearTimeout(timeout);
    }

    cachedResponse = responseBody;
    cacheExpiresAt = now() + cacheDurationMs;
    return responseBody;
  }

  return async function getMobileAppUpdateResponse() {
    if (cachedResponse && now() < cacheExpiresAt) return cachedResponse;
    if (pendingRequest) return pendingRequest;

    pendingRequest = fetchLatestRelease();
    try {
      return await pendingRequest;
    } finally {
      pendingRequest = undefined;
    }
  };
}
