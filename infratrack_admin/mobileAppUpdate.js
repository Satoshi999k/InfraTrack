const githubLatestReleaseUrl =
  "https://api.github.com/repos/Satoshi999k/InfraTrack/releases/latest";
const githubReleaseFeedUrl =
  "https://github.com/Satoshi999k/InfraTrack/releases.atom";
const githubRequestTimeoutMs = 3_000;
const cacheDurationMs = 5 * 60 * 1_000;
const unavailableResponse = {
  status: 503,
  body: {
    error: "No compatible published Android APK release is available.",
  },
};

function decodeXmlEntities(value) {
  const namedEntities = {
    amp: "&",
    apos: "'",
    gt: ">",
    lt: "<",
    quot: '"',
  };
  return value.replace(
    /&(#x[0-9a-f]+|#\d+|amp|apos|gt|lt|quot);/gi,
    (entity, value) => {
      if (value[0] !== "#") {
        return namedEntities[value.toLowerCase()] ?? entity;
      }

      const codePoint =
        value[1].toLowerCase() === "x"
          ? Number.parseInt(value.slice(2), 16)
          : Number.parseInt(value.slice(1), 10);
      return codePoint <= 0x10ffff ? String.fromCodePoint(codePoint) : entity;
    },
  );
}

function releaseNotesFromAtomEntry(entry) {
  const content = /<content\b[^>]*>([\s\S]*?)<\/content>/i.exec(entry);
  if (!content) return "";

  return decodeXmlEntities(content[1])
    .replace(/<br\s*\/?>/gi, "\n")
    .replace(/<li\b[^>]*>/gi, "- ")
    .replace(/<\/li>/gi, "\n")
    .replace(/<\/(?:h[1-6]|p|div|ul|ol)>/gi, "\n")
    .replace(/<[^>]*>/g, "")
    .replace(/^([*-])[ \t]*(?:\r?\n[ \t]*)+/gm, "$1 ")
    .replace(/\n{3,}/g, "\n\n")
    .trim();
}

function releasesFromAtomFeed(feed) {
  if (typeof feed !== "string") return [];

  const releases = [];
  for (const [, entry] of feed.matchAll(
    /<entry\b[^>]*>([\s\S]*?)<\/entry>/gi,
  )) {
    const link = /<link\b[^>]*\bhref=(["'])(.*?)\1/i.exec(entry);
    if (!link) continue;

    let releaseUrl;
    try {
      releaseUrl = new URL(decodeXmlEntities(link[2]));
    } catch (error) {
      if (error instanceof TypeError) continue;
      throw error;
    }

    const tagPrefix = "/Satoshi999k/InfraTrack/releases/tag/";
    if (
      releaseUrl.protocol !== "https:" ||
      releaseUrl.hostname !== "github.com" ||
      !releaseUrl.pathname.startsWith(tagPrefix)
    ) {
      continue;
    }

    let tagName;
    try {
      tagName = decodeURIComponent(releaseUrl.pathname.slice(tagPrefix.length));
    } catch (error) {
      if (error instanceof URIError) continue;
      throw error;
    }
    if (!/^v?\d+\.\d+\.\d+(?:\+\d+)?$/.test(tagName)) continue;

    releases.push({
      tag_name: tagName,
      body: releaseNotesFromAtomEntry(entry),
      assets: [
        {
          name: "app-release.apk",
          browser_download_url: new URL(
            `${encodeURIComponent(tagName)}/app-release.apk`,
            "https://github.com/Satoshi999k/InfraTrack/releases/download/",
          ).href,
        },
      ],
    });
  }

  return releases;
}

async function getMobileAppUpdate(release, fetchImpl, signal) {
  if (!release || typeof release !== "object") return null;

  const tagName = release.tag_name;
  const match =
    typeof tagName === "string"
      ? /^v?(\d+\.\d+\.\d+)(?:\+(\d+))?$/.exec(tagName.trim())
      : null;
  if (!match) return null;

  const pubspecUrl = new URL(
    `${encodeURIComponent(tagName.trim())}/infratrack_mobile/pubspec.yaml`,
    "https://raw.githubusercontent.com/Satoshi999k/InfraTrack/",
  );
  const pubspecResponse = await fetchImpl(pubspecUrl, {
    headers: {
      Accept: "text/plain",
      "User-Agent": "InfraTrack-Mobile-App-Update",
    },
    signal,
  });
  if (!pubspecResponse.ok) {
    console.error(
      `GitHub release pubspec lookup returned HTTP ${pubspecResponse.status}.`,
    );
    return null;
  }

  const pubspec = await pubspecResponse.text();
  const versionLine =
    typeof pubspec === "string"
      ? /^version:\s*['"]?(\d+\.\d+\.\d+)\+(\d+)['"]?\s*$/m.exec(pubspec)
      : null;
  if (
    !versionLine ||
    versionLine[1] !== match[1] ||
    (match[2] && versionLine[2] !== match[2])
  ) {
    return null;
  }
  const rawBuildNumber = match[2] ?? versionLine[2];

  const buildNumber = Number(rawBuildNumber);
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

async function getMobileAppUpdateFromReleaseFeed(fetchImpl, signal) {
  const response = await fetchImpl(githubReleaseFeedUrl, {
    headers: {
      Accept: "application/atom+xml",
      "User-Agent": "InfraTrack-Mobile-App-Update",
    },
    signal,
  });
  if (!response.ok) {
    console.error(
      `GitHub release feed lookup returned HTTP ${response.status}.`,
    );
    return null;
  }

  const releases = releasesFromAtomFeed(await response.text());
  for (const release of releases) {
    const update = await getMobileAppUpdate(release, fetchImpl, signal);
    if (!update) continue;

    const assetResponse = await fetchImpl(update.apkUrl, {
      method: "HEAD",
      headers: { "User-Agent": "InfraTrack-Mobile-App-Update" },
      signal,
    });
    if (assetResponse.status === 404) continue;
    if (!assetResponse.ok) {
      console.error(
        `GitHub release APK lookup returned HTTP ${assetResponse.status}.`,
      );
      return null;
    }

    return update;
  }

  return null;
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

      let update = null;
      if (!response.ok) {
        if (response.status !== 404) {
          console.error(
            `GitHub release lookup returned HTTP ${response.status}.`,
          );
        }
      } else {
        const release = await response.json();
        update = await getMobileAppUpdate(
          release,
          fetchImpl,
          controller.signal,
        );
      }

      if (!update) {
        update = await getMobileAppUpdateFromReleaseFeed(
          fetchImpl,
          controller.signal,
        );
      }
      if (update) responseBody = { status: 200, body: update };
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
