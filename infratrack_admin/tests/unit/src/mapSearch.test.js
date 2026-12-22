import test from "node:test";
import assert from "node:assert/strict";

import {
  formatReverseGeocodedAddress,
  getIssueCoordinates,
  getIssueMapLayerConfig,
  reverseGeocodeCoordinates,
  searchAddressLocations,
} from "../../../src/mapSearch.js";

test("falls back to local issue matches when the geocoder request fails", async () => {
  const issues = [
    {
      title: "Road repair",
      location: "Mati City",
      latitude: 6.95,
      longitude: 126.2,
    },
    {
      title: "Damaged drainage",
      location: "Dahican",
      latitude: 6.94,
      longitude: 126.27,
    },
  ];

  const results = await searchAddressLocations("road", issues, {
    fetchImpl: async () => {
      throw new Error("Failed to fetch");
    },
  });

  assert.equal(results.length, 1);
  assert.equal(
    results[0].display_name,
    "Issue report: Road repair · Mati City",
  );
});

test("returns Nominatim matches when the geocoder succeeds", async () => {
  const issues = [
    {
      title: "Road repair",
      location: "Mati City",
      latitude: 6.95,
      longitude: 126.2,
    },
  ];

  const results = await searchAddressLocations("dahican", issues, {
    fetchImpl: async () => ({
      ok: true,
      json: async () => [
        {
          lat: "6.946",
          lon: "126.26",
          display_name: "Dahican, Mati City, Davao Oriental",
        },
      ],
    }),
  });

  assert.equal(results.length, 1);
  assert.equal(results[0].display_name, "Dahican, Mati City, Davao Oriental");
});

test("formats mapped house numbers and streets as address details", () => {
  assert.deepEqual(
    formatReverseGeocodedAddress({
      address: {
        house_number: "12",
        road: "Central Road",
      },
    }),
    { text: "12 Central Road", approximate: false },
  );
});

test("labels street-only reverse geocoding results as approximate", () => {
  assert.deepEqual(
    formatReverseGeocodedAddress({
      address: {
        road: "Central Road",
      },
    }),
    { text: "Near Central Road (approx.)", approximate: true },
  );
});

test("prefers the mapped locality over a nearby residential area name", () => {
  assert.deepEqual(
    formatReverseGeocodedAddress({
      address: {
        residential: "Don Luis Village",
        suburb: "Magapo",
      },
    }),
    { text: "Magapo", approximate: true },
  );
});

test("prefers the mapped quarter over a nested neighborhood", () => {
  assert.deepEqual(
    formatReverseGeocodedAddress({
      address: {
        neighbourhood: "Don Luis Village",
        quarter: "Magapo",
        suburb: "Sainz",
      },
    }),
    { text: "Magapo", approximate: true },
  );
});

test("does not present a residential area as a street when locality is missing", () => {
  assert.equal(
    formatReverseGeocodedAddress({
      address: {
        residential: "Don Luis Village",
      },
    }),
    null,
  );
});

test("returns no address when the map has no street or locality details", () => {
  assert.equal(formatReverseGeocodedAddress({ address: {} }), null);
});

test("normalizes valid report coordinates for the issue map", () => {
  assert.deepEqual(
    getIssueCoordinates("6.95323", "126.21224"),
    [6.95323, 126.21224],
  );
});

test("rejects missing and out-of-range report coordinates for the issue map", () => {
  assert.equal(getIssueCoordinates(null, 126.21224), null);
  assert.equal(getIssueCoordinates(" ", 126.21224), null);
  assert.equal(getIssueCoordinates(91, 126.21224), null);
});

test("satellite issue maps use Esri imagery tiles and attribution", () => {
  assert.deepEqual(getIssueMapLayerConfig("satellite"), {
    url: "https://server.arcgisonline.com/ArcGIS/rest/services/World_Imagery/MapServer/tile/{z}/{y}/{x}",
    attribution:
      "Tiles &copy; Esri — Source: Esri, Maxar, Earthstar Geographics, and the GIS User Community",
  });
});

test("street issue maps keep OpenStreetMap tiles", () => {
  assert.deepEqual(getIssueMapLayerConfig("street"), {
    url: "https://{s}.tile.openstreetmap.org/{z}/{x}/{y}.png",
    attribution:
      '&copy; <a href="https://www.openstreetmap.org/copyright">OpenStreetMap</a>',
  });
});

test("reverse geocodes report coordinates with OpenStreetMap address details", async () => {
  let requestUrl;
  const result = await reverseGeocodeCoordinates(6.95323, 126.21224, {
    fetchImpl: async (url, options) => {
      requestUrl = new URL(url);
      assert.equal(options.headers["Accept-Language"], "en");
      return {
        ok: true,
        json: async () => ({
          address: {
            house_number: "12",
            road: "Central Road",
          },
        }),
      };
    },
  });

  assert.equal(requestUrl.origin, "https://nominatim.openstreetmap.org");
  assert.equal(requestUrl.pathname, "/reverse");
  assert.equal(requestUrl.searchParams.get("format"), "jsonv2");
  assert.equal(requestUrl.searchParams.get("addressdetails"), "1");
  assert.equal(requestUrl.searchParams.get("lat"), "6.95323");
  assert.equal(requestUrl.searchParams.get("lon"), "126.21224");
  assert.deepEqual(result.address, {
    house_number: "12",
    road: "Central Road",
  });
});

test("caches reverse geocoding requests for the same coordinates", async () => {
  let requestCount = 0;
  const fetchImpl = async () => {
    requestCount += 1;
    return {
      ok: true,
      json: async () => ({ address: { road: "Central Road" } }),
    };
  };

  const first = await reverseGeocodeCoordinates(8.12345, 120.12345, {
    fetchImpl,
  });
  const second = await reverseGeocodeCoordinates(8.12345, 120.12345, {
    fetchImpl,
  });

  assert.strictEqual(second, first);
  assert.equal(requestCount, 1);
});

test("spaces Nominatim requests at least one second apart", async () => {
  const requestTimes = [];
  const fetchImpl = async () => {
    requestTimes.push(Date.now());
    return {
      ok: true,
      json: async () => ({ address: { road: "Central Road" } }),
    };
  };

  await reverseGeocodeCoordinates(8.12346, 120.12346, { fetchImpl });
  await searchAddressLocations("Central Road", [], { fetchImpl });

  assert.ok(requestTimes[1] - requestTimes[0] >= 1000);
});

test("rejects invalid coordinates before contacting the map service", async () => {
  await assert.rejects(
    reverseGeocodeCoordinates(91, 126.21224, {
      fetchImpl: async () => {
        assert.fail("Invalid coordinates must not be sent to Nominatim");
      },
    }),
    /Valid latitude and longitude/,
  );
});

test("rejects blank coordinates before contacting the map service", async () => {
  await assert.rejects(
    reverseGeocodeCoordinates(null, "", {
      fetchImpl: async () => {
        assert.fail("Blank coordinates must not be sent to Nominatim");
      },
    }),
    /Valid latitude and longitude/,
  );
});
