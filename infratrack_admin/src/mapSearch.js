const NOMINATIM_MIN_INTERVAL_MS = 1000;
const reverseGeocodeCache = new Map();
let lastNominatimRequestAt = 0;
let nominatimRequestQueue = Promise.resolve();

function fetchNominatim(url, options, fetchImpl) {
  const request = async () => {
    const wait = Math.max(
      0,
      lastNominatimRequestAt + NOMINATIM_MIN_INTERVAL_MS - Date.now(),
    );
    if (wait) {
      await new Promise((resolve) => setTimeout(resolve, wait));
    }

    lastNominatimRequestAt = Date.now();
    return fetchImpl(url, options);
  };

  const result = nominatimRequestQueue.then(request, request);
  nominatimRequestQueue = result.then(
    () => undefined,
    () => undefined,
  );
  return result;
}

export function buildLocalIssueMatches(issues, term) {
  const normalized = term.trim();
  if (!normalized) return [];

  const lower = normalized.toLowerCase();
  return issues
    .filter((issue) =>
      `${issue.title} ${issue.location} ${issue.public_id ?? ""}`
        .toLowerCase()
        .includes(lower),
    )
    .map((issue) => ({
      display_name: `Issue report: ${issue.title} · ${issue.location}`,
      lat: issue.latitude,
      lon: issue.longitude,
      issue,
    }));
}

export async function searchAddressLocations(
  term,
  issues,
  { fetchImpl = fetch, timeoutMs = 6000 } = {},
) {
  const normalized = term.trim();
  if (!normalized) return [];

  const url = `https://nominatim.openstreetmap.org/search?format=jsonv2&addressdetails=1&limit=5&countrycodes=ph&bounded=1&viewbox=126.15,6.85,126.35,7.05&q=${encodeURIComponent(`${normalized}, Mati City, Davao Oriental, Philippines`)}`;

  let timeout = null;

  try {
    const controller =
      typeof AbortController !== "undefined" ? new AbortController() : null;
    timeout = controller
      ? setTimeout(() => controller.abort(), timeoutMs)
      : null;
    const response = await fetchNominatim(
      url,
      {
        headers: {
          Accept: "application/json",
          "Accept-Language": "en",
        },
        signal: controller?.signal,
      },
      fetchImpl,
    );

    if (!response.ok) {
      throw new Error(`Geocoder request failed with status ${response.status}`);
    }

    const data = await response.json();
    if (Array.isArray(data) && data.length) {
      return data;
    }
  } catch (error) {
    const fallback = buildLocalIssueMatches(issues, normalized);
    if (fallback.length) {
      return fallback;
    }
    return [];
  } finally {
    if (timeout) clearTimeout(timeout);
  }

  return buildLocalIssueMatches(issues, normalized);
}

export function formatReverseGeocodedAddress(result) {
  const address =
    result?.address && typeof result.address === "object" ? result.address : {};
  const road = [address.road, address.pedestrian, address.footway].find(
    (value) => typeof value === "string" && value.trim(),
  );
  const houseNumber =
    typeof address.house_number === "string" ? address.house_number.trim() : "";

  if (road && houseNumber) {
    return { text: `${houseNumber} ${road}`, approximate: false };
  }

  const locality = [
    address.quarter,
    address.neighbourhood,
    address.suburb,
    address.village,
    address.hamlet,
    address.locality,
  ].find((value) => typeof value === "string" && value.trim());
  if (locality) return { text: locality, approximate: true };

  const nearbyPlace = road;

  return nearbyPlace
    ? { text: `Near ${nearbyPlace} (approx.)`, approximate: true }
    : null;
}

export function getIssueCoordinates(latitude, longitude) {
  const lat =
    typeof latitude === "number" ||
    (typeof latitude === "string" && latitude.trim())
      ? Number(latitude)
      : Number.NaN;
  const lon =
    typeof longitude === "number" ||
    (typeof longitude === "string" && longitude.trim())
      ? Number(longitude)
      : Number.NaN;
  if (
    !Number.isFinite(lat) ||
    !Number.isFinite(lon) ||
    Math.abs(lat) > 90 ||
    Math.abs(lon) > 180
  ) {
    return null;
  }

  return [lat, lon];
}

export function getIssueMapLayerConfig(layer) {
  if (layer === "satellite") {
    return {
      attribution:
        "Tiles &copy; Esri — Source: Esri, Maxar, Earthstar Geographics, and the GIS User Community",
      url: "https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}",
    };
  }

  return {
    attribution:
      '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>',
    url: "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
  };
}

export function reverseGeocodeCoordinates(
  latitude,
  longitude,
  { fetchImpl = fetch, timeoutMs = 6000 } = {},
) {
  const coordinates = getIssueCoordinates(latitude, longitude);
  if (!coordinates) {
    return Promise.reject(
      new TypeError("Valid latitude and longitude are required."),
    );
  }
  const [lat, lon] = coordinates;

  const cacheKey = `${lat.toFixed(7)},${lon.toFixed(7)}`;
  if (reverseGeocodeCache.has(cacheKey)) {
    return reverseGeocodeCache.get(cacheKey);
  }

  const url = `https://nominatim.openstreetmap.org/reverse?format=jsonv2&addressdetails=1&lat=${encodeURIComponent(lat)}&lon=${encodeURIComponent(lon)}`;
  const controller =
    typeof AbortController !== "undefined" ? new AbortController() : null;
  const timeout = controller
    ? setTimeout(() => controller.abort(), timeoutMs)
    : null;
  const request = fetchNominatim(
    url,
    {
      headers: {
        Accept: "application/json",
        "Accept-Language": "en",
      },
      signal: controller?.signal,
    },
    fetchImpl,
  )
    .then((response) => {
      if (!response.ok) {
        throw new Error(
          `Reverse geocoding failed with status ${response.status}`,
        );
      }
      return response.json();
    })
    .finally(() => {
      if (timeout) clearTimeout(timeout);
    });

  reverseGeocodeCache.set(cacheKey, request);
  return request;
}
