const providers = [
  async (ip, fetchImpl, signal) => {
    const response = await fetchImpl(
      `https://ipwho.is/${encodeURIComponent(ip)}`,
      { signal },
    );
    if (!response.ok) throw new Error(`ipwho.is returned ${response.status}`);

    const data = await response.json();
    if (data.success === false) {
      throw new Error(data.message || "ipwho.is could not locate the address");
    }

    const latitude = Number(data.latitude);
    const longitude = Number(data.longitude);
    if (!Number.isFinite(latitude) || !Number.isFinite(longitude)) {
      throw new Error("ipwho.is returned invalid coordinates");
    }

    return {
      available: true,
      ip,
      source: "ipwho.is",
      latitude,
      longitude,
      city: data.city || null,
      region: data.region || null,
      country: data.country || null,
      isp: data.connection?.isp || data.isp || null,
      org: data.connection?.org || data.org || null,
    };
  },
  async (ip, fetchImpl, signal) => {
    const response = await fetchImpl(
      `https://ipinfo.io/${encodeURIComponent(ip)}/json`,
      { signal },
    );
    if (!response.ok) throw new Error(`ipinfo.io returned ${response.status}`);

    const data = await response.json();
    const [latitude, longitude] = String(data.loc || "")
      .split(",")
      .map(Number);
    if (
      data.bogon ||
      !Number.isFinite(latitude) ||
      !Number.isFinite(longitude)
    ) {
      throw new Error("ipinfo.io returned no usable location");
    }

    return {
      available: true,
      ip,
      source: "ipinfo.io",
      latitude,
      longitude,
      city: data.city || null,
      region: data.region || null,
      country: data.country || null,
      isp: null,
      org: data.org || null,
    };
  },
];

export async function lookupIpLocation(ip, fetchImpl = fetch) {
  let lastError;

  for (const provider of providers) {
    const controller = new AbortController();
    const timeout = setTimeout(() => controller.abort(), 5000);

    try {
      return await provider(ip, fetchImpl, controller.signal);
    } catch (error) {
      lastError = error;
    } finally {
      clearTimeout(timeout);
    }
  }

  throw new Error(
    `IP location providers unavailable: ${lastError?.message || "unknown error"}`,
  );
}
