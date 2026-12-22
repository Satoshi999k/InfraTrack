import {
  barangayPolygons,
  resolveReportLocation,
} from "./barangay-boundaries.js";

export function getAdvisoryScope(user, tableAlias = "advisories") {
  if (user?.role !== "barangay_staff") {
    return { sql: "", params: [], allows: () => true };
  }

  return {
    sql: ` AND ${tableAlias}.barangay = ?`,
    params: [user.barangay],
    allows: (advisory) => advisory?.barangay === user.barangay,
  };
}

export function getAdvisoryReadScope(user, tableAlias = "a") {
  if (user?.role !== "barangay_staff") {
    return { sql: "", params: [], allows: () => true };
  }

  return {
    sql: ` AND (${tableAlias}.barangay = ? OR ${tableAlias}.audience = 'All barangays')`,
    params: [user.barangay],
    allows: (advisory) =>
      advisory?.barangay === user.barangay ||
      advisory?.audience === "All barangays",
  };
}

export function normalizeBarangayName(value) {
  return String(value ?? "")
    .trim()
    .toLowerCase()
    .replace(/^(?:brgy\.?|barangay)\s*/, "")
    .replace(/\s+/g, " ");
}

function normalizedBarangaySql(value) {
  return `TRIM(REPLACE(REPLACE(REPLACE(LOWER(TRIM(${value})), 'barangay ', ''), 'brgy. ', ''), 'brgy ', ''))`;
}

function getPointInPolygonSql(tableAlias, polygon) {
  const crossings = polygon.map(([latitude, longitude], index) => {
    const [previousLatitude, previousLongitude] =
      polygon[(index + polygon.length - 1) % polygon.length];
    const crossesLatitude = `((${latitude} > ${tableAlias}.latitude) <> (${previousLatitude} > ${tableAlias}.latitude))`;
    const crossesLongitude = `${tableAlias}.longitude < (${longitude} + ((${previousLongitude} - ${longitude}) * (${tableAlias}.latitude - ${latitude}) / NULLIF(${previousLatitude} - ${latitude}, 0)))`;
    return `CASE WHEN ${crossesLatitude} AND ${crossesLongitude} THEN 1 ELSE 0 END`;
  });

  return `MOD(${crossings.join(" + ")}, 2) = 1`;
}

function getCoordinateBarangaySql(tableAlias, barangay) {
  const entries = Object.entries(barangayPolygons);
  const targetIndex = entries.findIndex(
    ([name]) => normalizeBarangayName(name) === normalizeBarangayName(barangay),
  );
  if (targetIndex < 0) return "";

  const [targetName, targetPolygon] = entries[targetIndex];
  const targetPolygonSql = getPointInPolygonSql(tableAlias, targetPolygon);
  const allPolygonSql = entries
    .map(([, polygon]) => getPointInPolygonSql(tableAlias, polygon))
    .join(" OR ");
  const centroid = (polygon) =>
    polygon.reduce(
      (total, [latitude, longitude]) => [
        total[0] + latitude / polygon.length,
        total[1] + longitude / polygon.length,
      ],
      [0, 0],
    );
  const [targetLatitude, targetLongitude] = centroid(targetPolygon);
  const targetDistance = `(POW(${tableAlias}.latitude - ${targetLatitude}, 2) + POW(${tableAlias}.longitude - ${targetLongitude}, 2))`;
  const nearestConditions = entries
    .filter(([name]) => name !== targetName)
    .map(([name, polygon]) => {
      const otherIndex = entries.findIndex(([entryName]) => entryName === name);
      const [otherLatitude, otherLongitude] = centroid(polygon);
      const otherDistance = `(POW(${tableAlias}.latitude - ${otherLatitude}, 2) + POW(${tableAlias}.longitude - ${otherLongitude}, 2))`;
      return `${targetDistance} ${otherIndex < targetIndex ? "<" : "<="} ${otherDistance}`;
    })
    .join(" AND ");

  return `(
    (${targetPolygonSql})
    OR (
      ${tableAlias}.latitude BETWEEN 6.86 AND 7.05
      AND ${tableAlias}.longitude BETWEEN 126.14 AND 126.35
      AND NOT (${allPolygonSql})
      AND ${nearestConditions}
    )
  )`;
}

export function reportMatchesBarangay(report, barangay) {
  if (!normalizeBarangayName(barangay)) return false;
  const location = resolveReportLocation({
    latitude: report?.latitude,
    longitude: report?.longitude,
    location: report?.location,
    reporterBarangay: report?.reporter_barangay,
  });
  return normalizeBarangayName(location) === normalizeBarangayName(barangay);
}

export function getResidentScope(user, column = "u.barangay") {
  if (user?.role !== "barangay_staff") {
    return { sql: "", params: [], allows: () => true };
  }

  return {
    sql: ` AND ${normalizedBarangaySql(column)} = ${normalizedBarangaySql("?")}`,
    params: [user.barangay],
    allows: (resident) =>
      Boolean(normalizeBarangayName(user.barangay)) &&
      normalizeBarangayName(resident?.barangay) ===
        normalizeBarangayName(user.barangay),
  };
}

export function canAccessCommentReport(user, report) {
  return (
    getAdvisoryReadScope(user).allows(report) &&
    getResidentScope(user).allows({ barangay: report?.author_barangay })
  );
}

export function getReportScope(user, tableAlias = "r") {
  if (user?.role !== "barangay_staff") {
    return { sql: "", params: [], allows: () => true };
  }

  const coordinateBarangaySql = getCoordinateBarangaySql(
    tableAlias,
    user.barangay,
  );
  const coordinateScope = coordinateBarangaySql
    ? ` OR (${coordinateBarangaySql})`
    : "";

  return {
    sql: ` AND (
      ${normalizedBarangaySql(`${tableAlias}.location`)} = ${normalizedBarangaySql("?")}
      OR (
        LOWER(TRIM(${tableAlias}.location)) IN (
          '', 'mati', 'mati city', 'mati city (barangay unverified)'
        )
        AND ${tableAlias}.latitude IS NULL
        AND ${tableAlias}.longitude IS NULL
        AND EXISTS (
          SELECT 1 FROM users report_owner
          WHERE report_owner.id = ${tableAlias}.reporter_id
            AND ${normalizedBarangaySql("report_owner.barangay")} = ${normalizedBarangaySql("?")}
        )
      )
      ${coordinateScope}
    )`,
    params: [user.barangay, user.barangay],
    allows: (report) => reportMatchesBarangay(report, user.barangay),
  };
}
