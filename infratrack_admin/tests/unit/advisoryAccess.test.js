import test from "node:test";
import assert from "node:assert/strict";

import {
  canAccessCommentReport,
  getAdvisoryReadScope,
  getAdvisoryScope,
  getResidentScope,
  getReportScope,
} from "../../advisoryAccess.js";

test("barangay staff can moderate only reports about residents in their area", () => {
  const staff = { role: "barangay_staff", barangay: "Brgy. Central" };
  const report = {
    barangay: "Brgy. Dawan",
    audience: "All barangays",
    author_barangay: "Brgy. Dawan",
  };

  assert.equal(canAccessCommentReport(staff, report), false);
  assert.equal(
    canAccessCommentReport(staff, {
      ...report,
      author_barangay: "Barangay Central",
    }),
    true,
  );
  assert.equal(
    canAccessCommentReport({ role: "lgu" }, report),
    true,
  );
});

const reports = [
  { public_id: "CENTRAL-1", location: "Brgy. Central" },
  { public_id: "DAWAN-1", location: "Brgy. Dawan" },
  {
    public_id: "CENTRAL-GENERIC-1",
    location: "Mati City",
    reporter_barangay: "Barangay Central",
  },
  {
    public_id: "DAWAN-GENERIC-1",
    location: "Mati City",
    reporter_barangay: "Barangay Dawan",
  },
];

const advisories = [
  { id: 1, barangay: "Brgy. Central", audience: "Brgy. Central" },
  { id: 2, barangay: "Brgy. Dawan", audience: "Brgy. Dawan" },
  { id: 3, barangay: null, audience: "All barangays" },
];

function visibleRecords(records, scope) {
  return records.filter(scope.allows);
}

test("Central staff see Central reports and barangay-wide advisories only", () => {
  const staff = { role: "barangay_staff", barangay: "Brgy. Central" };
  const reportScope = getReportScope(staff, "r");
  const advisoryScope = getAdvisoryReadScope(staff, "a");

  assert.match(reportScope.sql, /report_owner\.barangay/);
  assert.deepEqual(reportScope.params, ["Brgy. Central", "Brgy. Central"]);
  assert.equal((reportScope.sql.match(/\?/g) ?? []).length, reportScope.params.length);
  assert.equal(
    advisoryScope.sql,
    " AND (a.barangay = ? OR a.audience = 'All barangays')",
  );
  assert.deepEqual(advisoryScope.params, ["Brgy. Central"]);
  assert.deepEqual(
    visibleRecords(reports, reportScope),
    [reports[0], reports[2]],
  );
  assert.deepEqual(visibleRecords(advisories, advisoryScope), [
    advisories[0],
    advisories[2],
  ]);
});

test("Dawan staff see Dawan reports and barangay-wide advisories only", () => {
  const staff = { role: "barangay_staff", barangay: "Brgy. Dawan" };
  const reportScope = getReportScope(staff, "r");
  const advisoryScope = getAdvisoryReadScope(staff, "a");

  assert.match(reportScope.sql, /report_owner\.barangay/);
  assert.deepEqual(reportScope.params, ["Brgy. Dawan", "Brgy. Dawan"]);
  assert.deepEqual(advisoryScope.params, ["Brgy. Dawan"]);
  assert.deepEqual(
    visibleRecords(reports, reportScope),
    [reports[1], reports[3]],
  );
  assert.deepEqual(visibleRecords(advisories, advisoryScope), [
    advisories[1],
    advisories[2],
  ]);
});

test("Central and Dawan staff cannot edit or archive another barangay's advisories", () => {
  const centralScope = getAdvisoryScope({
    role: "barangay_staff",
    barangay: "Brgy. Central",
  });
  const dawanScope = getAdvisoryScope({
    role: "barangay_staff",
    barangay: "Brgy. Dawan",
  });

  assert.equal(centralScope.sql, " AND advisories.barangay = ?");
  assert.deepEqual(centralScope.params, ["Brgy. Central"]);
  assert.deepEqual(dawanScope.params, ["Brgy. Dawan"]);
  assert.equal(centralScope.allows(advisories[0]), true);
  assert.equal(centralScope.allows(advisories[1]), false);
  assert.equal(dawanScope.allows(advisories[1]), true);
  assert.equal(dawanScope.allows(advisories[0]), false);
  assert.equal(centralScope.allows(advisories[2]), false);
  assert.equal(dawanScope.allows(advisories[2]), false);
});

test("LGU administrators retain city-wide advisory access", () => {
  const staff = { role: "barangay_staff", barangay: "Brgy. Central" };
  const lguScope = getAdvisoryReadScope({ role: "lgu" });
  const adminScope = getAdvisoryScope({ role: "admin" });

  assert.equal(lguScope.sql, "");
  assert.deepEqual(lguScope.params, []);
  assert.deepEqual(visibleRecords(advisories, lguScope), advisories);
  assert.equal(adminScope.sql, "");
  assert.deepEqual(adminScope.params, []);
  assert.deepEqual(visibleRecords(advisories, adminScope), advisories);
  assert.equal(getReportScope(staff).params[0], staff.barangay);
});

test("barangay staff see resident accounts despite label prefix differences", () => {
  const scope = getResidentScope({
    role: "barangay_staff",
    barangay: "Brgy. Central",
  });

  assert.match(scope.sql, /u\.barangay/);
  assert.deepEqual(scope.params, ["Brgy. Central"]);
  assert.equal((scope.sql.match(/\?/g) ?? []).length, scope.params.length);
  assert.equal(scope.allows({ barangay: "Barangay Central" }), true);
  assert.equal(scope.allows({ barangay: "Central" }), true);
  assert.equal(scope.allows({ barangay: "Brgy. Dawan" }), false);
});

test("report matching uses reporter barangay only for generic city locations", () => {
  const scope = getReportScope({
    role: "barangay_staff",
    barangay: "Central",
  });

  assert.equal(scope.allows(reports[2]), true);
  assert.equal(scope.allows(reports[3]), false);
  assert.match(scope.sql, /mati city \(barangay unverified\)/);
  assert.equal(
    scope.allows({
      location: "Brgy. Dawan",
      reporter_barangay: "Barangay Central",
    }),
    false,
  );
  assert.equal(
    scope.allows({
      location: "Mati City",
      latitude: 6.9450796,
      longitude: 126.2323952,
      reporter_barangay: "Barangay Central",
    }),
    false,
  );
  assert.match(scope.sql, /r\.latitude IS NULL/);
});

test("report matching routes generic city reports by GPS location, not reporter home", () => {
  const centralScope = getReportScope({
    role: "barangay_staff",
    barangay: "Brgy. Central",
  });
  const dawanScope = getReportScope({
    role: "barangay_staff",
    barangay: "Brgy. Dawan",
  });
  const report = {
    location: "Mati City",
    latitude: 6.9632,
    longitude: 126.2103,
    reporter_barangay: "Brgy. Dawan",
  };

  assert.equal(centralScope.allows(report), true);
  assert.equal(dawanScope.allows(report), false);
  assert.match(centralScope.sql, /MOD\(/);
  assert.doesNotMatch(
    centralScope.sql,
    /ST_Contains|ST_GeomFromText|POINT\(/,
  );
});
