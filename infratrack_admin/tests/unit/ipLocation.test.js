import test from "node:test";
import assert from "node:assert/strict";

import { lookupIpLocation } from "../../ipLocation.js";

const jsonResponse = (body, status = 200) =>
  new Response(JSON.stringify(body), {
    status,
    headers: { "Content-Type": "application/json" },
  });

test("IP location falls back when the primary provider rejects a lookup", async () => {
  const requests = [];
  const location = await lookupIpLocation("1.1.1.1", async (url) => {
    requests.push(url);
    if (url.startsWith("https://ipwho.is/")) {
      return jsonResponse({ success: false, message: "provider unavailable" });
    }
    return jsonResponse({
      ip: "1.1.1.1",
      loc: "-27.4679,153.0281",
      city: "Brisbane",
      region: "Queensland",
      country: "AU",
      org: "AS13335 Cloudflare, Inc.",
    });
  });

  assert.deepEqual(location, {
    available: true,
    ip: "1.1.1.1",
    source: "ipinfo.io",
    latitude: -27.4679,
    longitude: 153.0281,
    city: "Brisbane",
    region: "Queensland",
    country: "AU",
    isp: null,
    org: "AS13335 Cloudflare, Inc.",
  });
  assert.equal(requests.length, 2);
  assert.ok(requests[1].startsWith("https://ipinfo.io/"));
});

test("IP location uses the primary provider without querying a fallback on success", async () => {
  const requests = [];
  const location = await lookupIpLocation("1.1.1.1", async (url) => {
    requests.push(url);
    return jsonResponse({
      success: true,
      latitude: -27.4679,
      longitude: 153.0281,
      city: "Brisbane",
      region: "Queensland",
      country: "Australia",
      connection: { isp: "Cloudflare, Inc." },
    });
  });

  assert.equal(location.source, "ipwho.is");
  assert.equal(location.latitude, -27.4679);
  assert.equal(requests.length, 1);
});

test("IP location reports failure when neither provider returns usable coordinates", async () => {
  await assert.rejects(
    lookupIpLocation("1.1.1.1", async () => jsonResponse({ success: false })),
    /IP location providers unavailable/,
  );
});
