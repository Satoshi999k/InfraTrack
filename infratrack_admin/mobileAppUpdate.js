function trimmedString(value) {
  return typeof value === "string" ? value.trim() : "";
}

export function getMobileAppUpdateConfig(env = process.env) {
  const version = trimmedString(env.MOBILE_APP_VERSION);
  const rawBuildNumber = trimmedString(env.MOBILE_APP_BUILD_NUMBER);
  const rawApkUrl = trimmedString(env.MOBILE_APP_APK_URL);
  const releaseNotes = trimmedString(env.MOBILE_APP_RELEASE_NOTES);

  if (!version || !/^\d+$/.test(rawBuildNumber) || !rawApkUrl) return null;

  const buildNumber = Number(rawBuildNumber);
  if (!Number.isSafeInteger(buildNumber) || buildNumber < 1) return null;

  let apkUrl;
  try {
    apkUrl = new URL(rawApkUrl);
  } catch (error) {
    if (error instanceof TypeError) return null;
    throw error;
  }

  if (
    apkUrl.protocol !== "https:" ||
    !apkUrl.hostname ||
    apkUrl.username ||
    apkUrl.password
  ) {
    return null;
  }

  return {
    version,
    buildNumber,
    apkUrl: apkUrl.href,
    releaseNotes,
  };
}

export function getMobileAppUpdateResponse(env = process.env) {
  const update = getMobileAppUpdateConfig(env);
  if (!update) {
    return {
      status: 503,
      body: { error: "Mobile app update is not configured." },
    };
  }

  return { status: 200, body: update };
}
