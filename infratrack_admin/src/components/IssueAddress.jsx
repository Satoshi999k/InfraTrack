import { useEffect, useState } from "react";
import {
  formatReverseGeocodedAddress,
  getIssueCoordinates,
  reverseGeocodeCoordinates,
} from "../mapSearch.js";

export default function IssueAddress({ issue, onOpenMap, onAddressChange }) {
  const coordinates = getIssueCoordinates(issue.latitude, issue.longitude);
  const [latitude, longitude] = coordinates ?? [Number.NaN, Number.NaN];
  const hasCoordinates = Boolean(coordinates);
  const cacheKey = hasCoordinates
    ? `${latitude.toFixed(7)},${longitude.toFixed(7)}`
    : "no-coordinates";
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

  useEffect(() => {
    onAddressChange?.(addressText);
  }, [addressText, onAddressChange]);

  return (
    <small
      className="issue-address-detail"
      aria-live="polite"
      title={currentLookup.message}
    >
      {onOpenMap && hasCoordinates ? (
        <button
          type="button"
          className="issue-address-map-link"
          onClick={onOpenMap}
          aria-label={`Open report location map for ${addressText}`}
        >
          {addressText} <span aria-hidden="true">· Open map</span>
        </button>
      ) : (
        addressText
      )}
    </small>
  );
}
