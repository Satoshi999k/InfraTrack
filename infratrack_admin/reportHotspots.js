import { resolveReportLocation } from "./barangay-boundaries.js";

export function aggregateReportHotspots(reports) {
  const locations = new Map();

  for (const report of reports) {
    const resolvedLocation = resolveReportLocation({
      latitude: report.latitude,
      longitude: report.longitude,
      location: report.location,
      reporterBarangay: report.reporter_barangay,
    });
    const name = resolvedLocation || "Location not specified";
    const key = name.trim().toLowerCase();
    let hotspot = locations.get(key);

    if (!hotspot) {
      hotspot = { name, count: 0, categories: new Map() };
      locations.set(key, hotspot);
    }

    hotspot.count += 1;
    const category = String(report.category ?? "").trim();
    if (category) {
      hotspot.categories.set(
        category,
        (hotspot.categories.get(category) ?? 0) + 1,
      );
    }
  }

  return [...locations.values()]
    .map((hotspot) => ({
      name: hotspot.name,
      count: hotspot.count,
      categories: [...hotspot.categories]
        .sort(
          ([leftName, leftCount], [rightName, rightCount]) =>
            rightCount - leftCount || leftName.localeCompare(rightName),
        )
        .map(([category]) => category)
        .join(", "),
    }))
    .sort(
      (left, right) =>
        right.count - left.count || left.name.localeCompare(right.name),
    )
    .slice(0, 5);
}
