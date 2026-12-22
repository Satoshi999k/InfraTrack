import test from 'node:test';
import assert from 'node:assert/strict';
import { readFile } from 'node:fs/promises';
import { normalizeIssueText, computeDuplicateMatch, escalateIssueSeverity } from '../../automation.js';
import {
  getBarangayForCoordinates,
  resolveReportLocation,
  validateBarangayCoordinates,
} from '../../barangay-boundaries.js';

test('mobile community feed resolves the issue location from report coordinates', async () => {
  const server = await readFile(new URL('../../server.js', import.meta.url), 'utf8');
  const routeStart = server.indexOf('app.get("/api/mobile/issues"');
  const routeEnd = server.indexOf('app.get("/api/mobile/overview"', routeStart);
  const mobileIssueRoute = server.slice(routeStart, routeEnd);

  assert.match(mobileIssueRoute, /location:\s*resolveReportLocation\(\{/);
  assert.match(mobileIssueRoute, /reporterBarangay:\s*issue\.reporter_barangay/);
});

test('analytics hotspots resolve report locations from coordinates', async () => {
  const server = await readFile(new URL('../../server.js', import.meta.url), 'utf8');
  const routeStart = server.indexOf('app.get("/api/analytics"');
  const routeEnd = server.indexOf('app.get("/api/users"', routeStart);
  const analyticsRoute = server.slice(routeStart, routeEnd);

  assert.match(
    analyticsRoute,
    /SELECT r\.title,\s*r\.description,\s*r\.category,\s*r\.location,\s*u\.barangay AS reporter_barangay,\s*r\.latitude,\s*r\.longitude/,
  );
  assert.match(
    analyticsRoute,
    /aggregateReportHotspots\(reportsForThemes\)/,
  );
});

test("LGU support request route is restricted to in-scope barangay staff", async () => {
  const server = await readFile(new URL("../../server.js", import.meta.url), "utf8");
  const routeStart = server.indexOf(
    'app.post("/api/issues/:id/lgu-support-request"',
  );
  const routeEnd = server.indexOf('app.patch("/api/issues/:id"', routeStart);
  const supportRoute = server.slice(routeStart, routeEnd);

  assert.notEqual(routeStart, -1);
  assert.match(supportRoute, /req\.auth\.role !== "barangay_staff"/);
  assert.match(supportRoute, /getReportScope\(req\.auth\)\.allows\(report\)/);
  assert.match(supportRoute, /createLguSupportRequest/);
  assert.match(supportRoute, /requesterId:\s*req\.auth\.id/);
  assert.doesNotMatch(supportRoute, /SET\s+status\s*=|assigned_team\s*=/i);
});

test("barangay LGU support action shows request state and failures", async () => {
  const app = await readFile(new URL("../../src/App.jsx", import.meta.url), "utf8");
  const modals = await readFile(
    new URL("../../src/components/Modals.jsx", import.meta.url),
    "utf8",
  );

  assert.match(app, /onRequestLguSupport=\{async \(reportId\) =>/);
  assert.match(
    app,
    /\/issues\/\$\{encodeURIComponent\(reportId\)\}\/lgu-support-request/,
  );
  assert.match(modals, /user\?\.role === "barangay_staff"/);
  assert.match(modals, /Request LGU support/);
  assert.match(modals, /LGU notified/);
  assert.match(modals, /Could not notify LGU/);
});

test("LGU support notifications remain linked to the issue detail modal", async () => {
  const app = await readFile(new URL("../../src/App.jsx", import.meta.url), "utf8");

  assert.match(app, /"lgu_support_request"/);
  assert.match(
    app,
    /Number\(item\.id\)\s*===\s*Number\(notification\.report_id\)/,
  );
  assert.match(app, /setModal\(\{ type: "issue", \.\.\.issue \}\)/);
});

test('duplicate detection catches same-issue reports in the same barangay', () => {
  const existing = {
    id: 42,
    reporter_id: 17,
    category: 'Roads',
    location: 'Brgy. Central',
    title: 'Deep pothole along Rizal Street',
    latitude: 6.953,
    longitude: 126.228,
    created_at: '2026-09-19T08:00:00Z',
  };

  const current = {
    reporter_id: 17,
    category: 'Roads',
    location: 'Brgy. Central',
    title: 'Pothole on Rizal St near the market',
    latitude: 6.9531,
    longitude: 126.2282,
  };

  assert.equal(computeDuplicateMatch(current, existing), true);
  assert.equal(normalizeIssueText('Road repair near Rizal St.').includes('rizal'), true);
});

test('duplicate detection does not match reports from different residents', () => {
  const existing = {
    reporter_id: 17,
    category: 'Roads',
    location: 'Brgy. Central',
    title: 'Deep pothole along Rizal Street',
    latitude: 6.953,
    longitude: 126.228,
  };
  const current = {
    reporter_id: 18,
    category: 'Roads',
    location: 'Brgy. Central',
    title: 'Deep pothole along Rizal Street',
    latitude: 6.953,
    longitude: 126.228,
  };

  assert.equal(computeDuplicateMatch(current, existing), false);
});

test('duplicate detection does not match reports without resident identities', () => {
  const report = {
    category: 'Roads',
    location: 'Brgy. Central',
    title: 'Deep pothole along Rizal Street',
    latitude: 6.953,
    longitude: 126.228,
  };

  assert.equal(computeDuplicateMatch(report, { ...report, reporter_id: 17 }), false);
  assert.equal(computeDuplicateMatch({ ...report, reporter_id: 17 }, report), false);
});

test('priority escalation raises delayed items by urgency level', () => {
  assert.equal(escalateIssueSeverity('Low', 96), 'Medium');
  assert.equal(escalateIssueSeverity('Medium', 72), 'High');
  assert.equal(escalateIssueSeverity('High', 48), 'Critical');
  assert.equal(escalateIssueSeverity('Resolved', 24), 'Resolved');
});

test('priority escalation uses configured workflow thresholds', () => {
  const thresholds = { low: 24, medium: 12, high: 6 };
  assert.equal(escalateIssueSeverity('Low', 23, thresholds), 'Low');
  assert.equal(escalateIssueSeverity('Low', 24, thresholds), 'Medium');
  assert.equal(escalateIssueSeverity('Medium', 12, thresholds), 'High');
  assert.equal(escalateIssueSeverity('High', 6, thresholds), 'Critical');
});

test('barangay validation recognizes a report inside a valid subdivision', () => {
  assert.equal(getBarangayForCoordinates(6.9632, 126.2103), 'Brgy. Central');
  assert.equal(validateBarangayCoordinates({ latitude: 6.9632, longitude: 126.2103, location: 'Brgy. Central' }).valid, true);
  assert.equal(validateBarangayCoordinates({ latitude: 6.9632, longitude: 126.2103, location: 'Brgy. Dawan' }).valid, false);
});

test('report coordinates override the generic Mati City location for routing', () => {
  assert.equal(
    resolveReportLocation({
      latitude: 6.9450796,
      longitude: 126.2323952,
      location: 'Mati City',
    }),
    'Brgy. Matiao',
  );
});

test('unmapped public report coordinates resolve to the nearest Mati barangay', () => {
  assert.equal(
    resolveReportLocation({
      latitude: 6.95321,
      longitude: 126.21202,
      location: 'Mati City',
      reporterBarangay: 'Barangay Central',
    }),
    'Brgy. Central',
  );
  assert.equal(
    resolveReportLocation({ location: 'Mati City' }),
    'Mati City (barangay unverified)',
  );
});

test('reports without shared GPS use the reporter barangay when location is city-wide', () => {
  assert.equal(
    resolveReportLocation({
      location: 'Mati City',
      reporterBarangay: 'Barangay Central',
    }),
    'Brgy. Central',
  );
});

test('legacy unverified city locations use the reporter barangay when GPS is unavailable', () => {
  assert.equal(
    resolveReportLocation({
      location: 'Mati City (barangay unverified)',
      reporterBarangay: 'Barangay Central',
    }),
    'Brgy. Central',
  );
});

test('city fallback accepts Mati locations not covered by a barangay polygon', () => {
  assert.equal(
    validateBarangayCoordinates({
      latitude: 6.95321,
      longitude: 126.21202,
      location: 'Mati City',
    }).valid,
    true,
  );
});
