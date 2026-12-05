import { useEffect, useState } from "react";
import {
  buildIssueMapUrl,
  formatReverseGeocodedAddress,
  reverseGeocodeCoordinates,
} from "../mapSearch.js";

export default function IssueAddress({ issue, linkToMap = false }) {
  const latitude = Number(issue.latitude);
  const longitude = Number(issue.longitude);
  const hasCoordinateValues = [issue.latitude, issue.longitude].every(
    (value) =>
      (typeof value === "number" || typeof value === "string") &&
      String(value).trim() !== "",
  );
  const hasCoordinates =
    hasCoordinateValues &&
    issue.latitude != null &&
    issue.latitude !== "" &&
    issue.longitude != null &&
    issue.longitude !== "" &&
    Number.isFinite(latitude) &&
    Number.isFinite(longitude) &&
    Math.abs(latitude) <= 90 &&
    Math.abs(longitude) <= 180;
  const cacheKey = hasCoordinates
    ? `${latitude.toFixed(7)},${longitude.toFixed(7)}`
    : "no-coordinates";
  const mapUrl = linkToMap
    ? buildIssueMapUrl(issue.latitude, issue.longitude)
    : null;
  const [lookup, setLookup] = useState(null);

  useEffect(() => {
    let active = true;
    if (!hasCoordinates) {
      setLookup({ cacheKey, status: "unavailable" });
      return () => {
        active = false;
      };
    }

    setLookup({ cacheKey, status: "loading" });
    reverseGeocodeCoordinates(latitude, longitude).then(
      (result) => {
        if (active) {
          setLookup({
            cacheKey,
            status: "complete",
            address: formatReverseGeocodedAddress(result),
          });
        }
      },
      (error) => {
        if (active) {
          setLookup({
            cacheKey,
            status: "error",
            message:
              error instanceof Error ? error.message : "Address lookup failed",
          });
        }
      },
    );

    return () => {
      active = false;
    };
  }, [cacheKey, hasCoordinates, latitude, longitude]);

  const currentLookup =
    lookup?.cacheKey === cacheKey
      ? lookup
      : { status: hasCoordinates ? "loading" : "unavailable" };
  let addressText = "Address not listed on map";
  if (currentLookup.status === "loading") {
    addressText = "Looking up street address…";
  } else if (currentLookup.status === "error") {
    addressText = "Address lookup failed";
  } else if (currentLookup.status === "unavailable") {
    addressText = "Street address unavailable";
  } else if (currentLookup.address) {
    addressText = currentLookup.address.text;
  }

  return (
    <small
      className="issue-address-detail"
      aria-live="polite"
      title={currentLookup.message}
    >
      {mapUrl ? (
        <a
          className="issue-address-map-link"
          href={mapUrl}
          target="_blank"
          rel="noopener noreferrer"
          aria-label={`Open report location in OpenStreetMap: ${addressText}`}
        >
          {addressText}
        </a>
      ) : (
        addressText
      )}
    </small>
  );
}
