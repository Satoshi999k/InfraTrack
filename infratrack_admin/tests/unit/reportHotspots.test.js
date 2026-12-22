import test from "node:test";
import assert from "node:assert/strict";

import { aggregateReportHotspots } from "../../reportHotspots.js";

test("groups generic city reports by GPS-derived barangay", () => {
  assert.deepEqual(
    aggregateReportHotspots([
      {
        category: "Streetlights",
        location: "Mati City (barangay unverified)",
        latitude: "6.9632",
        longitude: "126.2103",
      },
      {
        category: "Streetlights",
        location: "Mati City",
        latitude: 6.9633,
        longitude: 126.2104,
      },
      {
        category: "Drainage",
        location: "Brgy. Central",
        latitude: 6.9631,
        longitude: 126.2102,
      },
      {
        category: "Roads",
        location: "Mati City",
        latitude: null,
        longitude: null,
      },
    ]),
    [
      {
        name: "Brgy. Central",
        count: 3,
        categories: "Streetlights, Drainage",
      },
      {
        name: "Mati City (barangay unverified)",
        count: 1,
        categories: "Roads",
      },
    ],
  );
});

test("uses the reporter barangay for city-wide reports without GPS", () => {
  assert.deepEqual(
    aggregateReportHotspots([
      {
        category: "Roads",
        location: "Mati City",
        reporter_barangay: "Barangay Central",
      },
    ]),
    [{ name: "Brgy. Central", count: 1, categories: "Roads" }],
  );
});
